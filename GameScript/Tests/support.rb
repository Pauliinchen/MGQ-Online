#----------------------------------------------------------------
#  support.rb
#
#  Changelog:
#      Paulinchen  2026-12-23: Let a test move the time the scripts measure by hand
#      Paulinchen  2026-12-15: Loaded the Mod Framework before core_hooks.rbx, whose hooks it carries
#      Paulinchen  2026-11-08: Handed the classes shared before the Great Decision as the DLL tells them
#      Paulinchen  2026-11-06: Checked that every stand-in of the Mod Framework's engine patches the engine's own module
#                            - Wrote a Classic party's table out instead of reading a recorded one
#      Paulinchen  2026-11-05: Kept a message sent as the scripts hand it instead of writing and reading it as a copy of the DLL's codec
#                            - Handed the Classic party's table recorded in fixtures/story/classic.json instead of building it as a copy of the C# one
#                            - Handed the story tables' self switch rules as the DLL's rows
#                            - Wrote and read each message field by its kind, as the DLL's MessageFields does
#                            - Dropped the export table's checks and wrote messages as the DLL does for the stand-ins of the world room and the battle channel
#                            - Loaded the story's ids with the table the DLL hands
#                            - Let a test move the scripts' clock, the bridge's frame, by hand
#      Paulinchen  2026-11-01: Stood in for a wheel of the Mod Framework
#      Paulinchen  2026-10-31: Loaded the Mod Framework's scripts before the mod's, as the game does
#      Paulinchen  2026-10-28: Stood in for the game's sizes and chest flags the DLL reads from its events database
#                            - Kept the script's own Classic party's table for the test that builds it
#      Paulinchen  2026-10-24: Counted the key frames as the tests count the game's
#      Paulinchen  2026-10-23: Loaded the bridge, closed, with the first script
#                            - Loaded story_keys.rbx after story_state.rbx, with the Classic party's table the DLL builds
#                            - Stood in for a Raid World's story mapping with a table of the earlier Raid personal lists
#      Paulinchen  2026-10-13: Named the mod folder as Multiplayer.rb does
#      Paulinchen  2026-10-12: Collected the log lines a block writes
#      Paulinchen  2026-10-08: Stood in for watching keys
#      Paulinchen  2026-10-07: Read each DLL export's signature from the table in Multiplayer.rb
#      Paulinchen  2026-10-06: Refused a DLL call whose arguments differ from its signature
#                            - Loaded Zlib
#      Paulinchen  2026-10-04: Followed the scripts to their new names
#      Paulinchen  2026-10-03: Loaded core_game_access.rbx before the first script too
#                            - Loaded core_log.rbx before the first script too
#      Paulinchen  2026-10-02: Loaded core_hooks.rbx before the first script
#      Paulinchen  2026-09-30: Created
#
#----------------------------------------------------------------

# What every test file shares: checks that count and report, and loading the mod's scripts outside
# RGSS. Each test file runs in a Ruby process of its own (see run.rb), since each brings its own
# stand-ins for the game.

# RGSS has Zlib built in, which the scripts use as it is.
require "zlib"
require "json"

# Folder of the mod's scripts in the repository.
SCRIPTS_DIR = File.expand_path("../Multiplayer/Scripts", __dir__)

# The Mod Framework, whose keys, look and boxes the mod's scripts use as they load.
require_relative "framework_support"

# The mod folder as Multiplayer.rb names it, which the scripts build their files' paths on.
module MGQ_Multiplayer; MOD_DIR = "Patch\\Multiplayer"; end

# Stands in for a wheel of the Mod Framework, for a test that loads no wheel: open while its block
# answers true.
StandInWheel = Struct.new(:block) do
  # Answers whether the wheel is open.
  def open?; block.call ? true : false; end
end

