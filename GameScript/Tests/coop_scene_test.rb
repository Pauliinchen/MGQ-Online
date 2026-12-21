#----------------------------------------------------------------
#  coop_scene_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-20: Checked that the guard's work goes beneath the leader's scene only from a state older than its first change
#      Paulinchen  2026-11-18: Checked that a telling that reached its end hands the guard what its scene set last, and one whose teller left does not
#                            - Dropped the stand-in of the frozen fights' held values, which no script reads
#      Paulinchen  2026-11-05: Answered the scene's messages, refusals and the guard's plans with fixed values and checked what goes to the DLL and what a member makes of its answers
#                            - Told the telling of the story as true
#                            - Wrote the leader's changes through the codec's stand-in
#                            - Expected the ids a map message names as a list
#                            - Put the viewer's screen back through the one guard of the game's flow, answered by its stand-in, and moved the checks of the player's own scene to flow_guard_test.rb
#                            - Read the scripts' clock from $frame_count
#      Paulinchen  2026-10-31: Checked the escape spell's ban as the one ban of the place a viewer takes
#      Paulinchen  2026-10-28: Answered the queue and checks of the scene from the stand-in of the DLL
#      Paulinchen  2026-10-24: Checked that a viewer takes the warp and escape bans of the teller's scene
#      Paulinchen  2026-10-23: Handed the map's scenes to the route past the DLL's map gate
#                            - Checked that the teller's values a viewer takes never go to the relay as theirs, through the hook of story_keys.rbx
#                            - Checked what an event ended early and the return to the Great Decision take back
#                            - Checked that a viewer the story brought to another map comes back shown and without a tint
#      Paulinchen  2026-10-12: Checked missing pictures and picture and screen changes with bad arguments
#                            - Checked that a frame's changes go out at its end in one message, also while skipping
#                            - Checked how a viewer takes the changes of one message
#                            - Checked that the changes of one message stay within MAX_BATCH_BYTES
#      Paulinchen  2026-10-11: Checked that a scene switch reaches the viewers and goes back after the scene
#                            - Checked that a viewer the story brought to another map keeps the character the story showed
#                            - Checked that the viewer's character skips blocked steps and stops after the scene
#                            - Checked that the story's audio and the map's look reach the viewers
#                            - Checked that the player's route, the camera and the map's zoom reach the viewers
#                            - Checked that a viewer the story values moved on keeps watching the telling
#                            - Checked that a Raid World teller tells story values, routes, balloons and erasures
#      Paulinchen  2026-10-09: Checked that a Raid World's scene goes to several viewers in one message
#                            - Stood in for MGQ_MpOverworldSync::Peers.all
#      Paulinchen  2026-10-08: Checked that a Raid World teller shows the scene to players whose story matches
#                            - Stood in for the players the story took along, of coop_gather.rbx
#      Paulinchen  2026-10-07: Checked that the scene goes only to the members who follow the story
#      Paulinchen  2026-10-06: Covered the first change after gathering, the tint, the state grace and dotted names
#      Paulinchen  2026-10-04: Created
#
#----------------------------------------------------------------

# Covers coop_scene.rbx with fixed answers of the DLL (telling_support.rb): the leader's story hands
# the DLL its pictures, screen effects and the leader's hidden character and tells the party the
# messages the DLL makes of them, a member on the leader's map sees what the DLL does not refuse,
# and the member's screen comes back once the story ended as the one guard of the game's flow plans.
# In a Raid World the teller on the map shows it to everyone there whose story matches. How the DLL
# merges, paces and refuses changes is SceneQueueTests' and SceneChecksTests' to cover.

require_relative "support"
require_relative "rules_support"

# Stands in for the loader's log, printing its lines.
module MGQ_Multiplayer; module Log; def self.write(m); puts "  log: #{m}"; end; end; end
# Stands in for a battler.
class Game_Battler; end
# Stands in for a battler's action.
class Game_Action; end
# Stands in for an action's result.
class Game_ActionResult; end
# Stands in for an action's item.
class Game_BaseItem; end
# Stands in for the game's data classes.
module RPG
  # Stands in for the base of every item.
  class BaseItem; end
  # Stands in for a skill.
  class Skill < BaseItem; end
  # Stands in for an item.
  class Item < BaseItem; end
  # Stands in for a state.
  class State < BaseItem; end
  # Stands in for a weapon.
  class Weapon < BaseItem; end
  # Stands in for an armor.
  class Armor < BaseItem; end
  # An event's command.
  EventCommand = Struct.new(:code, :indent, :parameters)
  # A move route, with the game's defaults.
  class MoveRoute
    attr_accessor :repeat, :skippable, :wait, :list
    def initialize; @repeat = true; @skippable = false; @wait = false; @list = [MoveCommand.new]; end
  end
  # A move route's command.
  class MoveCommand
    attr_accessor :code, :parameters
    def initialize(code = 0, parameters = []); @code = code; @parameters = parameters; end
  end
  # A sound, which notes what is played, stopped and faded in $played.
  class SE
    attr_reader :name, :volume, :pitch
    def initialize(name = "", volume = 100, pitch = 100); @name = name; @volume = volume; @pitch = pitch; end
    def play(*pos); ($played ||= []) << [self.class.name.split("::").last, @name, @volume, @pitch, *pos]; end
    def self.stop; ($played ||= []) << [name.split("::").last, :stop]; end
    def self.fade(time); ($played ||= []) << [name.split("::").last, :fade, time]; end
  end
  # A piece of music.
  class BGM < SE; end
  # A background sound.
  class BGS < SE; end
  # A music effect.
  class ME < SE; end
end
# A screen or picture tint.
Tone = Struct.new(:red, :green, :blue, :gray)
# A color of a flash.
Color = Struct.new(:red, :green, :blue, :alpha)

