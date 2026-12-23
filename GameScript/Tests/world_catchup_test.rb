#----------------------------------------------------------------
#  world_catchup_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-24: Checked that a boat with no water beside the player is asked for again only once they stand beside water
#      Paulinchen  2026-12-23: Measured the slices of the look's changes on a clock of the test's own, so a busy PC fails none
#      Paulinchen  2026-11-18: Checked that a vehicle the tables give stands beside the player on a field map and waits off the map elsewhere
#                            - Checked that the story's values the catch-up sets are the multiplayer's own writes
#                            - Checked that a vehicle the tables give is placed by a later look without a lay or an audit, and once a replay was given up
#      Paulinchen  2026-11-14: Checked that the catch-up gives an enchanted armor at the rarity its event gives it at
#                            - Checked that the roster's growth goes over several frames, each within its slice, and is logged in one line
#                            - Checked that every kind of action a look gives goes over several frames in its order, a story laid over the player's meanwhile followed after, each kind logged in one line
#                            - Checked that a look's changes left waiting are carried out before another world's story is laid, and outside every Raid World
#      Paulinchen  2026-11-13: Checked that a quiet look asks the DLL again once a replay gave a run up
#                            - Dropped the replay's waiting runs from its stand-in
#                            - Stood in for the replay's quiet moment by the map's quiet
#                            - Checked that a vehicle only the world's log gave stays where a logged event left it
#      Paulinchen  2026-11-11: Handed the world's track with the keys the DLL lays at their defaults
#                            - Expected no job or race items in the snapshot, which the DLL reads from the events database, and listed a job item among the key items
#                            - Dropped the checks of the level the relay hears, which the DLL's catch-up tells it now
#      Paulinchen  2026-11-10: Checked that a look whose question a quiet look answered asks the DLL nothing until the story changes
#      Paulinchen  2026-11-05: Answered the DLL's catch-up topics with fixed values per case instead of from the catch-up engine of engine.rb, and checked what the scripts send and what they do with each action, leaving the engine's decisions to the C# tests
#                            - Answered the story's part with fixed values per progress
#                            - Built the story chest without the flags only older games needed
#                            - Handed and expected the story's keys as [kind, key] with values, and the sites a replay plays as plain values
#                            - Expected the shared companions added through the DLL's topic, their ids as numbers
#                            - Checked that a prize's row gives only as history before the world's log, but the Medal King's free gift
#                            - Checked that the orbs' event plays only as history before the world's log
#                            - Checked that the repair never gives back an item an event takes away, read as the events database lists it
#                            - Checked that a found item's gain notes nothing for the world but a Makina, whose items the story replay hands over
#      Paulinchen  2026-11-01: Checked that a key item another player found comes once, to a player behind too, and its next gain adds nothing
#                            - Checked that a Small Medal the player holds is not noted for the world
#                            - Checked that a key item an event used up leaves every player of the world who holds it, with the Yggdrasil Fruit the Queen Harpy takes
#                            - Stood in for the replay's name of a command
#                            - Checked that a player on a route in a save of another player's starting save is asked, keeps the route's switches and loses the other side's companion once they answered, and one in a save of their own is not asked
#      Paulinchen  2026-10-31: Dropped the warp ban's lift on the maps where warping is free
#                            - Checked that a missed companion's recruit page is played once a route finished
#                            - Expected the plainer texts the player reads
#                            - Checked that the rows give only the history before the world's log
#                            - Checked that a world chest and a Makina by level are played in the player's game
#                            - Stood in for the replay the world's track waits on
#      Paulinchen  2026-10-28: Dropped the stand-in for the telling that may go on after a move
#                            - Checked that the rules of the catch-up come from the DLL once per revision of the mapping
#                            - Checked that the tables built from the rows before the rules came are kept, and built again once
#                            - Checked the catch-up through the DLL's catch-up topics: what it reads asked once per revision of the mapping, the save's notes handed once
#                            - Moved the game's stand-ins and the helpers into catchup_support.rb
#      Paulinchen  2026-10-24: Checked that a prize another player claimed reaches the player
#                            - Checked that Alice's Power-up counts the steps the world did
#                            - Checked that a join's persona waits behind a later change of the story
#                            - Checked that a power-up carried past changes the character once at its level
#                            - Checked that a companion of the roster takes the persona a join brings
#      Paulinchen  2026-10-23: Answered the rules the DLL owns through the bridge from the golden cases
#                            - Followed the relay's tracks through the DLL's story topics: a player behind on their part's checkpoint and moved on by the relay
#                            - Checked that a found job item comes to every player at once
#                            - Checked that the gate's notices name the cap of another mod below it
#                            - Checked that the story sets a return point only on the map of its event
#      Paulinchen  2026-10-17: Checked that the Unlocks page lists no companion the story took away
#                            - Checked that the catch-up waits while a lost raid boss battle's defeat runs
#                            - Checked that a player on Ilias's side gets the Remina Key Card back
#                            - Checked a key item one event gives and takes back
#                            - Checked job items of one-time gifts
#                            - Checked the rewards repair
#                            - Checked found job items by the story
#                            - Checked the question of a side for a player without one
#      Paulinchen  2026-10-15: Checked that a lasting join on another page of a visit's event waits for the gate
#      Paulinchen  2026-10-14: Checked that a return point left at Adramelech moves on with the story
#                            - Checked that a visit's own event brings its companion along before the gate
#      Paulinchen  2026-10-13: Checked that a Makina comes and shows only once a player of the world got or held it
#                            - Checked that a join the story takes back in the same step counts nowhere in the catch-up
#      Paulinchen  2026-10-12: Checked that story and quest classes and races reach the roster
#                            - Checked that story and quest skills reach the roster's companions
#                            - Stood in for a companion's name
#                            - Checked that a shared companion whose talk the player's story passed still joins
#                            - Checked that a job or race item held before is noted on entering
#                            - Checked that a job or race item any player got comes to every other player once
#                            - Read the catch-up's gifts from its log
#                            - Checked which pages keep the encounters with the map
#                            - Checked a move on at a level cap whose checkpoint is dropped
#                            - Checked Galda coming back to its start once a story is laid over
#                            - Stood in for the vehicles' start positions and a vehicle's tile
#                            - Checked that another mod's cap brings no Makina or waiting companion
#                            - Checked the story's skills and items held from a player behind or at a cap
#                            - Checked that a vehicle no story event gave yet leaves its map
#                            - Stood in for the map's vehicles and the one the player rides
#                            - Checked a world-wide chest's flags and the Randolphs found
#                            - Checked the game over's return point and a player behind getting none of the world's later part
#                            - Checked a vehicle leaving for a player behind and Galda staying
#                            - Checked that an audit reads the story's part anew
#      Paulinchen  2026-10-11: Checked the Levels page list of the catch-up and the level it counts
#                            - Checked Makina at their area level, one each
#                            - Checked that a watched telling takes its scene's key items
#                            - Checked that Amira in the roster raises her information network to 2
#                            - Checked one look at everything on entering and on a level up
#                            - Stood in for random encounters and the map's events
#                            - Checked a key item the story's place owes
#      Paulinchen  2026-10-10: Stood in for MGQ_MpCoopEvents.telling_or_moved?
#                            - Checked a shared save's own story counting as the player's in a Raid World started from it
#                            - Checked a save noting the player behind staying behind once loaded again
#                            - Checked a player moving on past a finished route to the world's route
#                            - Checked that changes made while behind stay under the checkpoint
#      Paulinchen  2026-10-09: Loaded story_state.rbx before coop_story.rbx and read the story through MGQ_MpStoryState
#                            - Checked key items whose event only plays and the last orb's event
#                            - Checked that a save noting the player behind holds the story until the world's came
#                            - Checked that a shared companion whose join the player's story passed is not brought back
#                            - Checked that a player behind in the world's part moves on to the world's story
#                            - Created
#
#----------------------------------------------------------------

