#----------------------------------------------------------------
#  story_replay_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-23: Measured the replays' time limits on a clock of the test's own, so a busy PC fails none
#      Paulinchen  2026-12-21: Checked that the summed notice of the runs the player caught up with shows once the DLL answers it with no run
#                            - Answered what a replay leaves out as the DLL names it
#      Paulinchen  2026-12-20: Checked that a replay starts no split party in the receiver's game
#      Paulinchen  2026-12-15: Took a run once the DLL tells one waits
#      Paulinchen  2026-12-09: Held a common event's list as the game does, as the Mod Framework finds a list's common event
#      Paulinchen  2026-11-18: Checked that a read outside every command makes no object
#                            - Checked that the opener notes the vehicle they ride and the place they stand, so the replay of Galda's landing takes its step for a receiver on foot
#      Paulinchen  2026-11-14: Checked that the history's silent runs end on the game's question menus once they moved their item, or stop within their own time limit
#                            - Checked that a run waits while changes of the story wait to be carried out
#      Paulinchen  2026-11-13: Checked that a replay that gave a found item has the next quiet moment look at the bag at once
#                            - Checked that the game's snapshot at a battle's start keeps none of the story's writes
#                            - Checked that a replay handed back for a key item keeps that item alone, without experience, skills, companions or switches, and asks nothing, and that one for a used-up key item takes it alone
#                            - Checked that a replay the DLL hands back for a key item the bag lacks gives back that item alone, and tells the DLL the found items it gave
#                            - Checked that a replay parks the vehicle the event boards the player on where the event leaves it, and boards no one (F82)
#                            - Checked that a replay of an event the game lacks tells the DLL why it cannot start
#                            - Checked that the save keeps the story's unanswered writes and a loaded save hands them back
#                            - Took the runs handed to the player from a stand-in of the DLL's log, checked that the others go on while a replay asks, and left a run the DLL cannot decide yet to the C# tests
#                            - Checked that a lost raid boss battle's undo holds the runs handed to the player
#                            - Checked that a run the DLL cannot decide yet holds back no later run
#      Paulinchen  2026-11-12: Checked that a replay undone after it changed the party's order and the gear a companion wears leaves both as they were
#                            - Checked that a replay that asks runs again on its first run's draw, and that a join held back before it asks reaches the DLL once
#                            - Checked that a replay logs its time split into its snapshot, run, commit and rollback
#                            - Checked that a check of an item the record lacks passes and that a check of a companion in the party is read alone
#                            - Checked that a replay that raises tells the DLL it failed, as one past the time limit does
#                            - Checked that a replay logs its time with its staging, split by part
#                            - Checked that a replay that loops or waits past the time limit stops within it, keeps nothing and tells the DLL so
#                            - Checked that a replay whose companion the world holds back still ends, on the game's own Queen's Cup final
#                            - Gave the party's stand-in its members and roster, and the interpreter's labels, actor checks and joins
#      Paulinchen  2026-11-11: Dressed the party's member in socketed gear, and checked that the DLL hears what the player holds only after a replay read it
#                            - Named the inputs by their commands' codes and numbers, a number at its Input Number, and dropped the shapes a take handed over
#                            - Checked that a receiver whose translation merged two text boxes takes the opener's number, choice, draw and battle
#                            - Answered a take with the whole record, as the DLL does
#      Paulinchen  2026-11-10: Checked that a locked chest opens in a replay
#                            - Cut a page by a check of the party's gold, since a lock no longer cuts a replay
#                            - Gave the party's stand-in the bag's lists of what it holds
#      Paulinchen  2026-11-06: Checked that a number takes the opener's answer, and one the record lacks the game's start, without asking
#                            - Checked that a join in a replay reads the receiver's own story
#                            - Gave the party a member whose levels the game keeps per kind in one Hash
#                            - Dropped the checks of the replayer's lists against recorded ones
#      Paulinchen  2026-11-05: Handed and expected sites as plain values
#                            - Handed and expected the keys, values and things a replay reads as [kind, key] with values
#                            - Checked that a replay takes a key item it uses up, and dropped the copy got as found
#                            - Checked that a member ahead keeps the route's key items when the leader returns to the Great Decision
#                            - Checked the replayer's lists against the fixture the generator's gate is checked against, instead of reading C# source
#                            - Dropped the stand-in of the game's frame counter, which no script reads
#                            - Checked that another player's battle drop gives its item with its notice
#      Paulinchen  2026-11-01: Checked that a choice the record lacks is asked with what its cancel answers
#                            - Covered a replay that costs nothing and follows the opener through the checks of what the party holds
#                            - Covered a replay done with the receiver's own answer only when it differs from the opener's
#                            - Covered a replay giving a key item the receiver got as found
#                            - Covered a choice noted at its Show Choices by its place among the kept commands, and the shapes a take hands over
#                            - Covered an extended choice noted at the script command that shows it, and asked with the answers the game shows
#      Paulinchen  2026-10-31: Checked that a party run's entry is kept in the party's stream at once
#                            - Covered asking the receiver a number, item or present the record lacks
#                            - Covered a replay committing only once it finished
#                            - Created
#
#----------------------------------------------------------------

# Covers story_replay.rbx: a run replayed in the receiving game, over an interpreter that runs its
# commands as the game's scripts 042, 148 and 167 do. The receiver's own keys decide, a world key
# reads its start value and never reaches the save, the page stays bound to its map and event, the
# presentation and the opener's play stay shut, the record answers the inputs, a replay keeps
# nothing until it finished and reached its step, and another player's battle drop gives its item.

require "json"
require "timeout"
require_relative "support"

$log = []
# Stands in for the mod's log, keeping its lines in $log.
module MGQ_Multiplayer; module Log; def self.write(m); $log << m; end; end; end

# The game's constants the scripts name.
module NWConst; module Var; MAP_TRANSFER = 57; EX_CHOICE_RESULT = 15; end; end

# The game's database objects, as RPG_Module has them.
module RPG
  EventCommand = Struct.new(:code, :indent, :parameters)
  MoveCommand = Struct.new(:code, :parameters)
  MoveRoute = Struct.new(:list, :wait)
  Page = Struct.new(:list)
  Event = Struct.new(:pages)
  Map = Struct.new(:events)
  # A common event, its list held in @list as the game's own holds it.
  class CommonEvent; attr_accessor :list; def initialize(list); @list = list; end; end
  # Music, which plays through Audio.
  class BGM; def initialize(name); @name = name; end; def play; Audio.bgm_play(@name); end; end
end

# Stands in for the sound, noting what plays in $played.
module Audio; def self.bgm_play(name); $played << name; end; end
# Stands in for the scene manager, noting the scenes called in $scenes.
module SceneManager; def self.call(scene); $scenes << scene; end; def self.scene; :map; end; end
# A scene the events open.
class Scene_JobChange; end
# Stands in for the frame counter.
module Graphics; def self.update; end; end
# Stands in for the keyboard: no key pressed.
module Input; def self.press?(_key); false; end; end
# The maps' files by id, as DataManager names them.
module DataManager; def self.map_file_name(id); "Map#{id}"; end; end
$maps = {}
# Reads a map's file: the map of $maps.
#
# @param name [String] The file, such as "Map215".
# @return [RPG::Map] The map.
def load_data(name); $maps.fetch(name[/\d+/].to_i); end

# Stands in for the game's switches, off unless set, refreshing the map as the game does.
class Game_Switches
  def initialize; @data = []; end
  def [](id); @data[id] || false; end
  def []=(id, value); @data[id] = value; $game_map.need_refresh = true; end
end
# Stands in for the game's variables, 0 unless set.
class Game_Variables
  def initialize; @data = []; end
  def [](id); @data[id] || 0; end
  def []=(id, value); @data[id] = value; end
end
# Stands in for the game's self switches, with script 148's reset of maps.
class Game_SelfSwitches
  def initialize; @data = {}; end
  def [](key); @data[key] == true; end
  def []=(key, value); @data[key] = value; end
  def delete(map_ids); @data.reject! { |key, _| map_ids.include?(key[0]) }; end
end
# Stands in for the message the window shows: text, and a choice or an extended choice (script 223)
# that waits for its answer.
class Game_Message
  attr_reader :texts, :choices
  attr_accessor :choice_proc, :choice_cancel_type, :num_input_variable_id, :num_input_digits_max, :item_choice_variable_id, :present_actor_id
  attr_accessor :ex_choice_item, :ex_choice_setting
  def initialize; clear; ex_choice_clear; @present_actor_id = 0; end
  def ex_choice_clear; @ex_choice_item = []; @ex_choice_setting = nil; end
  def ex_choice?; @ex_choice_setting; end
  def clear; @texts = []; @choices = []; @choice_proc = nil; @num_input_variable_id = 0; @num_input_digits_max = 0; @item_choice_variable_id = 0; end
  def add(text); @texts << text; end
  def choice?; !@choices.empty?; end
  def num_input?; @num_input_variable_id > 0; end
  def item_choice?; @item_choice_variable_id > 0; end
  def present_choice?; @present_actor_id > 0; end
  def busy?; !@texts.empty? || choice? || num_input? || item_choice? || present_choice? || !@ex_choice_setting.nil?; end
end
# Stands in for a screen, noting the pictures shown.
class Game_Screen; attr_reader :pictures; def initialize; @pictures = []; end; def show_picture(name); @pictures << name; end; end
# Stands in for the player, noting a reserved transfer, the place they stand and the vehicle they
# ride.
class Game_Player
  attr_reader :reserved, :x, :y
  attr_accessor :vehicle
  def initialize; @x = 7; @y = 8; end
  def reserve_transfer(*args); @reserved = args; end
  def transfer?; false; end
  def force_move_route(_route); @moved = true; end
  def moved?; @moved == true; end
end
# Stands in for the timer.
class Game_Timer; def sec; 0; end; def working?; false; end; end
# Stands in for a vehicle (script 039): where it stands, its music, and a set place refreshed as the
# game refreshes it, on the map's place only while it stands on the player's map.
class Game_Vehicle
  attr_accessor :bgm
  def initialize; @map_id = 0; @x = 0; @y = 0; @shown = nil; end
  def set_location(map_id, x, y); @map_id = map_id; @x = x; @y = y; @shown = [x, y] if map_id == $game_map.map_id; end
  def spot; [@map_id, @x, @y]; end
  def shown; @shown; end
end
# Stands in for the map: map 3, with its screen, its refresh, its own interpreter, its vehicles, and
# its events and parallel common events, which a transfer makes anew (script 033).
class Game_Map
  attr_accessor :map_id, :events, :need_refresh, :screen
  attr_reader :interpreter, :vehicles
  def initialize; @map_id = 3; @events = {}; @screen = Game_Screen.new; @interpreter = Game_Interpreter.new; @common_events = []; @vehicles = Array.new(3) { Game_Vehicle.new }; end
  def vehicle(type); @vehicles[[:boat, :ship, :airship].index(type)]; end
  def airship; vehicle(:airship); end
  def update; end
end
# Stands in for a map event: the interpreter of its parallel page (script 041).
class Game_Event; attr_reader :id; def initialize(id); @id = id; @interpreter = Game_Interpreter.new; end; end
# Stands in for the battle manager: the handler of a battle's outcome, which the battle's end calls
# (script 009).
module BattleManager
  def self.event_proc=(proc); @event_proc = proc; end
  def self.battle_end(result); @event_proc.call(result) if @event_proc; @event_proc = nil; end