# A picture that notes what was done to it.
class Game_Picture
  attr_reader :number, :name, :done
  def initialize(number); @number = number; @name = ""; @done = []; end
  def show(name, *rest); @name = name; @done << [:show, name] + rest; end
  def move(*args); @done << [:move] + args; end
  def rotate(speed); @done << [:rotate, speed]; end
  def start_tone_change(tone, duration); @done << [:tone, tone.to_a, duration]; end
  def erase; @name = ""; @done << [:erase]; end
end
# The pictures of a screen, made as they are asked for.
class Game_Pictures
  def initialize; @data = []; end
  def [](number); @data[number] ||= Game_Picture.new(number); end
end
# A screen that notes its effects.
class Game_Screen
  attr_reader :pictures, :done, :brightness, :tone
  def initialize; @pictures = Game_Pictures.new; @done = []; @brightness = 255; @tone = Tone.new(0, 0, 0, 0); end
  def start_fadeout(duration); @brightness = 0; @done << [:fadeout, duration]; end
  def start_fadein(duration); @brightness = 255; @done << [:fadein, duration]; end
  def start_tone_change(tone, duration); @tone = tone; @done << [:tone, tone.to_a, duration]; end
  def start_flash(color, duration); @done << [:flash, color.to_a, duration]; end
  def start_shake(power, speed, duration); @done << [:shake, power, speed, duration]; end
  def clear_flash; @done << [:clear_flash]; end
  def clear_shake; @done << [:clear_shake]; end
end
# Stands in for the game's interpreter, whose update runs the work a test hands it, running while
# running is set.
class Game_Interpreter
  def initialize(depth = 0); @depth = depth; @list = []; @index = 0; end
  def update; @work.call if @work; end
  def setup(list, _event_id = 0); @list = list; @index = 0; end
  def running?; @running ? true : false; end
  attr_accessor :list, :index, :work, :running
  def map_zoom(rate = 100); $game_system.zoom_mode = rate; end
end
# Stands in for the story's switches.
class Game_Switches; def initialize; @data = []; end; def [](id); @data[id]; end; def []=(id, value); @data[id] = value; end; end
# Stands in for the story's variables.
class Game_Variables; def initialize; @data = []; end; def [](id); @data[id]; end; def []=(id, value); @data[id] = value; end; end
# Stands in for the story's self switches.
class Game_SelfSwitches; def initialize; @data = {}; end; def [](key); @data[key]; end; def []=(key, value); @data[key] = value; end; end
# Stands in for the base of every character, with its animation and balloon.
class Game_CharacterBase; attr_accessor :animation_id, :balloon_id; end
# Stands in for a character, keeping its forced route and noting its restore in $restored.
class Game_Character < Game_CharacterBase; attr_reader :route; def force_move_route(route); @route = route; end; def restore_move_route; $restored = true; $forcing = false; end; end
# Stands in for a map event, noting its erasure.
class Game_Event < Game_Character; attr_reader :id, :erased; def initialize(id); @id = id; end; def erase; @erased = true; end; end
# Stands in for the player's character at 3, 4, forced while $forcing is and noting in
# $nonmoving and $touched what the game would start.
class Game_Player < Game_Character
  attr_accessor :transparent
  def move_route_forcing; $forcing; end
  def update_nonmoving(_last_moving); $nonmoving = true; end
  def check_event_trigger_touch(_x, _y); $touched = true; end
  def x; 3; end
  def y; 4; end
  def followers; @followers ||= Struct.new(:visible).new(true); end
  def refresh; end
  def center(x, y); $game_map.set_display_pos(x - 8.5, y - 6.5); end
  def update; end
end
# Stands in for the game's system, holding the map's zoom.
class Game_System; attr_accessor :zoom_mode; def initialize; @zoom_mode = 100; end; end
# Stands in for map 7, noting the changes of its look in looks.
class Game_Map
  attr_accessor :map_id, :interpreter, :events
  attr_reader :screen
  def initialize; @map_id = 7; @screen = Game_Screen.new; @interpreter = Game_Interpreter.new; @events = {}; end
  def update(main = false); end
  def change_tileset(id); (@looks ||= []) << [:tileset, id]; end
  def change_battleback(one, two); (@looks ||= []) << [:battleback, one, two]; end
  def change_parallax(*args); (@looks ||= []) << [:parallax, *args]; end
  attr_reader :looks
  def display_x; @display_x || 0.0; end
  def display_y; @display_y || 0.0; end
  def set_display_pos(x, y); @display_x = x; @display_y = y; end
end
# Stands in for the map's screen.
class Scene_Map; end
# The game's Audio, which notes its calls in $audio.
module Audio
  %w(bgm_play bgm_stop bgm_fade bgs_play bgs_stop bgs_fade me_play me_stop me_fade se_play se_stop).each do |call|
    define_singleton_method(call) { |*args| ($audio ||= []) << [call, *args] }
  end
end
# Stands in for the scene manager, holding the scene shown.
module SceneManager; class << self; attr_accessor :scene; end; end
# Stands in for the data manager.
module DataManager; def self.extract_save_contents(contents); end; def self.setup_new_game; end; end
# Stands in for the world room's players, each a Peer of seat and state, who are named by their
# state, and its routes, which keep each field's handler in $routes.
module MGQ_MpOverworldSync
  module Peers; Peer = Struct.new(:seat, :state); def self.all; [$leader].select { |peer| peer.is_a?(Peer) }; end; end
  def self.route(field, _gate = nil, &handler); ($routes ||= {})[field] = handler; end
  def self.who(peer); peer.state["name"].to_s; end
end
# Stands in for coop.rbx: routes in $routes, tells in $sent and the leader in $leader.
module MGQ_MpCoop
  def self.route(field, &handler); ($routes ||= {})[field] = handler; end
  def self.tell(seat, field, value, fields = {}); ($sent ||= []) << [seat, { field => value }.merge(fields)]; true; end
  def self.party_leader; $leader; end
  def self.party_leading?; $leader == :me; end