# Covers world_catchup.rbx with world_story.rbx, story_keys.rbx, story_state.rbx, coop_story.rbx
# and coop_choices.rbx in the game catchup_support.rb stands in for: what the scripts hand the DLL's
# catch-up (the snapshot of the story, the roster and the items, the save's notes) and what they do
# with each action it answers, set per case as the C# engine would hand it back. What the story
# owes, its gates, removals, sides and audits are the DLL's (CatchupEngineTests over engine.json,
# ClassicCatchupTests, StoryRowsTests, CompanionScopeTests).

require_relative "catchup_support"

# The part of the story the DLL finds by the progress the checks below reach, no route under way
# (StoryPartsTests covers the rule).
$rule_answers.cases("story.part", { 7 => "1", 9 => "1", 18 => "1", 26 => "2", 30 => "2", 31 => "2", 33 => "2" }) { |request| request["p"] }

# Stands in for story_replay.rbx: the pages the catch-up hands the player's game to play, in
# $derived as [fields, why], a command's name, the quiet moment as the map's quiet, and the runs
# the replays gave up as $replays_given_up.
$replays_given_up = 0
module MGQ_MpStoryReplay
  def self.input_at(site, _list, index); "#{site}@#{index}"; end
  def self.derive(fields, why); ($derived ||= []) << [fields, why]; end
  def self.running?; false; end
  def self.quiet?; MGQ_MpWorldStory.quiet?; end
  def self.given_up; $replays_given_up; end
end

story = MGQ_MpWorldStory
catchup = MGQ_MpWorldCatchup
answers = $answers

# Answers the save's catch-up notes.
#
# @return [Hash, nil] The notes.
notes = lambda { $game_system.instance_variable_get(:@mgq_mp_catchup) }

# Lists the requests of a catch-up topic that handed the save's notes.
#
# @return [Array<Hash>] The requests.
ledger_handed = lambda { (answers.asked("catchup.check") + answers.asked("catchup.note")).select { |request| request.key?("ledger") } }

$data_skills[544] = RPG::Skill.new(544, "Defense +10%")
# Stands in for RPG::Class, a class or a race.
ClassData = Struct.new(:id, :name)
$data_classes = Array.new(400)
$data_classes[301] = ClassData.new(301, "Fighter")
$data_actors[7] = ActorData.new(7, "Alice", 1)
Game_Actors::PERSONAS[7] = 5
$data_actors[26] = ActorData.new(26, "Ilias", 1)

$game_map = Game_Map.new
$game_player = Game_Player.new
SceneManager.scene = Scene_Map.new

# A player behind: the relay puts them on their part's checkpoint, and the DLL notes it.
new_game({ 1001 => 7, 3001 => 40 }, [4], 12)
$game_party.add_actor(16)
$game_party.gain_item($data_items[600], 2)
frames(1)
check("before the mapping came, the catch-up asks the DLL nothing", [MGQ_MpStoryKeys.raid_table, answers.asked("catchup.keys") + answers.asked("catchup.check")], [nil, []])
answers.set("catchup.note") { |request| { "actions" => [], "ledger" => { "world" => "w1", "checkpoint" => request["checkpoint"] } } }
checkpoint("1", packed({ 1001 => 18, 1032 => 5 }, [500, 2300]))
frames(70)
noted = answers.asked("catchup.note").first
check("a player the relay puts on a track of their own at their part's checkpoint is behind, told the level of the part's gate",
      [story.mode, $notices], [:behind, ["The world's story is further than yours. You see the world as it was before the end of Part 1; reach level 25 to move on."]])
check("whose story events are held", [catchup.holds_story?, catchup.refusal_text], [true, "Reach level 25 to continue the story."])
check("the DLL notes the checkpoint taken for the open world",
      [noted["checkpoint"], noted["world"], noted["mode"]], ["1", "w1", "behind"])
check("with the story values the catch-up reads, the roster with each base level and cap, and the counts of its items",
      [noted["own"], noted["roster"], noted["items"]],
      [{ "s" => [4, 500], "v" => [[1001, 18], [1032, 5]], "ss" => [] }, [[1, 1, 12, 9999], [16, 16, 20, 9999]], { "i501" => 0, "i502" => 0, "i600" => 2 }])
check("and the world's summary, its companion sharing and the start levels of its shared companions",
      [noted["summary"]["part"], noted["sharing"], noted["starts"], noted["encounters"]], ["2", "off", [], true])