end
# Stands in for the party's members, as script 148's Member keeps the ids.
class Members < Array; def set(ids); replace(ids); end; end
# Stands in for the party: items by id, gold, its unlock level, and its members and roster as
# script 153 adds, removes and finds them.
class Game_Party
  attr_accessor :unlock_level
  attr_reader :gold, :actors
  def initialize; @items = Hash.new(0); @gold = 0; @unlock_level = 0; @actors = Members.new; @include_actors = []; end
  def add_actor(id); add_stand_actor(id); @actors.set(@actors | [id]); end
  def add_stand_actor(id); @include_actors |= [id]; end
  def remove_actor(id); @include_actors.delete(id); @actors.delete(id); end
  def persona_change(_id); end
  def exist_party_actor_id?(id); @actors.include?(id); end
  def exist_party_persona_id?(id); @actors.include?(id); end
  def exist_stand_actor_id?(id); @include_actors.include?(id) && !@actors.include?(id); end
  def gain_item(item, amount); @items[item.respond_to?(:id) ? item.id : item] += amount; end
  def lose_item(item, amount); gain_item(item.id, -amount); end
  def gain_gold(amount); @gold += amount; end
  def item_number(id); @items[id]; end
  def in_battle; false; end
end
# Stands in for a companion: their id, level, affection, experience, skills and what a present raises
# affection by.
class Game_Actor
  attr_accessor :love, :exp
  def initialize(id); @id = id; @love = 0; @exp = 0; end
  def skills; @skills ||= []; end
  def id; @id; end
  def base_level; 10; end
  def present_loveup(_item_id); 5; end
end
# Stands in for the actors, each made when first asked for (script 029).
class Game_Actors; def initialize; @data = []; end; def [](id); @data[id] ||= Game_Actor.new(id); end; end
# Stands in for the temporary data: the medals the popup shows and the present picked.
class Game_Temp; attr_accessor :choice_present_id; def initialize; @gain_medals = []; end; def gain_medal_push(id); @gain_medals << id; end; end
# Stands in for the library: the medals gained, which pop up (script 159).
class Game_Library; attr_reader :medals; def initialize; @medals = []; end; def gain_medal(id); @medals << id; $game_temp.gain_medal_push(id); end; end

# Stands in for the game's interpreter, its commands as scripts 042, 148 and 167 run them.
class Game_Interpreter
  attr_reader :map_id, :event_id
  def initialize(depth = 0); @depth = depth; clear; end
  def clear; @map_id = 0; @event_id = 0; @list = nil; @index = 0; @branch = {}; @fiber = nil; end
  def setup(list, event_id = 0); clear; @map_id = $game_map.map_id; @event_id = event_id; @list = list; create_fiber; end
  def create_fiber; @fiber = Fiber.new { run } if @list; end
  def same_map?; @map_id == $game_map.map_id; end
  def run; wait_for_message; while @list[@index]; execute_command; @index += 1; end; Fiber.yield; @fiber = nil; end
  def running?; @fiber != nil; end
  def update; @fiber.resume if @fiber; end
  def screen; $game_map.screen; end
  def execute_command; command = @list[@index]; @params = command.parameters; @indent = command.indent; send("command_#{command.code}") if respond_to?("command_#{command.code}"); end
  def command_skip; @index += 1 while @list[@index + 1].indent > @indent; end
  def next_event_code; @list[@index + 1].code; end
  def get_character(param); param < 0 ? $game_player : (same_map? ? $game_map.events : {})[param > 0 ? param : @event_id]; end
  def wait(duration); duration.times { Fiber.yield }; end
  def wait_for_message; Fiber.yield while $game_message.busy?; end
  def command_0; end
  def command_101
    wait_for_message
    while next_event_code == 401; @index += 1; $game_message.add(@list[@index].parameters[0]); end
    case next_event_code
    when 102 then @index += 1; setup_choices(@list[@index].parameters)
    when 103 then @index += 1; $game_message.num_input_variable_id = @list[@index].parameters[0]; $game_message.num_input_digits_max = @list[@index].parameters[1]
    when 104 then @index += 1; $game_message.item_choice_variable_id = @list[@index].parameters[0]
    end
    wait_for_message
  end
  def command_102; wait_for_message; setup_choices(@params); Fiber.yield while $game_message.choice?; end
  def setup_choices(params); params[0].each { |s| $game_message.choices.push(s) }; $game_message.choice_cancel_type = params[1]; $game_message.choice_proc = proc { |n| @branch[@indent] = n }; end
  def command_402; command_skip if @branch[@indent] != @params[0]; end
  def command_111
    result = case @params[0]
             when 0 then $game_switches[@params[1]] == (@params[2] == 0)
             when 1 then $game_variables[@params[1]] == @params[3]
             when 2 then @event_id > 0 && $game_self_switches[[@map_id, @event_id, @params[1]]] == (@params[2] == 0)
             when 4 then $game_party.exist_party_persona_id?(@params[1])
             when 7 then $game_party.gold >= @params[1]
             when 8 then $game_party.item_number(@params[1]) > 0
             when 11 then Input.press?(@params[1])
             when 12 then eval(@params[1])
             when 13 then $game_player.vehicle == $game_map.vehicles[@params[1]]
             end
    @branch[@indent] = result
    command_skip unless @branch[@indent]
  end
  def command_411; command_skip if @branch[@indent]; end
  def command_115; @index = @list.size; end
  def command_118; end
  def command_119; @list.each_with_index { |command, i| return @index = i if command.code == 118 && command.parameters[0] == @params[0] }; end
  def command_117; common_event = $data_common_events[@params[0]]; return unless common_event; child = Game_Interpreter.new(@depth + 1); child.setup(common_event.list, same_map? ? @event_id : 0); child.run; end
  def command_121; (@params[0]..@params[1]).each { |id| $game_switches[id] = @params[2] == 0 }; end
  def command_122
    value = case @params[3]
            when 2 then @params[4] + rand(@params[5] - @params[4] + 1)
            when 3 then game_data_operand(@params[4], @params[5], @params[6])
            else @params[4]
            end
    $game_variables[@params[0]] = value
  end
  def game_data_operand(type, param1, _param2); type == 7 ? $game_party.gold : $game_party.item_number(param1); end
  def command_123; $game_self_switches[[@map_id, @event_id, @params[0]]] = @params[1] == 0 if @event_id > 0; end
  def command_125; $game_party.gain_gold(@params[0] == 0 ? @params[2] : -@params[2]); end
  def command_126; $game_party.gain_item(($data_items && $data_items[@params[0]]) || @params[0], @params[1] == 0 ? @params[3] : -@params[3]); end
  def command_201
    if $game_variables[NWConst::Var::MAP_TRANSFER] > 0
      map_id = $game_variables[NWConst::Var::MAP_TRANSFER]
      $game_variables[NWConst::Var::MAP_TRANSFER] = 0
    else
      map_id = @params[1]
    end
    $game_player.reserve_transfer(map_id, @params[2], @params[3])
  end
  def command_205; character = get_character(@params[0]); character.force_move_route(@params[1]) if character; end
  def command_230; wait(@params[0]); end
  def command_231; screen.show_picture(@params[1]); end
  def command_241; @params[0].play; end
  def command_301; BattleManager.event_proc = proc { |n| @branch[@indent] = n }; SceneManager.call(:battle); Fiber.yield; end
  def command_601; command_skip if @branch[@indent] != 0; end
  def command_603; command_skip if @branch[@indent] != 2; end
  def command_355; script = @list[@index].parameters[0] + "\n"; while next_event_code == 655; @index += 1; script += @list[@index].parameters[0] + "\n"; end; eval(script); end
  def unlock_level; $game_party.unlock_level; end
  def forced_get_on_airship; $game_map.airship.set_location($game_map.map_id, $game_player.x, $game_player.y); $boarded = true; end
  def set_airship_bgm(name); $game_map.airship.bgm = name; end
  def start_multiparty(*_args); $split_party = true; end
  def end_multiparty; $split_party = false; end
  def gain_medal(id); $game_library.gain_medal(id); end
  def add_actor_ex(id); $game_party.persona_change(id); $game_party.add_actor(id) unless $game_party.exist_party_actor_id?(id); end
  def delete_actor_ex(id); $game_party.remove_actor(id); end
  def ex_choice_add(name, id, e = "true", disable = 0); $game_message.ex_choice_item.push([name, id, e, disable]); end
  def ex_choice_show(cancel = -1, row_max = 14, pos = [0, 0]); $game_message.ex_choice_setting = [cancel, row_max, pos]; wait_for_message; end
  def present_start(actor_id)
    loop do
      wait_for_message
      $game_message.present_actor_id = actor_id
      Fiber.yield while $game_message.present_choice?
      return if $game_temp.choice_present_id < 1
    end
  end
end

$data_common_events = []
load_script "story_state"
load_script "story_replay"

# A command of a list.
#
# @param code [Integer] Its code.
# @param params [Array] Its parameters.
# @param indent [Integer] Its depth in branches.
# @return [RPG::EventCommand] The command.
def c(code, *params, indent: 0); RPG::EventCommand.new(code, indent, params); end

# Puts a page on a map of $maps.
#
# @param map [Integer] The map.
# @param event [Integer] The event.
# @param list [Array<RPG::EventCommand>] The page's commands, the list's end added.
def page(map, event, list)
  ($maps[map] ||= RPG::Map.new({})).events[event] = RPG::Event.new([RPG::Page.new(list + [c(0)])])
end

# Starts the receiver's game: their own save, on map 3.
def new_game
  $game_switches = Game_Switches.new
  $game_variables = Game_Variables.new
  $game_self_switches = Game_SelfSwitches.new
  $game_message = Game_Message.new
  $game_player = Game_Player.new
  $game_timer = Game_Timer.new
  $game_map = Game_Map.new
  $game_party = Game_Party.new
  $game_actors = Game_Actors.new
  $game_temp = Game_Temp.new
  $game_library = Game_Library.new
  $played = []
  $scenes = []
  $inbox = []
end

# The world keys of the tests: the switches 1500-1599, the variables from 1000 and map 588's self
# switches; and the work key v57.
WORLD = lambda { |kind, key| (kind == 0 && (1500..1599).include?(key)) || (kind == 1 && (key >= 1000 || key == 57)) || (kind == 2 && key[0] == 588) }

# Replays a page of a map.
#
# @param site [String] The run's site.
# @param fields [Hash] The run's other fields: "start" and "inputs".
# @return [MGQ_MpStoryReplay::Replay] The replay.
def replay(site, fields = {})
  MGQ_MpStoryReplay.play({ "site" => site }.merge(fields), :view => WORLD)
end

# The mod's hooks on the game's interpreter, which a replay must not reach.
$hooked = []
MGQ_MpHooks.after(Game_Interpreter, :run, "coop_events") { $hooked << :run }
MGQ_MpHooks.before(Game_Interpreter, :execute_command, "coop_gather") { $hooked << :command }

# What a replay leaves out, as the DLL names it from the gate's classes, the replay's own answers
# such as its screen and waits among them, which stay its own; asked once, before the first replay.
require_relative "bridge_support"
closing = FakeBridge.new
closing.answer("story.replay_closed") do |_request|
  { "codes" => [105, 124, 132, 133, 134, 135, 136, 137, 138, 201, 203, 204, 206, 211, 212, 213, 214, 216, 217, 221, 222, 223, 224, 225,
                230, 231, 232, 233, 234, 235, 236, 241, 242, 243, 244, 245, 246, 249, 250, 251, 261, 281, 282, 283, 284, 302, 303, 337,
                340, 351, 352, 353, 354, 401, 405, 605],
    "functions" => %w[battle_memory battler_graphic_hide battler_graphic_show call_casino_prize call_party_edit call_poker_scene
                      call_slot_scene call_synthesize clear_skill_name common_data_to_text common_text_to_data display_skill_name
                      edit_multiparty forced_get_off_vehicle forced_transfer map_zoom play_base_bgm retry_battle screen set_title_bg
                      set_title_bgm start_multiparty start_poker wait] }
