#----------------------------------------------------------------
#  hooks_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-26: Counted the calls the scripts' hooks leave open around nested common events, in a world and in none
#      Paulinchen  2026-12-15: Checked only what core_hooks.rbx adds to the Mod Framework's hooks, entering and leaving a world included
#      Paulinchen  2026-11-12: Checked skip, its nesting with around and its refusal of a method with arguments
#      Paulinchen  2026-10-31: Checked that the game's own method of a hooked one runs without the hooks
#      Paulinchen  2026-10-30: Checked that the hooks stand aside while the mod sleeps
#      Paulinchen  2026-10-12: Checked around with other arguments
#      Paulinchen  2026-10-08: Checked the hook report and a wrap of a method defined later
#                            - Checked that the hooks are logged as one line per script, once
#      Paulinchen  2026-10-07: Checked that who holds the player is logged when it changes
#      Paulinchen  2026-10-04: Followed the scripts to their new names, without mp_
#      Paulinchen  2026-10-03: Checked around and holding the player
#      Paulinchen  2026-10-02: Created
#
#----------------------------------------------------------------

# Covers core_hooks.rbx over the Mod Framework's own hooks: the hooks of a script leave the game's
# methods while the mod sleeps and, those of an open world, while none is open; a failing block is
# logged as Multiplayer's own; the player is held while a script says so; the game's own method of a
# hooked one runs without any script's hook; and the scripts' own hooks on the event commands leave
# room on an event's small stack for the common events it nests.

require_relative "support"

$calls = []
$log = []

# Stands in for the loader's log, keeping its lines in $log.
module MGQ_Multiplayer; module Log; def self.write(m); $log << m; end; end; end

# A stand-in for a game class.
class Scene_Test
  def update(value); $calls << [:update, value]; value * 2; end
  def step; $calls << :step; :stepped; end
end
PLAIN_STEP = Scene_Test.instance_method(:step)

load_script "core_game_access"
MGQ_MpHooks.in_world(false)

MGQ_MpHooks.before(Scene_Test, :update, "first") { |value| $calls << [:first_before, value] }
MGQ_MpHooks.after(Scene_Test, :update, "first", :world => true) { |value| $calls << [:first_after, value] }
MGQ_MpHooks.around(Scene_Test, :step, "second", :world => true, :lend => true) { |_scene, _args, original| [original.call] }

# Entering and leaving a world.
check("without a world the hooks of an open world stay out: the rest run, and a method only they hook is the game's own",
      [Scene_Test.new.update(3), Scene_Test.new.step, $calls, Scene_Test.instance_method(:step) == PLAIN_STEP],
      [6, :stepped, [[:first_before, 3], [:update, 3], :step], true])
$calls.clear
MGQ_MpHooks.in_world(true)
check("in a world they run", [Scene_Test.new.update(3), Scene_Test.new.step, $calls],
      [6, [:stepped], [[:first_before, 3], [:update, 3], [:first_after, 3], :step]])

# Asleep: the player entered the game without the mod, whose title part hooked the game already.
$calls.clear
$asleep = true
MGQ_MpHooks.sleep_while { $asleep }
check("while the mod sleeps no hook runs, an open world or not", [Scene_Test.new.update(2), Scene_Test.new.step, $calls], [4, :stepped, [[:update, 2], :step]])
$asleep = false
MGQ_MpHooks.set_gates
$calls.clear
check("awake they run again", [Scene_Test.new.update(2), Scene_Test.new.step, $calls.size], [4, [:stepped], 4])
MGQ_MpHooks.in_world(false)
$calls.clear
check("and once the world closed its hooks are out again", [Scene_Test.new.step, Scene_Test.instance_method(:step) == PLAIN_STEP], [:stepped, true])
MGQ_MpHooks.in_world(true)

