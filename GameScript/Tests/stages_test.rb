#----------------------------------------------------------------
#  stages_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-15: Checked that an old framework gets only the scripts that ask for its update and that the hooks hear of every change of their sleep
#      Paulinchen  2026-11-18: Dropped the check of the Discord invite a restart carried, which no restart carries any more
#      Paulinchen  2026-11-12: Checked that Multiplayer offers the update of a Mod Framework 0.1.0 while only the framework keeps the mod off
#      Paulinchen  2026-11-11: Expected the Mod Framework version the mod requires, whichever it is, in the line without the framework
#      Paulinchen  2026-11-07: Checked that the title's Multiplayer command is greyed through disabled: only while the mod cannot run
#      Paulinchen  2026-11-06: Checked that a script that did not load keeps the mod off, its hooks asleep, and tells the player once
#                            - Checked that the game's message box tells where to get a Mod Framework that is not installed
#      Paulinchen  2026-11-01: Dropped the check of a tag the package declares in the mod's folder
#      Paulinchen  2026-10-31: Checked that the mod stays off without the Mod Framework, and logs whether the framework keeps it off and keeps the game running behind other windows as its first stage loads
#      Paulinchen  2026-10-30: Created
#
#----------------------------------------------------------------

# Covers how Multiplayer.rb loads: without the Mod Framework all at once, under it as a Title mod,
# its title part as the game starts and the rest as the player enters the game, with the hooks
# asleep in a game entered without the mod or once a script did not load.

require_relative "support"
require "fileutils"
require "tmpdir"

source = File.read(File.expand_path("../Multiplayer.rb", __dir__), :encoding => "UTF-8")

$calls = []
$log = []
$loaded = []
$msgboxes = []

# Stands in for RGSS's message box, noting each text in $msgboxes.
def msgbox(*texts); $msgboxes << texts.join; end

# The parts of MGQ_Multiplayer the stages call, standing in for the DLL, the hooks and the log.
module MGQ_Multiplayer
  SCRIPTS_DIR = "Scripts"
  SCRIPT_EXTENSION = ".rbx"
  SCRIPTS = %w[core_hooks ui world coop battles]
  BOOT_SCRIPTS = %w[core_hooks ui]
  UPDATE_SCRIPTS = %w[ui]
  WORLD_SCRIPTS = %w[world]
  module Log; def self.write(line); $log << line; end; def self.settle(open); $calls << [:settled, open]; end; def self.flush; end; end
  def self.start; $calls << :start; end
  def self.log_framework_gap; $calls << :framework_gap; end
  def self.install_hooks; $calls << :hooks; end
  def self.available?; true; end
  def self.closing(error); $calls << [:closing, error]; end
end
MGQ_Multiplayer.module_eval(source[/  MOD_FRAMEWORK_REQUIRED = .*\n/])
MGQ_Multiplayer.module_eval(source[/  def self\.path\(name\)\n.*?\n  end\n/m])
MGQ_Multiplayer.module_eval(source[/  def self\.load_scripts\(names = SCRIPTS, part = false\)\n.*?\n  end\n/m])
MGQ_Multiplayer.module_eval(source[/  def self\.load_script\(name, part\)\n.*?\n  end\n/m])
MGQ_Multiplayer.module_eval(source[/  HALF_LOADED_MESSAGE = .*\n/])
MGQ_Multiplayer.module_eval(source[/  HALF_LOADED_SECONDS = .*\n/])
MGQ_Multiplayer.module_eval(source[/  def self\.half_loaded\?\n.*?\n  end\n/m])
MGQ_Multiplayer.module_eval(source[/  def self\.stay_off\n.*?\n  end\n/m])
MGQ_Multiplayer.module_eval(source[/  def self\.framework_too_old\?\n.*?\n  end\n/m])
MGQ_Multiplayer.module_eval(source[/  def self\.framework_update_needed\?\n.*?\n  end\n/m])
MGQ_Multiplayer.module_eval(source[/  module Stages\n.*?\n  end\n/m])
Mod_Framework.define_singleton_method(:toast) { |text, options = {}| $calls << [:toast, text, options]; nil }

# Stands in for the game's scenes.
module SceneManager; def self.scene; :title; end; end