end
MGQ_Multiplayer::Bridge.open(closing)
closed = MGQ_MpStoryReplay::Interpreter.close
MGQ_Multiplayer::Bridge.close
line = lambda { |name| MGQ_MpStoryReplay::Interpreter.instance_method(name).source_location[1] }
own = %w[command_201 screen wait forced_get_off_vehicle forced_transfer].map { |name| line.call(name) }
check("a replay leaves out what the DLL names but what it answers itself",
      [closed, MGQ_MpStoryReplay::Interpreter.allocate.map_zoom(2), own.include?(line.call(:map_zoom))], [true, nil, false])

# A Makina chest, 215:23: if 2045 is off, the Makina and 2045; the chest's own A. The opener's 2045
# was on; the receiver's is off, and the receiver's own decides.
new_game
page(215, 23, [c(111, 0, 2045, 1), c(126, 606, 0, 0, 1, indent: 1), c(121, 2045, 2045, 0, indent: 1), c(412), c(123, "A", 0)])
done = replay(["map", 215, 23, 1])
check("a Makina chest replayed for a receiver whose 2045 is off gives the Makina, 2045 and the chest's A",
      [done.state, $game_party.item_number(606), $game_switches[2045], $game_self_switches[[215, 23, "A"]]], [:done, 1, true, true])
check("and neither the receiver's map nor the mod's hooks on the interpreter saw it", [$game_self_switches[[3, 23, "A"]], $hooked], [false, []])
check("the replay notes the receiver's own keys it read", done.reads, { [0, 2045] => false })

# The replay's log line splits its time into the snapshot of the holdings, the run, the commit and a
# rollback, so a slow replay shows the part it pays for.
new_game
line = logged_lines { replay(["map", 215, 23, 1]) }.grep(/replayed /).first.to_s
times = Hash[line.scan(/(\w+) (\d+\.\d) ms/).map { |part, ms| [part, ms.to_f] }]
whole = times.values_at("snapshot", "run", "commit", "rollback").compact.inject(0.0, :+)
check("a replay that keeps the Makina logs its time split by part",
      [times.keys, (times["in"] - whole).abs < 0.2, line.end_with?(", kept")], [%w(in snapshot run commit rollback), true, true])

# A companion joining in a replay: the catch-up's look before the join reads the whole story the
# replay stands in for, the receiver's own.
new_game
$game_switches[2045] = true
page(215, 24, [c(355, "$story = [$game_switches, $game_variables, $game_self_switches].map { |keys| MGQ_MpStoryState.data_of(keys) }"), c(129, 45, 0, 0)])
replay(["map", 215, 24, 1])
check("a join in a replay reads the receiver's own story past the replay's stand-ins", [$story[0][2045], $story[1].class, $story[2].class], [true, Array, Hash])

# A world chest whose opened key arrived by value already (588:9): it reads the run's start value,
# gives, and the save keeps its own value of the key.
new_game
$game_self_switches[[588, 9, "A"]] = true
page(588, 9, [c(111, 2, "A", 1), c(123, "A", 0, indent: 1), c(126, 606, 0, 0, 1, indent: 1), c(412)])
done = replay(["map", 588, 9, 1], "start" => [[2, [588, 9, "A"], false]])
check("a world chest whose opened key already arrived still gives", $game_party.item_number(606), 1)
check("and the replay's write of the world key stayed in the view", [$game_self_switches[[588, 9, "A"]], done.writes.last], [true, [2, [588, 9, "A"], true, true]])

# A gift page that branches on a world key it writes itself (36:24): it goes the opener's way.
new_game
$game_variables[1020] = 3
page(36, 24, [c(111, 1, 1020, 0, 2), c(122, 1020, 1020, 0, 0, 3, indent: 1), c(126, 511, 0, 0, 1, indent: 1), c(412)])
replay(["map", 36, 24, 1], "start" => [[1, 1020, 2]])
check("a gift page that branches on a world key it writes goes the opener's way, and the save keeps its own value",
      [$game_party.item_number(511), $game_variables[1020]], [1, 3])

# A locked chest the receiver's own party cannot unlock still opens in a replay and gives what it
# holds (issue 81: a Makina chest owed by level waited at its lock for good).
new_game
page(419, 24, [c(111, 12, "unlock_level < 1"), c(101, "", 0, 0, 2, indent: 1), c(401, "It is locked.", indent: 1), c(115, indent: 1), c(412),
               c(126, 606, 0, 0, 1), c(123, "A", 0)])
done = replay(["map", 419, 24, 1])
check("a chest the receiver's party cannot unlock opens in a replay and gives",
      [done.state, $game_party.item_number(606), $game_self_switches[[419, 24, "A"]]], [:done, 1, true])

# A page off the receiver's map calls a common event whose Control Self Switch belongs to the
# calling event (CE 106).
new_game
$data_common_events[106] = RPG::CommonEvent.new([c(123, "B", 0), c(0)])
page(216, 4, [c(117, 106)])
replay(["map", 216, 4, 1])
check("a common event a page off the map calls sets the bound event's self switch, not the current map's",
      [$game_self_switches[[216, 4, "B"]], $game_self_switches[[3, 4, "B"]]], [true, false])

# The page the receiver's game picked, a sibling of the run's page, is the one replayed.
new_game
$maps[2] = RPG::Map.new({ 5 => RPG::Event.new([RPG::Page.new([c(126, 20, 0, 0, 1), c(0)]), RPG::Page.new([c(126, 21, 0, 0, 1), c(0)])]) })
MGQ_MpStoryReplay.play({ "site" => ["map", 2, 5, 1] }, :view => WORLD, :page => 2)
check("the page the receiver's game picked is the one replayed", [$game_party.item_number(20), $game_party.item_number(21)], [0, 1])

# Nothing shows, the player stays, no scene opens and no sound plays; a move route's switch still
# turns on; a battle with no record counts as won, a recorded loss as lost.
new_game
route = RPG::MoveRoute.new([RPG::MoveCommand.new(1, []), RPG::MoveCommand.new(27, [31]), RPG::MoveCommand.new(0, [])], true)
page(1502, 30, [c(101, "", 0, 0, 2), c(401, "A chest!"), c(231, 1, "flash"), c(241, RPG::BGM.new("Fanfare")), c(205, -1, route), c(230, 60),
                c(355, "SceneManager.call(Scene_JobChange)"), c(355, "gain_medal(104)"), c(201, 0, 20, 5, 5, 2),
                c(301, 0, 12, false, false), c(601), c(126, 3317, 0, 0, 1, indent: 1), c(603), c(126, 1, 0, 0, 1, indent: 1), c(604)])
done = replay(["map", 1502, 30, 1])
check("nothing shows, the player neither moves nor transfers, and no scene opens and no sound plays",
      [$game_message.busy?, $game_map.screen.pictures, $game_player.reserved, $game_player.moved?, $scenes, $played], [false, [], nil, false, [], []])
check("a move route's switch still turns on, and the medal goes to the notice instead of the popup",
      [$game_switches[31], $game_library.medals, done.medals, MGQ_MpGame.get($game_temp, :gain_medals)], [true, [104], [104], []])
check("a battle with no record counts as won", [$game_party.item_number(3317), $game_party.item_number(1)], [1, 0])
replay(["map", 1502, 30, 1], "inputs" => [[[["map", 1502, 30, 1], 301, 0], 0, "battle", 2]])
check("a recorded loss takes the loss's branch", $game_party.item_number(1), 1)

# The Chaos Domain's entrance (1836:3) ends a split party where its party edit was cancelled and
# starts one after it: the end is the receiver's state, the start the opener's play, so a replay
# never turns a split party on in the receiver's game (#98).
new_game
$split_party = nil
page(1836, 3, [c(355, "edit_multiparty(3,6)"), c(355, "start_multiparty(1751,74,7,2,"), c(655, "1751,22,16,2,1751,126,16,2)"), c(121, 3444, 3444, 0)])
done = replay(["map", 1836, 3, 1])
check("a replay of the Chaos Domain's entrance starts no split party in the receiver's game", [done.state, $split_party, $game_switches[3444]], [:done, nil, true])

# Galda's event (645:33) sends the player to the field and boards them on Galda there: the replay
# parks Galda where the event leaves it, with the music the event gives it, as the receiver's own
# game would, and boards no one; the receiver, on the field themselves, sees Galda stand there (F82).
new_game
$game_map.map_id = 2
page(645, 33, [c(122, 1001, 1001, 0, 0, 37), c(201, 0, 2, 237, 239, 2, 2), c(355, "set_airship_bgm(\"fieldg_air\")"), c(355, "forced_get_on_airship")])
done = replay(["map", 645, 33, 1])
check("a replay of Galda's event parks Galda where the event leaves it, and the receiver stays on foot where they stand",
      [done.state, $game_map.airship.spot, $game_map.airship.shown, $game_map.airship.bgm, $game_player.reserved, $boarded], [:done, [2, 237, 239], [237, 239], "fieldg_air", nil, nil])

# The ship's harbour (514:72) boards the player first and then sends them out to sea, which takes
# the ship along.
new_game
page(514, 72, [c(355, "forced_get_on_ship"), c(201, 0, 194, 74, 118, 8, 2)])
replay(["map", 514, 72, 1])
check("a vehicle boarded before the event sends the player on stands where they were sent", $game_map.vehicle(:ship).spot, [194, 74, 118])

# A stage pay-out (CE 129) sets the transfer's map v57 before the transfer the replay never makes,
# and a world value arriving while the replay waits for the receiver's answer stays.
new_game
page(624, 202, [c(122, 57, 57, 0, 0, 1980), c(201, 0, 1, 1, 1, 2), c(101, "", 0, 0, 2), c(401, "Take the prize?"), c(102, ["Yes", "No"], 2),
                c(402, 0, "Yes", indent: 0), c(126, 77, 0, 0, 1, indent: 1), c(404), c(111, 0, 1500, 0), c(121, 1501, 1501, 0, indent: 1), c(412)])
waiting = replay(["map", 624, 202, 1], "start" => [[0, 1500, false]])
asked = [waiting.state, waiting.question && waiting.question["labels"], waiting.question && waiting.question["lines"]]
$game_switches[1500] = true
waiting.answer(0)
check("an answer the record lacks is asked with the choice's labels and lines", asked, [:asking, ["Yes", "No"], ["Take the prize?"]])
check("the save never holds the replay's work key v57, and a world value that arrived while it waited stays",
      [waiting.state, $game_variables[57], $game_switches[1500], $game_switches[1501], $game_party.item_number(77)], [:done, 0, true, false, 1])

# A sibling page's common event reads a world key the run's page never reads (78:36 page 3): it
# reads the run's start value too.
new_game
$game_variables[1103] = 9
$data_common_events[310] = RPG::CommonEvent.new([c(111, 1, 1103, 0, 5), c(126, 900, 0, 0, 1, indent: 1), c(412), c(0)])
page(78, 36, [c(117, 310)])
replay(["map", 78, 36, 1], "start" => [[1, 1103, 5]])
check("a called common event reads the run's start value of a key only it reads", $game_party.item_number(900), 1)

# The opener's choice and random draw are used, the record naming each by its command's code and number.
new_game
page(1994, 42, [c(102, ["Give", "Keep"], 2), c(402, 0, "Give"), c(126, 10, 0, 0, 1, indent: 1), c(402, 1, "Keep"), c(126, 11, 0, 0, 1, indent: 1), c(404),
                c(122, 200, 200, 0, 2, 1, 100)])
replay(["map", 1994, 42, 1], "inputs" => [[[["map", 1994, 42, 1], 102, 0], 0, "choice", 1], [[["map", 1994, 42, 1], 122, 0], 0, "rand", 41]])
check("a recorded choice and random draw are used", [$game_party.item_number(10), $game_party.item_number(11), $game_variables[200]], [0, 1, 42])