end
# Stands in for coop_events.rbx, the story playing while $playing is and skipped while $skipping is.
module MGQ_MpCoopEvents
  def self.story_playing?; $playing; end
  def self.skip_held?; $skipping ? true : false; end
  def self.leading_story?; $leader == :me && !$followers.empty?; end
  def self.following?; $follows != false; end
end
# Stands in for coop_story.rbx, the members who follow the leader's story kept in $followers.
module MGQ_MpCoopStory; def self.synced_members; $followers; end; end
$followers = [MGQ_MpOverworldSync::Peers::Peer.new(4, { "name" => "Friend" })]
# The scripts' clock reads $frame_count.
clock_from { $frame_count }

# Stands in for coop_gather.rbx: the story's map is this one or the one in $following, and nobody
# is taken along.
module MGQ_MpCoopGather; def self.story_map?(map_id); map_id == $game_map.map_id || map_id == $following; end; def self.taken_along; []; end
  def self.take_place_ban(id, banned, map); ($bans_on_way ||= []) << [id, banned, map]; end; end
load_script "battles_sync_wire"
load_script "coop_scope"
load_script "coop_scene"
load_script "coop_flow"
load_script "story_keys"
open_rules_bridge

# Hands a message to a map route, as the DLL does once it passed the map's gate.
#
# @param field [String] The field the script registered.
# @param peer [MGQ_MpOverworldSync::Peers::Peer] Who sent it.
# @param message [Hash] The message's fields.
def take_map(field, peer, message)
  $routes[MGQ_MpCoop::MAP_PREFIX + field].call(peer, message)
end

$game_map = Game_Map.new
$game_player = Game_Player.new
SceneManager.scene = Scene_Map.new
$frame_count = 1000
main = $game_map.interpreter
pictures = $game_map.screen.pictures
run = lambda { |interpreter, work| interpreter.work = work; interpreter.update; interpreter.work = nil }
# A frame of the map: the interpreter's update, then the map's update, at whose end the frame's
# changes go out.
frame = lambda { |interpreter, work| run.call(interpreter, work); $game_map.update }
# The changes in the messages sent, a batch split into its changes, each as seat, kind, arguments
# and map.
changes = lambda do |messages, field|
  messages.map do |seat, fields|
    if fields[field] == "batch"
      wire_values(fields["args"]).map { |kind, args| [seat, kind, args, fields["map"]] }
    else
      [[seat, fields[field], wire_values(fields["args"]), fields["map"]]]
    end
  end.flatten(1)
end

# The kinds of the changes handed to the DLL since the answers were last cleared.
handed = lambda { $tells.asked("scene.change").map { |request| request["kind"] } }

# The leader's game hands the DLL the story's changes and sends the members who follow the story
# the messages the DLL makes of them at the frame's end.
$leader = :me
$playing = true
$sent = []
$tells.clear
run.call(main, lambda do
  pictures[3].show("story_cg", 0, 0, 0, 100, 100, 255, 0)
  $game_map.screen.start_tone_change(Tone.new(-68, -68, 0, 0), 30)
  $game_player.transparent = true
end)
check("the story's picture, tint and hidden leader go to the DLL and wait for the frame's end",
      [handed.call, $tells.asked("scene.change")[0].values_at("args", "map", "skip"), $sent],
      [["picture.show", "screen.start_tone_change", "player.transparent"], [[3, "story_cg", 0, 0, 0, 100, 100, 255, 0], 7, false], []])
$game_map.update
check("then the camera's place goes too, and the DLL's messages go to the members who follow the story with the map they happened on",
      [handed.call.last, $sent.map { |seat, fields| [seat, fields["pscene"], fields["map"]] }],
      ["map.camera", [[4, "picture.show", 7], [4, "screen.start_tone_change", 7], [4, "player.transparent", 7], [4, "map.camera", 7]]])
$sent.clear
batch = [["picture.show", [5, "story_cg", 0, 0, 0, 100, 100, 255, 0]], ["screen.start_fadeout", [30]]]
$tells.set("scene.flush", [{ "map" => 7, "kind" => "batch", "args" => FakeLines.line(batch),
                             "changes" => [["picture.show", "5 story_cg", true], ["screen.start_fadeout", "30", false]] }])
lines = logged_lines { frame.call(main, lambda { $game_map.screen.start_fadeout(30) }) }
check("a message of several changes the DLL makes goes out as it is, logged with the changes it logs",
      [$sent.map { |seat, fields| [seat, fields["pscene"], fields["args"]] }, lines.grep(/told Friend 2 changes in one message on map 7|with picture.show 5 story_cg|with screen/).size],
      [[[4, "batch", FakeLines.line(batch)]], 2])
$tells.set("scene.flush", nil)
$sent.clear
following = $followers
$followers = []
$tells.clear
frame.call(main, lambda { pictures[5].show("story_cg", 0, 0, 0, 100, 100, 255, 0) })
check("with no member following it, the story's scene goes to nobody and the DLL keeps none of it", [$sent, handed.call], [[], []])
$followers = following
$game_map.update
$sent.clear
$tells.clear
parallel = Game_Interpreter.new
frame.call(parallel, lambda { pictures[20].show("hud", 0, 0, 0, 100, 100, 255, 0) })
check("a parallel event's picture, such as the map's display, stays the leader's own", [$sent, handed.call], [[], []])
frame.call(main, lambda do
  Game_Interpreter.new(1)
  pictures[4].erase
  pictures[4].show("cg2", 0, 0, 0, 100, 100, 255, 0)
end)
check("but a common event the story calls is the story's, an erasure of a picture never shown left out",
      [handed.call, $sent.map { |_, fields| fields["pscene"] }], [["picture.show"], ["picture.show"]])
$sent.clear
frame.call(parallel, lambda {})
frame.call(main, lambda { $game_map.screen.start_fadeout(30) })
check("the story's first change after parallel events ran meanwhile, as while the party gathers, goes out",
      $sent.map { |_, fields| fields["pscene"] }, ["screen.start_fadeout"])