check("the save keeps the notes the DLL answered", notes.call, { "world" => "w1", "checkpoint" => "1" })
check("what the catch-up reads was asked of the DLL once for the mapping's revision", answers.asked("catchup.keys").size, 1)
check("and the save's notes went to the DLL once, with its first call", ledger_handed.call.size, 1)

# Each look hands the DLL the story and carries out the actions it answers, in order, each with the
# game's own grant; an action that fails is logged and the others still run.
$game_party.add_actor(45)
$game_party.add_actor(5)
$game_party.gain_item($data_items[502], 1)
answers.queue("catchup.check", "actions" => [
  ["give", "i", 600, 3, "g:map:36:17:1:i600", true], ["give", "i", 502, -1, "k:map:7:25:1:502:-1", true], ["give", "skill", 937, 1, "g:map:406:7:2:skill937", true],
  ["give", "i", 650, 1, "g:map:60:3:1:i650", true], ["give", "i", 501, 1, "k:owed:501", false], ["learn", 930, "g:map:1697:7:2:skill930"], ["teach", 16, 544], ["class", 16, 301, 10], ["gifts"],
  ["change", 999, "map:1:1:1", nil], ["join", 77, 9, "level 7 reached"], ["join", 80, nil, "shared"], ["raise", 16, 30], ["leave", 45, "map:50:2:1"], ["dismiss", 5],
  ["set", 1009, 2], ["switch", 3150, true], ["log", "{actor:77} took the lead"], ["replay", { "site" => ["map", 215, 23, 1] }, "makina:700 at level 6"], ["gifts"],
], "growth" => { "seen" => 3 }, "visiting" => [80], "ledger" => { "world" => "w1", "checkpoint" => "1", "done" => { "g:map:36:17:1:i600" => true } })
$logs.clear
seen = answers.asked("catchup.check").size
catchup.level_up
frames(40)
looks = answers.asked("catchup.check")[seen..-1]
check("a level up has the next look look at everything, as a look from a world's track",
      [looks.first["look"], looks.first["audit"], looks.first["vehicles"], looks.first["growth"]], ["tick", true, false, nil])
check("the items given and taken, the skills Luka learns, and a companion's skill and class",
      [$game_party.items[600], $game_party.items[501], $game_party.items[502], MGQ_MpStoryState.knows?($game_actors[1], 937), MGQ_MpStoryState.knows?($game_actors[1], 930),
       MGQ_MpStoryState.knows?($game_actors[16], 544), $game_actors[16].level_list[301]], [5, 1, 0, true, true, true, 10])
check("what the game gave is logged at each tell of the gifts, never an item the game lacks, one taken nor one the DLL counts no gift, and each kind of change in one line",
      [$logs.grep(/the story gave the player/), $logs.grep(/over 1 frame\(s\)/).first(3)],
      [["catch-up: the story gave the player Herb x3, Demon Decapitation, Angel Dance"],
       ["catch-up: gave or took 4 item(s) and skill(s) over 1 frame(s): Herb x3 (g:map:36:17:1:i600), took Pass x1 (k:map:7:25:1:502:-1), " \
        "Demon Decapitation (g:map:406:7:2:skill937), Purple Orb (k:owed:501); 1 held already or missing from the game",
        "catch-up: taught Luka 1 skill(s) over 1 frame(s): Angel Dance (g:map:1697:7:2:skill930)",
        "co-op story: taught companions 1 skill(s) over 1 frame(s): companion 16 Granberia: skill 544 Defense +10%"]])
check("an action that fails is logged once and the others still run", [$logs.grep(/carrying out change failed/).size, roster.include?(77)], [1, true])
check("companions join and are raised to the join's level, leave or are dismissed, each told",
      [roster, $game_actors[77].base_level, $game_actors[80].base_level, $game_actors[16].base_level, $messages],
      [[1, 16, 77, 80], 9, 9, 30, ["Slime joined you.", "Harpy joined you.", "Tamamo left with the story.", "Alice left you."]])
check("the story's variables and switches are set as the DLL answered", [$game_variables[1009], $game_switches[3150]], [2, true])
check("a log line names the companions it names", $logs.grep(/took the lead/), ["catch-up: 77 Slime took the lead"])
check("a page to play goes to the story replay", $derived, [[{ "site" => ["map", 215, 23, 1] }, "makina:700 at level 6"]])
check("the save keeps the notes the look answered", notes.call["done"], { "g:map:36:17:1:i600" => true })
check("a companion on a visit counts neither toward the player's level nor in the catch-up",
      [catchup.counted_level, catchup.counts?($game_actors[80]), catchup.counts?($game_actors[16])], [30, false, true])
frames(40)
looks = answers.asked("catchup.check")[seen..-1]
check("the next look is no audit and hands the DLL the growth it answered", [looks[1]["audit"], looks[1]["growth"]], [false, { "seen" => 3 }])
$derived = nil
answers.set("catchup.check", "actions" => [["gifts"], ["teach", 16, 544]], "growth" => { "count" => 0, "roster" => [1, 16, 77, 80] })
frames(40)
seen = answers.asked("catchup.check").size
frames(120)
held = answers.asked("catchup.check").size - seen
$replays_given_up = 1
frames(40)
after_give_up = answers.asked("catchup.check").size - seen
$game_variables[1032] = 6
frames(40)
check("a look whose question a quiet look after the roster's growth answered, teaching a skill held, asks the DLL nothing; a run a replay gave up since asks again, and so does a story changed since",
      [held, after_give_up, answers.asked("catchup.check").size - seen], [0, 1, 2])
$game_variables[1032] = 5