# The Fortune Teller (51:23): her intro behind self switch A, then the trade of a wrist for a job
# item behind a check that the party holds the wrist, which turns B on. The opener had heard the
# intro and traded; the receiver never talked to her and holds no wrist, yet gets what the opener
# got, and keeps what they hold.
FORTUNE_TELLER = [c(111, 2, "A", 1), c(123, "A", 0, indent: 1), c(115, indent: 1), c(411), c(111, 8, 1734, indent: 1),
                  c(102, ["Trade", "Decline"], 1, indent: 2), c(402, 0, "Trade", indent: 2), c(126, 1734, 1, 0, 1, indent: 3),
                  c(126, 610, 0, 0, 1, indent: 3), c(123, "B", 0, indent: 3), c(402, 1, "Decline", indent: 2), c(404, indent: 2), c(412, indent: 1), c(412)]
TRADED = [[[["map", 51, 23, 1], 111, 0], 0, "branch", 0], [[["map", 51, 23, 1], 111, 1], 0, "branch", 1], [[["map", 51, 23, 1], 102, 0], 0, "choice", 0]]
new_game
page(51, 23, FORTUNE_TELLER)
traded = replay(["map", 51, 23, 1], "keys" => [[2, [51, 23, "B"], false]], "inputs" => TRADED)
check("a receiver who never heard the intro and holds no wrist goes the opener's way and gets the job item, the trade's B on",
      [traded.committed?, $game_party.item_number(610), $game_party.item_number(1734), $game_self_switches[[51, 23, "B"]], $game_self_switches[[51, 23, "A"]]],
      [true, 1, 0, true, false])
new_game
$game_party.gain_item(1734, 1)
replay(["map", 51, 23, 1], "keys" => [[2, [51, 23, "B"], false]], "inputs" => TRADED)
check("a receiver who holds a wrist keeps it", [$game_party.item_number(610), $game_party.item_number(1734)], [1, 1])

# A chest closed by its own B: the opener's B was off, the receiver's is on, so the receiver's own
# decides and the chest gives nothing again.
new_game
$game_self_switches[[51, 24, "B"]] = true
page(51, 24, [c(111, 2, "B", 1), c(126, 611, 0, 0, 1, indent: 1), c(123, "B", 0, indent: 1), c(412)])
again = replay(["map", 51, 24, 1], "keys" => [[2, [51, 24, "B"], false]], "inputs" => [[[["map", 51, 24, 1], 111, 0], 0, "branch", 1]])
check("a check of the step's own self switch reads the receiver's, so a chest they opened gives nothing again", [again.committed?, $game_party.item_number(611)], [false, 0])

# The Medal King (CE 140): the medals held read into a variable, a prize for two of them, and a
# bet of gold; the opener held 50 medals and the gold, the receiver neither, and pays nothing.
new_game
page(140, 1, [c(122, 300, 300, 0, 3, 0, 32, 0), c(111, 1, 300, 0, 50, 0), c(126, 32, 1, 0, 2, indent: 1), c(126, 24, 0, 0, 1, indent: 1), c(412),
              c(111, 7, 180, 0), c(125, 1, 0, 180, indent: 1), c(126, 25, 0, 0, 1, indent: 1), c(412), c(123, "A", 0)])
replay(["map", 140, 1, 1], "inputs" => [[[["map", 140, 1, 1], 122, 0], 0, "holding", 50], [[["map", 140, 1, 1], 111, 1], 0, "branch", 1]])
check("a count and gold the opener held decide, and the receiver gets the prizes without paying medals or gold",
      [$game_variables[300], $game_party.item_number(24), $game_party.item_number(25), $game_party.item_number(32), $game_party.gold], [50, 1, 1, 0, 0])

# A page that takes back what it gave keeps nothing of it, and still takes nothing of the receiver's.
new_game
$game_party.gain_item(26, 1)
page(140, 2, [c(126, 26, 0, 0, 1), c(126, 26, 1, 0, 3), c(123, "A", 0)])
replay(["map", 140, 2, 1])
check("a page that takes back what it gave leaves the receiver what they held", $game_party.item_number(26), 1)

# A page that gives an item, a companion's affection and the receiver's own switch and variable,
# then stops at a check of the party's gold before its step's key: nothing of it stays, and once
# the party holds the gold the replay from the start gives each once.
new_game
page(419, 40, [c(126, 606, 0, 0, 1), c(355, "$game_actors[5].love += 3"), c(121, 2046, 2046, 0), c(122, 300, 300, 0, 0, 4),
               c(111, 12, "$game_party.gold < 500"), c(115, indent: 1), c(412), c(123, "A", 0)])
cut = replay(["map", 419, 40, 1], "keys" => [[2, [419, 40, "A"], false]])
check("a page cut by a check that fails before its step writes and gives nothing",
      [cut.state, cut.committed?, $game_party.item_number(606), $game_actors[5].love, $game_switches[2046], $game_variables[300]], [:done, false, 0, 0, false, 0])
$game_party.gain_gold(500)
replay(["map", 419, 40, 1], "keys" => [[2, [419, 40, "A"], false]])
check("its retry gives each once", [$game_party.item_number(606), $game_actors[5].love, $game_switches[2046], $game_variables[300], $game_self_switches[[419, 40, "A"]]],
      [1, 3, true, 4, true])

# A replay that waits for the receiver's answer while the game gains gold: the receiver holds
# nothing of it meanwhile, and once answered it runs again from its start on the draw its first run
# made, so the game's gold stays beside the replay's.
new_game
page(624, 210, [c(125, 0, 0, 100), c(122, 300, 300, 0, 2, 1, 1000), c(102, ["Yes", "No"], 2), c(402, 0, "Yes"), c(126, 77, 0, 0, 1, indent: 1), c(404)])
srand(7)
first_draw = 1 + rand(1000)
srand(7)
waiting = replay(["map", 624, 210, 1])
meanwhile = [waiting.state, $game_party.gold]
$game_party.gain_gold(50)
srand(8)
waiting.answer(0)
check("a replay that waits gives nothing yet, and once it ends on its first draw the gold the game gained meanwhile stays beside its gift",
      [meanwhile, $game_party.gold, $game_party.item_number(77), $game_variables[300]], [[:asking, 0], 150, 1, first_draw])

# A replay that raises leaves the save as it was.
new_game
$game_variables[300] = 2
page(624, 211, [c(126, 606, 0, 0, 1), c(121, 2046, 2046, 0), c(122, 300, 300, 0, 0, 9), c(355, "raise 'broken'")])
broken = replay(["map", 624, 211, 1])
check("a replay that raises leaves the save as it was",
      [broken.state, $game_party.item_number(606), $game_switches[2046], $game_variables[300], $log.last.include?("broken")], [:failed, 0, false, 2, true])

# A replay that benches a member, adds another, sells a piece of enchanted gear, strips a companion
# and then raises is undone exactly: the party in its order, and the gear the companion wears still
# the very piece the party's list holds, as the game keeps worn unique gear in the list (script 179).
Enchanted = Struct.new(:id, :enchant)
new_game
$game_party.instance_variable_set(:@actors, Members.new([1, 2, 3]))
$game_party.instance_variable_set(:@include_actors, [1, 2, 3])
gear = [Enchanted.new(901, "Fire"), Enchanted.new(902, "Ice"), Enchanted.new(903, "Wind")]
$game_party.instance_variable_set(:@enchants, gear)
$game_actors[5].instance_variable_set(:@equips, [gear[1]])
$game_actors[5].love = 2
page(624, 214, [c(355, "delete_actor_ex(2)"), c(355, "add_actor_ex(4)"), c(355, "$game_party.instance_variable_get(:@enchants).shift"),
                c(355, "$game_actors[5].instance_variable_get(:@equips).clear"), c(126, 606, 0, 0, 1), c(355, "$game_actors[5].love += 3"), c(355, "raise 'broken'")])
replay(["map", 624, 214, 1])
enchants = $game_party.instance_variable_get(:@enchants)
check("a replay that changed the party's order, its gear and a companion and then raised is undone exactly",
      [$game_party.actors.to_a, $game_party.instance_variable_get(:@include_actors), enchants.map(&:id),
       $game_actors[5].instance_variable_get(:@equips)[0].equal?(enchants[1]), $game_party.item_number(606), $game_actors[5].love],
      [[1, 2, 3], [1, 2, 3], [901, 902, 903], true, 0, 2])

check("a plain interpreter still runs the mod's hooks", lambda {
  $hooked.clear
  interpreter = Game_Interpreter.new
  interpreter.setup([c(0)])
  interpreter.update while interpreter.running?
  $hooked.uniq.sort
}.call, [:command, :run])

# The runs of the player's own game and the runs handed to them, over a stand-in of the DLL's topics:
# a Classic world's party, where 2045 and the chest's A are the party's, v1001 the world's and
# v57 the work's.
require_relative "bridge_support"

# Stands in for the party of a Classic world: in party p1.
module MGQ_MpCoop; def self.in_party?; true; end; module Party; def self.id; "p1"; end; end; module Scope; def self.raid?; false; end; end; end
# Stands in for the world: open, the player free on the map, the notices kept in $notices.
module MGQ_MpOverworldSync; def self.in_world?; true; end; def self.map_free?; true; end; def self.notice(text, _icon = nil); $notices << text; end; end
# Stands in for the co-op events: the entries handed to the party kept in $handed.
module MGQ_MpCoopEvents; def self.hand_entry(entry); $handed << entry; end; end
# Stands in for the choices' screen: the question kept in $asked.
module MGQ_MpCoopChoices; def self.ask(opener, lines, labels, done, cancel = nil); $asked = [opener, lines, labels, done, cancel]; end; end
# The currency's name.
module Vocab; def self.currency_unit; "G"; end; end
# An item of the database, a key item as its flag says.
module RPG; class Item < Struct.new(:id, :name, :icon_index, :key); def key_item?; key == true; end; end; end
Item = RPG::Item
$data_items = Array.new(800)
$data_items[511] = Item.new(511, "Silver Key", 3, true)
$data_items[700] = Item.new(700, "Flower", 4)
$data_items[606] = Item.new(606, "Makina", 5)
$data_weapons = []
$data_armors = []
# A member of the party, whose level the game keeps per kind in one Hash.
Member = Struct.new(:id, :name, :base_level, :skills, :equips) { def level; { :base => base_level, :class => 1, :tribe => 1 }; end }
# A piece of gear a member wears.
Equip = Struct.new(:id)
# The party's gold and members, its items read by the item as the game reads them, and the bag's
# lists of what it holds. The member wears socketed gear, whose id the game makes a Rational
# (socket_equip.rb), which cannot cross the bridge.
class Game_Party
  def members; [Member.new(1, "Luka", 12, [], [Equip.new(Rational(1005003, 1000))])]; end
  def all_members; members; end
  def items; @items.keys.sort.map { |id| $data_items[id] }.compact; end
  def weapons; []; end
  def armors; []; end
  def has_item?(item); item_number(item) > 0; end
  alias_method :item_number_by_id, :item_number
  def item_number(item); item_number_by_id(item.respond_to?(:id) ? item.id : item); end
end

fake = FakeBridge.new
MGQ_Multiplayer::Bridge.open(fake)
switches = "\0" * 2100
switches.setbyte(2045, MGQ_MpStoryKeys::SCOPE_PARTY)
variables = "\0" * 1100
variables.setbyte(1001, MGQ_MpStoryKeys::SCOPE_WORLD)
variables.setbyte(57, MGQ_MpStoryKeys::SCOPE_WORK)
fake.answer("story.replay_scopes") { |_request| { "switches" => switches, "variables" => variables, "keys" => [[215, 23, "A", 2]], "self" => [], "common" => [], "index" => [],
                                                          "self_default" => 0 } }