# Counts a test file's checks and reports them once the file ends.
module Checks
  @count = 0
  @failures = 0

  # Compares a value with the expected one and prints the result.
  #
  # @param label [String] What is checked.
  # @param actual [Object] What came out.
  # @param expected [Object] What should have.
  def self.check(label, actual, expected)
    @count += 1
    ok = actual == expected
    @failures += 1 unless ok
    puts "#{ok ? 'ok  ' : 'FAIL'} #{label}#{ok ? '' : ": #{actual.inspect} (expected #{expected.inspect})"}"
  end

  # Prints how many checks ran and how many failed, and ends the process with 1 when one failed.
  #
  # @param error [Exception, nil] What stopped the file early, nil when it ran to its end.
  def self.finish(error)
    stopped = error && !error.is_a?(SystemExit) ? ", stopped by #{error.class}: #{error.message}" : ""
    puts "#{@count} checks, #{@failures.zero? ? 'all passed' : "#{@failures} FAILED"}#{stopped}"
    exit(1) unless @failures.zero?
  end
end

# Checks a value, see Checks.check.
#
# @param label [String] What is checked.
# @param actual [Object] What came out.
# @param expected [Object] What should have.
def check(label, actual, expected)
  Checks.check(label, actual, expected)
end

# A message as the scripts hand it to the DLL to send (world.send, served.send and the like), for the
# stand-ins of the world room and the battle channel: its fields by name as handed, its body under
# :payload. The C# tests own how the DLL writes and reads a message.
#
# @param fields [Hash] The fields.
# @param body [String] The body.
# @return [Hash] The message.
def sent_message(fields, body = "")
  message = {}
  fields.each { |key, value| message[key.to_s] = value }
  message[:payload] = body.to_s
  message
end

# Collects the log lines a block writes, then lets the log write as before.
#
# @yield The block whose log lines are collected.
# @return [Array<String>] The lines.
def logged_lines
  lines = []
  writer = MGQ_Multiplayer::Log.method(:write)
  MGQ_Multiplayer::Log.define_singleton_method(:write) { |line| lines << line }
  begin
    yield
  ensure
    MGQ_Multiplayer::Log.define_singleton_method(:write, writer)
  end
  lines
end

# Loads MGQ_Multiplayer::Bridge out of Multiplayer.rb, as the game has it, closed until a test opens
# it with a FakeBridge (bridge_support.rb).
def load_bridge
  source = File.read(File.expand_path("../Multiplayer.rb", __dir__), :encoding => "UTF-8")
  MGQ_Multiplayer.module_eval(source[/  module Bridge\n.*?\n  end\n/m])
end

# Makes the scripts' clock, the bridge's frame, read a test's own count, for a test that moves
# time by hand.
#
# @yieldreturn [Integer] The frame.
def clock_from(&count)
  load_bridge unless defined?(MGQ_Multiplayer::Bridge)
  MGQ_Multiplayer::Bridge.define_singleton_method(:frame_number) { count.call.to_i }
end

# Runs a block while Time.now reads a clock of the test's own instead of the PC's, so a time limit
# is met at the same step however busy the PC is.
#
# @param step [Numeric] The seconds each reading moves the clock on.
# @yieldparam pass [Proc] Moves the clock on by the seconds it is given.
# @return [Object] What the block returns.
def on_test_clock(step = 0)
  now = Time.now
  real = Time.method(:now)
  Time.define_singleton_method(:now) { |*_args| now += step }
  yield lambda { |seconds| now += seconds }
ensure
  Time.define_singleton_method(:now, real)
end

# Loads one of the mod's scripts as Multiplayer.rb does, from GameScript/Multiplayer/Scripts, after
# core_log.rbx, core_hooks.rbx and core_game_access.rbx, which every script builds on, with the
# Mod Framework, whose hooks core_hooks.rbx hands every hook to, the hooks of an open world in their
# methods, and with the bridge, closed, and the story's ids (see load_story_ids).
#
# @param name [String] The script's name without its extension, such as "coop".
def load_script(name)
  load_bridge unless defined?(MGQ_Multiplayer::Bridge)
  load File.join(SCRIPTS_DIR, "core_log.rbx") unless defined?(MGQ_MpLog)
  load_hooks unless defined?(MGQ_MpHooks) || name == "core_log"
  load File.join(SCRIPTS_DIR, "core_game_access.rbx") unless defined?(MGQ_MpGame) || name == "core_log"
  load_story_ids unless defined?(MGQ_MpStoryIds) || name.start_with?("core_")
  load File.join(SCRIPTS_DIR, "#{name}.rbx")
  load_story_keys if name == "story_state"