# A joiner far behind moved onto the world's track was given 470 changes by one look, in one frame
# of 1.5 s: gifts, Luka's lessons, joins, actor changes. They go a slice of at most SLICE_SECONDS a
# frame in their order, the save keeps what waits, no look nor story laid over the player's (an
# outcome confirmed meanwhile) is followed before their end, and one line logs each kind.
(401..440).each { |id| $data_classes[id] = ClassData.new(id, "Class #{id}") }
(2001..2020).each { |id| $data_skills[id] = RPG::Skill.new(id, "Lesson #{id}") }
quick = Game_Interpreter.instance_method(:set_class_level)
class_seconds = 0.004
herbs = $game_party.items[600]
quiet = { "actions" => [], "growth" => { "count" => 0, "roster" => [1, 16, 77, 80] } }
answers.queue("catchup.check", quiet.merge("actions" => (1..20).map { |n| ["give", "i", 600, 1, "g:row#{n}", true] } + (2001..2020).map { |id| ["learn", id, "g:skill#{id}"] } +
                                           [["gifts"], ["join", 525, 30, "level 30 reached"]] + (401..440).map { |id| ["class", 16, id, 5] } + [["set", 1020, 3], ["gifts"]]))
answers.set("catchup.check", quiet)
$logs.clear
$game_variables[1032] = 7
seen = answers.asked("catchup.check").size
40.times { frames(1) if answers.asked("catchup.check").size == seen }
waits = MGQ_MpStoryState.waiting.size
saved = Marshal.load(Marshal.dump($game_system)).instance_variable_get(MGQ_MpStoryState::WAITING_FIELD).size
before = MGQ_MpStoryState.deep_copy(catchup.story_now)
$game_variables[1032] = 8
catchup.carried(before)
slices = []
looked = nil
on_test_clock do |pass|
  Game_Interpreter.send(:define_method, :set_class_level) do |*args|
    pass.call(class_seconds)
    quick.bind(self).call(*args)
  end
  until slices.size > 100 || !MGQ_MpStoryState.waiting?
    looked = answers.asked("catchup.check").size - seen
    began = Time.now
    frames(1)
    slices << Time.now - began
  end
end
frames(40)
Game_Interpreter.send(:define_method, :set_class_level, quick)
carried = answers.asked("catchup.check")[seen..-1].select { |request| request["look"] == "carried" }
check("the look's 84 changes go over several frames, none longer than its slice and the change that ends it, while the save keeps what waits and the DLL is asked nothing",
      [waits, saved, slices.size > 1, slices.max <= MGQ_MpStoryState::SLICE_SECONDS + class_seconds, looked], [84, 84, true, true, 1])
check("and the story laid over the player's meanwhile is followed once they are carried out, from the story before it",
      [carried.size, carried.first && carried.first["before"]["v"].assoc(1032)], [1, [1032, 7]])
check("the player ends with each of them once, in their order",
      [$game_party.items[600] - herbs, (2001..2020).all? { |id| MGQ_MpStoryState.knows?($game_actors[1], id) }, roster.include?(525), $game_actors[525].base_level,
       (401..440).all? { |id| $game_actors[16].level_list[id] == 5 }, $game_variables[1020]], [20, true, true, 30, true, 3])