# Stands in for the title's commands, which a pick turns off and an answer gives back.
class StandInCommands
  # Whether the commands take the input.
  attr_reader :active

  # Makes them take the input.
  def initialize; @active = true; end
  # Lets them take the input.
  def activate; @active = true; end
  # Stops them taking the input.
  def deactivate; @active = false; end
  # Answers that they are still shown.
  def disposed?; false; end
end

# Stands in for the reach into the game's private fields: the title's commands are $commands.
module MGQ_MpGame; def self.get(_object, field); field == :command_window ? $commands : nil; end; end

# Puts the stages back as they were before the game started.
def fresh_stages
  $calls.clear
  $loaded.clear
  MGQ_Multiplayer.instance_variable_set(:@loaded, [])
  MGQ_Multiplayer.instance_variable_set(:@half_loaded, nil)
  stages = MGQ_Multiplayer::Stages
  [:@staged, :@everything_loaded, :@world_loaded].each { |name| stages.instance_variable_set(name, nil) }
  stages.instance_variable_set(:@waiting, [])
end

Dir.mktmpdir do |game|
  Dir.chdir(game) do
    folder = File.join("Patch", "Multiplayer", "Scripts")
    FileUtils.mkdir_p(folder)
    File.write(File.join(folder, "core_hooks.rbx"), "module MGQ_MpHooks; def self.sleep_while(&asleep); $asleep = asleep; set_gates; end; def self.set_gates; $sleeps = $asleep.call; end; end\n$loaded << 'core_hooks'\n")
    %w[ui coop battles].each { |name| File.write(File.join(folder, "#{name}.rbx"), "$loaded << '#{name}'\n") }
    # The world screens, opened and told of a restart in $calls.
    File.write(File.join(folder, "world.rbx"), "$loaded << 'world'\n" \
               "module MGQ_MpWorld; def self.open_world_screen(scene); $calls << [:world_screen, scene]; end; end\n" \
               "module MGQ_MpWorldMods; def self.restarted_for(world); $calls << [:restarted_for, world]; end; end\n")

    # Without the Mod Framework, which the files a player removed took away.
    framework_mods = Mod_Framework.send(:remove_const, :Mods)
    fresh_stages
    $log.clear
    MGQ_Multiplayer::Stages.when_loaded("test") { $calls << :loaded }
    MGQ_Multiplayer::Stages.boot
    check("without the framework no script loads and the mod stays off, saying why in one line and where to get it in the game's message box",
          [$calls, $loaded, MGQ_Multiplayer::Stages.staged?, $log, $msgboxes],
          [[[:settled, false]], [], false, ["Monster Girl Quest! Online needs the Mod Framework #{MGQ_Multiplayer::MOD_FRAMEWORK_REQUIRED} or newer, which is not installed"],
           ["Monster Girl Quest! Online needs the Mod Framework, which is not installed. Get it from https://mgqonline.org/mods, then start the game again."]])
    check("and no world enters", MGQ_Multiplayer::Stages.enter("the world W"), false)
    Mod_Framework.const_set(:Mods, framework_mods)

    # Under the Mod Framework.
    module ::Mod_Framework
      module Mods
        @commands = []
        @enter_blocks = []
        @parts = []
        @restarts = {}
        class << self
          attr_reader :commands, :parts, :entered_by, :restarts
          def after_restart(name, tag, &block); @restarts[name] = block; end
          attr_accessor :entered
          def title_command(name, options = {}, &block); @commands << [name, options, block]; :command; end
          def on_enter(tag, &block); @enter_blocks << [tag, block]; end
          def entered?; @entered == true; end
          def on_entered(tag, &block); @told = block; end
          def load_part(path)
            @parts << path
            file = File.join("Patch", "Multiplayer", path)
            eval(File.read(file), TOPLEVEL_BINDING, file)
            true
          end
          def enter(reason, options = {})
            return false if @entered

            @entered = true
            @told.call(true) if @told
            @entered_by = [reason, options]
            @enter_blocks.each { |_tag, block| block.call }
            true
          end
        end
      end
      module Hooks; def self.loading; yield; end; end
      module Run
        @closings = []
        class << self
          attr_reader :closings
          def on_start(tag, options = {}, &block); block.call; end
          def on_close(tag, &block); @closings << block; end
        end
      end
    end
    fresh_stages
    MGQ_Multiplayer::Stages.when_loaded("test") { $calls << :loaded }
    Mod_Framework.define_singleton_method(:keep_running=) { |on| $calls << [:keep_running, on] }
    MGQ_Multiplayer::Stages.boot
    name, options, picked = Mod_Framework::Mods.commands.first
    check("under the framework the title's Multiplayer command comes after Continue, greyed only while the DLL does not run",
          [name, options[:after], options[:disabled].call(:window)], ["Multiplayer", :continue, false])
    check("as the game starts the DLL starts, the log says whether the framework keeps the mod off, the game keeps running behind other windows and the first stage loads through the framework, which counts the mod as used",
          [$calls, Mod_Framework::Mods.parts, $loaded], [[:start, :framework_gap, [:keep_running, true], :hooks], %w[Scripts/core_hooks.rbx Scripts/ui.rbx], %w[core_hooks ui]])
    check("the hooks sleep only in a game entered without the mod", [$asleep.call, MGQ_Multiplayer::Stages.staged?], [false, true])
    picked.call(:window)
    check("the command loads the world screens through the framework and opens one", [Mod_Framework::Mods.parts.last, $loaded.last, $calls.last], ["Scripts/world.rbx", "world", [:world_screen, :title]])
    picked.call(:window)
    check("and loads them once", $loaded.count("world"), 1)
    Mod_Framework::Mods.restarts["multiplayer.rejoin"].call("w9")
    check("a restart the framework made for a world's mods enters that world again", $calls.last, [:restarted_for, "w9"])
    Mod_Framework::Mods.restarts["multiplayer.open"].call(nil)
    check("one an update made opens the world screen", $calls.last, [:world_screen, :title])

    $calls.clear
    MGQ_Multiplayer::Stages.enter("the world W")
    check("a world enters through the framework, which loads the rest of the scripts in their order, as do the blocks that waited",
          [Mod_Framework::Mods.entered_by, $loaded.last(2), $calls], [["the world W", {}], %w[coop battles], [:loaded]])
    check("then the hooks stay awake", [$asleep.call, $sleeps], [false, false])
    Mod_Framework::Run.closings.first.call
    check("and the framework writes how the game closes", $calls.last, [:closing, nil])

    # A restart for a world's mods loads the world screens before it enters the world again.
    fresh_stages
    Mod_Framework::Mods.entered = false
    Mod_Framework::Mods.instance_variable_set(:@enter_blocks, [])
    MGQ_Multiplayer::Stages.boot
    Mod_Framework::Mods.restarts["multiplayer.rejoin"].call("w8")
    check("a restart the framework made for a world's mods loads the world screens and enters that world again", [$loaded, $calls.last], [%w[core_hooks ui world], [:restarted_for, "w8"]])

    # A game entered without the mod, turned off after the game started.
    fresh_stages
    Mod_Framework::Mods.entered = false
    Mod_Framework::Mods.instance_variable_set(:@enter_blocks, [])
    MGQ_Multiplayer::Stages.boot
    Mod_Framework::Mods.instance_variable_set(:@enter_blocks, [])
    Mod_Framework::Mods.enter("New Game")
    check("a game entered without the mod loads none of its rest and its hooks sleep", [$loaded, $asleep.call, $sleeps], [%w[core_hooks ui], true, true])

    # A Mod Framework 0.1.0, older than the mod needs, while the mod's own DLL started and every
    # script loaded, with Mods.require as 0.1.0 has it: it asks, or waits for the mod lists.
    fresh_stages
    $log.clear
    $commands = StandInCommands.new
    asked = []
    waiting = []
    $answer = :declined
    framework_version = Mod_Framework::VERSION
    Mod_Framework.send(:remove_const, :VERSION)
    Mod_Framework.const_set(:VERSION, "0.1.0")
    Mod_Framework::Mods.define_singleton_method(:require) do |name, version, options = {}, &done|
      asked << [name, version, options]
      if $answer == :waiting
        waiting << done
        next :waiting
      end
      done.call($answer)
      $answer
    end
    MGQ_Multiplayer.define_singleton_method(:available?) { false }
    MGQ_Multiplayer.instance_variable_set(:@available, true)
    Mod_Framework::Mods.instance_variable_set(:@commands, [])
    MGQ_Multiplayer::Stages.boot
    _name, options, picked = Mod_Framework::Mods.commands.first
    greyed = options[:disabled].call(:window)
    MGQ_Multiplayer.instance_variable_set(:@available, false)
    greyed_without_dll = options[:disabled].call(:window)
    MGQ_Multiplayer.instance_variable_set(:@available, true)
    check("with an old framework the command stays on, but greyed once the mod's own DLL did not start", [greyed, greyed_without_dll], [false, true])

    required = MGQ_Multiplayer::MOD_FRAMEWORK_REQUIRED
    answer = picked.call(:window)
    check("picking it asks the framework for its own update, which opens the world screen after the restart, and loads no world screen",
          [asked.last, answer, $loaded.include?("world")],
          [["mod-framework", required, { :have => "0.1.0", :title => "Mod Framework", :reason => "Multiplayer needs a newer Mod Framework.", :action => "multiplayer.open" }],
           :off, false])
    check("going back gives the title's commands the input again, and the log tells both",
          [$commands.active, $log.last(2)],
          [true, ["asking the Mod Framework to update itself from 0.1.0 to #{required}, which Multiplayer needs", "the Mod Framework update to #{required}: declined"]])

    $answer = :waiting
    $calls.clear
    picked.call(:window)
    looking = [$commands.active, $calls.select { |call| call.is_a?(Array) && call[0] == :toast }]
    waiting.shift.call(:restarting)
    check("while the mod lists load the title says the update is looked up, and an update that restarts keeps the commands off",
          [looking, $commands.active], [[false, [[:toast, "Looking up the Mod Framework update on the website.", { :severity => :info }]]], false])

    $answer = :unavailable
    $commands = StandInCommands.new
    Mod_Framework::Mods.restarts["multiplayer.open"].call(nil)
    Mod_Framework::Mods.entered = false
    Mod_Framework::Mods.enter("New Game")
    check("an old framework, whose hooks have no gates, gets only the scripts that ask for its update, entering the game included", $loaded, %w[ui])
    check("the restart after an update of only MGQ Online asks the same instead of opening the world screen",
          [asked.length, asked.last[0], $calls.any? { |call| call.is_a?(Array) && call[0] == :world_screen }, $commands.active], [3, "mod-framework", false, true])
    Mod_Framework.send(:remove_const, :VERSION)
    Mod_Framework.const_set(:VERSION, framework_version)
    MGQ_Multiplayer.define_singleton_method(:available?) { true }
    MGQ_Multiplayer.instance_variable_set(:@available, nil)

    # A script of the rest that did not load, such as an old copy the Mod Framework refused, while
    # the player starts a New Game.
    fresh_stages
    $log.clear
    Mod_Framework::Mods.entered = false
    Mod_Framework::Mods.instance_variable_set(:@enter_blocks, [])
    MGQ_Multiplayer::Stages.boot
    MGQ_Multiplayer::Stages.when_loaded("test") { $calls << :loaded }
    File.delete(File.join(folder, "world.rbx"))
    Mod_Framework::Mods.enter("New Game")
    Mod_Framework::Mods.restarts["multiplayer.open"].call(nil)
    Mod_Framework::Mods.restarts["multiplayer.rejoin"].call("w7")
    reached = $calls.select { |call| call == :loaded || (call.is_a?(Array) && [:world_screen, :restarted_for].include?(call[0])) }
    check("a script that did not load keeps the mod off for the game session: its hooks sleep, and nothing that waited for every script nor any world screen runs",
          [$sleeps, reached], [true, []])
    check("the log names the script that did not load once and the player sees one notice that the mod did not load",
          [$log.last(2), $calls.select { |call| call.is_a?(Array) && call[0] == :toast }],
          [["loaded 2 of 3 scripts, not world", "Monster Girl Quest! Online is off for this game session, since some of its scripts did not load"],
           [[:toast, MGQ_Multiplayer::HALF_LOADED_MESSAGE, { :severity => :error, :seconds => MGQ_Multiplayer::HALF_LOADED_SECONDS }]]])
  end
end