fake.answer("story.replay_reads") { |_request| [[1, 1001]] }
$ran = []
$resets = []
fake.answer("story.replay_ran") { |request| $ran << request; { "id" => "e1", "site" => request["site"], "stream" => request["party_stream"], "scope" => "party" } }
fake.answer("story.replay_reset") { |resets| $resets.concat(resets); nil }

# The Makina chest the opener's game runs: if 2045 is off, the Makina and 2045; then a choice whose
# taking draws a number; a range of switches turned off; the chest's A.
CHEST = [c(111, 0, 2045, 1), c(126, 606, 0, 0, 1, indent: 1), c(121, 2045, 2045, 0, indent: 1), c(412), c(102, ["Take", "Leave"], 1), c(402, 0, "Take"),
         c(122, 300, 300, 0, 2, 1, 6, indent: 1), c(404), c(121, 40, 45, 1), c(123, "A", 0), c(0)]

new_game
$handed = []
$game_map.map_id = 215
$game_variables[1001] = 5
opener = Game_Interpreter.new
opener.setup(CHEST, 23)
opener.update until $game_message.choice?
$game_variables[1001] = 6
$game_message.choice_proc.call(0)
$game_message.clear
opener.update while opener.running?
drawn = $game_variables[300]
request = $ran.last
check("a run of the player's own chest names the party keys it changed, their values before, and goes to the party's stream",
      [request["site"], request["changed"], request["owner"], request["party_stream"], request["place"]],
      [["map", 215, 23, 1], [[0, 2045, false, true], [2, [215, 23, "A"], false, true]], true, "party:p1", [5, 0, 0, 0]])
check("it carries the start values of the world keys its event reads, and the choice and draw of its player by their commands",
      [request["start"], request["inputs"]], [[[1, 1001, 5]], [[[["map", 215, 23, 1], 102, 0], 0, "choice", 0], [[["map", 215, 23, 1], 122, 0], 0, "rand", drawn - 1]]])
check("its range of switches went to the DLL as a reset, and its entry to the party", [$resets, $handed.map { |entry| entry["id"] }], [[[0, 40, 45, false]], ["e1"]])

# The landing on Galda (#89): the opener's event checks that the player rides the airship and
# where they stand, then takes its step. The opener's game notes both reads, so the replay for a
# receiver on foot elsewhere follows the opener and takes the step; the record of an earlier
# release, which lacked them, stopped at the check.
LANDING = [c(111, 13, 2), c(355, "$game_variables[22] = $game_player.x", indent: 1), c(121, 2045, 2045, 0, indent: 1), c(412), c(0)]
new_game
$game_map.map_id = 2
$game_player.vehicle = $game_map.airship
opener = Game_Interpreter.new
opener.setup(LANDING, 286)
opener.update while opener.running?
landing = $ran.last
check("the opener's landing notes the airship they ride and the place they stand as its inputs",
      [landing["site"], landing["inputs"]],
      [["map", 2, 286, 1], [[[["map", 2, 286, 1], 111, 0], 0, "player.vehicle", 2], [[["map", 2, 286, 1], 355, 0], 0, "player.x", 7]]])
new_game
$game_player.instance_variable_set(:@x, 40)
page(2, 286, LANDING[0..-2])
followed = replay(["map", 2, 286, 1], "keys" => [[0, 2045, false]], "inputs" => landing["inputs"])
check("the landing replayed for a receiver on foot elsewhere follows the opener and takes its step",
      [followed.state, followed.committed?, $game_switches[2045], $game_variables[22], $game_player.vehicle], [:done, true, true, 7, nil])
new_game
stopped = replay(["map", 2, 286, 1], "keys" => [[0, 2045, false]], "inputs" => [])
check("a record without them stops at the check, kept nothing and read nothing of the receiver's own keys",
      [stopped.committed?, $game_switches[2045], stopped.reads], [false, false, {}])
reads_made = GC.stat(:total_allocated_objects)
1000.times { $game_player.x }
check("a read outside every command, as the engine makes each frame, makes no object of its own", GC.stat(:total_allocated_objects) - reads_made < 10, true)

# Stands in for the DLL's log of the runs handed to the player: they wait in $inbox, oldest first,
# and the one due now is decided by the block given, which stands for rule 2, its request holding
# the run's "entry"; a decided run leaves the log. Whether a replay waits for the player's answer is
# kept in $asking_told, and each ask for a run counted in $next_asks.
def decide(fake, &rule)
  fake.every_frame("story.replay_waits") { !$inbox.empty? }
  fake.answer("story.replay_asking") { |asking| $asking_told = asking; nil }
  fake.answer("story.replay_queue") { |queued_entry| $inbox << queued_entry; nil }
  fake.answer("story.replay_next") do |request|
    $next_asks = $next_asks.to_i + 1
    entry = $inbox.first
    next nil unless entry

    answer = rule.call(request.merge("entry" => entry))
    next answer unless answer.is_a?(Hash) && answer["do"]

    $inbox.shift
    answer.merge("entry" => entry)
  end
end

# Plays a frame: the bridge's exchange, then the map's update.
def replay_frame
  MGQ_Multiplayer::Bridge.frame
  MGQ_MpStoryReplay.update
end

# The receiver's game takes the chest's entry: it names the value the DLL asks for, replays the
# page, and the DLL tells the notice from what the receiver held before and after.
taken = []
decide(fake) do |request|
  taken << request["values"]
  request["values"].any? { |kind, key, _value| [kind, key] == [2, [215, 23, "A"]] } ? { "do" => "replay", "page" => 1 } : { "needs" => [[2, [215, 23, "A"]]] }
end
done = []
fake.answer("story.replay_done") { |request| done << request; { "notice" => "Ana opened a chest for the party: Makina." } }
page(215, 23, CHEST[0..-2])
entry = { "id" => "e1", "site" => ["map", 215, 23, 1], "stream" => "party:p1", "scope" => "party", "opener" => "Ana", "keys" => [[0, 2045, false], [2, [215, 23, "A"], false]],
          "place" => [5, 0, 0, 0], "start" => [[1, 1001, 5]], "inputs" => request["inputs"], "derived" => false }
new_game
$notices = []
replay_frame
check("a frame without a run handed over asks the DLL for none", $next_asks, nil)
MGQ_MpStoryReplay.receive(entry)
replay_frame
check("a member's game asks for its own value the DLL lacks, then replays the chest with the opener's choice and draw",
      [taken, $game_party.item_number(606), $game_switches[2045], $game_self_switches[[215, 23, "A"]], $game_variables[300]],
      [[[], [[2, [215, 23, "A"], false]]], 1, true, true, drawn])
check("the replay reached the step and told the DLL what the member held after, which tells the one notice",
      [done.last["reached"], done.last["before"], done.last["has"].assoc("i606"), $notices, $inbox],
      [true, [[0, 2045, false], [2, [215, 23, "A"], false]], ["i606", 1, "Makina", false], ["Ana opened a chest for the party: Makina."], []])

# An answer the record lacks is asked on the choices' screen; the run waits for it while the other
# runs go on, a battle drop here.
decide(fake) { |request| request["entry"]["id"] == "d2" ? { "do" => "gain", "items" => [[511, 1]] } : { "do" => "replay", "page" => 1 } }
new_game
$notices = []
MGQ_MpStoryReplay.receive(entry.merge("inputs" => []))
replay_frame
asked = $asked
MGQ_MpStoryReplay.receive("id" => "d2", "site" => ["game", "drop"], "stream" => "party:p1", "scope" => "party", "opener" => "Ana", "keys" => [], "place" => nil,
                          "start" => [], "inputs" => [], "derived" => false, "found" => true, "drops" => [[511, 1]])
replay_frame
$notices.clear
check("a choice the record lacks is asked with its labels and the label its cancel answers, and the run waits while the others go on",
      [asked[0], asked[2], asked[4], $game_self_switches[[215, 23, "A"]], $game_party.item_number(511), $asking_told], ["Ana", ["Take", "Leave"], 0, false, 1, true])
asked[3].call(1)
MGQ_Multiplayer::Bridge.frame
check("the receiver's own answer plays on, and the DLL hears nobody is asked any more",
      [$game_self_switches[[215, 23, "A"]], $game_variables[300], $notices.size, $asking_told], [true, 0, 1, false])

# A run waits while changes of the story a catch-up's look gave wait to be carried out, so none
# plays on a half-carried look.
decide(fake) { |_request| { "do" => "replay", "page" => 1 } }
new_game
$game_system = Object.new
$game_system.instance_variable_set(MGQ_MpStoryState::WAITING_FIELD, [["teach", 16, 544]])
MGQ_MpStoryReplay.receive(entry.merge("id" => "w1"))
replay_frame
held = $game_self_switches[[215, 23, "A"]]
MGQ_MpStoryState.waiting.clear
replay_frame
check("a run waits while changes of the story wait, and plays once none waits", [held, $game_self_switches[[215, 23, "A"]]], [false, true])
$game_system = nil

# The DLL answers the summed notice of the runs the player caught up with, with no run, once none of
# them is due any more.
decide(fake) { |_request| { "notice" => "Caught up: Wind Stone x2." } }
new_game
$notices = []
MGQ_MpStoryReplay.receive(entry.merge("id" => "n1"))
replay_frame
check("the summed notice of the runs caught up with shows, and no run is taken", [$notices, $inbox.size], [["Caught up: Wind Stone x2."], 1])
$inbox.clear

# The bag lost the Silver Key a gift gave (36:30: a choice, then the key, a flower, gold, Luka's
# experience and a skill, a companion, the player's own switch and the event's A): the DLL hands
# the gift's run back for the key alone, so the replay answers the choice without asking, gives the
# key back and keeps nothing else, and tells the DLL the found item it gave, which it counts as
# given back.
decide(fake) { |_request| { "do" => "replay", "page" => 1, "only" => [[511, 1]] } }
page(36, 30, [c(102, ["Take", "Leave"], 0), c(402, 0, "Take"), c(126, 511, 0, 0, 1, indent: 1), c(404), c(126, 700, 0, 0, 1), c(125, 0, 0, 500),
              c(355, "$game_actors[1].exp += 300; $game_actors[1].skills << 9; add_actor_ex(45)"), c(121, 2046, 2046, 0), c(123, "A", 0)])
new_game
$asked = nil
lacked = MGQ_MpStoryReplay.own_value("bag", 511)
MGQ_MpStoryReplay.receive(entry.merge("id" => "g1", "site" => ["map", 36, 30, 1], "keys" => [[2, [36, 30, "A"], false]], "inputs" => []))
replay_frame
check("a replay handed back for a key item the bag lacks gives back that item alone and names it to the DLL",
      [lacked, MGQ_MpStoryReplay.own_value("bag", 511), $game_party.item_number(700), $game_party.gold, done.last["reached"], done.last["found"], $asked],
      [0, 1, 0, 0, true, [[511, 1]], nil])
check("and keeps no experience, skill, companion, switch or self switch of the same page",
      [$game_actors[1].exp, $game_actors[1].skills, $game_party.exist_party_actor_id?(45), $game_switches[2046], $game_self_switches[[36, 30, "A"]]],
      [0, [], false, false, false])
looks = 0
fake.answer("story.replay_due") { |_request| looks += 1; [] }
replay_frame
check("the next quiet moment looks at the bag at once, before the player can sell or store the item", looks, 1)

# A save the old restock gave a used-up key item back to: the replay of the event that used it up
# (36:31, which also pays gold) takes the item alone.
decide(fake) { |_request| { "do" => "replay", "page" => 1, "only" => [[511, -1]] } }
page(36, 31, [c(126, 511, 1, 0, 1), c(125, 0, 0, 500)])
new_game
$game_party.gain_item($data_items[511], 1)
MGQ_MpStoryReplay.receive(entry.merge("id" => "g2", "site" => ["map", 36, 31, 1], "keys" => [], "inputs" => []))
replay_frame
check("a replay that keeps only a used-up key item takes it and nothing else",
      [$game_party.item_number(511), $game_party.gold, done.last["found"]], [0, 0, [[511, -1]]])

