#----------------------------------------------------------------
#  hand_over_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-27: Created
#
#----------------------------------------------------------------

# Covers core_hand_over.rbx: what the player set for the Quests window goes from Player.ini to the
# Mod Framework once, never over what they set there, and leaves Player.ini once it is written.

require_relative "bridge_support"

# Player.ini and the framework's settings file, and whether the framework may write its file.
$player_ini = {}
$ini = {}
$writable = true
$log = []
# Stands in for the loader's log and Player.ini in $player_ini.
module MGQ_Multiplayer
  module Log; def self.write(message); $log << message; end; end
  module Player
    def self.setting(key); $player_ini[key]; end
    def self.store(key, value); $player_ini[key] = value.to_s; true; end
    def self.change(changes); changes.each { |key, value| value.nil? ? $player_ini.delete(key) : $player_ini[key] = value.to_s }; true; end
  end
end
# Stands in for the game's scenes.
module SceneManager; def self.scene; nil; end; end

load_script "core_hotkeys"
framework = FakeBridge.new
FakeEdit.new(framework, FakeUi.new(framework)) { ["", 0] }
open_framework(framework)
framework.answer("ini.read") { |_file| $ini.dup }
framework.answer("ini.write") { |(_file, values)| $writable ? ($ini = values.dup; true) : false }
load_script "core_hand_over"

keybinds = Mod_Framework::Hotkeys
# Starts the game with a Player.ini and a settings file of the framework, hands over and lets the
# framework write its file, as the next frame does; tells the Quests keybind's key in both layouts,
# whether faces show, and what Player.ini holds after.
start = lambda do |player, settings|
  $player_ini = player
  $ini = settings
  $log.clear
  Mod_Framework::Settings.load
  MGQ_MpHandOver.run
  Mod_Framework::Settings.flush(true)
  Mod_Framework::Settings.load
  [keybinds.code(:mf_quests, :classic), keybinds.code(:mf_quests, :wasd), Mod_Framework::Additions.quest_faces?, $player_ini]
end
old = { "key_overview_quests" => "55", "key_overview_quests_wasd" => "56", "quest_portraits" => "Faces", "name" => "Me" }

check("the key bound in each layout and the faces picked go to the Mod Framework, and Player.ini keeps none of them", start.call(old.dup, {}), [0x37, 0x38, true, { "name" => "Me" }])
handed = $ini.dup
check("the next start keeps them", start.call({ "name" => "Me" }, handed), [0x37, 0x38, true, { "name" => "Me" }])
check("a player who changed nothing, or put it back, follows the Mod Framework's defaults, which its file keeps no copy of",
      [start.call({ "key_overview_quests" => "76", "key_overview_quests_wasd" => "", "quest_portraits" => "Sprites" }, {}), $ini.keys.grep(/quests|portraits/)],
      [[0x4C, 0x4C, false, {}], []])
check("what the player set in the Mod Framework stays", start.call(old.dup, { "key_mf_quests" => "57", "key_mf_quests_wasd" => "", "ui_additions_quest_portraits" => "1" }),
      [0x39, 0x4C, false, { "name" => "Me" }])
check("a key the player bound to another keybind since stays that keybind's, and Quests keeps its default, which the log says",
      [start.call({ "key_overview_quests" => "55", "key_wheel" => "55" }, {}), keybinds.code(:mgq_online_wheel, :classic), $log.grep(/hand-over: the Quests keybind/)],
      [[0x4C, 0x4C, false, { "key_wheel" => "55" }], 0x37, ["hand-over: the Quests keybind does not take 7, the key of Action Wheel now (classic)"]])
remembered = { "hotkey.mgq_online_overview_quests" => "Multiplayer\t75\t76\t[MGQ Online Hotkeys] Quests\tHelp.\t76\t76" }
check("the keybind the Mod Framework remembers for the old window is forgotten, with nothing to hand over too",
      [start.call({}, remembered), $ini.keys.grep(/overview_quests/)], [[0x4C, 0x4C, false, {}], []])
check("a keybind another took the key from stays without one", start.call({ "key_overview_quests" => "none" }, {}), [0, 0x4C, false, {}])
$writable = false
check("while the Mod Framework cannot write its file Player.ini keeps everything", start.call(old.dup, {}).last, old)
$writable = true