$sent.clear
$tells.clear
pictures[8].show("menu", 0, 0, 0, 100, 100, 255, 0)
$game_map.update
check("a change outside every interpreter is the leader's own", [$sent, handed.call], [[], []])
$playing = false
frame.call(main, lambda { pictures[3].erase })
check("nothing goes out once the story ended", [$sent, handed.call], [[], []])
$playing = true
$game_map.update
$sent.clear

# While the teller holds the game's skip, each change and each flush tells the DLL so, and the
# changes wait while the DLL answers that they are not due yet.
$skipping = true
step = RPG::MoveRoute.new
step.list = [RPG::MoveCommand.new(4), RPG::MoveCommand.new(0)]
$tells.clear
$tells.set("scene.flush", false)
frame.call(main, lambda do
  pictures[3].move(0, 20, 10, 100, 100, 255, 0, 30)
  Audio.se_play("Audio/SE/Door", 80, 100)
  $game_player.force_move_route(step)
end)
check("while the skip is held, the changes go to the DLL marked so, the sound by its file and the player's route with its commands",
      $tells.asked("scene.change").map { |request| request.values_at("kind", "args", "skip") },
      [["picture.move", [3, 0, 20, 10, 100, 100, 255, 0, 30], true], ["audio.se_play", ["Door", 80, 100], true], ["event.route", [-1, true, false, [[4], [0]]], true]])
check("and wait while the DLL answers they are not due", [$sent, $tells.asked("scene.flush").last], [[], { "skip" => true, "playing" => true }])
$tells.set("scene.flush", nil)
frame.call(main, lambda {})
check("then go out once it hands them", $sent.map { |_, fields| fields["pscene"] }, ["picture.move", "audio.se_play", "event.route"])
$sent.clear
$tells.set("scene.flush", false)
frame.call(main, lambda { $game_map.screen.start_fadein(30) })
$tells.set("scene.flush", nil)
$playing = false
$game_map.update
check("once the story stopped playing, the DLL is told so and hands the changes waiting",
      [$tells.asked("scene.flush").last, $sent.map { |_, fields| fields["pscene"] }], [{ "skip" => true, "playing" => false }, ["screen.start_fadein"]])
$skipping = false
$playing = true
$game_map.set_display_pos(0.0, 0.0)
$game_map.update
$sent.clear

# A member sees them on the leader's map.
leader = MGQ_MpOverworldSync::Peers::Peer.new(2, { "name" => "Leader", "map" => "7", "telling" => true })
$leader = leader
$game_map = Game_Map.new
$game_player = Game_Player.new
$game_player.transparent = false
$game_map.screen.start_tone_change(Tone.new(-34, -34, -34, 0), 0)
$game_map.screen.done.clear
# Stands in for overworld.rbx, knowing only these pictures of this game.
module MGQ_MpOverworld; def self.graphic?(folder, name); folder == :picture && %w(story_cg ev_aguni._hb1 ahead elsewhere).include?(name); end; end
take = lambda { |kind, args, map = 7| $routes["pscene"].call(leader, { "pscene" => kind, "map" => map.to_s, "args" => wire_line(args) }) }
# Has the DLL refuse the changes of the next messages a member takes for the reasons given, nil for
# a change that passes, or the whole message for a text.
refuse = lambda { |refusals| $tells.set("scene.take") { |request| { "args" => FakeLines.parse(request["line"]), "refusals" => refusals } } }
$tells.clear
take.call("picture.show", [3, "story_cg", 0, 0, 0, 100, 100, 255, 0])
take.call("screen.start_fadeout", [30])
take.call("screen.start_flash", [Color.new(255, 255, 255, 170), 20])
take.call("player.transparent", [true])
check("a member hands the DLL each message with the teller's map and their own", $tells.asked("scene.take")[0].reject { |key, _| key == "line" },
      { "kind" => "picture.show", "map" => 7, "here" => 7 })