# Measures a block on a clock of the test's own, which moves on a millisecond each time a script
# reads it.
#
# @yield What is measured.
# @return [Float] The seconds it took.
def seconds_of
  on_test_clock(0.001) do
    began = Time.now
    yield
    Time.now - began
  end
end

# The history's silent runs on the game's question menus, which ask until "I have no questions"
# (1650:1, a label and a jump back): one that gives its item before the menu ends there, one that
# gives it once the menu is left takes the next answer each time the menu comes again, and one that
# waits for good stops within the silent time limit, telling the DLL it failed; none asks.
decide(fake) { |_request| { "do" => "replay", "page" => 1, "only" => [[511, 1]] } }
menu = [c(118, "Ask"), c(102, ["About the spear", "About the others", "No questions"], 0), c(402, 0, "About the spear"), c(119, "Ask", indent: 1),
        c(402, 1, "About the others"), c(119, "Ask", indent: 1), c(402, 2, "No questions"), c(404)]
page(1650, 41, [c(126, 511, 0, 0, 1)] + menu)
page(1650, 42, [c(111, 8, 511), c(0, indent: 1), c(411), c(126, 511, 0, 0, 1, indent: 1), c(0, indent: 1), c(412)] + menu)
page(1650, 43, menu + [c(126, 511, 0, 0, 1)])
page(1650, 44, [c(355, "Fiber.yield until $game_switches[9]"), c(126, 511, 0, 0, 1)])
[[41, "gives its item before the menu"], [42, "gives its item past a check of the bag"], [43, "gives its item once the menu is left"]].each do |event, shape|
  new_game
  $asked = nil
  took = seconds_of do
    MGQ_MpStoryReplay.receive(entry.merge("id" => "h#{event}", "site" => ["map", 1650, event, 1], "keys" => [], "inputs" => []))
    replay_frame
  end
  check("a silent run that #{shape} ends at once, keeps the item and asks nothing",
        [took < 0.2, $game_party.item_number(511), done.last["reached"], $asked], [true, 1, true, nil])
end
new_game
lines = []
took = seconds_of do
  lines = logged_lines { MGQ_MpStoryReplay.receive(entry.merge("id" => "h44", "site" => ["map", 1650, 44, 1], "keys" => [], "inputs" => [])); replay_frame }
end
check("a silent run that waits for good stops within its time limit and tells the DLL it failed",
      [took < 0.6, $game_party.item_number(511), done.last["failed"], lines.grep(/waited 0.25 s without ending/).size], [true, 0, true, 1])

# A choice without cancel hands none, and one with its own cancel branch hands the place after its
# labels, whose answer it adds last.
replay = MGQ_MpStoryReplay::Replay.allocate
choice = Struct.new(:choices, :choice_cancel_type)
check("a choice hands no cancel, or its own branch after the labels",
      [replay.send(:choices_of, choice.new(["Yes", "No"], 0)), replay.send(:choices_of, choice.new(["Sword", "Shield"], 3))],
      [[["Yes", "No"], [0, 1], nil], [["Sword", "Shield"], [0, 1, 2], 2]])

# A replay that never ends stops once its step ran past the time limit, keeps nothing, logs one line
# naming where it stood and tells the DLL it failed: a label loop that never yields, which only the
# commands' look at the clock sees, and a script that waits for a switch the replay never brings,
# which only the resumes' look sees. A replay that raises tells the DLL it failed too, so the DLL
# counts it and does not retry it on every change of what it read.
MGQ_MpStoryReplay.send(:remove_const, :STEP_SECONDS)
MGQ_MpStoryReplay.const_set(:STEP_SECONDS, 0.2)
decide(fake) { |_request| { "do" => "replay", "page" => 1 } }
fake.answer("story.replay_done") { |request| done << request; { "notice" => nil } }
page(624, 212, [c(126, 606, 0, 0, 1), c(121, 2046, 2046, 0), c(118, "Loop"), c(119, "Loop")])
page(624, 213, [c(126, 606, 0, 0, 1), c(121, 2046, 2046, 0), c(355, "Fiber.yield until $game_switches[9]")])
[[212, "a label loop that never yields", 'ran 0.2 s without ending, at ["map", 624, 212, 1] place'],
 [213, "a script that waits for what the replay never brings", 'waited 0.2 s without ending, at ["map", 624, 213, 1]']].each do |event, shape, where|
  new_game
  done.clear
  lines = []
  took = seconds_of do
    lines = logged_lines { Timeout.timeout(60) { MGQ_MpStoryReplay.receive(entry.merge("id" => "e#{event}", "site" => ["map", 624, event, 1], "inputs" => [])); replay_frame } }
  end
  check("#{shape} stops within the time limit, keeps nothing and tells the DLL it failed",
        [took < 0.7, $game_party.item_number(606), $game_switches[2046], done.last["reached"], done.last["failed"]], [true, 0, false, false, true])
  check("with one line naming where it stood", lines.grep(/failed, nothing kept/).map { |line| line.include?(where) }, [true])
end
MGQ_MpStoryReplay.send(:remove_const, :STEP_SECONDS)
MGQ_MpStoryReplay.const_set(:STEP_SECONDS, 5)
new_game
MGQ_MpStoryReplay.receive(entry.merge("id" => "e211", "site" => ["map", 624, 211, 1], "inputs" => []))
replay_frame
check("a replay that raises tells the DLL it failed", [done.last["reached"], done.last["failed"]], [false, true])
MGQ_MpStoryReplay.receive(entry.merge("id" => "e299", "site" => ["map", 624, 299, 1], "inputs" => []))
replay_frame
check("a replay of an event the game lacks tells the DLL why it cannot start", [done.last["reached"], done.last["unplayable"]], [false, 'no list to replay at ["map", 624, 299, 1]'])
fake.answer("story.replay_done") { |request| done << request; { "notice" => request["reached"] ? "Ana opened a chest for the party: Makina." : nil } }

# A run that waits, as for a lock, is taken again once the DLL names it due, which puts it first in
# its log.
new_game
decide(fake) { |_request| { "do" => "pending", "why" => "page 2 shows" } }
MGQ_MpStoryReplay.receive(entry)
replay_frame
waited = [$game_party.item_number(606), $inbox.dup]
decide(fake) { |_request| { "do" => "replay", "page" => 1 } }
fake.answer("story.replay_due") { |request| request["values"].any? { |kind, _key, _value| kind == "actor" } ? $inbox.unshift(entry).first(1) : { "needs" => [["actor", 1]] } }
MGQ_MpStoryReplay.instance_variable_set(:@due_at, -MGQ_MpStoryReplay::DUE_FRAMES)
2.times { replay_frame }
check("a run that waits leaves the queue, and is replayed once the DLL names it due", [waited, $game_party.item_number(606)], [[0, []], 1])
fake.answer("story.replay_due") { |_request| [] }

# A lost raid boss battle's undo holds every run handed to the player, as it puts back what its
# battle's event set: no run is asked for until it ended.
new_game
module MGQ_MpRaidFreeze; def self.holding_writes?; $holding; end; end
$holding = true
asks = 0
decide(fake) { |_request| asks += 1; { "do" => "replay", "page" => 1 } }
MGQ_MpStoryReplay.receive(entry)
replay_frame
held = [asks, $game_party.item_number(606)]
$holding = false
replay_frame
check("a run handed to the player waits while a lost raid boss battle's undo holds the story, and is taken once it ended",
      [held, $game_party.item_number(606)], [[0, 0], 1])
Object.send(:remove_const, :MGQ_MpRaidFreeze)

# Issue 73's class: a chest that turns on a switch another event reads. The opener already had 2045,
# so their run changed the chest's A alone; the member whose 2045 is off still gets the Makina and
# 2045 by playing the chest in their own game, whatever the opener held.
decide(fake) { |_request| { "do" => "replay", "page" => 1 } }
new_game
$handed = []
$game_map.map_id = 215
$game_switches[2045] = true
opener = Game_Interpreter.new
opener.setup(CHEST, 23)
opener.update until $game_message.choice?
$game_message.choice_proc.call(1)
$game_message.clear
opener.update while opener.running?
handed = $ran.last
check("an opener who had 2045 already hands over the chest with its A alone", handed["changed"], [[2, [215, 23, "A"], false, true]])
new_game
MGQ_MpStoryReplay.receive(entry.merge("keys" => [[2, [215, 23, "A"], false]], "inputs" => handed["inputs"]))
replay_frame
check("a member whose 2045 is off gets the Makina, 2045 and the chest's A from that run",
      [$game_party.item_number(606), $game_switches[2045], $game_self_switches[[215, 23, "A"]]], [1, true, true])

# The same chest taken through the catch-up, as an entry of the player's own history: its world
# key already arrived and reads as shut, and the player's own 2045 decides.
page(588, 9, [c(126, 606, 0, 0, 1), c(111, 0, 2045, 1), c(121, 2045, 2045, 0, indent: 1), c(0, indent: 1), c(412), c(123, "A", 0)])
new_game
$game_self_switches[[588, 9, "A"]] = true
MGQ_MpStoryReplay.receive({ "id" => "derived:map:588:9:1", "site" => ["map", 588, 9, 1], "stream" => "derived", "scope" => "world", "opener" => nil,
                            "keys" => [[2, [588, 9, "A"], false]], "start" => [[2, [588, 9, "A"], false]], "inputs" => [], "derived" => true })
replay_frame
check("a world chest the catch-up hands over gives the item and the player's own 2045, its key left as the world wrote it",
      [$game_party.item_number(606), $game_switches[2045], $game_self_switches[[588, 9, "A"]]], [1, true, true])

# A guest who borrows the leader's story keeps what a replay writes of their own keys in their own
# story kept aside, the chest's A and 2045 among them.
module MGQ_MpCoopStory; def self.guest?; true; end; def self.keep_own(kind, key, value); ($kept ||= []) << [kind, key, value]; end; end
new_game
$kept = []
MGQ_MpStoryReplay.receive(entry.merge("keys" => [[2, [215, 23, "A"], false]], "inputs" => handed["inputs"]))
replay_frame
check("a guest keeps the chest's A and 2045 a replay wrote in their own story", [$kept.include?([0, 2045, true]), $kept.include?([2, [215, 23, "A"], true])], [true, true])
module MGQ_MpCoopStory; def self.guest?; false; end; end

# A receiver asked the Fortune Teller's trade who answers Decline is done with their own answer, so
# the question does not come back. Their record lacks the opener's check of the wrist, which passes
# as if they held it (user decision 2026-11-12), so they are asked the trade without one.
new_game
$notices = []
done.clear
MGQ_MpStoryReplay.receive(entry.merge("id" => "e7", "site" => ["map", 51, 23, 1], "keys" => [[2, [51, 23, "B"], false]], "inputs" => TRADED.first(1)))
replay_frame
$asked[3].call(1)
check("a receiver without the wrist whose record lacks the opener's check of it is asked the trade as if they held it, and is done with Decline",
      [done.last["reached"], $game_party.item_number(610), $game_party.item_number(1734), $game_self_switches[[51, 23, "B"]], $inbox],
      [true, 0, 0, false, []])

# A check whether a companion is in the party, as Rami's page 6:20:2 makes, is the one thing of
# the receiver's party a run that missed its step waits on.
page(6, 20, [c(111, 4, 56, 0), c(123, "A", 0, indent: 1), c(412)])
new_game
MGQ_MpStoryReplay.receive(entry.merge("id" => "e12", "site" => ["map", 6, 20, 1], "keys" => [[2, [6, 20, "A"], false]], "inputs" => []))
replay_frame
check("a replay that checks whether a companion missing from the party is in it waits on that companion alone",
      [done.last["reached"], done.last["reads"]], [false, [["actor", 56, false]]])