end

# Loads core_hooks.rbx over the Mod Framework's hooks, the hooks of an open world in their methods.
def load_hooks
  load_framework
  load File.join(SCRIPTS_DIR, "core_hooks.rbx")
  MGQ_MpHooks.in_world(true)
end

# The story's ids as the DLL hands them (topic story.ids): the relay's copy, which the generator
# writes from MGQOnline.Game's StoryIds and MGQOnline.Game.Tests holds to it.
STORY_IDS_FILE = File.expand_path("../../Relay/core/story_ids.json", __dir__)

# Loads story_ids.rbx with the table the DLL would hand, so no test needs the DLL for the story's ids.
def load_story_ids
  require "json"
  load File.join(SCRIPTS_DIR, "story_ids.rbx")
  MGQ_MpStoryIds.instance_variable_set(:@table, JSON.parse(File.read(STORY_IDS_FILE)).freeze)
end

# Loads story_keys.rbx, which Multiplayer.rb loads right after story_state.rbx, with the
# Classic party's table the DLL hands (see classic_table_hash) and the classes it tells shared (see
# SHARED_CLASSES), so no test needs the DLL to tell what a party shares; the script's own fetch
# stays as bridge_classic_table for the test that checks it.
def load_story_keys
  load File.join(SCRIPTS_DIR, "story_keys.rbx")
  MGQ_MpStoryKeys.singleton_class.send(:alias_method, :bridge_classic_table, :classic_table)
  MGQ_MpStoryKeys.define_singleton_method(:classic_table) { @classic ||= table_of(classic_table_hash) }
  MGQ_MpStoryKeys.define_singleton_method(:shared_classes) { |_variables| SHARED_CLASSES }
end

# The first classes of what the DLL tells shared before the Great Decision (topic catchup.shared):
# 1 kept and 3 kept one way are shared; a class past them, such as 8 a chest's or 129 a side
# switch's, reads as each player's own.
SHARED_CLASSES = [0, 1, 0, 1].pack("C*").freeze

# The classes of a Classic party's switches as the DLL hands them, as runs [from, to, class]: 0
# each player's own, 1 kept for the party, 129 the side switches, 8 the chest flags 7102 to 7104.
CLASSIC_SWITCHES = [[0, 0, 0], [1, 3, 1], [4, 5, 129], [6, 21, 1], [22, 22, 0], [23, 72, 1], [73, 73, 0], [74, 93, 1], [94, 95, 0], [96, 96, 1], [97, 97, 0],
                    [98, 99, 1], [100, 100, 0], [101, 444, 1], [445, 447, 0], [448, 501, 1], [502, 502, 0], [503, 1000, 1], [1001, 2000, 0],
                    [2001, 5999, 1], [6000, 6999, 0], [7000, 7101, 1], [7102, 7104, 8], [7105, 9999, 1]].freeze

# The classes of a Classic party's variables as the DLL hands them, as runs [from, to, class].
CLASSIC_VARIABLES = [[0, 0, 0], [1, 8, 1], [9, 9, 0], [10, 20, 1], [21, 23, 0], [24, 45, 1], [46, 48, 0], [49, 54, 1], [55, 57, 0], [58, 58, 1], [59, 59, 0],
                     [60, 128, 1], [129, 129, 0], [130, 149, 1], [150, 150, 0], [151, 199, 1], [200, 201, 0], [202, 1001, 1], [1002, 1002, 0],
                     [1003, 1999, 1], [2000, 3999, 0], [4000, 4999, 1]].freeze

