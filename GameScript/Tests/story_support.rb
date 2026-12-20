#----------------------------------------------------------------
#  story_support.rb
#
#  Changelog:
#      Paulinchen  2026-12-20: Kept the drop of a run the scripts staged
#      Paulinchen  2026-11-13: Kept a run's battle going on and its retry the scripts staged
#                            - Kept the writes a run holds, its end and a lost run's end the scripts staged
#      Paulinchen  2026-11-11: Answered the lay of a take with its rows, which the DLL lays by its rules
#                            - Dropped the level topic, which the DLL's catch-up feeds now
#      Paulinchen  2026-11-06: Named the story mapping's table and dropped the readers of recorded key names
#      Paulinchen  2026-11-05: Handed the self switch rules and the takes' keys as the DLL's rows, and read a fixture's key names and sites into plain values
#                            - Handed the scripts no rule of used up items' marks, which the story replay hands over
#      Paulinchen  2026-11-01: Dropped the stand-in of the player's telling topic, which no script stages
#                            - Kept the found items' marks the whole world's in the mapping's table
#                            - Kept the marks of the items used up the whole world's too
#      Paulinchen  2026-10-28: Added the seat whose ended telling the game waits for to the status
#      Paulinchen  2026-10-23: Created
#
#----------------------------------------------------------------

# The DLL's side of a Raid World's story on the relay's tracks (StoryTopics) for the script tests:
# the story topics answered by FakeBridge, what the scripts staged kept, and the tables the DLL
# hands out, among them a story mapping's table written as the DLL writes it.

require_relative "rules_support"

# A story mapping's table as the DLL hands it to the scripts: a few keys of each kind, events and
# the parts' gates.
#
# @return [Hash] The table.
def mapping_table
  story_table_hash(
    [[0, 22, 0], [23, 23, 64], [24, 30, 0], [31, 31, 65], [32, 2028, 0], [2029, 2029, 4], [2030, 7095, 0], [7096, 7096, 1], [7097, 7101, 0], [7102, 7102, 8]],
    [[0, 1000, 0], [1001, 1001, 3], [1002, 1051, 0], [1052, 1052, 1], [1053, 1061, 0], [1062, 1062, 1], [1063, 1140, 0], [1141, 1141, 3], [1142, 1353, 0],
     [1354, 1354, 17], [1355, 3004, 0], [3005, 3005, 35]],
    0,
    "rev" => 7,
    "self" => [[0, nil, "F", 33], [12, 5, "A", 8], [231, nil, nil, 1], [231, 4, nil, 0], [231, 5, "B", 1], [40, nil, "C", 0]],
    "common" => [[154, nil, 1], [20, "A", 0]],
    "index" => [7_000_039, 40_000_002],
    "local_steps" => [[1052, [3, 4, 5], 2, [[484, 30], [483, 0]]]],
    "gates" => { "1" => 25, "2" => 55 })
end

# Answers the story topics of the DLL on a FakeBridge: the staged ones kept in $story_staged as
# [topic, payload], story.take from $takes (oldest first), story.classes from $classes, and
# story.lay, its requests kept in $lay_requests, from $lay_answers while it holds one, else with
# every row of the take handed last as a write and its frozen fights as they came.
#
# @param fake [FakeBridge] The bridge.
def answer_story(fake)
  $story_staged = []
  $takes = []
  $lay_requests = []
  $lay_answers = []
  $classes = nil
  %w(story.enter story.close story.writes story.run_hold story.run_end story.run_lost story.run_drop story.run_battle_on story.run_battle_retry story.seed story.watch).each do |topic|
    fake.answer(topic) do |payload|
      $story_staged << [topic, payload]
      nil
    end
  end
  fake.answer("story.take") { $taken = $takes.shift }
  fake.answer("story.lay") do |request|
    $lay_requests << request
    next $lay_answers.shift unless $lay_answers.empty?

    state = $taken["state"]
    rows = (state ? state["keys"] + state["chests"] : []) + $taken["keys"]
    { "writes" => rows.reject { |kind, _key, _value| kind == 3 }, "freezes" => rows.select { |kind, _key, _value| kind == 3 }.map { |_kind, troop, value| [troop, value] } }
  end
  fake.answer("story.classes") { $classes }
end

# Lists the payloads the scripts staged on a story topic.
#
# @param topic [String] The topic, such as "story.writes".
# @return [Array] The payloads, oldest first.
def staged(topic)
  $story_staged.select { |name, _| name == topic }.map { |_, payload| payload }
end

# Makes the status the DLL posts, see StoryTopics.StatusOf.
#
# @param fields [Hash] The fields that differ from a player placed on the world's track at revision 1.
# @return [Hash] The status.
def story_status(fields = {})
  { "synced" => true, "track" => "world", "part" => "1", "gate" => nil, "rev" => 1, "taken" => 0,
    "world" => { "rev" => 1, "part" => "1", "route" => "none", "done" => [], "checkpoints" => [] }, "pending" => false, "pending_progress" => nil, "need_seed" => false,
    "classes" => 1, "tellings" => {}, "told" => {}, "await" => nil, "telling" => nil, "holder" => nil, "unanswered" => 0 }.merge(fields)
end

# Makes a whole track as the DLL hands it in a take, see StoryTopics.TakeOf, with the track's keys
# the DLL keeps for its lay, which the stand-in of story.lay writes.
#
# @param keys [Array<Array>] The track's keys, each [kind, key, value].
# @param fields [Hash] The state's fields that differ from the world's track in Part 1.
# @return [Hash] The take.
def track_take(keys, fields = {}, rev = 1)
  { "state" => { "why" => "sync", "track" => "world", "part" => "1", "gate" => nil, "move" => nil, "keys" => keys, "chests" => [], "held" => [] }.merge(fields),
    "keys" => [], "rev" => rev }
end

# Makes a take of keys alone, as pushes and answers bring them.
#
# @param keys [Array<Array>] Each key's kind, key and value.
# @param rev [Integer] The revision the take brings the game to.
# @return [Hash] The take.
def keys_take(keys, rev = 2)
  { "state" => nil, "keys" => keys, "rev" => rev }
end