# A receiver asked the trade who answers Trade, as the opener did, goes the opener's way: a later
# check of their own that fails leaves the run waiting instead of done.
page(51, 25, [c(102, ["Trade", "Decline"], 1), c(402, 0, "Trade"), c(111, 0, 900, 0, indent: 1), c(126, 612, 0, 0, 1, indent: 2), c(123, "B", 0, indent: 2),
              c(412, indent: 1), c(402, 1, "Decline"), c(404)])
decide(fake) { |request| { "do" => "replay", "page" => 1, "inputs" => [], "recorded" => request["entry"]["inputs"] } }
new_game
MGQ_MpStoryReplay.receive(entry.merge("id" => "e8", "site" => ["map", 51, 25, 1], "keys" => [[2, [51, 25, "B"], false]], "inputs" => [[[["map", 51, 25, 1], 102, 0], 0, "choice", 0]]))
replay_frame
$asked[3].call(0)
check("a receiver who answers as the opener did and fails a later check of their own is not done",
      [done.last["reached"], $game_party.item_number(612), $game_self_switches[[51, 25, "B"]]], [false, 0, false])
decide(fake) { |_request| { "do" => "replay", "page" => 1 } }

# A replay of a run that used up a key item takes the receiver's too, though a replay costs nothing
# else (user decision 2026-11-04), so a later page that asks for the item, as the World Seed's for
# Lucretia, does not open early; a plain item it uses up stays theirs.
$data_items[610] = Item.new(610, "World Seed", 6, true)
$data_items[611] = Item.new(611, "Herb", 6, false)
page(51, 24, [c(126, 610, 1, 0, 1), c(126, 611, 1, 0, 1), c(123, "B", 0)])
new_game
$game_party.gain_item($data_items[610], 1)
$game_party.gain_item($data_items[611], 1)
MGQ_MpStoryReplay.receive(entry.merge("id" => "e9", "site" => ["map", 51, 24, 1], "keys" => [[2, [51, 24, "B"], false]], "inputs" => []))
replay_frame
check("a replay that uses up a key item takes the receiver's, a plain item it uses up not",
      [$game_self_switches[[51, 24, "B"]], $game_party.item_number(610), $game_party.item_number(611)], [true, 0, 1])

# The leader returns to the Great Decision (map 889, event 3), whose page calls the Final Chapter's
# reset (common event 154): it turns switches 2444 to 2484 off and takes the route's key items 568
# to 580. A Classic member ahead of the leader replays it and keeps their own.
(568..580).each { |id| $data_items[id] = Item.new(id, "Route key #{id}", 6, true) }
$data_common_events[154] = RPG::CommonEvent.new([c(121, 2444, 2484, 1)] + (568..580).map { |id| c(126, id, 1, 0, 1) } + [c(0)])
page(889, 3, [c(117, 154), c(123, "A", 0)])
new_game
(568..580).each { |id| $game_party.gain_item($data_items[id], 1) }
MGQ_MpStoryReplay.receive(entry.merge("id" => "e10", "site" => ["map", 889, 3, 1], "keys" => [[2, [889, 3, "A"], false]], "inputs" => []))
replay_frame
check("a Classic member ahead of the leader keeps the route key items when the leader returns to the Great Decision",
      [$game_self_switches[[889, 3, "A"]], (568..580).map { |id| $game_party.item_number(id) }.uniq], [true, [1]])

# The save keeps the DLL's log and the story's writes the relay has not answered; a loaded save
# hands both back with its place.
logs = []
outbox = { "version" => 1, "world" => "w1", "batches" => [] }
fake.answer("story.replay_log_save") { |_request| { "version" => 1, "steps" => [] } }
fake.answer("story.outbox_save") { |_request| outbox }
fake.answer("story.replay_log") { |request| logs << request; nil }
$game_system = Object.new
MGQ_MpStoryReplay.saving
MGQ_MpStoryReplay.loaded
check("the save keeps the log and the story's unanswered writes, and a loaded save hands both back with its place",
      logs, [{ "log" => { "version" => 1, "steps" => [] }, "place" => [0, 0, 0, 0], "outbox" => outbox }])

# The game's own snapshot as a battle starts keeps none of the story's writes, which the DLL keeps
# across the battle's retry itself.
class Scene_Battle; end
def SceneManager.scene; Scene_Battle.new; end
MGQ_MpStoryReplay.saving
check("the game's snapshot at a battle's start keeps none of the story's writes", $game_system.instance_variable_get(:@mgq_mp_story_outbox), nil)
def SceneManager.scene; :map; end
MGQ_MpStoryReplay.saving

# A run handed over while the player is not free waits in the DLL's log, which nothing is asked of
# meanwhile; a loaded save hands its log back, and a world that closes forgets it.
queued = []
nexts = 0
fake.answer("story.replay_queue") { |waiting_entry| queued << waiting_entry["id"]; nil }
fake.answer("story.replay_next") { |_request| nexts += 1; nil }
fake.every_frame("story.replay_waits") { true }
fake.answer("story.replay_log") { |request| logs << request; [] }
def MGQ_MpOverworldSync.map_free?; false; end
MGQ_MpStoryReplay.receive(entry)
replay_frame
held = [queued, nexts]
$game_system.instance_variable_set(:@mgq_mp_replay_log, { "version" => 1 })
MGQ_MpStoryReplay.loaded
MGQ_MpStoryReplay.forget
check("a run handed over while the player is not free waits in the DLL's log, which a loaded save hands back and a world that closes forgets",
      [held, logs.last(2)], [[["e1"], 0], [{ "log" => { "version" => 1 }, "place" => [0, 0, 0, 0], "outbox" => outbox }, { "log" => nil, "place" => nil, "outbox" => nil }]])
def MGQ_MpOverworldSync.map_free?; true; end

# A battle the opener's run fought is noted by the command that started it once the battle ended,
# which happens while the run waits inside that command; a number asked after a text is noted by its
# Input Number command, which the text sets up.
new_game
$game_map.map_id = 215
opener = Game_Interpreter.new
opener.setup([c(301, 0, 12, true, false), c(101, "", 0, 0, 2), c(401, "How many?"), c(103, 300, 2), c(123, "A", 0), c(0)], 23)
opener.update
BattleManager.battle_end(1)
opener.update until $game_message.num_input?
$game_variables[300] = 12
$game_message.clear
opener.update while opener.running?
check("a battle's outcome is noted by the command that started it, and a number asked after a text by its Input Number",
      $ran.last["inputs"], [[[["map", 215, 23, 1], 301, 0], 0, "battle", 1], [[["map", 215, 23, 1], 103, 0], 0, "number", 12]])

# The opener's checks of the event's own self switch and of what the party holds, and a count of
# what it holds read into a variable, are noted by their commands.
new_game
$game_map.map_id = 215
$game_party.gain_item(1734, 1)
$game_party.gain_item(32, 5)
opener = Game_Interpreter.new
opener.setup([c(111, 2, "B", 1), c(111, 8, 1734, indent: 1), c(412, indent: 1), c(412), c(122, 300, 300, 0, 3, 0, 32, 0), c(123, "A", 0), c(0)], 23)
opener.update while opener.running?
check("the opener's checks of its self switch and of what the party holds and a count it read are noted by their commands",
      $ran.last["inputs"], [[[["map", 215, 23, 1], 111, 0], 0, "branch", 1], [[["map", 215, 23, 1], 111, 1], 0, "branch", 1], [[["map", 215, 23, 1], 122, 0], 0, "holding", 5]])

# A number takes the opener's answer, such as the coins they put in, and the receiver is asked
# nothing (user decision 2026-11-06).
new_game
page(215, 30, [c(126, 606, 0, 0, 1), c(101, "", 0, 0, 2), c(401, "How many coins do you put in?"), c(103, 300, 2), c(123, "A", 0)])
$game_variables[300] = 4
coins = replay(["map", 215, 30, 1], "inputs" => [[[["map", 215, 30, 1], 103, 0], 0, "number", 50]])
check("a recorded number takes the opener's answer without asking, and the page goes on",
      [coins.state, coins.question, $game_variables[300], $game_party.item_number(606)], [:done, nil, 50, 1])

# A number or a present the record lacks takes what the game's window starts with: the variable's
# value within the number's digits, no present.
new_game
$game_variables[300] = 123
lacking = replay(["map", 215, 30, 1])
check("a number the record lacks keeps the variable's value within its digits without asking",
      [lacking.state, lacking.question, $game_variables[300], $game_party.item_number(606)], [:done, nil, 99, 1])
page(215, 32, [c(355, "present_start(5)"), c(123, "A", 0)])
new_game
$game_party.gain_item(700, 1)
replay(["map", 215, 32, 1])
check("a present the record lacks gives nothing", [$game_party.item_number(700), $game_actors[5].love, $game_self_switches[[215, 32, "A"]]], [1, 0, true])

# A parallel event's run whose event the map made anew on a transfer closes with it, while the run
# of the map's own interpreter, which goes on across the transfer, stays open.
new_game
$game_map.map_id = 215
$game_map.events = { 23 => Game_Event.new(23) }
parallel = $game_map.events[23].instance_variable_get(:@interpreter)
parallel.setup([c(230, 5), c(123, "A", 0), c(0)], 23)
parallel.update
own = $game_map.interpreter
own.setup([c(230, 5), c(123, "B", 0), c(0)], 24)
own.update
open = MGQ_MpStoryKeys.instance_variable_get(:@runs).size
$game_map.events = { 23 => Game_Event.new(23) }
$game_map.update
check("a run whose interpreter the map let go closes, and the map's own run stays",
      [open, MGQ_MpStoryKeys.instance_variable_get(:@runs).keys, MGQ_MpStoryKeys.instance_variable_get(:@stacks).keys], [2, [own.object_id], [own.object_id]])

# A choice a text sets up is noted at its Show Choices, by its number among the list's Show Choices,
# so a receiver whose translation gives the text another number of lines finds the opener's answer
# at the same choice.
new_game
$game_map.map_id = 215
opener = Game_Interpreter.new
opener.setup([c(101, "", 0, 0, 2), c(401, "Take her along?"), c(401, "She waits."), c(102, ["Reconsider", "Take her along"], 1), c(402, 0, "Reconsider"),
              c(402, 1, "Take her along"), c(126, 77, 0, 0, 1, indent: 1), c(404), c(123, "A", 0), c(0)], 23)
opener.update until $game_message.choice?
$game_message.choice_proc.call(1)
$game_message.clear
opener.update while opener.running?
recorded = $ran.last["inputs"]
check("a choice after a text is noted at its Show Choices, counted among the list's Show Choices", recorded, [[[["map", 215, 23, 1], 102, 0], 0, "choice", 1]])
new_game
page(215, 23, [c(101, "", 0, 0, 2), c(401, "Take her along? She waits."), c(102, ["Reconsider", "Take her along"], 1), c(402, 0, "Reconsider"),
               c(402, 1, "Take her along"), c(126, 77, 0, 0, 1, indent: 1), c(404), c(123, "A", 0)])
replay(["map", 215, 23, 1], "inputs" => recorded)
check("a receiver whose text has a line less takes the opener's answer at the same place", $game_party.item_number(77), 1)