# The Classic party's table the DLL hands (topic story.classic_table) for the game's sizes.
#
# @return [Hash] The table, see story_table_hash.
def classic_table_hash
  story_table_hash(CLASSIC_SWITCHES, CLASSIC_VARIABLES, 1)
end

# Builds a story table as the DLL hands it (StoryTopics.TableOf).
#
# @param switches [Array<Array>] The switches' classes as runs, each [from, to, class].
# @param variables [Array<Array>] The variables' classes alike.
# @param self_default [Integer] The class of a self switch no rule names.
# @param rest [Hash] The table's other fields, such as "self" and "common" (the self switch rules'
#   rows), "index" or "rev".
# @return [Hash] The table.
def story_table_hash(switches, variables, self_default = 0, rest = {})
  bytes = lambda do |runs|
    text = "".force_encoding("ASCII-8BIT")
    runs.each { |from, to, found| text << ([found].pack("C") * (to - from + 1)) }
    text
  end
  { "rev" => 0, "switches" => bytes.call(switches), "variables" => bytes.call(variables), "self" => [], "common" => [], "index" => [], "local_steps" => [],
    "gates" => {}, "self_default" => self_default }.merge(rest)
end

# Checks that every stand-in of a part of the framework's engine patched the engine's own module.
#
# A stand-in written as `module Mod_Framework::UI::Key` makes a new empty module, since UI no longer
# stands for the engine, and its methods would reach nothing without any other check failing.
def check_stand_ins_reach_the_engine
  strays = Mod_Framework::UI.constants(false) & Mod_Framework::UI::Engine.constants(false) - [:Component]
  check("every stand-in of the framework's engine patches the engine's own module", strays, [])
end

at_exit do
  check_stand_ins_reach_the_engine
  Checks.finish($!)
end

# The switches the Raid personal lists of earlier builds kept each player's own, beside a Classic
# party's: the refusal of recruits, a special boss's NORMAL, the Colosseum and its match, the
# Labyrinth, the collab's hidden key items, the final battles' NORMAL and the castle's tour.
LISTED_RAID_SWITCHES = [3, 23, 28, 41, 87, 504, 507, 2013, 2015]

# The variables alike: the difficulty's rates, the Ruler Ruler's, the Labyrinth's, the difficulty
# and its records.
LISTED_RAID_VARIABLES = [[41, 45], [49, 49], [92, 99], [121, 121], [123, 123], [149, 149], [151, 151], [902, 903], [906, 906], [908, 908]]

# Builds a story mapping's table that keeps what the Raid personal lists of earlier builds shared,
# for the checks of a Raid World whose events must still sort as story: the recorded Classic
# party's table with the side switches, LISTED_RAID_SWITCHES and LISTED_RAID_VARIABLES each
# player's own.
#
# @param scene [Array<Integer>] The scene switches.
# @return [Hash] The table, see story_table_hash.
def listed_raid_table_hash(scene = [])
  table = classic_table_hash
  switches = table["switches"].unpack("C*")
  variables = table["variables"].unpack("C*")
  ([4, 5] + LISTED_RAID_SWITCHES).each { |id| switches[id] = 0 if id < switches.size }
  scene.each { |id| switches[id] = 4 if id < switches.size }
  LISTED_RAID_VARIABLES.each { |from, to| (from..to).each { |id| variables[id] = 0 if id < variables.size } }
  table.merge("rev" => 1, "switches" => switches.pack("C*"), "variables" => variables.pack("C*"))
end

# Gives story_keys.rbx a Raid World's story mapping, see listed_raid_table_hash.
#
# @param scene [Array<Integer>] The scene switches.
def use_listed_raid_table(scene = [])
  MGQ_MpStoryKeys.instance_variable_set(:@raid, MGQ_MpStoryKeys.table_of(listed_raid_table_hash(scene)))
end