check("and on the leader's map sees the picture", $game_map.screen.pictures[3].done, [[:show, "story_cg", 0, 0, 0, 100, 100, 255, 0]])
check("and the screen's fade and flash", $game_map.screen.done, [[:fadeout, 30], [:flash, [255, 255, 255, 170], 20]])
check("and hides their own character as the leader's is", $game_player.transparent, true)
refuse.call(["'../../evil' is no picture's file name"])
lines = logged_lines { take.call("picture.show", [5, "../../evil", 0, 0, 0, 100, 100, 255, 0]) }
$tells.set("scene.take", nil)
check("a change the DLL refuses is left out, logged with its reason",
      [$game_map.screen.pictures[5].done, lines.grep(/ignored picture.show .* on map 7: '\.\.\/\.\.\/evil' is no picture's file name/).size], [[], 1])
take.call("screen.exit", [])
check("a screen change this game has no such change for is left out", $game_map.screen.done.size, 2)
take.call("picture.show", [10, "ev_aguni._hb1", 0, 0, 0, 100, 100, 255, 0])
check("a picture whose name holds a dot shows", $game_map.screen.pictures[10].done.size, 1)
take.call("picture.show", [10, "mod_cg", 0, 0, 0, 100, 100, 255, 0])
check("a picture this game lacks erases the picture's place instead of showing", $game_map.screen.pictures[10].done.last, [:erase])
take.call("picture.move", [12, 0, 10.5, -20, 100, 100, 255, 0, 30.0])
take.call("picture.rotate", [12, -5])
take.call("screen.start_shake", [5, 9, 30])
check("a picture's move and turn and the screen's shake are made with the teller's numbers",
      [$game_map.screen.pictures[12].done, $game_map.screen.done.last], [[[:move, 0, 10.5, -20, 100, 100, 255, 0, 30.0], [:rotate, -5]], [:shake, 5, 9, 30]])
$follows = false
take.call("picture.show", [11, "story_cg", 0, 0, 0, 100, 100, 255, 0])
check("a member who plays their own story sees none of the leader's scene", [$game_map.screen.pictures[11].done, MGQ_MpCoopScene.watching?], [[], false])
$follows = true
take.call("picture.show", [6, "elsewhere", 0, 0, 0, 100, 100, 255, 0], 8)
check("a change on another map is left out", $game_map.screen.pictures[6].done, [])
$following = 8
take.call("picture.show", [6, "ahead", 0, 0, 0, 100, 100, 255, 0], 8)
check("but not on the map the member follows the leader to", $game_map.screen.pictures[6].done, [[:show, "ahead", 0, 0, 0, 100, 100, 255, 0]])
refuse.call([nil, "the player is still on the way, on map 7", nil])
take.call("batch", [["picture.show", [14, "ahead", 0, 0, 0, 100, 100, 255, 0]], ["event.balloon", [1, 3]], ["picture.move", [14, 0, 5, 5, 100, 100, 255, 0, 30]]], 8)
check("a message of several changes makes them in their order, each but those the DLL refuses",
      [$game_map.screen.pictures[14].done, $tells.asked("scene.take").last["kind"]], [[[:show, "ahead", 0, 0, 0, 100, 100, 255, 0], [:move, 0, 5, 5, 100, 100, 255, 0, 30]], "batch"])
refuse.call("more than 256 or not changes")
lines = logged_lines { take.call("batch", [["picture.rotate", [15, 1]], ["picture.rotate", [15, 2]]], 8) }
$tells.set("scene.take", nil)
check("one the DLL refuses whole is left out whole, logged with its reason",
      [$game_map.screen.pictures[15].done, lines.grep(/ignored 2 changes from Leader in one message: more than 256 or not changes/).size], [[], 1])
$game_map.screen.pictures[14].erase
$game_map.screen.pictures[6].erase
$following = nil
$tells.clear
$game_map.update
check("while the story plays, nothing is put back", [$game_map.screen.pictures[3].done.size, $tells.asked("flow.plan")], [1, []])

# Once the story ended, the member's screen comes back as the one guard of the game's flow plans.
plan = lambda do |named|
  $tells.set("flow.plan", { "erase" => [], "fade_in" => false, "tone" => nil, "hidden" => nil, "followers" => nil, "release_party" => false, "music" => nil,
                            "lift" => [], "end_route" => false, "clear_effects" => false, "frames" => 30 }.merge(named))
end
plan.call("erase" => [3], "fade_in" => true, "hidden" => false, "clear_effects" => true)
leader.state["telling"] = "0"
$game_map.update
check("right after a change, the leader's state may still follow, so nothing is put back yet", $tells.asked("flow.plan"), [])
$frame_count += MGQ_MpCoopScene::STATE_GRACE_FRAMES
$game_map.update
ended = $tells.asked("flow.plan").last
check("then the guard is handed the state before the scene first changed the screen and what of it reached the screen",
      [ended && ended["cut"], ended && ended["before"].values_at("map", "tone", "hidden"), ended && ended["watch"].values_at("screen", "hidden", "music", "route"),
       ended && ended["watch"]["pictures"].include?(3)], ["watched", [7, [-34, -34, -34, 0], false], [true, true, false, false], true])
check("and puts back what it plans: the story's pictures erased, the screen's effects cleared and faded in, the character shown",
      [$game_map.screen.pictures[3].done.last, $game_map.screen.done.last(3), $game_player.transparent], [[:erase], [[:clear_flash], [:clear_shake], [:fadein, 30]], false])
asked = $tells.asked("flow.plan").size
$game_map.update
check("only once", $tells.asked("flow.plan").size, asked)

# #90: the player's own event hid their character before the leader's scene reached them, and the
# scene shows it at its end. A telling that reached its end leaves what the scene set last; one
# whose teller left is cut and puts back the state before it.
plan.call({})
$game_player.transparent = true
leader.state["telling"] = true
take.call("player.transparent", [false])
take.call("screen.start_tone_change", [Tone.new(-68, -68, 0, 0), 30])
leader.state["telling"] = "0"
$frame_count += MGQ_MpCoopScene::STATE_GRACE_FRAMES
lines = logged_lines { $game_map.update }
ended = $tells.asked("flow.plan").last
check("a telling that reached its end hands the guard what the scene set last, logged",
      [ended["before"]["hidden"], ended["watch"].values_at("ended", "last_hidden", "last_tone"), lines.grep(/\(the telling reached its end\)/).size],
      [true, [true, false, [-68, -68, 0, 0]], 1])
leader.state["telling"] = true
take.call("player.transparent", [true])
$leader = nil
$frame_count += MGQ_MpCoopScene::STATE_GRACE_FRAMES
lines = logged_lines { $game_map.update }
$leader = leader
check("a scene whose teller left is cut, logged", [$tells.asked("flow.plan").last["watch"]["ended"], lines.grep(/\(the scene was cut\)/).size], [false, 1])
$game_map.screen.start_tone_change(Tone.new(-34, -34, -34, 0), 0)
$game_player.transparent = false

# #104: what the guard puts back beneath a watched scene comes from the state the player's own
# scene began from; one that began while the watched scene hid the character holds that hide, which
# must not become the state before the scene, else its cut hides the character again.
older = MGQ_MpFlowGuard.stamp
leader.state["telling"] = true
take.call("player.transparent", [true])
MGQ_MpCoopScene.beneath({ "hidden" => true }, MGQ_MpFlowGuard.stamp)
during = MGQ_MpCoopScene.instance_variable_get(:@before)["hidden"]
MGQ_MpCoopScene.beneath({ "hidden" => true }, older)
check("the guard's work goes beneath the leader's scene only from a state older than its first change",
      [during, MGQ_MpCoopScene.instance_variable_get(:@before)["hidden"]], [false, true])
MGQ_MpCoopScene.forget
$game_player.transparent = false

# The leader's scene reached the member first with its music on another map, then tinted the
# member's screen on the map they stand on now, and the story brought them to another map before it
# ended.
leader.state["telling"] = "1"
$game_map.map_id = 8
take.call("audio.bgm_play", ["Story", 90, 100], 8)
$game_map.map_id = 7
take.call("screen.start_tone_change", [Tone.new(-68, -68, 0, 0), 30])
$game_map.map_id = 8
leader.state["telling"] = "0"
plan.call("tone" => [0, 0, 0, 0])
$frame_count += MGQ_MpCoopScene::STATE_GRACE_FRAMES
$game_map.update
ended = $tells.asked("flow.plan").last
check("its end hands the guard the state of the map the tint came on, and the state on the map the player is on now",
      [ended["before"].values_at("map", "tone"), ended["now"]["map"], ended["watch"].values_at("screen", "music")], [[7, [-34, -34, -34, 0]], 8, [true, true]])
check("and takes the tint the guard plans", $game_map.screen.done.last, [:tone, [0, 0, 0, 0], 30])
$tells.set("flow.plan", nil)
$game_map.map_id = 7

# In a Raid World the player telling the story on the map shows it to everyone there whose story
# matches.

# Stands in for world.rbx, a Raid World while $raid is.
module MGQ_MpWorld; def self.raid?; $raid; end; end
# Gives the world room stand-in who, tell into $told, the player's own state and $peers.
module MGQ_MpOverworldSync
  def self.in_world?; true; end
  def self.who(peer); peer == :me ? "the player" : peer.state["name"].to_s; end
  def self.tell(seat, fields); $told << [seat, fields]; true; end
  module Me; def self.map_since; 2000; end; def self.id; "me"; end; end
  module Peers
    def self.present; $peers; end
    def self.all; $peers; end
    def self.on_this_map?(peer); peer.state["map"].to_i == $game_map.map_id; end
  end
end
# Lets the coop_events.rbx stand-in tell while $playing is.
module MGQ_MpCoopEvents
  def self.telling?; $playing; end
  def self.leading_story?; MGQ_MpCoop::Scope.leads_story?; end
end
# The world's story: the player's track from $track, and the tellings the relay told of on it from
# $tellings, by seat.
module MGQ_MpWorldStory
  def self.track; $track; end
  def self.telling_of(seat); $tellings[seat]; end
end
$raid = true
$told = []
$track = "world"
$tellings = {}
$game_variables = {}
$game_map = Game_Map.new
$game_player = Game_Player.new
main = $game_map.interpreter
matching = MGQ_MpOverworldSync::Peers::Peer.new(4, { "name" => "Match", "id" => "m", "map" => "7", "trk" => "world", "since" => "3000" })
behind = MGQ_MpOverworldSync::Peers::Peer.new(5, { "name" => "Behind", "id" => "b", "map" => "7", "trk" => "t2", "since" => "3000" })
away = MGQ_MpOverworldSync::Peers::Peer.new(6, { "name" => "Away", "id" => "a", "map" => "9", "trk" => "world", "since" => "3000" })
$peers = [matching, behind, away]
$playing = true
frame.call(main, lambda { $game_map.screen.pictures[3].show("story_cg", 0, 0, 0, 100, 100, 255, 0) })
check("the teller's scene goes through the map's gate to the players on the map who play the player's track, naming the map",
      $told.map { |seat, fields| [seat, fields["map_pscene"], fields["mmap"]] }, [[4, "picture.show", 7], [4, "map.camera", 7]])
second = MGQ_MpOverworldSync::Peers::Peer.new(7, { "name" => "Second", "id" => "s", "map" => "7", "trk" => "world", "since" => "3000" })
$peers = [matching, behind, second]
$told.clear
frame.call(main, lambda { $game_map.screen.pictures[3].show("story_cg", 0, 0, 0, 100, 100, 255, 0) })
check("to several of them in one message that names them",
      $told.map { |seat, fields| [seat, fields["map_pscene"], fields["mto"]] }, [[-1, "picture.show", %w[m s]]])

$playing = false
$game_map = Game_Map.new
teller = MGQ_MpOverworldSync::Peers::Peer.new(2, { "name" => "Teller", "id" => "t", "map" => "7", "trk" => "world", "since" => "1000" })
$tellings[2] = ["x1", 7, "map:7:1:1"]
$peers = [teller, matching]
show = lambda do |sender, number|
  take_map("pscene", sender, { "map_pscene" => "picture.show", "mmap" => "7", "map" => "7", "args" => wire_line([number, "story_cg", 0, 0, 0, 100, 100, 255, 0]) })
end
show.call(teller, 3)
check("a player the relay told of the teller's telling sees the scene",
      [$game_map.screen.pictures[3].done.size, MGQ_MpCoopScene.watching?], [1, true])
show.call(matching, 4)
check("but none from a player who does not tell it", $game_map.screen.pictures[4].done, [])
$tellings.delete(2)
show.call(teller, 5)
check("a player the relay told of no telling of theirs, as one on another track, sees none of it", [$game_map.screen.pictures[5].done, MGQ_MpCoopScene.watching?], [[], false])
$tellings[2] = ["x1", 7, "map:7:1:1"]
$raid = false

# In a Raid World the teller's story values, the move routes it gives the map's events and the
# effects it shows on them reach the viewers, and the viewers' games take the values as the world's.

# Stands in for world_story.rbx: switches 4 and 2029 are each player's own.
module MGQ_MpWorldStory
  def self.personal?(kind, key); kind == 0 && [4, 94, 100, 2029].include?(key); end
end
# Stands in for story_state.rbx: ids below 5000 are known and switch 2029 is a scene switch.
module MGQ_MpStoryState; PLACE_BANS = [94]; def self.known_id?(_kind, id); id < 5000; end; def self.scene_switch?(id); id == 2029; end; end
# Lets the overworld.rbx stand-in know only the graphic Actor1.
module MGQ_MpOverworld; def self.graphic?(_folder, name); name == "Actor1"; end; end
$data_animations = Array.new(10)
$raid = true
$playing = true
$game_map = Game_Map.new
$game_player = Game_Player.new
$game_switches = Game_Switches.new
$game_variables = Game_Variables.new
$game_self_switches = Game_SelfSwitches.new
main = $game_map.interpreter
mover = Game_Event.new(12)
$game_map.events = { 12 => mover }
$peers = [matching, teller]
$told.clear
route = RPG::MoveRoute.new
route.repeat = false
route.list = [RPG::MoveCommand.new(1), RPG::MoveCommand.new(45, ["$game_switches[1] = true"]), RPG::MoveCommand.new(41, ["Actor1", 2]),
              RPG::MoveCommand.new(44, [RPG::SE.new("Door", 80, 100)]), RPG::MoveCommand.new(0)]
frame.call(main, lambda do
  $game_switches[40] = true
  $game_switches[4] = true
  $game_switches[40] = true
  $game_variables[1001] = 41
  $game_switches[2029] = true
  $game_variables[1002] = [1, 2]
  $game_self_switches[[7, 12, "A"]] = true
  mover.force_move_route(route)
  mover.balloon_id = 1
  mover.erase
end)
$game_map.update
told = lambda { |kind| changes.call($told, "map_pscene").select { |_, told_kind, _, _| told_kind == kind }.map { |_, _, args, _| args } }
check("the teller's story values go out once at the frame's end, what is each player's own and a list left out, but a scene switch",
      told.call("story.values"), [[[0, 40, true], [1, 1001, 41], [0, 2029, true], [2, [7, 12, "A"], true]]])
check("the move route goes out without its script, its sound by its file",
      told.call("event.route"), [[12, false, false, [[1], [41, "Actor1", 2], [44, "Door", 80, 100], [0]]]])
check("so do the balloon and the erasure", [told.call("event.balloon"), told.call("event.erase")], [[[12, 1]], [[12]]])
$told.clear
$playing = false
$game_switches[41] = true
$game_map.update
$told.clear
$playing = true
frame.call(main, lambda do
  Audio.bgm_play("Audio/BGM/Story", 90, 100, 0)
  Audio.se_play("Audio/SE/Door", 80, 110)
  Audio.se_play("Audio/SE/Knock")
  Audio.bgs_play("Audio/BGS/Rain", 70)
  Audio.bgm_fade(1000)
  $game_map.change_tileset(5)
  $game_map.change_parallax("Sky", true, false, 2, 0)
end)
$playing = false
Audio.bgm_play("Audio/BGM/Field", 100, 100, 0)
$game_map.update
check("the story's music, sounds and fades and the map's look go out with the camera's place, every sound effect while the skip is not held, the game's defaults for what the story left out; a sound outside the story does not",
      changes.call($told, "map_pscene").map { |_, kind, args, _| [kind, args] },
      [["audio.bgm_play", ["Story", 90, 100, 0]], ["audio.se_play", ["Door", 80, 110]], ["audio.se_play", ["Knock", 100, 100]], ["audio.bgs_play", ["Rain", 70, 100, 0]],
       ["audio.bgm_fade", [1000]], ["map.tileset", [5]], ["map.parallax", ["Sky", true, false, 2, 0]], ["map.camera", [0.0, 0.0]]])
$told.clear
check("outside the story nothing goes out", $told, [])
$playing = true
$game_system = Game_System.new
walk = RPG::MoveRoute.new
walk.list = [RPG::MoveCommand.new(4), RPG::MoveCommand.new(0)]
$game_map.set_display_pos(12.5, 3.0)
frame.call(main, lambda do
  $game_player.force_move_route(walk)
  main.map_zoom(150)
end)
$game_map.set_display_pos(12.75, 3.0)
$game_map.update
$frame_count += MGQ_MpCoopScene::CAMERA_FRAMES
$game_map.update
check("the player's route, the map's zoom and the camera's place go out, the place once it moved and no sooner than CAMERA_FRAMES after the last",
      [told.call("event.route").last, told.call("map.zoom"), told.call("map.camera")], [[-1, true, false, [[4], [0]]], [[150]], [[12.5, 3.0], [12.75, 3.0]]])
$told.clear
$playing = false
$playing = true
stranger = MGQ_MpOverworldSync::Peers::Peer.new(8, { "name" => "Stranger", "id" => "x", "map" => "7", "trk" => "t2", "since" => "3000" })
$peers = [matching, stranger]
check("a player on another track is no viewer, whoever is on the map",
      MGQ_MpCoop::Scope.viewers.map { |peer| peer.state["name"] }, ["Match"])
$peers = [matching, teller]
$playing = false

$game_map = Game_Map.new
viewed = Game_Event.new(12)
$game_map.events = { 12 => viewed }
$game_switches = Game_Switches.new
$game_variables = Game_Variables.new
$game_self_switches = Game_SelfSwitches.new
# A Raid World's story that records the player's writes of every key.
MGQ_MpStoryKeys.instance_variable_set(:@raid, MGQ_MpStoryKeys.table_of(story_table_hash([[0, 9999, 1]], [[0, 9999, 1]], 1, "rev" => 1)))
MGQ_MpStoryKeys.recording = :raid
scene = lambda do |kind, args, map = "7"|
  take_map("pscene", teller, { "map_pscene" => kind, "mmap" => "7", "map" => map, "args" => wire_line(args) })
end
scene.call("story.values", [[0, 40, true], [0, 4, true], [1, 1001, 41], [0, 2029, true], [2, [7, 12, "A"], true], [1, 9999, 3], [2, [7, 12, "Z"], true]])
check("a viewer takes the teller's story values, never what is their own or names nothing of this game, but the scene switches",
      [$game_switches[40], $game_switches[4], $game_variables[1001], $game_switches[2029], $game_self_switches[[7, 12, "A"]], $game_variables[9999], $game_self_switches[[7, 12, "Z"]]],
      [true, nil, 41, true, true, nil, nil])
check("as the multiplayer's own, so none goes to the relay as the viewer's", MGQ_MpStoryKeys.instance_variable_get(:@batch), [])
MGQ_MpStoryKeys.recording = nil
scene.call("story.values", [[0, 94, true]])
check("a viewer takes the escape spell's ban the teller's scene sets where they both stand", $game_switches[94], true)
$following = 8
scene.call("story.values", [[0, 94, false]], "8")
$following = nil
check("and keeps a ban lifted on the map they are on the way to for their arrival", [$game_switches[94], $bans_on_way], [true, [[94, false, 8]]])
$game_switches[94] = nil
scene.call("event.route", [12, true, false, [[1], [41, "Actor1", 2], [41, "Missing", 0], [41, "../evil", 0], [44, "Door", 80, 100], [45, "exit"], [2, "x"]]])
check("the event walks the teller's route, without a graphic or sound this game lacks, a script or a broken command",
      [viewed.route.list.map(&:code), viewed.route.list[1].parameters, viewed.route.repeat, viewed.route.wait], [[1, 41, 0], ["Actor1", 2], true, false])
scene.call("event.balloon", [12, 3])
scene.call("event.animation", [-1, 4])
scene.call("event.animation", [12, 99])
scene.call("event.erase", [12])
check("and shows the balloon, the player's character the animation, and is erased; an animation the game lacks is left out",
      [viewed.balloon_id, $game_player.animation_id, viewed.animation_id, viewed.erased], [3, 4, nil, true])
viewed.instance_variable_set(:@route, nil)
scene.call("event.route", [12, false, false, [[1]]], "8")
check("an event change on another map, which the viewer is still on the way to, is left out", viewed.route, nil)
$peers = [teller]
scene.call("map.zoom", [5000])
scene.call("map.camera", [20.0, 10.0])
$game_player.update
far = [$game_map.display_x, $game_map.display_y]
scene.call("map.camera", [21.0, 10.0])
$game_player.update
check("the viewer's camera jumps to the teller's far away and eases toward it near, and zooms as the teller's, the zoom kept within the game's",
      [far, [$game_map.display_x, $game_map.display_y], $game_system.zoom_mode], [[20.0, 10.0], [20.25, 10.0], 2000])
scene.call("map.camera", [30.0, 10.0], "8")
$game_player.update
check("a camera place of another map is left out", $game_map.display_x, 20.4375)
$played = []
scene.call("audio.bgm_play", ["Story", 90, 100, 0])
scene.call("audio.bgm_fade", [1000])
scene.call("audio.exit", [])
check("the viewer plays the teller's music and fades, never an unknown call", $played, [["BGM", "Story", 90, 100, 0], ["BGM", :fade, 1000]])
$played = []
scene.call("audio.se_play", ["Door"])
check("a sound sent without volume and pitch plays at the game's defaults", $played, [["SE", "Door", 100, 100]])
$played = []
SceneManager.scene = Object.new
scene.call("audio.bgm_play", ["Theme", 90, 100, 0])
scene.call("audio.se_play", ["Hit", 80, 100])
away = $played.dup
SceneManager.scene = Scene_Map.new
$game_map.update
$game_map.update
check("away from the map's screen, as in a battle, the viewer hears none of the story's sounds, and its music once back on the map",
      [away, $played], [[], [["BGM", "Theme", 90, 100, 0]]])
$played = []
$following = 8
scene.call("audio.bgs_play", ["Rain", 70, 100, 0], "8")
scene.call("audio.se_play", ["Step", 80, 100], "8")
$game_map.update
on_the_way = $played.dup
teller.state["map"] = "8"
$game_map.map_id = 8
$game_map.update
check("a viewer on the way to the teller's map hears its background sound once there, after the map's own, and none of its sound effects",
      [on_the_way, $played], [[], [["BGS", "Rain", 70, 100, 0]]])
$game_map.map_id = 7
teller.state["map"] = "7"
$following = nil
$data_tilesets = [nil, 1, 2, 3, 4, 5]
# Lets the overworld.rbx stand-in know the graphics Actor1 and Sky.
module MGQ_MpOverworld; def self.graphic?(_folder, name); %w(Actor1 Sky).include?(name); end; end
scene.call("map.tileset", [5])
scene.call("map.tileset", [99])
scene.call("map.parallax", ["Sky", true, false, 2, 0])
scene.call("map.parallax", ["Missing", true, false, 2, 0])
scene.call("map.battleback", ["", ""])
scene.call("map.tileset", [4], "8")
check("and changes the map's look on the teller's map, never a tileset or picture the game lacks",
      $game_map.looks, [[:tileset, 5], [:parallax, "Sky", true, false, 2, 0], [:battleback, "", ""]])
scene.call("event.route", [-1, false, false, [[4], [0]]])
$forcing = true
$nonmoving = $touched = nil
$game_player.update_nonmoving(true)
$game_player.check_event_trigger_touch(1, 1)
check("the viewer's own character walks the teller's route, starting nothing it touches and meeting no enemies",
      [$game_player.route.list.map(&:code), $nonmoving, $touched], [[4, 0], nil, nil])
$forcing = false
$game_player.update_nonmoving(true)
check("once the route ended, it does again", $nonmoving, true)
check("the route skips a step the viewer's character cannot take, which stands elsewhere than the teller's",
      $game_player.route.skippable, true)
scene.call("event.route", [-1, true, false, [[4], [0]]])
$forcing = true
$restored = nil
$tellings.delete(2)
plan.call("end_route" => true)
$game_map.update
check("a route still walked once the relay ended the telling, which ends the scene at once, is handed to the guard, whose plan gives the player their character back",
      [$tells.asked("flow.plan").last["watch"]["route"], $restored, $game_player.instance_variable_get(:@move_route_forcing), MGQ_MpCoopScene.walks_player?],
      [true, true, false, false])
$tells.set("flow.plan", nil)
check("and the scene switch the scene turned on is off again", $game_switches[2029], false)
$tellings[2] = ["x1", 7, "map:7:1:1"]
$raid = false