# A translation that merges two text boxes into one with a face leaves every input's code and
# number where it was: the receiver's replay takes the opener's number, choice, draw and battle
# outcome and asks nothing.
OPENED = [c(101, "", 0, 0, 2), c(401, "A chest lies here."), c(101, "", 0, 0, 2), c(401, "How many coins?"), c(103, 300, 2),
          c(102, ["Take", "Leave"], 1), c(402, 0, "Take"), c(126, 77, 0, 0, 1, indent: 1), c(402, 1, "Leave"), c(404), c(122, 301, 301, 0, 2, 1, 6),
          c(301, 0, 12, false, true), c(601), c(126, 78, 0, 0, 1, indent: 1), c(603), c(126, 79, 0, 0, 1, indent: 1), c(604), c(123, "A", 0)]
new_game
$game_map.map_id = 215
opener = Game_Interpreter.new
opener.setup(OPENED + [c(0)], 23)
until $game_message.num_input?
  opener.update
  $game_message.clear unless $game_message.num_input?
end
$game_variables[300] = 12
$game_message.clear
opener.update until $game_message.choice?
$game_message.choice_proc.call(0)
$game_message.clear
opener.update
BattleManager.battle_end(2)
opener.update while opener.running?
drawn = $game_variables[301]
recorded = $ran.last["inputs"]
site = ["map", 215, 23, 1]
check("the opener's number, choice, draw and battle are noted by their commands' codes and numbers",
      recorded, [[[site, 103, 0], 0, "number", 12], [[site, 102, 0], 0, "choice", 0], [[site, 122, 0], 0, "rand", drawn - 1], [[site, 301, 0], 0, "battle", 2]])
new_game
page(215, 23, [c(101, "Luka", 0, 0, 2), c(401, "A chest lies here. How many coins?")] + OPENED[4..-1])
merged = replay(site, "inputs" => recorded)
check("a receiver whose translation merged the two text boxes takes them all and is asked nothing",
      [merged.state, merged.question, $game_variables[300], $game_variables[301], $game_party.item_number(77), $game_party.item_number(79), $game_party.item_number(78)],
      [:done, nil, 12, drawn, 1, 1, 0])

# A cup of the Colosseum's extended choice (CE 161), its answers added by the script that shows it,
# is noted at that script command; a receiver is asked only the cups the game shows them.
CUPS = [c(355, 'ex_choice_add("Demon Cup", 1)'), c(655, 'ex_choice_add("Saja Cup", 4, "s[1600]", 0)'), c(655, "ex_choice_show(0)"),
        c(111, 1, 15, 0, 1, 0), c(126, 81, 0, 0, 1, indent: 1), c(412), c(111, 1, 15, 0, 4, 0), c(126, 84, 0, 0, 1, indent: 1), c(412), c(123, "A", 0)]
new_game
$game_map.map_id = 215
$game_switches[1600] = true
opener = Game_Interpreter.new
opener.setup(CUPS + [c(0)], 23)
opener.update until $game_message.ex_choice?
$game_variables[15] = 4
$game_message.ex_choice_clear
opener.update while opener.running?
check("an extended choice is noted at the script command that shows it", $ran.last["inputs"], [[[["map", 215, 23, 1], 355, 0], 0, "choice", 4]])
new_game
page(215, 23, CUPS)
waiting = replay(["map", 215, 23, 1])
asked = [waiting.state, waiting.question && waiting.question["at"], waiting.question && waiting.question["labels"], waiting.question && waiting.question["values"],
         waiting.question && waiting.question["cancel"]]
waiting.answer(1)
check("a receiver is asked an extended choice with the answers the game shows them, and what its cancel answers after them", asked, [:asking, [["map", 215, 23, 1], 355, 0], ["Demon Cup"], [1, 0], 1])
check("and their answer plays on", [waiting.state, $game_party.item_number(81), $game_party.item_number(84)], [:done, 1, 0])


# Another player's battle drop of a key item gives the receiver the item, with no event to replay,
# and the DLL tells the notice from what they held before and after (user decision 2026-11-05).
decide(fake) { |_request| { "do" => "gain", "items" => [[511, 1]] } }
fake.answer("story.replay_done") { |request| done << request; { "notice" => "Ana won a battle drop for everyone: Silver Key." } }
new_game
$notices = []
MGQ_MpStoryReplay.receive("id" => "d1", "site" => ["game", "drop"], "stream" => "party:p1", "scope" => "party", "opener" => "Ana", "keys" => [], "place" => nil,
                          "start" => [], "inputs" => [], "derived" => false, "found" => true, "drops" => [[511, 1]])
replay_frame
check("another player's battle drop gives the receiver its key item, and the DLL its notice",
      [$game_party.item_number(511), done.last["reached"], done.last["had"].assoc("i511"), done.last["has"].assoc("i511"), $notices, $inbox],
      [1, true, nil, ["i511", 1, "Silver Key", false], ["Ana won a battle drop for everyone: Silver Key."], []])

# The Queen's Cup final (map 483, event 86, page 1) read from the game folder BATTLE_GAME_DIR names,
# as the C# tests over real game data do: after its second battle it loops back to a label until
# the companion it adds (19) stands in the party. A Raid World holds that join back from a replay
# below the join's level, so the replay lets the event see the join, runs to the event's end and
# takes the companion back before it keeps its changes. The cycle (v912 1) keeps the companion in
# the page, so the take-back is what leaves them out.
GAME_MAP = File.join(ENV["BATTLE_GAME_DIR"].to_s, "Data", "Map483.rvdata2")

# Reads a page's commands from a map file of the game, into the stand-ins of this file: a move
# route as RPG::MoveRoute, any other object of the game's (music, sound, a move's command of the
# route editor's list) as nil, since a replay leaves those out.
#
# @param path [String] The map file.
# @param event [Integer] The event.
# @param page [Integer] The page, from 1.
# @return [Array<RPG::EventCommand>] The commands.
def real_page(path, event, page)
  raw = with_game_classes do
    map = Marshal.load(File.binread(path))
    commands = map.instance_variable_get(:@events)[event].instance_variable_get(:@pages)[page - 1].instance_variable_get(:@list)
    commands.map { |command| [:code, :indent, :parameters].map { |field| command.instance_variable_get(:"@#{field}") } }
  end
  raw.map { |code, indent, params| c(code, *params.map { |value| real_value(value) }, indent: indent) }
end

# Runs a block with the game's own RPG classes in place of this file's stand-ins, each made empty as
# Marshal first names it, so a map file of the game loads.
#
# @yield Loads the file.
# @return [Object] What the block returns.
def with_game_classes
  saved = RPG.constants.map { |name| [name, RPG.send(:remove_const, name)] }
  [:Table, :Color, :Tone].each { |name| Object.const_set(name, Class.new { def self._load(_bytes); new; end }) unless Object.const_defined?(name) }
  begin
    yield
  rescue ArgumentError => e
    path = e.message[/undefined class\/module (\S+)/, 1]
    raise unless path

    path.split("::").inject(Object) { |scope, name| scope.const_defined?(name, false) ? scope.const_get(name) : scope.const_set(name, Class.new) }
    retry
  end
ensure
  RPG.constants.each { |name| RPG.send(:remove_const, name) }
  saved.each { |name, value| RPG.const_set(name, value) }
end

# Turns a parameter of the game's file into the stand-ins, see real_page.
#
# @param value [Object] The parameter.
# @return [Object] The stand-in's value.
def real_value(value)
  case value
  when Integer, String, true, false, nil then value
  when Array then value.map { |item| real_value(item) }
  else
    return nil unless value.class.name == "RPG::MoveRoute"

    moves = value.instance_variable_get(:@list).map { |move| RPG::MoveCommand.new(move.instance_variable_get(:@code), real_value(move.instance_variable_get(:@parameters))) }
    RPG::MoveRoute.new(moves, value.instance_variable_get(:@wait))
  end
end

if File.file?(GAME_MAP)
  # A Raid World whose story the player follows on the world's track, sharing every companion,
  # which the replay's join asks about.
  module MGQ_MpWorldStory; def self.active?; true; end; def self.mode; :world; end; def self.world_id; "w1"; end; def self.track; "world"; end; end
  # The world's companion sharing.
  module MGQ_MpWorld; def self.companion_sharing; :all; end; end
  # The party's companions as their ids in the party stand.
  class Game_Party; def members; @actors.map { |id| Member.new(id, "Companion #{id}", 10, [], []) }; end; end
  $data_actors = []
  load_script "world_catchup"
  fake.answer("story.classes") { |_request| classic_table_hash }
  MGQ_MpStoryKeys.load_raid
  fake.answer("catchup.keys") { |_request| { "switches" => [], "variables" => [], "selves" => [], "items" => [], "makina" => [], "parts" => [], "orb_event" => 0 } }
  holds = []
  # The DLL refuses the join of a replay, as for a player below the join's level 60.
  fake.answer("catchup.hold_join") do |request|
    holds << request
    next { "actions" => [] } unless request["replay"]

    { "actions" => [["log", "left out the join of {actor:#{request['actor']}} a replay hands out: the world's companion sharing (all) brings them once the player's level reaches 60"]],
      "refused" => true }
  end
  decide(fake) { |_request| { "do" => "replay", "page" => 1 } }
  fake.answer("story.replay_due") { |_request| [] }
  fake.answer("story.replay_done") { |request| done << request; nil }
  $maps[483] = RPG::Map.new({ 86 => RPG::Event.new([RPG::Page.new(real_page(GAME_MAP, 86, 1))]) })

  new_game
  $notices = []
  $game_variables[912] = 1
  $game_party.instance_variable_set(:@actors, Members.new([1, 4, 7]))
  $game_party.instance_variable_set(:@include_actors, [1, 4, 7, 9])
  MGQ_MpStoryReplay.receive("id" => "e483", "site" => ["map", 483, 86, 1], "stream" => "world", "scope" => "world", "opener" => "Ana", "keys" => [[1, 1002, 0]],
                            "place" => nil, "start" => [[1, 1052, 5]], "inputs" => [], "derived" => false)
  lines = logged_lines { Timeout.timeout(60) { replay_frame } }
  check("a replay whose companion the world holds back still ends, and keeps its step's story, item and medal",
        [done.last["reached"], $game_variables[1002], $game_party.item_number(539), $game_library.medals.include?(33)], [true, 24, 1, true])
  check("the held companion is out of the party it keeps, the others as they were",
        [$game_party.actors.to_a, $game_party.instance_variable_get(:@include_actors)], [[1, 4, 7], [1, 4, 7, 9]])
  check("the DLL was asked once, and one line tells the join left out", [holds.size, lines.grep(/left out the join of 19/).size], [1, 1])

  # A replay that holds a join back and then asks the receiver: the party holds nothing of it while
  # they are asked, and the run after the answer keeps the gift without the companion, the DLL asked
  # once, as the opener's way since the join came before the answer.
  page(483, 90, [c(355, "add_actor_ex(19)"), c(102, ["Yes", "No"], 2), c(402, 0, "Yes"), c(126, 77, 0, 0, 1, indent: 1), c(404)])
  new_game
  holds.clear
  $game_party.instance_variable_set(:@actors, Members.new([1, 4, 7]))
  $game_party.instance_variable_set(:@include_actors, [1, 4, 7])
  MGQ_MpStoryReplay.receive("id" => "e490", "site" => ["map", 483, 90, 1], "stream" => "world", "scope" => "world", "opener" => "Ana", "keys" => [],
                            "place" => nil, "start" => [], "inputs" => [], "derived" => false)
  replay_frame
  asking = $game_party.actors.to_a
  $asked[3].call(0)
  check("a replay that holds a join back and then asks holds nothing meanwhile, and keeps its gift without the companion, the DLL asked once",
        [asking, holds.size, holds.first["own_way"], $game_party.actors.to_a, $game_party.item_number(77), done.last["reached"]], [[1, 4, 7], 1, false, [1, 4, 7], 1, true])
else
  puts "skip a replay whose companion the world holds back still ends: BATTLE_GAME_DIR names no game folder with Data/Map483.rvdata2"
end