MGQ_MpHooks.before(Scene_Test, :update, "broken") { |_value| raise "boom" }
2.times { Scene_Test.new.update(1) }
check("a failing block is logged once in Multiplayer's log", $log.grep(/hooks: broken failed before Scene_Test#update: RuntimeError: boom/).size, 1)

# The game's own method of a hooked one, which the story replay runs without the hooks.
$calls.clear
plain = [Scene_Test.new.send(MGQ_MpHooks.plain(Scene_Test, :update), 3), Scene_Test.new.send(MGQ_MpHooks.plain(Scene_Test, :step))]
check("the game's own method of a followed and of a wrapped method runs without their hooks", [plain, $calls], [[6, :stepped], [[:update, 3], :step]])
check("a method no hook wraps is its own plain method, and the hooked methods of a class are listed",
      [MGQ_MpHooks.plain(Scene_Test, :to_s), MGQ_MpHooks.hooked(Scene_Test).sort], [:to_s, [:step, :update]])

# Holding the player: no moving, no menu, while any script says so.
# Stands in for the map's player, always movable.
class Game_Player; def movable?; true; end; end
# Stands in for the map scene, telling whether the menu was called.
class Scene_Map; attr_reader :menu_calling; def update_call_menu; @menu_calling = true; end; end
$held = false
MGQ_MpHooks.hold_player("one") { $held }
MGQ_MpHooks.hold_player("two") { raise "boom" }
map = Scene_Map.new
map.update_call_menu
check("a player nobody holds moves and opens the menu", [Game_Player.new.movable?, map.menu_calling], [true, true])
$held = true
map.update_call_menu
check("a held player stands still and opens no menu", [Game_Player.new.movable?, map.menu_calling], [false, false])
check("a failing hold is logged once and holds nobody", $log.grep(/two failed holding the player: RuntimeError: boom/).size, 1)
check("who holds the player is logged once when it changes", $log.grep(/player held by one/).size, 1)
$held = false
Game_Player.new.movable?
check("and the release too", $log.grep(/player free again, released by one/).size, 1)

# Common events that call each other fill the event's own stack, which is small in the game, so each
# method of the interpreter the scripts hook leaves one call open around the game's, and none where
# only an open world needs the hook.
module RPG
  EventCommand = Struct.new(:code, :indent, :parameters)
  CommonEvent = Struct.new(:list)
end
module BattleManager; def self.setup(*_args); end; end
module SceneManager; def self.run; end; end
class Scene_Title; def start; end; end
class Game_Map; attr_accessor :interpreter, :map_id, :events; def update_interpreter; end; end
# The game's interpreter, its run, commands and Call Common Event nested as the game nests them.
class Game_Interpreter
  attr_reader :event_id
  def initialize(depth = 0); @depth = depth; end
  def setup(list, event_id = 0); @map_id, @event_id, @list, @index, @branch = 7, event_id, list, 0, {}; end
  def wait_for_message; end
  def update; run; end
  def run
    while @list[@index]
      execute_command
      @index += 1
    end
  end
  def execute_command
    @params = @list[@index].parameters
    @indent = @list[@index].indent
    send("command_#{@list[@index].code}")
  end
  def command_117
    child = Game_Interpreter.new(@depth + 1)
    child.setup($data_common_events[@params[0]].list, @event_id)
    child.run
  end
  def command_301; $open = caller(0).map { |frame| frame[/(\w+\.rbx?):\d+:in .(\w+)/] && [$1, $2] }; end
end
%w(battles_raid_pool battles_raid_tiers battles_raid_freeze coop_events coop_scene core_async story_state).each { |script| load_script(script) }
$game_map = Game_Map.new
$game_map.map_id, $game_map.events, $game_map.interpreter = 7, {}, Game_Interpreter.new
$data_common_events = (0..4).map { |id| RPG::CommonEvent.new([id == 4 ? RPG::EventCommand.new(301, 0, [0, 1]) : RPG::EventCommand.new(117, 0, [id + 1])]) }
levels = [false, true].map do |open|
  MGQ_MpHooks.in_world(open)
  $game_map.interpreter.setup($data_common_events[0].list, 12)
  $game_map.interpreter.update
  calls = $open.each_index.select { |index| $open[index] == ["hooks_test.rb", "command_117"] }
  [$open[0...calls[0]], $open[calls[1]...calls[2]]].map { |level| level.reject { |file, _name| file == "hooks_test.rb" } }
end
check("nested common events leave one call open for each hooked method and none of a script [battle command, each common event], without a world and in one", levels,
      [[[["hooks.rbx", "command_301"]], []],
       [%w(command_301 execute_command run).map { |name| ["hooks.rbx", name] }, %w(command_117 execute_command run).map { |name| ["hooks.rbx", name] }]])