check("logged in one line a kind, the gifts told once",
      [$logs.grep(/over \d+ frame\(s\)/).map { |line| line[/^[^:]+: \D+\d+/] }, $logs.grep(/the story gave the player/).size, $logs.grep(/catch-up: gave Herb|Luka learned|joined the player's roster|got /)],
      [["catch-up: gave or took 20", "catch-up: taught Luka 20", "catch-up: brought 1", "co-op story: gave 40", "catch-up: set 1"], 1, []])
$game_variables[1032] = 5
# The relay moves the player on by their level: the notice, the gate noted, and the world's story
# written into theirs, which the DLL looks at as a story laid over the player's.
$game_actors[1].level = 25
$messages.clear
answers.clear
frames(40)

seen = answers.asked("catchup.check").size
# The world's track as the DLL lays it, the keys it never wrote at their defaults.
moved("1", "world", packed({ 1001 => 26, 1009 => 0, 1032 => 0 }, [2300]) + [[0, 500, false]], "rev" => 2)
frames(40)
looks = answers.asked("catchup.check")[seen..-1]
carried = looks.find { |request| request["look"] == "carried" }
check("moved on into the world's story, the player is told and plays it",
      [$messages, story.mode, $game_variables[1001], catchup.holds_story?], [["Level 25 reached: catching up to the world's story."], :world, 26, false])
check("the DLL notes the gate the player passed, and that they left the checkpoint",
      answers.asked("catchup.note").map { |request| request.key?("capped") ? ["capped", request["capped"]] : ["checkpoint", request["checkpoint"]] }, [["capped", 25], ["checkpoint", nil]])
check("and looks at the story laid over the player's while they are still behind, with their story from before it and the world's story told",
      [carried["mode"], carried["before"], carried["told"]],
      ["behind", { "s" => [4, 500], "v" => [[1001, 18], [1009, 2], [1032, 5]], "ss" => [] }, { "s" => [4], "v" => [[1001, 26], [1009, 0], [1032, 0]], "ss" => [] }])
check("the next look follows the vehicles", looks.select { |request| request["look"] == "tick" }.map { |request| request["vehicles"] }.first, true)

# A gate a cap of another mod opened names the cap in the notices.
new_game({ 1001 => 7 }, [], 30)
frames(1)
checkpoint("1", packed({ 1001 => 18 }), "part" => "3", "checkpoints" => "1,2")
frames(70)
$game_actors[1].cap = 20
check("a player capped below the gate is told to reach the cap",
      [catchup.refusal_text, catchup.behind_text("1")],
      ["Reach level 20 to continue the story.", "The world's story is further than yours. You see the world as it was before the end of Part 1; reach level 20 to move on."])
$game_actors[1].level = 20
frames(40)

moved("1", "2", packed({ 1001 => 33 }), { "part" => "3", "checkpoints" => "1,2" }, "cap")
frames(70)
check("moved on by the cap, the notice names the cap", [$messages.last, story.mode, catchup.refusal_text], ["Level 20 reached: catching up to Part 2.", :behind, "Reach level 20 to continue the story."])
$game_actors[1].cap = 9999

# A save that noted the player behind holds their story from its load until the world's story came.
new_game({ 1001 => 7 }, [], 5)
check("a fresh game holds nothing before the world's story came", [story.mode, catchup.holds_story?], [nil, false])
frames(1)
answers.set("catchup.note") { |request| { "actions" => [], "ledger" => { "world" => "w1", "checkpoint" => request["checkpoint"] } } }
checkpoint("1", packed({ 1001 => 18 }))
frames(70)
story.loaded(:load)
catchup.loaded
check("a save noting the checkpoint of its own part holds the story from the moment it loads", [story.mode, catchup.holds_story?], [nil, true])
MGQ_MpWorld.world = MGQ_MpWorld::World.new("w2")
check("but not in another world", catchup.holds_story?, false)
MGQ_MpWorld.world = MGQ_MpWorld::World.new("w1")
$game_variables[1001] = 26
check("nor once its story is in another part", catchup.holds_story?, false)

# The vehicles go as the DLL found the story: one no event gave yet leaves its map unless the
# player rides it, one the tables give that stands on no map comes to stand beside the player on a
# field map (#89, "Beside the player"). Map 2 is the field, land from x 2 east, the boat's water from
# x 20 east.
class Game_Map
  # Answers whether the map is a field map.
  def field?; @map_id == 2; end
  # Answers whether a tile lies on the map.
  def valid?(x, y); x >= 0 && y >= 0; end
  # Answers whether Galda can land on a tile: land.
  def airship_land_ok?(x, _y); x >= 2; end
  # Answers whether the boat can sail a tile: the water in the east.
  def boat_passable?(x, _y); x >= 20; end
  # Answers the events on a tile: none.
  def events_xy(_x, _y); []; end
end
# Answers the map a vehicle stands on.
#
# @param type [Symbol] The vehicle.
# @return [Integer] The map, 0 for none.
vehicle_map = lambda { |type| $game_map.vehicle(type).instance_variable_get(:@map_id) }
new_game({ 1001 => 9 }, [], 40)
$game_map.vehicle(:boat).set_location(0, 0, 0)
$game_map.vehicle(:ship).set_location(2, 306, 2)
$game_map.vehicle(:airship).set_location(0, 0, 0)
$game_player.vehicle = $game_map.vehicle(:ship)
answers.set("catchup.check", "actions" => [["vehicles", [true, false, true]]])
frames(1)
relay({ "rev" => 26, "wrev" => 26, "p" => 9, "part" => "1" }, packed({ 1001 => 9 }))
frames(40)
check("Galda the tables give waits off the map while the player stands in a town, the ship it has not given stays while the player rides it",
      [vehicle_map.call(:airship), vehicle_map.call(:ship), vehicle_map.call(:boat)], [0, 2, 0])
$game_player.vehicle = nil
frames(40)
check("the ship leaves once the player got off, at the look at everything that follows",
      [vehicle_map.call(:ship), answers.asked("catchup.check").last["audit"]], [0, true])
$game_map.map_id = 2
seen = answers.asked("catchup.check").size
lines = logged_lines { frames(40) }
check("on the field the next look, owing Galda still, sets it on the nearest land beside the player, logged, and the boat with no water beside them stays off",
      [answers.asked("catchup.check")[seen]["vehicles"], $game_map.vehicle(:airship).spot, vehicle_map.call(:boat),
       lines.grep(/put the airship the story gave beside the player on map 2 \(2,0\)/).size], [true, [2, 2, 0], 0, 1])
$game_map.vehicle(:airship).set_location(2, 237, 239)
answers.set("catchup.check", "actions" => [["vehicles", [nil, nil, true]]])
catchup.level_up
frames(40)
check("a Galda on a map stays where it is, and a ship only the world's log gave stays off the map, where a logged event left it",
      [$game_map.vehicle(:airship).spot, vehicle_map.call(:ship)], [[2, 237, 239], 0])
# A replay given up whose step the tables pay (#89, Galda's landing): the next look asks for the
# vehicles, with no story laid and no audit.
$game_map.vehicle(:airship).set_location(0, 0, 0)
answers.set("catchup.check", "actions" => [])
frames(40)
answers.set("catchup.check", "actions" => [["vehicles", [nil, nil, true]]])
$replays_given_up += 1
frames(40)
check("a replay given up has the next look ask for the vehicles, which sets Galda beside the player",
      [answers.asked("catchup.check").map { |request| request["vehicles"] }.include?(true), $game_map.vehicle(:airship).spot], [true, [2, 2, 0]])
$game_map.vehicle(:airship).set_location(0, 0, 0)
$game_player.vehicle = $game_map.vehicle(:airship)
catchup.level_up
frames(40)
check("and one the player rides is never moved", vehicle_map.call(:airship), 0)
$game_player.vehicle = nil

# A boat the tables give with no water beside the player, as in a town: the looks go quiet, instead of
# asking for the vehicles and logging it twice a second until the player finds water.
new_game({ 1001 => 9 }, [], 40)
answers.set("catchup.check") do |request|
  { "actions" => request["audit"] || request["vehicles"] ? [["vehicles", [true, nil, nil]], ["join", 80, nil, "shared"], ["gifts"]] : [["gifts"]], "growth" => { "count" => 0 } }
end
# Moves the player to a tile and lets five looks pass.
#
# @param map_id [Integer] The map.
# @param x [Integer] The tile's x.
# @return [Array] How many looks asked for the vehicles, how many times changes were carried out, and
#   the boat's map.
stand = lambda do |map_id, x|
  $game_map.map_id = map_id
  $game_player.instance_variable_set(:@x, x)
  asked = answers.asked("catchup.check").size
  lines = logged_lines { frames(150) }
  [answers.asked("catchup.check")[asked..-1].count { |request| request["vehicles"] }, lines.grep(/carrying out/).size, vehicle_map.call(:boat)]
end
frames(1)
$game_map.map_id = 5
relay({ "rev" => 27, "wrev" => 27, "p" => 9, "part" => "1" }, packed({ 1001 => 9 }))
lines = logged_lines { frames(150) }
check("the look at everything leaves the boat off, logged once, and carries out what follows it",
      [vehicle_map.call(:boat), lines.grep(/left the boat the story gave on no map/).size, roster.include?(80)], [0, 1, true])
check("no look asks for the boat again in the town, in another one nor inland on the field [asked, carried out, the boat's map]",
      [stand.call(3, 1), stand.call(4, 1), stand.call(2, 5), stand.call(2, 6)], [[0, 0, 0]] * 4)
check("beside water one look does, which sets it there, and none after", [stand.call(2, 18), $game_map.vehicle(:boat).spot, stand.call(2, 17)], [[1, 1, 2], [2, 20, 0], [0, 0, 2]])
$game_player.instance_variable_set(:@x, 1)

# A value the story sets of the player's own: the random encounters unless a page of the map that
# applies now sets them the other way, and a place only on the map of the event that sets it.
new_game({ 1001 => 9, 1002 => 1 }, [], 40)
$game_system.encounter_disabled = true
answers.set("catchup.check", "actions" => [["setting", "encounters", 0, true, ["map", 6, 30, 2]], ["setting", "v", 1002, 2, ["map", 6, 30, 2]], ["setting", "v", 1009, 4, ["map", 6, 30, 2]]])
$player_writes = []
MGQ_MpHooks.before(Game_Variables, :[]=, "world_catchup_test") { |id, _value| $player_writes << id unless MGQ_MpStoryKeys.applying? }
frames(1)
relay({ "rev" => 25, "wrev" => 25, "p" => 9, "part" => "1" }, packed({ 1001 => 9 }))
frames(40)
check("the story turns the encounters on, sets a value, and leaves the return point away from its event's map",
      [$game_system.encounter_disabled, $game_variables[1009], $game_variables[1002]], [false, 4, 1])
$game_map.map_id = 6
catchup.level_up
frames(40)
check("but sets the return point on that map", $game_variables[1002], 2)
check("the story's values are the multiplayer's own writes, which no story sends on as the player's", $player_writes.select { |id| [1002, 1009].include?(id) }, [])
# Stands in for an event page.
encounter_page = Struct.new(:list)
# Stands in for a map event whose page that applies now is the one it holds.
map_event = Struct.new(:proper) { def find_proper_page; proper; end }
[[encounter_page.new([RPG::EventCommand.new(136, 0, [0])]), true, "a page that applies now turns them off"],
 [nil, false, "no page applies now"], [encounter_page.new([RPG::EventCommand.new(136, 0, [1])]), false, "the page that applies now turns them on too"]].each do |page, kept, why|
  $game_map.events[1] = map_event.new(page)
  $game_system.encounter_disabled = true
  catchup.level_up
  frames(40)
  check("the encounters #{kept ? 'stay with the map' : 'follow the story'} where #{why}", $game_system.encounter_disabled, kept)
end
$game_map.events.clear
$game_map.map_id = 3

# What a power-up changes of a character runs through the game's own calls: a call only a first
# playthrough runs on a first playthrough alone, and none whose change the character shows.
power_up = ["change", 5, "map:1330:15:1", [["persona_change", [7], false], ["level_adjust", [7, 250], true]]]
[[0, [7, 250]], [1, [7, 1]]].each do |playthrough, expected|
  new_game({ 1001 => 9, 912 => playthrough }, [], 250)
  $game_party.add_actor(5)
  answers.set("catchup.check", "actions" => [power_up])
  frames(1)
  relay({ "rev" => 50, "wrev" => 50, "p" => 9, "part" => "1" }, packed({ 1001 => 9, 912 => playthrough }))
  frames(40)
  check("on playthrough #{playthrough} Alice takes her persona#{playthrough == 0 ? ' and her level' : ', not the level'}", [$game_actors[5].persona, $game_actors[5].base_level], expected)
end
check("and the log tells it", $logs.grep(/took what map:1330:15:1 changes/).size, 1)
$logs.clear
catchup.level_up
frames(40)
check("a character who shows the change already takes nothing", $logs.grep(/shows what map:1330:15:1 changes already/).size, 1)

# A join of a companion's main persona leaves the other persona an actor change gave them, and a
# join in another persona turns a companion of the roster into it.
new_game({ 1001 => 9 }, [], 40)
answers.set("catchup.check", "actions" => [["form", 841, "map:1834:20:1"], ["join", 525, nil, "level 1 reached"]])
frames(1)
relay({ "rev" => 51, "wrev" => 51, "p" => 9, "part" => "1" }, packed({ 1001 => 9 }))
frames(40)
check("the persona a join brings turns the companion into it, and a join of the main persona then keeps that persona",
      [roster.include?(525), $game_actors[525].persona], [true, 841])

# A player whose story went past the choice of a side without one is asked once while they are free,
# and the side the DLL's rule answers sets the side switches and brings its companion.
new_game({ 1001 => 9 }, [5001], 40)
$game_message = Game_Message.new
answers.set("catchup.check", "actions" => [], "ask_side" => true)
frames(1)
relay({ "rev" => 26, "wrev" => 26, "p" => 9, "part" => "1" }, packed({ 1001 => 9 }, [5001]))
frames(40)
check("a player whose story went past the choice without one is asked whom they take along, with no way to cancel",
      [$game_message.choices, $game_message.choice_cancel_type], [["Alice", "Ilias"], 0])
frames(40)
check("and asked only once while the question is open", $game_message.choices, ["Alice", "Ilias"])
$game_message = Game_Message.new
frames(40)
check("and again once something cleared the question", $game_message.choices, ["Alice", "Ilias"])
choose = $game_message.choice_proc
$game_message = Game_Message.new
answers.set("catchup.check", "actions" => [])
answers.set("catchup.side", "switches" => [[4, true], [5, false]], "companion" => 5)
choose.call(0)
side = answers.asked("catchup.side").find { |request| request.key?("chose") }
check("taking Alice asks the DLL's rule of the side with the side switches and markers of the player's story",
      [side["chose"], side["own"]["s"], side["own"]["v"].assoc(1001)], ["alice", [], [1001, 9]])
check("sets the side switches it answers and brings the companion it names", [$game_switches[4], $game_switches[5], roster.include?(5)], [true, false, true])
check("and the DLL notes the side in the save's notes", answers.asked("catchup.note").last["side"], "alice")
frames(40)
check("the next look looks at everything", [answers.asked("catchup.check").last["audit"], $game_message.choices], [true, []])
new_game({ 1001 => 40, 1141 => 10 }, [4], 80)
$game_party.add_actor(26)
answers.set("catchup.side", "switches" => [], "companion" => nil)
catchup.take_side(:alice)
check("a player on a route keeps the switches, which tell the route there", [$game_switches[4], $game_switches[5], roster.include?(26)], [true, false, true])

# The companions new in the roster that the DLL finds the world's list takes go to the relay, a few
# together; a failed addition goes again later.
$sharing = :all
new_game({ 1001 => 9 }, [], 40)
$game_party.add_actor(77)
$game_party.add_actor(80)
answers.set("catchup.check", "actions" => [], "sharable" => [77, 80], "visiting" => [80])
frames(1)
relay({ "rev" => 9, "wrev" => 9, "p" => 9, "part" => "1", "comps" => "16" }, packed({ 1001 => 9 }))
frames(40)
check("a companion the world's list takes goes to it, never one on a visit", calls_of("raid.companions.add"), [{ "world" => "w1", "ids" => [77] }])
check("the look hands the DLL the world's sharing and the start level of each shared companion",
      [answers.asked("catchup.check").last["sharing"], answers.asked("catchup.check").last["starts"]], ["all", [[16, 20]]])
$raid_story["companions"] = "failed"
frames(40)
check("a failed addition waits", calls_of("raid.companions.add").size, 1)
$frame_count = MGQ_Multiplayer::Bridge.frame_number
frames(MGQ_MpWorldCatchup::RETRY_FRAMES)
check("and goes again later", calls_of("raid.companions.add").last, { "world" => "w1", "ids" => [77] })
$raid_story["companions"] = "done"
frames(MGQ_MpWorldCatchup::SHARE_FRAMES + 40)
check("one that went through goes once", calls_of("raid.companions.add").size, 2)
$sharing = :off
new_game({ 1001 => 9 }, [], 40)
$game_party.add_actor(77)
answers.set("catchup.check", "actions" => [], "sharable" => [77])
frames(1)
relay({ "rev" => 10, "wrev" => 10, "p" => 9, "part" => "1" }, packed({ 1001 => 9 }))
frames(40)
check("with sharing off nothing goes to the world's list", calls_of("raid.companions.add"), [])

# The orbs' event plays once the DLL found it due, once, when the player is free on the map.
new_game({ 1001 => 30 }, [], 40)
answers.set("catchup.check", "actions" => [], "orbs" => true)
frames(1)
$setups = []
relay({ "rev" => 22, "wrev" => 22, "p" => 31, "part" => "2" }, packed({ 1001 => 31 }))
frames(40)
check("the orbs' event plays once the DLL found it due", $setups.map { |list| list.map { |entry| [entry.code, entry.parameters] } }, [[[117, [330]], [0, []]]])
frames(40)
check("once", $setups.size, 1)

# A companion the player's own story event hands out goes through the DLL: it may wait for its gate,
# be refused or join.
new_game({ 1001 => 24 }, [], 40)
frames(1)
relay({ "rev" => 8, "wrev" => 8, "p" => 24, "part" => "2" }, packed({ 1001 => 24 }))
frames(40)
# Stands in for a map event and its pages.
paged_event = Struct.new(:mgq_mp_pages)
event_page = Struct.new(:list)
pages = [event_page.new([RPG::EventCommand.new(129, 0, [45])])]
$game_map.events[86] = paged_event.new(pages)
$game_map.map_id = 483
$game_map.interpreter.setup(pages[0].list, 86)
$game_map.interpreter.event_id = 86
$telling = true
answers.set("catchup.hold_join", "actions" => [], "gate" => 60)
$game_party.add_actor(45)
held = answers.asked("catchup.hold_join").last
check("the game's own join during the player's telling asks the DLL with the companion, the running page and the player's story",
      [held["actor"], held["site"], held["scope_only"], held["replay"], held["own_way"], held["sharing"], held["start"], held["own"]["v"]],
      [45, ["map", 483, 86, 1], false, false, false, "off", 12, [[1001, 24]]])
check("a join the DLL holds for its gate waits, told so", [roster.include?(45), $messages.last], [false, "Tamamo joins you once you reach level 60."])
$messages.clear
answers.set("catchup.hold_join", "actions" => [["log", "refused {actor:45}"]], "refused" => true)
$game_party.add_actor(45)
check("one it refuses stays out untold, the actions it answers carried out", [roster.include?(45), $messages, $logs.grep(/refused 45/).size], [false, [], 1])
$telling = false
answers.set("catchup.hold_join", "actions" => [])
$game_party.add_actor(45)
check("one it lets go joins, a join of another player's event asked for the world's scope only", [roster.include?(45), answers.asked("catchup.hold_join").last["scope_only"]], [true, true])
$game_map.interpreter.event_id = 0
$game_map.events.clear
$game_map.map_id = 3

# The World overview's Unlocks page lists what the DLL answers, named from the game's data and
# sorted by level, then kind and name.
$data_items[622] = RPG::Item.new(622, "Soul of the Warrior God", "[Job] Allows access to advanced Warrior jobs.")
new_game({ 1001 => 9 }, [], 10)
frames(1)
relay({ "rev" => 31, "wrev" => 31, "p" => 9, "part" => "1" }, packed({ 1001 => 9 }))
frames(40)
answers.set("catchup.unlocks", "unlocks" => [[30, "makina", 701, nil, false, false, []], [7, "companion", 77, nil, true, false, []], [6, "makina", 700, nil, false, true, []],
                                             [25, "story", nil, "Part 1", false, false, [["i", 600, 2], ["skill", 930, 1], ["i", 502, 1], ["i", 622, 1]]],
                                             [6, "makina", 799, nil, false, true, []]])
unlocks = catchup.unlocks
check("the Unlocks page asks the DLL with the snapshot", answers.asked("catchup.unlocks").last["own"], { "s" => [], "v" => [[1001, 9]], "ss" => [] })
check("and lists what it answers by level, a Makina the game lacks left out",
      unlocks.map { |unlock| [unlock.level, unlock.kind, unlock.name, unlock.got, unlock.due, unlock.id] },
      [[6, :makina, "Auto Crossbow", false, true, 700], [7, :companion, "Slime", true, false, 77], [25, :story, "Part 1", false, false, nil], [30, :makina, "Bio Blaster", false, false, 701]])
check("moving on from a part lists the key items first, job items among them, then skills and items",
      unlocks[2].gains.map { |gain| [gain.kind, gain.name, gain.amount] }, [[:key, "Pass", 1], [:key, "Soul of the Warrior God", 1], [:skill, "Angel Dance", 1], [:item, "Herb", 2]])

# A Makina the player gets is found for the world, so every other player gets it by level; one held
# before is noted at the next look at everything.
new_game({ 1001 => 9 }, [], 10)
$game_party.gain_item($data_items[701], 1)
frames(1)
relay({ "rev" => 30, "wrev" => 30, "p" => 9, "part" => "1" }, packed({ 1001 => 9 }))
frames(40)
check("a Makina held before is noted as found on entering, and goes to the DLL with the snapshot",
      [$game_self_switches[[0, 701, "F"]], answers.asked("catchup.check").last["own"]["ss"]], [true, [[0, 701, "F"]]])
$game_party.gain_item($data_items[616], 1)
$game_party.gain_item($data_items[700], 1)
check("a Makina gained is noted, a job item notes nothing", [$game_self_switches[[0, 700, "F"]], $game_self_switches[[0, 616, "F"]]], [true, false])

# A telling the player watched counts as a story laid over theirs once they are free, from their
# story before the teller's values came.
new_game({ 1001 => 29, 1032 => 3 }, [], 40)
frames(1)
relay({ "rev" => 22, "wrev" => 22, "p" => 29, "part" => "2" }, packed({ 1001 => 29, 1032 => 3 }))
frames(40)
answers.clear
catchup.watched { MGQ_MpStoryState.deep_copy(catchup.story_now) }
MGQ_MpStoryKeys.applying { $game_variables[1032] = 4 }
frames(40)
carried = answers.asked("catchup.check").find { |request| request["look"] == "carried" }
check("a telling the player watched is looked at as a story laid over theirs, from the story before it",
      [carried && carried["before"]["v"], carried && carried["own"]["v"]], [[[1001, 29], [1032, 3]], [[1001, 29], [1032, 4]]])

# A lost raid boss battle's defeat takes items its undo gives back, so the catch-up waits meanwhile.
# Stands in for the freeze engine: a lost raid boss battle's defeat runs while $holding.
module MGQ_MpRaidFreeze; def self.holding_writes?; $holding ? true : false; end; def self.unjournaled; yield; end; end
new_game({ 1001 => 26 }, [], 12)
frames(1)
relay({ "rev" => 40, "wrev" => 40, "p" => 26, "part" => "2" }, packed({ 1001 => 26 }))
frames(40)
$holding = true
seen = answers.asked("catchup.check").size
catchup.level_up
relay({ "rev" => 41, "wrev" => 41, "p" => 30, "part" => "2" }, packed({ 1001 => 30 }))
frames(40)
check("nothing the relay hands is written and the DLL is asked nothing while a lost raid boss battle's defeat runs",
      [$game_variables[1001], answers.asked("catchup.check").size], [26, seen])
$holding = false
frames(40)
check("but once it ended", [$game_variables[1001], answers.asked("catchup.check").size > seen], [30, true])

# An enchanted armor, which the game makes at the rarity variable 150 holds, as the event that gives
# it sets it (the Chaos Pillar of ce:148 at 18000; at 0 the game finds no enchantments and fails):
# the catch-up gives it at that rarity and puts the variable back.
module NWConst; module Var; ENCHANT_RARELITY_ID = 150; end; end unless defined?(NWConst::Var::ENCHANT_RARELITY_ID)
$data_armors[9] = Struct.new(:id, :name) { def need_enchant?; true; end }.new(9, "Chaos Pillar")
$game_variables[150] = 0
made = []
$game_party.define_singleton_method(:gain_item) { |item, amount| made << [item.id, amount, $game_variables[150]] }
answers.queue("catchup.check", "actions" => [["give", "a", 9, 1, "g:ce:148:a9", true, 18000]])
catchup.level_up
frames(40)
check("an enchanted armor is given at the rarity its event gives it at, and the variable is put back", [made, $game_variables[150]], [[[9, 1, 18000]], 0])

# A look's changes still wait as the player enters another Raid World, or leaves every one: the
# ledger counts them as given, so they are carried out, never over another world's story and never
# held back outside a world, where they would stop the replays of a Classic party.
new_game({ 1001 => 7 }, [], 30)
frames(1)
checkpoint("1", packed({ 1001 => 18 }))
frames(70)
herbs = $game_party.items[600]
answers.queue("catchup.check", "actions" => [["give", "i", 600, 2, "g:w1", true], ["set", 1001, 26], ["gifts"]])
catchup.level_up
40.times { frames(1) unless MGQ_MpStoryState.waiting? }
from_w1 = MGQ_MpStoryState.waiting.size
MGQ_MpWorld.world = MGQ_MpWorld::World.new("w2")
checkpoint("1", packed({ 1001 => 18 }))
# The game is never quiet before the open world's track came, so its story is laid first.
story.tick
frames(5)
check("changes another world's look left waiting are carried out at once before the open world's story is laid, never over it",
      [from_w1, MGQ_MpStoryState.waiting?, $game_party.items[600] - herbs, $game_variables[1001], $logs.grep(/that wait at once/).size], [3, false, 2, 18, 1])
answers.queue("catchup.check", "actions" => [["give", "i", 600, 1, "g:w2", true], ["set", 1020, 3], ["gifts"]])
catchup.level_up
40.times { frames(1) unless MGQ_MpStoryState.waiting? }
from_w2 = MGQ_MpStoryState.waiting.size
$raid = false
frames(5)
check("and changes left waiting as the player leaves every Raid World are carried out outside it",
      [from_w2, MGQ_MpStoryState.waiting?, $game_party.items[600] - herbs, $game_variables[1020]], [3, false, 3, 3])
MGQ_MpWorld.world = MGQ_MpWorld::World.new("w1")

# Classic worlds have no catch-up.
$raid = false
new_game({ 1001 => 3 }, [], 99)
frames(40)
check("a Classic world holds no story and asks the DLL's catch-up nothing", [catchup.holds_story?, answers.asked("catchup.check")], [false, []])
