#----------------------------------------------------------------
#  story_replay.rbx
#
#  Changelog:
#      Paulinchen  2026-12-21: Showed the summed notice of the runs the player caught up with that the DLL answers once none is due
#                            - Took the command codes and script functions a replay leaves out from the DLL, the one list of them, and ran the game's own forced transfer on the stand-in
#                            - Held a run back while the DLL named nothing a replay leaves out
#      Paulinchen  2026-12-20: Left the start of the split party out of a replay, the opener's play as the party edit before it
#      Paulinchen  2026-12-15: Asked the DLL for a run only while it tells one waits
#      Paulinchen  2026-12-09: Found the common event of a list through the Mod Framework, which leaves the other common events packed
#      Paulinchen  2026-11-18: Took how many runs the DLL gave up from its answer of the run due too, so the catch-up's next look pays a run given up without its replay
#                            - Counted no moment quiet while the own half of the world's route waits to play
#      Paulinchen  2026-11-14: Ended a silent replay once it moved its key items, and stopped one still running after a quarter of a second
#                            - Answered a choice that comes again in a silent replay with its next answer, so a menu that asks until its last ends
#                            - Read what the player holds in a silent replay's checks the record lacks
#                            - Took no run while changes of the story wait that may be carried out now
#      Paulinchen  2026-11-13: Looked at the bag at the next quiet moment once a run or replay gave or used up a found item
#                            - Kept none of the story's writes in the game's snapshot at a battle's start, which its retry puts back
#                            - Counted no moment quiet while the values of a watched scene lie over the player's story
#                            - Kept of a replay handed back for key items those items alone, without its experience, companions, skills, gold or key writes, and never asked the player in it
#                            - Replayed a run the DLL hands back for key items the bag lacks giving back only those, told the DLL the found items a replay gave, and read how many of a key item the bag holds
#                            - Parked the vehicle an event boards the player on where the event leaves it, without the boarding, and kept the airship's music it sets
#                            - Told the DLL why a replay could not start, which gives its run up at once
#                            - Kept the story's writes the relay has not answered in the save and handed a loaded save's to the DLL
#                            - Noted how many runs the DLL gave up at each replay's end, which the catch-up's look reads
#                            - Kept no queue of the runs handed to the player and took the one the DLL's log names due at each quiet moment, the others going on while a replay asks the player
#                            - Took the runs handed to the player only at a quiet moment, which a lost raid boss battle's undo holds too
#                            - Put a run the DLL cannot decide yet behind the other waiting runs, so it holds back none of them
#      Paulinchen  2026-11-12: Ran a replay on the player's own holdings and undid a run it does not keep from one copy, instead of merging a staged copy back
#                            - Ran a replay that asks the player again from its start with the answer and the inputs its earlier run read
#                            - Read no item the player holds for the DLL, which picks a replay's page without one
#                            - Passed a check of what the party holds that the record lacks, and let a run wait only on keys and on a companion checked in the party
#                            - Told the DLL that a replay failed, by a script error too, not only that it ran out of time
#                            - Logged a replay's time with its staging, split into staging, run and commit, the commit into its compare and merge, with the garbage collections of each
#                            - Stopped a replay step after five seconds instead of after a count of commands or resumes, and told the DLL a replay stopped so
#                            - Took a companion the world holds back out of the party a replay keeps, and put back the member they benched
#                            - Failed a replay step that runs too many commands, instead of freezing the game
#                            - Took one waiting run a frame
#      Paulinchen  2026-11-11: Named each input by its command's code and number among its list's commands of that code, so games of different languages name the same command
#                            - Named a number or item input by the command the interpreter stands at, as a choice
#                            - Handed the DLL no shapes of the player's lists, which a choice's name no longer needs
#                            - Replayed with the whole record the DLL answers, which names an earlier release's inputs anew
#                            - Handed the DLL what the player holds only after a replay read it, and without the gear worn
#                            - Merged no holdings a replay left unchanged, and logged that it left them so
#      Paulinchen  2026-11-10: Handed over no run of the player's history again while it waits for the player's own things
#                            - Opened every chest's lock in a replay, so a chest handed to a player gives what it holds
#                            - Read what the player holds from the bag's own lists instead of every item of the game
#      Paulinchen  2026-11-06: Answered a number, a key item and a present the record lacks as the game's window starts, asking only choices
#                            - Handed the DLL each companion's base level, as the game keeps every kind of level in one Hash
#      Paulinchen  2026-11-05: Handed the DLL the keys and the player's own things as [kind, key] with their values, sites and commands' places as plain values, and what the player holds whole for the DLL to sum up
#                            - Read the story markers from story_ids.rbx
#                            - Took a found item a replay uses up from the receiver, but none a story reset takes, and dropped the copy got as found, which the story replay replaces
#                            - Told whether a replay goes the receiver's own way, whose companion joins as their own
#                            - Took the runs handed to the player only while no screen waits, see MGQ_MpCoop.screens_wait?
#                            - Counted its asks by the bridge's frame
#                            - Gave the player the found items another player's battle drops gave, with their notice
#      Paulinchen  2026-11-01: Handed the question screen what a choice's cancel answers
#                            - Let a replay cost the receiver nothing, taking back of the gold and the items only what it gave
#                            - Followed the opener's path through the checks of what the party holds and of the event's own self switches
#                            - Counted a replay whose receiver answered a question other than the opener as done with their own answer
#                            - Let the copy of a key item the receiver got as found stand for the replay's gain of it
#                            - Named an input by its command's place among the commands the events database keeps, and a choice by its Show Choices command
#                            - Named an extended choice by the script command that shows it, and asked the receiver only the answers the game shows
#                            - Handed the DLL the shapes of the player's lists of a run's choices, by which it finds them in its events database
#      Paulinchen  2026-10-31: Replayed a run with the inputs the DLL leaves of the opener's, asking the receiver the choices that are theirs
#                            - Asked the receiver a number, item or present the record lacks
#                            - Committed a replay only once it finished
#                            - Created
#
#----------------------------------------------------------------

# Replays a run of an event that another player's game ran, in the receiving game ("same event, own
# game"): the receiver's own interpreter runs the page's real list, bound to its map and event,
# against the receiver's own save. What the event does for that player, it does, as the game would.
#
# The replay works at the engine's objects. While its fiber runs, the world's and the game's work
# keys live in a view that only the replay sees and that is dropped at its end; the receiver's own
# keys are staged, and the replay keeps them only once it finished and reached its step; it changes
# the receiver's holdings in place, from a copy taken at its start that undoes a run it does not
# keep, so a replay that asks the receiver is undone and runs again from its start with the answer;
# the screen, the message, the player, the timer, the map's display and events, the sound and the
# scenes are stand-ins or closed; and every input (a choice, a number, an item, a present, a random
# draw, a read of the player's or an event's position, the timer, a key press, a battle's outcome,
# a check of what the party holds or of the event's own self switch) is answered from the opener's
# record by the place of the command that asked for it, so the receiver gets what the opener got. A
# replay costs the receiver nothing: it takes back only what it gave. An input the
# record lacks is the receiver's own: a choice is asked of them on the choices' screen; a number, an
# item or a present takes what the game's window starts with (user decision 2026-11-06); a battle
# counts as won; a check of what the party holds passes (user decision 2026-11-12); any other input
# reads their own game.
#
# The record names each input by the place of its command, see input_at, which the opener's game
# records by, and by what it read; values are whole numbers, a yes or no 1 or 0.
#
# The runs handed to the player wait in the DLL's log, which names the one due now at each quiet
# moment (quiet?) and decides by rule 2 whether it is done, waits or is replayed, and which page;
# a replay that asks the player waits for their answer on the choices' screen while the other runs
# go on; the DLL builds the one notice from what the player held before and after. The save keeps
# the DLL's log of the steps its game took, with the runs that wait to be taken, so a save keeps
# what was handed to it.
#
# It must never break the game, so a failing replay stops, undoes what it changed and logs.
module MGQ_MpStoryReplay
  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "story replay"

  # The DLL's topics of runs handed to the player, see StoryTopics.Replay.cs: the run due now and how
  # it is taken, a replay's end, the waiting runs due again, the save's log, a run's entry written
  # for a message and read back, an entry of the player's own history, and a run handed to the
  # player, which the log keeps until it is taken.
  NEXT_TOPIC = "story.replay_next"
  DONE_TOPIC = "story.replay_done"
  DUE_TOPIC = "story.replay_due"
  LOG_TOPIC = "story.replay_log"
  LOG_SAVE_TOPIC = "story.replay_log_save"
  OUTBOX_SAVE_TOPIC = "story.outbox_save"
  WIRE_TOPIC = "story.replay_wire"
  UNWIRE_TOPIC = "story.replay_unwire"
  DERIVE_TOPIC = "story.replay_derive"
  QUEUE_TOPIC = "story.replay_queue"

  # The topic that takes whether a replay waits for the player's answer, once it changed.
  ASKING_TOPIC = "story.replay_asking"

  # The topic that names the command codes and script functions a replay leaves out, those the
  # generator's gate classes as the presentation or the opener's play alone (ReplayChannels.cs).
  CLOSED_TOPIC = "story.replay_closed"

  # The event of whether a run waits that NEXT_TOPIC would hand over, once it changed.
  WAITS_EVENT = "story.replay_waits"

  # The field of $game_system the save keeps the DLL's log in.
  LOG_FIELD = :@mgq_mp_replay_log

  # The field of $game_system the save keeps the story's writes in that the relay has not answered.
  OUTBOX_FIELD = :@mgq_mp_story_outbox

  # Frames between two asks whether a waiting run is due again, two seconds.
  DUE_FRAMES = 120

  # How often a question to the DLL is asked again with the values it named lacking.
  NEEDS_ROUNDS = 3

  # The replay that waits for the player's answer: :replay, :entry, :had and :before; nil for none.
  @asking = nil

  # Whether a run waits to be taken, as the DLL told last.
  @waits = false

  # The frame of the last ask whether a waiting run is due again.
  @due_at = 0

  # How many runs the DLL gave up since the game started, as a replay's end answered last.
  @given_up = 0

  # Why the last replay refused was refused, see refuse; nil for none.
  @refused = nil

  # The codes of the commands the events database keeps, as MGQOnline.Data's EventSchema.KeptCodes,
  # which a list's shape covers.
  KEPT_CODES = [
    101, 102, 103, 104, 105, 111, 117, 118, 119, 121, 122, 123, 125, 126, 127, 128, 129, 132, 133, 136, 201, 202, 203,
    206, 222, 282, 283, 285, 301, 303, 353, 354, 355, 402, 403, 404, 411, 412, 999
  ].freeze

  # The bits a list's shape keeps: 24, so every step stays a Fixnum on the game's 32-bit Ruby.
  SHAPE_MASK = 0xFFFFFF

  # How many lists' numbers of their commands stay kept at most, see command_number.
  MAX_KEPT_LISTS = 256

  # The code of a script's continuation line.
  SCRIPT_LINE = 655

  # How many seconds one step of a replay runs at most. A step draws no frame, so a list that loops
  # or waits for something the replay never brings must stop well before the game looks frozen; the
  # slowest real replay logged took 0.77 s with its commit, which this limit leaves out.
  STEP_SECONDS = 5

  # How many seconds a replay that keeps only some key items runs at most. The history's silent runs
  # come one after another within a few frames, and the slowest that gave its item logged a run of
  # under 0.05 s, so one that runs longer loops or waits and is given up instead.
  SILENT_STEP_SECONDS = 0.25

  # How many commands a replay runs between two looks at the clock, so a loop that never yields
  # stops about a tenth of a second past the limit at most.
  CLOCK_COMMANDS = 100

  # Stops a replay step that ran past its time limit.
  class TimeUp < StandardError; end

  # Ends a replay that keeps only some key items once it moved each of them, since it keeps nothing
  # else of its run.
  class ItemsMoved < StandardError; end

  # The party's unlock level a replay reads: a chest handed to a player opens whatever lock it
  # checks (user decision 2026-11-10).
  OPEN_LOCK = 99

  # The script functions that board the player on a vehicle, by the vehicle: the replay parks the
  # vehicle where the event boards them, the receiver's state, and leaves the boarding out, the
  # opener's play (user decision 2026-11-13).
  BOARDINGS = { :forced_get_on_boat => :boat, :forced_get_on_ship => :ship, :forced_get_on_airship => :airship }.freeze

  # The reads of a character's place that are inputs.
  POSITION_READS = [:x, :y, :direction, :real_x, :real_y, :screen_x, :screen_y].freeze

  # The reads of the player's state that are inputs, besides the place.
  PLAYER_READS = [:in_boat?, :in_ship?, :in_airship?, :in_vehicle?, :normal_walk?, :dash?].freeze

  # The keys script 167's input_keys notes, in the order the record numbers them.
  KEY_SYMBOLS = [:U, :D, :L, :R, :B1, :B2, :B3, :B4, :B5, :B6, :B7, :B8].freeze

  # The conditional branches whose result is an input, by their type: a key held, and the checks a
  # replay follows the opener through, the event's own self switch and the gold, items, weapons and
  # armors the party holds.
  BRANCH_INPUTS = { 2 => "branch", 7 => "branch", 8 => "branch", 9 => "branch", 10 => "branch", 11 => "key" }.freeze

  # The conditional branches among BRANCH_INPUTS that check what the party holds: gold, items,
  # weapons and armors, which pass where the opener's record lacks them.
  HOLDING_BRANCHES = [7, 8, 9, 10].freeze

  # The conditional branch that checks a companion.
  ACTOR_BRANCH = 4

  # The check of ACTOR_BRANCH whether the companion is in the party.
  IN_PARTY = 0

  # The game data a Control Variables command reads whose value is an input: the counts of an item,
  # a weapon and an armor the party holds.
  HOLDING_DATA = [0, 1, 2].freeze

  # The game data of another kind a Control Variables command reads, such as the party's gold.
  OTHER_DATA = 7

  # The party's gold among the game data of another kind, whose value is an input too.
  GOLD_DATA = 2

  # The map's methods that change its display, which the replay leaves out, and its refresh, which
  # would read the replay's view into the receiver's events.
  MAP_CLOSED = [:start_scroll, :scroll_down, :scroll_left, :scroll_right, :scroll_up, :set_display_pos, :change_tileset,
                :change_battleback, :change_parallax, :autoplay, :setup, :refresh].freeze

  # The reads of the map that are inputs: what kind of map the opener stood on.
  MAP_READS = [:field?].freeze

  # The move route commands that turn a switch on, off, and run a script (Game_Character's
  # ROUTE_SWITCH_ON, ROUTE_SWITCH_OFF and ROUTE_SCRIPT).
  ROUTE_SWITCH_ON = 27
  ROUTE_SWITCH_OFF = 28
  ROUTE_SCRIPT = 45

  # The engine's calls a replay never makes, each [owner, whether the owner's own, methods]: the
  # sound of the Audio functions and of the audio files, the scene manager's moves and a battle's
  # defeat.
  CLOSED_CALLS = [["Audio", true, [:bgm_play, :bgm_stop, :bgm_fade, :bgs_play, :bgs_stop, :bgs_fade, :me_play, :me_stop, :me_fade, :se_play, :se_stop]],
                  ["RPG::BGM", false, [:play, :replay]], ["RPG::BGS", false, [:play, :replay]], ["RPG::ME", false, [:play]], ["RPG::SE", false, [:play]],
                  ["RPG::BGM", true, [:stop, :fade]], ["RPG::BGS", true, [:stop, :fade]], ["RPG::ME", true, [:stop, :fade]], ["RPG::SE", true, [:stop]],
                  ["SceneManager", true, [:call, :goto, :push, :return]], ["BattleManager", true, [:process_defeat]]].freeze

  # The replay whose fiber runs, nil while none does.
  @current = nil

  # Replays a run: binds its page or common event, runs it until it ends or asks the receiver, and
  # puts every object back.
  #
  # @param entry [Hash] The run: "site" (such as "map:215:23:1", pages from 1, or "ce:154"), "map"
  #   (the map a common event ran on, the receiver's own when missing), "start" (the world and work
  #   keys' values at the run's start as the tracks write them, such as {"s2045" => "1"}) and
  #   "inputs" (the record: [at, occurrence, kind, value], see input_at).
  #   "keys" names the step's keys, which the replay must write to keep anything; none for a run that
  #   keeps what it did once it finished.
  # @param options [Hash] :view, a block that tells whether a key of a kind is a world or work key
  #   (the open world's kept keys when missing); :own_write, a block called with each write of the
  #   receiver's own keys it keeps, such as a borrowing guest's keep_own; :page, the page of the run's
  #   event the receiver's game picked, from 1, the run's own when missing; :around_commit, a block
  #   called with the replay and a block that keeps what it did, to measure what changed; :holdings,
  #   a block that reads what the receiver holds, which each run of the replay notes at its start
  #   (Replay#had); :recorded, the opener's whole record when "inputs" lacks the answers asked of the
  #   receiver; :only, [[item id, 1 or -1], ...] the key items a replay keeps alone, see
  #   Replay#keep_only_items.
  # @return [Replay, nil] The replay: done, asking or failed; nil for a site the game does not have.
  def self.play(entry, options = {})
    return refuse("a replay asked for #{entry['site']} while #{@current.site} runs") if @current

    Replay.new(entry, options).start
  end

  # The replay whose fiber runs.
  #
  # @return [Replay, nil] The replay, nil while none runs.
  def self.current
    @current
  end

  # Sets the replay whose fiber runs.
  #
  # @param replay [Replay, nil] The replay, nil once it stopped.
  def self.current=(replay)
    @current = replay
  end

  # Reports whether a replay's fiber runs, which keeps the engine's CLOSED_CALLS shut.
  #
  # @return [Boolean] Whether one does.
  def self.running?
    !@current.nil?
  end

  # Names the command an input belongs to: its list, its code and its number among the list's
  # commands of that code (command_number), which stays the same where a translation merges, splits
  # or adds texts or adds commands of other codes. A choice, a number and an item go by the command
  # the interpreter stands at as the message waits, the Show Choices, Input Number or Select Key
  # Item a text sets up, where the database finds a choice's answers. A command that runs again (a
  # loop) counts its runs as the input's occurrence.
  #
  # What an input reads is its kind: a message's answer ("choice", a choice's place or an extended
  # choice's id; "number"; "item"; "present"), a random draw ("rand"), a key held ("key"), each key
  # pressed while the game read keys ("keys", its place in KEY_SYMBOLS), the map at a place
  # ("location"), a battle's outcome ("battle", 0 won, 1 escaped, 2 lost), a branch's check of the
  # event's own self switch or of what the party holds ("branch", see BRANCH_INPUTS), a count of
  # what the party holds read into a variable ("holding", see holding_read?), or a read of the
  # timer, the map, the player or an event ("timer.sec", "map.field?", "player.x",
  # "event12.direction"). A yes or no is 1 or 0.
  #
  # @param site [Array] The list: ["map", map, event, page from 1] or ["ce", id].
  # @param list [Array<RPG::EventCommand>, nil] The list's commands, nil for none known.
  # @param index [Integer] The command's place in the list.
  # @return [Array] The site, the code and the number, such as [["map", 1994, 42, 1], 102, 0];
  #   [site, 0, index] for no list or no command there.
  def self.input_at(site, list, index)
    command = list.is_a?(Array) ? list[index.to_i] : nil
    command ? [site, command.code, command_number(list, index.to_i)] : [site, 0, index.to_i]
  end

  # Names a choice as input_at names an input's command: the Show Choices, or the script command
  # that shows an extended choice, whose last line the interpreter stands at while it waits.
  #
  # @param site [Array] The list, see input_at.
  # @param list [Array<RPG::EventCommand>, nil] The list's commands, nil for none known.
  # @param index [Integer] The place the interpreter stands at.
  # @return [Array] Such as [["map", 6, 30, 2], 355, 1].
  def self.choice_at(site, list, index)
    index = index.to_i
    index -= 1 while list.is_a?(Array) && index > 0 && list[index] && list[index].code == SCRIPT_LINE
    input_at(site, list, index)
  end

  # Tells whether the extended choices window shows an answer that can be picked, as
  # Window_ExChoiceList#make_command_list tells it by the answer's condition, its switches s and
  # variables v.
  #
  # @param condition [String] The condition, such as "v[703] >= 1".
  # @param s [Game_Switches] The switches.
  # @param v [Game_Variables] The variables.
  # @return [Boolean] Whether it does; true for a condition that fails to run, which the game shows.
  def self.ex_choice_enabled?(condition, s, v)
    eval(condition.to_s) ? true : false
  rescue StandardError, SyntaxError => e
    log("the condition #{condition.inspect} of an extended choice failed: #{e.class}: #{e.message}")
    true
  end

  # Counts the commands of a list before a place that have the code of the command there, which the
  # battle freeze reads as a battle's number too.
  #
  # @param list [Array<RPG::EventCommand>] The commands.
  # @param index [Integer] The command's place.
  # @return [Integer] The count.
  def self.command_number(list, index)
    numbers = (@command_numbers ||= {}.compare_by_identity)[list]
    unless numbers && numbers.size == list.size
      @command_numbers.clear if @command_numbers.size >= MAX_KEPT_LISTS
      seen = Hash.new(0)
      numbers = list.map do |command|
        code = command ? command.code : nil
        number = seen[code]
        seen[code] += 1
        number
      end
      @command_numbers[list] = numbers
    end
    numbers[index] || 0
  end

  # Hashes a list's commands the events database keeps as MGQOnline.Data's ListShape does: code,
  # indent and every Integer parameter, in order.
  #
  # @param list [Array<RPG::EventCommand>] The commands.
  # @return [Integer] The shape.
  def self.list_shape(list)
    list.inject(0) do |hash, command|
      next hash unless command && kept_code?(command.code)

      hash = (hash * 31 + command.code) & SHAPE_MASK
      hash = (hash * 31 + command.indent) & SHAPE_MASK
      command.parameters.each { |value| hash = (hash * 31 + value) & SHAPE_MASK if value.is_a?(Integer) }
      hash
    end
  end

  # Tells whether the events database keeps the commands of a code.
  #
  # @param code [Integer] The code.
  # @return [Boolean] Whether it does.
  def self.kept_code?(code)
    (@kept_codes ||= Hash[KEPT_CODES.map { |kept| [kept, true] }])[code] == true
  end

  # Tells whether a Control Variables command's read of the game data is a read of what the party
  # holds, which a replay takes from the opener's record.
  #
  # @param type [Integer] The kind of game data.
  # @param param [Integer] Its first parameter: the item, or for OTHER_DATA what is read.
  # @return [Boolean] Whether it is.
  def self.holding_read?(type, param)
    HOLDING_DATA.include?(type) || (type == OTHER_DATA && param == GOLD_DATA)
  end

  # Tells how much of a change of what the receiver holds the replay that runs makes: all of a gain,
  # and of a loss only what the replay itself gained of the same thing, since a replay costs the
  # receiver nothing, but a found item it uses up outside a story reset, which leaves every player
  # who holds it.
  #
  # @param what [Object] What changes: :gold, or the item.
  # @param amount [Integer] The change, below 0 for a loss.
  # @return [Integer] The change to make.
  def self.kept_change(what, amount)
    @current ? @current.kept_change(what, amount) : amount
  end

  # Refuses a replay, which leaves the game as it is, and keeps why for start.
  #
  # @param message [String] Why, for the log.
  # @return [nil] No replay.
  def self.refuse(message)
    @refused = message
    log(message)
    nil
  end

  # Takes a run handed to the player, which waits in the save's log in the DLL until it is taken.
  #
  # @param entry [Hash] The run's entry, see ReplayEntry.Write in the DLL.
  def self.receive(entry)
    MGQ_Multiplayer::Bridge.call(QUEUE_TOPIC, entry)
    log("entry #{entry['id']} of #{entry['site']} waits to be taken")
  end

  # Takes the run the DLL names due now, one a frame so a queue of runs never holds one frame, at a
  # quiet moment once no change of the story waits that may be carried out now
  # (MGQ_MpStoryState.carrying?), and asks now and then whether a waiting run is due again. Called
  # after the map's update.
  #
  # A run that is not kept puts the game back as it was at its start, so none plays on a half-carried
  # look of the catch-up.
  def self.update
    due_again = MGQ_Multiplayer::Bridge.frame_number - @due_at >= DUE_FRAMES
    return unless (@waits || due_again) && quiet? && !(defined?(MGQ_MpStoryState) && MGQ_MpStoryState.carrying?)

    due if due_again
    take(ask_with_values(NEXT_TOPIC, {})) if @waits
  rescue => e
    log_once([:update, e.class], "taking a run failed: #{e.class}: #{e.message}")
  end

  # Takes whether a run waits to be taken, once it changed.
  #
  # @param waits [Boolean] Whether one does.
  def self.take_waits(waits)
    @waits = waits
  end

  # Keeps the replay that waits for the player's answer and tells the DLL, which holds the runs that
  # would ask the player too until then.
  #
  # @param state [Hash, nil] The replay, see finish; nil once none waits.
  def self.asking=(state)
    @asking = state
    MGQ_Multiplayer::Bridge.tell(ASKING_TOPIC, state ? true : false)
  end
  private_class_method :asking=

  # Reports whether this is a quiet moment, the one every step that changes the player's save
  # outside their own play waits for, a run handed to them and the catch-up's look: the player
  # stands free on the map, outside their own events, a battle, a transfer and a PvP battle, a Raid
  # World's story placed them, and no replay, teller's scene, screen that waits
  # (MGQ_MpCoop.screens_wait?), view of a watched scene's values (MGQ_MpWorldStory.viewing?), own
  # half of the world's route waiting (MGQ_MpWorldStory.route_fix_waits?) or lost raid boss battle's
  # undo (MGQ_MpRaidFreeze.holding_writes?) runs.
  #
  # @return [Boolean] Whether it is.
  def self.quiet?
    return false unless MGQ_Multiplayer::Bridge.open? && defined?(MGQ_MpOverworldSync) && MGQ_MpOverworldSync.map_free?
    return false if defined?(MGQ_MpCoop) && MGQ_MpCoop.respond_to?(:screens_wait?) && MGQ_MpCoop.screens_wait?
    return false if defined?(MGQ_MpCoopScene) && MGQ_MpCoopScene.pending?
    return false if defined?(MGQ_MpWorldStory) && MGQ_MpWorldStory.active? && MGQ_MpWorldStory.track.nil?
    return false if defined?(MGQ_MpWorldStory) && MGQ_MpWorldStory.respond_to?(:viewing?) && MGQ_MpWorldStory.viewing?
    return false if defined?(MGQ_MpWorldStory) && MGQ_MpWorldStory.respond_to?(:route_fix_waits?) && MGQ_MpWorldStory.route_fix_waits?
    return false if defined?(MGQ_MpRaidFreeze) && MGQ_MpRaidFreeze.holding_writes?

    !running? && !(defined?(MGQ_MpBattlesPvp) && MGQ_MpBattlesPvp::Battle.running?)
  end

  # Takes a run as the DLL decided it by rule 2: done, waiting, or replayed on which page with which
  # of the opener's inputs; the choices it leaves out are asked of the player (rule 4). Another
  # player's battle drops give their found items. The summed notice of the runs the player caught up
  # with shows once none of them is due.
  #
  # @param answer [Hash, nil] The DLL's answer, see story.replay_next; nil while no run is due.
  def self.take(answer)
    notice(answer, nil) if answer.is_a?(Hash) && !answer["entry"]
    return unless answer.is_a?(Hash) && (entry = answer["entry"])

    @given_up = answer["given_up"] if answer["given_up"]
    start(answer["inputs"] ? entry.merge("inputs" => answer["inputs"]) : entry, answer["page"], answer["recorded"], answer["only"]) if answer["do"] == "replay"
    gain(entry, answer["items"]) if answer["do"] == "gain"
  end

  # Gives the player the found items another player's battle drops gave, and tells the DLL, which
  # answers the notice.
  #
  # @param entry [Hash] The drops' entry.
  # @param items [Array<Array>] Each item's id and how many.
  def self.gain(entry, items)
    had = holdings
    Array(items).each do |id, count|
      item = $data_items[id.to_i]
      next log("entry #{entry['id']} names the item #{id}, which this game lacks") unless item

      $game_party.gain_item(item, count.to_i)
    end
    answer = done("entry" => entry, "reached" => true, "before" => [], "reads" => [], "had" => had, "has" => holdings)
    notice(answer, had)
  end


  # Reads the commands of a list of the player's game: a map event's page or a common event.
  #
  # @param site [Array] Such as ["map", 215, 23, 1] (pages from 1) or ["ce", 154].
  # @return [Array<RPG::EventCommand>, nil] The commands, nil for a list the game does not have.
  def self.list_at(site)
    case site[0]
    when "map"
      event = load_data(DataManager.map_file_name(site[1])).events[site[2]]
      page = event && event.pages[site[3] - 1]
      page && page.list
    when "ce"
      common_event = $data_common_events[site[1]]
      common_event && common_event.list
    end
  rescue => e
    log("reading the list of #{site} failed: #{e.class}: #{e.message}")
    nil
  end

  # Asks the DLL a question that reads the player's own things, again with the values it named
  # lacking.
  #
  # @param topic [String] The topic.
  # @param request [Hash] The request.
  # @return [Object] The answer, nil when the DLL did not give one.
  def self.ask_with_values(topic, request)
    values = []
    NEEDS_ROUNDS.times do
      answer = MGQ_Multiplayer::Bridge.call(topic, request.merge("values" => values))
      return answer unless answer.is_a?(Hash) && answer["needs"]

      Array(answer["needs"]).each { |kind, key| values << [kind, key, own_value(kind, key)] }
    end
    nil
  end

  # Replays a run on the page the player's game picked. A replay that cannot start, its list
  # missing or the holdings not copied, tells the DLL why, which gives the run up at once: the
  # holdings are what a save writes, so no later quiet moment copies them either, and a run that
  # read nothing has nothing to wait for. While the DLL names nothing a replay leaves out, the run
  # waits instead, as it may later.
  #
  # @param entry [Hash] The run's entry.
  # @param page [Integer, nil] The page, from 1; nil for a common event.
  # @param recorded [Array<Array>, nil] The opener's whole record, before the DLL left out the
  #   choices asked of the player; nil when the entry holds it.
  # @param only [Array<Array>, nil] The key items the replay keeps alone, each [item id, 1 to give or
  #   -1 to take], nil for a replay that keeps what it did.
  def self.start(entry, page, recorded = nil, only = nil)
    unless Interpreter.close
      log_once(:closed, "entry #{entry['id']} of #{entry['site']} waits: the DLL named nothing a replay leaves out")
      return done("entry" => entry, "later" => true)
    end

    state = { :entry => entry }
    @refused = nil
    replay = play(entry, :view => view_test, :own_write => own_write, :page => page, :recorded => recorded, :holdings => lambda { holdings },
                         :only => only, :around_commit => lambda { |kept, keep| committing(state, kept, keep) })
    unless replay
      log("entry #{entry['id']} of #{entry['site']} could not be replayed")
      return done("entry" => entry, "reached" => false, "unplayable" => @refused.to_s, "before" => [], "reads" => [], "had" => [], "has" => [])
    end

    state[:replay] = replay
    return finish(state) unless replay.state == :asking
    return ask_player(state) unless @asking

    log("entry #{entry['id']} of #{entry['site']} asks the player while another replay waits for their answer, so it waits for that")
    done("entry" => entry, "later" => true)
  end

  # Measures what a replay keeps: the step's keys just before, what the player held as its kept run
  # began, which ran in this frame, and what they hold just after, so values the game changed while
  # the replay waited for an answer count for neither.
  #
  # @param state [Hash] The replay's entry, which takes :before, :had and :has.
  # @param replay [Replay] The replay.
  # @param keep [Proc] Keeps what the replay did.
  def self.committing(state, replay, keep)
    state[:before] = Array(state[:entry]["keys"]).map { |kind, key, _value| [kind, key, own_value(kind, key)] }
    state[:had] = replay.had
    keep.call
    state[:has] = holdings + medals_of(replay.medals)
  end

  # Tells the DLL a replay ended: one it kept reached its step and answers its notice, any other
  # waits; one that failed, at the time limit or by a script error, says so, which the DLL counts.
  #
  # @param state [Hash] The replay, its entry, and what committing measured.
  def self.finish(state)
    replay = state[:replay]
    reads = replay.reads.map { |(kind, key), value| [kind, key, value] }
    reads.concat(replay.actors_read.map { |id| ["actor", id, own_value("actor", id)] })
    found = replay.found
    answer = done("entry" => state[:entry], "reached" => replay.committed?, "failed" => replay.state == :failed,
                   "before" => state[:before] || [], "reads" => reads, "had" => state[:had] || [], "has" => state[:has] || [], "found" => found)
    look_soon unless found.empty?
    notice(answer, state[:had])
  end

  # Tells the DLL a replay ended and notes how many runs it gave up so far, which the catch-up's
  # look reads (see given_up).
  #
  # @param request [Hash] The replay's end, see story.replay_done.
  # @return [Hash, nil] The answer; nil when the DLL did not give one.
  def self.done(request)
    answer = MGQ_Multiplayer::Bridge.call(DONE_TOPIC, request)
    @given_up = answer["given_up"] if answer.is_a?(Hash) && answer["given_up"]
    answer
  end

  # How many runs the DLL gave up since the game started, whose rewards and joins the catch-up's
  # next look gives, so a look whose question is the one kept still runs once it grew.
  #
  # @return [Integer] The count, as the DLL answered last.
  def self.given_up
    @given_up
  end

  # Shows the notice the DLL answered for what the player got.
  #
  # @param answer [Hash, nil] The DLL's answer, see story.replay_done.
  # @param had [Array<Array>, nil] What the player held before, see holdings; nil for a notice
  #   shown with no icon.
  def self.notice(answer, had)
    text = answer.is_a?(Hash) ? answer["notice"] : nil
    MGQ_MpOverworldSync.notice(text, had ? first_icon(had) : nil) if text && defined?(MGQ_MpOverworldSync)
  end

  # Shows the player the choice a replay waits on, on the choices' screen, with the message's last
  # lines and the choice's labels; the other runs go on meanwhile.
  #
  # @param state [Hash] The replay that asks, see finish.
  def self.ask_player(state)
    self.asking = state
    question = state[:replay].question
    entry = state[:entry]
    log("entry #{entry['id']} of #{entry['site']} asks the player: #{question['labels'].join(' / ')}")
    return answered(question["values"].empty? ? 0 : question["values"].first) unless defined?(MGQ_MpCoopChoices) && !question["labels"].empty?

    MGQ_MpCoopChoices.ask(entry["opener"], question["lines"], question["labels"], lambda { |place| answered(question["values"][place.to_i]) }, question["cancel"])
  end

  # Takes the player's answer to the question a replay waits on, and runs it on.
  #
  # @param value [Integer] The answer, one of the question's values.
  def self.answered(value)
    state = @asking
    return unless state

    self.asking = nil
    state[:replay].answer(value)
    state[:replay].state == :asking ? ask_player(state) : finish(state)
  rescue => e
    log("answering a replay failed: #{e.class}: #{e.message}")
  end

  # Asks the DLL which waiting runs one of whose reads changed are due again, which its log takes
  # first.
  def self.due
    @due_at = MGQ_Multiplayer::Bridge.frame_number
    answer = ask_with_values(DUE_TOPIC, {})
    log("#{answer.size} waiting runs are due again") if answer.is_a?(Array) && !answer.empty?
  end

  # Has the next quiet moment ask at once, once a run or replay gave or used up a found item: the
  # bag check takes a gift its look finds in the bag as arrived, so the look must come before the
  # player can sell, use or store the item.
  def self.look_soon
    @due_at = -DUE_FRAMES
  end

  # Tells whether a key is read at the run's start value in a replay, by who keeps it; nil while the
  # DLL named no scopes, so the replay reads the open world's kept keys.
  #
  # @return [Proc, nil] The test.
  def self.view_test
    MGQ_MpStoryKeys.scopes ? lambda { |kind, key| MGQ_MpStoryKeys.viewed?(kind, key) } : nil
  end

  # Keeps what a replay writes of the player's own keys where the player's own game keeps them
  # besides the save: a borrowing guest's in their own story kept aside, and in a Raid World a
  # chest's key, which the relay keeps with the player, as a request like the player's own write.
  #
  # @return [Proc, nil] The block, nil while neither applies.
  def self.own_write
    guest = defined?(MGQ_MpCoopStory) && MGQ_MpCoopStory.guest?
    raid = MGQ_MpStoryKeys.recording == :raid
    return nil unless guest || raid

    lambda do |kind, key, value|
      MGQ_MpCoopStory.keep_own(kind, key, value) if guest
      if raid && MGQ_MpStoryKeys.class_of(kind, key) & MGQ_MpStoryKeys::REQUESTED != 0
        MGQ_MpStoryKeys.request(kind, key, value, ["game", "replay"])
      end
    end
  end

  # Reads one of the player's own things as the DLL names it (StoryPlain in the DLL): a key's value,
  # whether the player has a companion in the party ("actor"), or how many of an item the bag holds
  # ("bag").
  #
  # @param kind [Integer, String] The key's kind, "actor" or "bag".
  # @param key [Integer, Array] The key or id.
  # @return [Object] Its value.
  def self.own_value(kind, key)
    case kind
    when "actor" then $game_party.members.any? { |actor| actor.id == key.to_i }
    when "bag" then (item = $data_items[key.to_i]) ? $game_party.item_number(item) : 0
    else MGQ_MpStoryKeys.plain_of(kind, MGQ_MpStoryKeys.value_of(kind, key))
    end
  end

  # Lists what the player holds, for the notice of a replay: items, weapons and armors in the bag,
  # gold, the companions and the skills of the party. The bag's own lists are read, not every item
  # of the game, with the database's items alone, as the game's unique copies are no story's.
  #
  # @return [Array<Array>] Each [key, amount, name, sum].
  def self.holdings
    held = []
    [["i", $game_party.items, $data_items], ["w", $game_party.weapons, $data_weapons], ["a", $game_party.armors, $data_armors]].each do |letter, items, data|
      items.each do |item|
        next unless item && data[item.id].equal?(item)

        count = $game_party.item_number(item)
        held << ["#{letter}#{item.id}", count, item.name.to_s, false] if count > 0
      end
    end
    held << ["g", $game_party.gold, Vocab.currency_unit.to_s, true]
    $game_party.all_members.each do |actor|
      held << ["c#{actor.id}", 1, actor.name.to_s, false]
      actor.skills.each { |skill| held << ["k#{actor.id}.#{skill.id}", 1, skill.name.to_s, false] }
    end
    held
  end

  # Names medals as the notice tells them.
  #
  # @param ids [Array<Integer>] The medals.
  # @return [Array<Array>] Each [key, amount, name, sum].
  def self.medals_of(ids)
    ids.map do |id|
      data = defined?(NWConst::Library::MEDAL_DATA) ? NWConst::Library::MEDAL_DATA[id] : nil
      ["m#{id}", 1, data ? data[:title].to_s : "Medal #{id}", false]
    end
  end

  # Finds the icon of the first item a replay gave, for its notice.
  #
  # @param had [Array<Array>] What the player held before.
  # @return [Integer, nil] The icon, nil for none.
  def self.first_icon(had)
    before = {}
    had.each { |key, amount| before[key] = amount }
    holdings.each do |key, amount|
      next unless key =~ /\A([iwa])(\d+)\z/ && amount > before[key].to_i

      item = MGQ_MpGame.item($1, $2.to_i)
      return item.icon_index if item && item.respond_to?(:icon_index)
    end
    nil
  end

  # Writes a run's entry for a message to another game.
  #
  # @param entry [Hash] The entry.
  # @return [String, nil] The text, nil when the DLL wrote none.
  def self.wire(entry)
    MGQ_Multiplayer::Bridge.call(WIRE_TOPIC, entry)
  end

  # Reads a run's entry another game wrote.
  #
  # @param text [String] The text.
  # @return [Hash, nil] The entry, nil for a text the DLL does not read.
  def self.unwire(text)
    MGQ_Multiplayer::Bridge.call(UNWIRE_TOPIC, text.to_s)
  end

  # Hands the player a run of their own history: a page a catch-up names, or the page that closes a
  # chest it names, played from their own values with the keys that close it read as shut where a
  # replay reads the run's start values, as a run handed to them; once while it waits to be taken
  # or for the player's own things.
  #
  # @param fields [Hash] "site", such as ["map", 215, 23, 1], or "chest", such as [2, [588, 9, "A"]].
  # @param why [String] What names it, for the log.
  def self.derive(fields, why)
    raid = defined?(MGQ_MpCoop::Scope) && MGQ_MpCoop::Scope.raid?
    entry = MGQ_Multiplayer::Bridge.call(DERIVE_TOPIC, fields.merge("party" => !raid))
    return log("no entry of #{fields.values.first} for #{why}: the DLL derived none") unless entry.is_a?(Hash)
    return if entry["waits"]

    log("#{why}: #{entry['site']} is played in the player's own game")
    receive(entry)
  end

  # Hands the DLL the log of the save loaded, or begins one at its place for a save without one, with
  # the story's writes it kept, and takes the runs that wait in it in place of those of the game
  # before. Called after a save's contents were read.
  def self.loaded
    system = $game_system
    log_of(system ? system.instance_variable_get(LOG_FIELD) : nil, true, system ? system.instance_variable_get(OUTBOX_FIELD) : nil)
  end

  # Begins the log of a new game, with no run waiting. Called after a new game's objects were made.
  def self.new_game
    log_of(nil, true)
  end

  # Forgets the runs handed to the player and the save's log once the world closed, whose game is
  # over; the next save loaded brings its own. Called by world.rbx.
  def self.forget
    log_of(nil, false)
  end

  # Hands the DLL a save's log, whose runs wait in it, and the story's writes it kept; the replay
  # that waited on the player is forgotten.
  #
  # @param saved [Hash, nil] The log, nil for none.
  # @param placed [Boolean] Whether a save is open, whose place starts a log it lacks.
  # @param outbox [Hash, nil] The story's writes the save kept, nil for none.
  def self.log_of(saved, placed, outbox = nil)
    self.asking = nil
    return unless MGQ_Multiplayer::Bridge.open? && (!placed || $game_variables)

    place = placed ? MGQ_MpStoryIds.markers.map { |id| $game_variables[id].to_i } : nil
    answer = MGQ_Multiplayer::Bridge.call(LOG_TOPIC, "log" => saved, "place" => place, "outbox" => outbox)
    log("#{answer.size} runs handed to the player wait in the save's log") if answer.is_a?(Array) && !answer.empty?
  rescue => e
    log("handing the save's log over failed: #{e.class}: #{e.message}")
  end

  # Keeps the DLL's log in the save, and the story's writes the relay has not answered, this frame's
  # too. Called before the game writes a save's contents.
  def self.saving
    return unless MGQ_Multiplayer::Bridge.open? && $game_system

    MGQ_MpStoryKeys.flush if defined?(MGQ_MpStoryKeys)
    MGQ_Multiplayer::Bridge.flush
    saved = MGQ_Multiplayer::Bridge.call(LOG_SAVE_TOPIC)
    $game_system.instance_variable_set(LOG_FIELD, saved) if saved
    $game_system.instance_variable_set(OUTBOX_FIELD, battle_snapshot? ? nil : MGQ_Multiplayer::Bridge.call(OUTBOX_SAVE_TOPIC))
  rescue => e
    log("keeping the log in the save failed: #{e.class}: #{e.message}")
  end

  # Reports whether the save made now is the game's own snapshot as a battle starts, which its
  # retry puts back: the DLL keeps the story's writes across a retry itself, so the snapshot has
  # none of them to keep.
  #
  # @return [Boolean] Whether it is.
  def self.battle_snapshot?
    defined?(Scene_Battle) && SceneManager.scene.is_a?(Scene_Battle) ? true : false
  end

  # The opener's inputs: the values of each command and kind in the order the run read them.
  class Record
    # Takes the record's inputs.
    #
    # @param inputs [Array<Array>] Each [at, occurrence, kind, value], in the order the run read them.
    def initialize(inputs)
      @values = {}
      inputs.each do |at, _occurrence, kind, value|
        (@values[[at, kind.to_s]] ||= []) << value
      end
    end

    # Takes the next value of a command's input.
    #
    # @param at [Array] The command, see MGQ_MpStoryReplay.input_at.
    # @param kind [String] What it read, see MGQ_MpStoryReplay.input_at.
    # @return [Integer, nil] The value, nil once the record holds none.
    def take(at, kind)
      values = @values[[at, kind]]
      values && !values.empty? ? values.shift : nil
    end

    # Adds a value to a command's input, taken after the values it holds already.
    #
    # @param at [Array] The command.
    # @param kind [String] What it read.
    # @param value [Object] The value.
    def push(at, kind, value)
      (@values[[at, kind]] ||= []) << value
    end
  end

  # The world's and the game's work keys as the replay reads and writes them: the run's start values,
  # then the replay's own writes, never the receiver's save.
  class View
    # Starts the view.
    #
    # @param start [Hash] The start values by [kind, key].
    # @param test [Proc] Tells whether a key of a kind belongs to the view.
    def initialize(start, test)
      @values = start
      @test = test
    end

    # Reports whether a key belongs to the view: one the run's start values carry, or a world or
    # work key.
    #
    # @param kind [Integer] 0 for a switch, 1 for a variable, 2 for a self switch.
    # @param key [Integer, Array] Its id, or a self switch's map, event and letter.
    # @return [Boolean] Whether it does.
    def holds?(kind, key)
      @values.key?([kind, key]) || @test.call(kind, key) == true
    rescue
      false
    end

    # Reads a key: the view's value, the receiver's own for a key the view never took.
    #
    # @param kind [Integer] The key's kind.
    # @param key [Integer, Array] The key.
    # @yieldreturn [Object] The receiver's own value.
    # @return [Object] The value.
    def read(kind, key)
      @values.key?([kind, key]) ? @values[[kind, key]] : yield
    end

    # Writes a key of the view.
    #
    # @param kind [Integer] The key's kind.
    # @param key [Integer, Array] The key.
    # @param value [Object] The value.
    # @return [Boolean] Whether the key belongs to the view, which took it.
    def write(kind, key, value)
      return false unless holds?(kind, key)

      @values[[kind, key]] = value
      true
    end

    # Turns off the view's self switches of maps, as the game resets the maps' self switches.
    #
    # @param map_ids [Array<Integer>] The maps.
    def reset_maps(map_ids)
      @values.keys.each { |kind, key| @values[[kind, key]] = false if kind == 2 && map_ids.include?(key[0]) }
    end

    # Drops the view's values of a kind, as the event made the receiver's object of that kind anew.
    #
    # @param kind [Integer] The kind.
    def drop(kind)
      @values.keys.each { |found, key| @values.delete([found, key]) if found == kind }
    end
  end

  # A stand-in for the game's switches, variables or self switches while the replay runs: a world
  # or work key goes to the view, every other key to the replay's staged writes over the receiver's
  # own object.
  class Keys
    # The receiver's own object, or the one the replay made anew.
    attr_reader :own

    # Makes the stand-in.
    #
    # @param replay [Replay] The replay.
    # @param kind [Integer] 0 for the switches, 1 for the variables, 2 for the self switches.
    # @param own [Object] The receiver's own object, or the one the replay made anew.
    def initialize(replay, kind, own)
      @replay = replay
      @kind = kind
      @own = own
    end

    # Reads a key.
    #
    # @param key [Integer, Array] The key.
    # @return [Object] Its value.
    def [](key)
      @replay.read(@kind, key) { @own[key] }
    end

    # Writes a key.
    #
    # @param key [Integer, Array] The key.
    # @param value [Object] The value.
    def []=(key, value)
      @replay.write(@kind, key, value) { @own[key] = value }
    end

    # Resets the self switches of maps, the receiver's own and the view's (script 148).
    #
    # @param map_ids [Array<Integer>] The maps.
    def delete(map_ids)
      @replay.reset_maps(map_ids)
    end

    # Hands any other call to the receiver's own object.
    #
    # @param name [Symbol] The method.
    # @param args [Array] Its arguments.
    # @return [Object] What it returns.
    def method_missing(name, *args, &block)
      @own.send(name, *args, &block)
    end

    # Tells whether the receiver's own object answers a method.
    #
    # @param name [Symbol] The method.
    # @param include_private [Boolean] Whether private methods count.
    # @return [Boolean] Whether it does.
    def respond_to_missing?(name, include_private = false)
      @own.respond_to?(name, include_private)
    end
  end

  # A stand-in for a character while the replay runs: it never moves or shows, its place is read
  # from the record, and a move route forced on it runs at once with only its switch and script
  # commands taking effect.
  class Character
    # Makes the stand-in.
    #
    # @param replay [Replay] The replay.
    # @param who [String] What the record names it by: "player" or "event<id>".
    # @param real [Object, nil] The receiver's own character it reads its place from without a record.
    # @param id [Integer] The event's id, 0 for the player.
    def initialize(replay, who, real, id)
      @replay = replay
      @who = who
      @real = real
      @id = id
      @map_id = replay.map_id
    end

    POSITION_READS.each do |name|
      define_method(name) { @replay.input("#{@who}.#{name}") { @real ? @real.send(name) : 0 } }
    end

    # Runs a move route at once: its switch commands and scripts take effect, every move is left out.
    #
    # @param route [RPG::MoveRoute] The route.
    def force_move_route(route)
      route.list.each do |command|
        case command.code
        when ROUTE_SWITCH_ON then $game_switches[command.parameters[0]] = true
        when ROUTE_SWITCH_OFF then $game_switches[command.parameters[0]] = false
        when ROUTE_SCRIPT then route_script(command.parameters[0])
        end
      end
      nil
    end

    # Reports that the character moves no route, so the event waits for none.
    #
    # @return [Boolean] False.
    def move_route_forcing
      false
    end

    # Runs a move route's script on the stand-in, as the game runs it on the character.
    #
    # @param script [String] The script.
    def route_script(script)
      instance_eval(script)
    rescue StandardError, ScriptError => e
      MGQ_MpStoryReplay.log_once([:route, script], "a move route's script failed on a stand-in in #{@replay.site}: #{e.class}: #{e.message}")
    end

    # Leaves out every other call: a move, a look, a sound.
    #
    # @param _name [Symbol] The method.
    # @param _args [Array] Its arguments.
    # @return [nil] Nothing.
    def method_missing(_name, *_args)
      nil
    end

    # Answers every method, as the character would.
    #
    # @param _name [Symbol] The method.
    # @param _include_private [Boolean] Whether private methods count.
    # @return [Boolean] True.
    def respond_to_missing?(_name, _include_private = false)
      true
    end
  end

  # A stand-in for the player while the replay runs: a character that is never moved, whose state is
  # read from the record.
  class Player < Character
    PLAYER_READS.each do |name|
      define_method(name) { @replay.flag("player.#{name}") { @real.send(name) } }
    end

    # Reads the vehicle the player is in, the record holding its place among the map's vehicles.
    #
    # @return [Game_Vehicle, nil] The vehicle, nil on foot.
    def vehicle
      index = @replay.input("player.vehicle") { @real.vehicle ? @replay.real_map.vehicles.index(@real.vehicle) : -1 }
      index && index >= 0 ? $game_map.vehicles[index] : nil
    end

    # Notes where the event sends the player, the event's place (Replay#moved_to); the receiver stays.
    #
    # @param map_id [Integer] The map.
    # @param x [Integer] The place's x.
    # @param y [Integer] The place's y.
    # @param _direction [Integer] Where the player faces.
    def reserve_transfer(map_id, x, y, _direction = 0)
      @replay.moved_to(map_id, x, y)
    end

    # Reports that no transfer is reserved, so the event waits for none.
    #
    # @return [Boolean] False.
    def transfer?
      false
    end

    # Reports that the player stands still.
    #
    # @return [Boolean] False.
    def moving?
      false
    end

    # The followers, which never move.
    #
    # @return [Followers] The followers.
    def followers
      @followers ||= Followers.new
    end
  end

  # A stand-in for the followers while the replay runs: they never move and count as gathered.
  class Followers
    # Reports the followers gathered, so the event waits for nothing.
    #
    # @return [Boolean] True.
    def gather?
      true
    end

    # Leaves out every other call.
    #
    # @param _name [Symbol] The method.
    # @param _args [Array] Its arguments.
    # @return [nil] Nothing.
    def method_missing(_name, *_args)
      nil
    end

    # Answers every method.
    #
    # @param _name [Symbol] The method.
    # @param _include_private [Boolean] Whether private methods count.
    # @return [Boolean] True.
    def respond_to_missing?(_name, _include_private = false)
      true
    end
  end

  # A stand-in for the timer while the replay runs: it is never started or stopped, and its reads
  # come from the record.
  class Timer
    # Makes the stand-in.
    #
    # @param replay [Replay] The replay.
    # @param real [Game_Timer] The receiver's own timer, read without a record.
    def initialize(replay, real)
      @replay = replay
      @real = real
    end

    # Reads the timer's seconds from the record.
    #
    # @return [Integer] The seconds.
    def sec
      @replay.input("timer.sec") { @real.sec }
    end

    # Reads from the record whether the timer runs.
    #
    # @return [Boolean] Whether it does.
    def working?
      @replay.flag("timer.working?") { @real.working? }
    end

    # Leaves out every other call.
    #
    # @param _name [Symbol] The method.
    # @param _args [Array] Its arguments.
    # @return [nil] Nothing.
    def method_missing(_name, *_args)
      nil
    end

    # Answers every method.
    #
    # @param _name [Symbol] The method.
    # @param _include_private [Boolean] Whether private methods count.
    # @return [Boolean] True.
    def respond_to_missing?(_name, _include_private = false)
      true
    end
  end

  # A stand-in for the map while the replay runs: it is the event's map, shows nothing new, has no
  # events of the receiver's to touch, and hands the rest to the receiver's own map.
  class Map
    # Makes the stand-in.
    #
    # @param replay [Replay] The replay.
    # @param real [Game_Map] The receiver's own map.
    def initialize(replay, real)
      @replay = replay
      @real = real
    end

    # The map the run ran on.
    #
    # @return [Integer] Its id.
    def map_id
      @replay.map_id
    end

    # The replay's scratch screen.
    #
    # @return [Game_Screen] The screen.
    def screen
      @replay.screen
    end

    # No events: the run's map is not the receiver's to move.
    #
    # @return [Hash] None.
    def events
      {}
    end

    MAP_CLOSED.each { |name| define_method(name) { |*_args| nil } }

    MAP_READS.each do |name|
      define_method(name) { @replay.flag("map.#{name}") { @real.send(name) } }
    end

    # Hands any other call to the receiver's own map.
    #
    # @param name [Symbol] The method.
    # @param args [Array] Its arguments.
    # @return [Object] What it returns.
    def method_missing(name, *args, &block)
      @real.send(name, *args, &block)
    end

    # Tells whether the receiver's own map answers a method.
    #
    # @param name [Symbol] The method.
    # @param include_private [Boolean] Whether private methods count.
    # @return [Boolean] Whether it does.
    def respond_to_missing?(name, include_private = false)
      @real.respond_to?(name, include_private)
    end
  end

  # A replay's time and garbage collections by part, each summed over its runs and steps, for its log
  # line.
  #
  # A collection is charged to whichever part triggers it, often one after the part that allocated,
  # so the line names the collections next to each part's time.
  class Cost
    # The parts the replay's whole time is made of: the snapshot of the holdings with the note of
    # what the receiver holds, the run, the commit and the rollback.
    PARTS = [:snapshot, :run, :commit, :rollback].freeze

    # Starts with no time spent.
    def initialize
      @seconds = Hash.new(0.0)
      @collections = Hash.new(0)
    end

    # Runs a block and adds its time and garbage collections to a part.
    #
    # @param part [Symbol] One of PARTS.
    # @return [Object] What the block returns.
    def measure(part)
      began = Time.now
      collections = GC.count
      yield
    ensure
      @seconds[part] += Time.now - began
      @collections[part] += GC.count - collections
    end

    # The replay's whole time, every part's.
    #
    # @return [Float] The time in milliseconds.
    def total_ms
      PARTS.inject(0.0) { |sum, part| sum + @seconds[part] } * 1000
    end

    # Names each part's time and collections, such as "snapshot 22.4 ms/0 gc, run 30.2 ms/0 gc,
    # commit 1.3 ms/0 gc, rollback 0.0 ms/0 gc".
    #
    # @return [String] The parts.
    def to_s
      PARTS.map { |part| format("%s %.1f ms/%d gc", part, @seconds[part] * 1000, @collections[part]) }.join(", ")
    end
  end

  # The receiver's holdings as a run of a replay began: the party, the actors, the library and the
  # map's vehicles, dumped in one piece as a save writes them, so what they share stays shared. The
  # run changes the receiver's own objects; a run that is not kept is undone from the dump.
  class Snapshot
    # Dumps the receiver's holdings.
    def initialize
      @roots = Snapshot.real
      @dump = Marshal.dump(@roots)
    end

    # The receiver's holdings.
    #
    # @return [Array] The party, the actors, the library and the map's vehicles.
    def self.real
      [$game_party, $game_actors, $game_library, $game_map ? $game_map.vehicles : nil]
    end

    # Reports whether the holdings differ from the dump.
    #
    # @return [Boolean] Whether they do; true for holdings that cannot be dumped.
    def changed?
      Marshal.dump(Snapshot.real) != @dump
    rescue StandardError
      true
    end

    # Puts the holdings back as dumped, the way a save loads them: the party, the actors and the
    # library each take every field of their copy, and each vehicle its copy's, so the map's sprites
    # keep their vehicles.
    #
    # The objects within get the copy's identities, which keeps every object they share one object;
    # so the game's cache of who wears each unique item (CacheUniq) is emptied.
    def restore
      copy = Marshal.load(@dump)
      $game_party, $game_actors, $game_library = @roots[0, 3]
      @roots[0, 3].each_with_index { |root, index| Snapshot.fill(root, copy[index]) }
      Array(@roots[3]).each_with_index { |vehicle, index| Snapshot.fill(vehicle, copy[3][index]) }
      CacheUniq.init if defined?(CacheUniq)
    end

    # Gives an object every field of its copy and drops the fields its copy lacks.
    #
    # @param real [Object, nil] The object, nil for none.
    # @param copy [Object, nil] Its copy.
    def self.fill(real, copy)
      return unless real && copy

      (real.instance_variables - copy.instance_variables).each { |name| real.send(:remove_instance_variable, name) }
      copy.instance_variables.each { |name| real.instance_variable_set(name, copy.instance_variable_get(name)) }
    end
  end

  # The receiver's interpreter for a replay: the game's own, without the mod's hooks, bound to the
  # run's map and event, with every common event it calls bound the same way.
  class Interpreter < ::Game_Interpreter
    # The interpreter class a script names, so a common event a script starts is replayed too.
    Game_Interpreter = self

    # Gives every hooked method of the game's interpreter that this class does not define the
    # game's own body, without the mod's hooks; a hook registered later is covered at the next replay.
    def self.unhook
      own = instance_methods(false) + private_instance_methods(false)
      MGQ_MpHooks.hooked(::Game_Interpreter).each do |name|
        next if own.include?(name)

        plain = MGQ_MpHooks.plain(::Game_Interpreter, name)
        define_method(name) { |*args, &block| send(plain, *args, &block) }
      end
    end

    # Leaves out the command codes and script functions the DLL names as the presentation or the
    # opener's play alone (CLOSED_TOPIC), but those this class answers with a body of its own, once
    # before the first replay unhooks the interpreter.
    #
    # @return [Boolean] Whether they are left out; false while the DLL names none.
    def self.close
      return true if @closed

      closed = MGQ_Multiplayer::Bridge.call(CLOSED_TOPIC)
      return false unless closed.is_a?(Hash)

      own = instance_methods(false) + private_instance_methods(false)
      closed["codes"].each { |code| define_method("command_#{code}") {} unless own.include?(:"command_#{code}") }
      closed["functions"].each { |name| define_method(name) { |*_args| nil } unless own.include?(name.to_sym) }
      @closed = true
    end

    # Reads the party's unlock level as open, see OPEN_LOCK.
    #
    # @return [Integer] OPEN_LOCK.
    def unlock_level
      OPEN_LOCK
    end
    BOARDINGS.each { |name, type| define_method(name) { @replay.board(type) } }

    # Sends the player as the game does, to the player's stand-in, which notes the place.
    #
    # @param map_id [Integer] The map.
    # @param x [Integer] The place's x.
    # @param y [Integer] The place's y.
    def forced_transfer(map_id, x, y)
      game(:forced_transfer, map_id, x, y)
    end

    # Leaves the vehicle the event boarded the player on where it stands, which the receiver never
    # boarded.
    def forced_get_off_vehicle
      @replay.board(nil)
    end

    # Sends the player as the game does, to the player's stand-in, which notes the event's place; the
    # fade of the receiver's own next transfer stays theirs.
    def command_201
      fade = $game_temp.instance_variable_get(:@fade_type)
      game(:command_201)
    ensure
      $game_temp.instance_variable_set(:@fade_type, fade)
    end

    # Sets a vehicle's place as the game does, refreshed against the receiver's own map and player,
    # so a vehicle on their map stands where it is set and one they drive stays with them.
    def command_202
      @replay.on_real_map { game(:command_202) }
    end

    # Makes an interpreter of a replay.
    #
    # @param depth [Integer] How deep it is called.
    # @param replay [Replay] The replay, the one running for an interpreter a script makes.
    def initialize(depth = 0, replay = MGQ_MpStoryReplay.current)
      @replay = replay
      super(depth)
    end

    # Runs the game's own body of one of its interpreter's methods, without the mod's hooks.
    #
    # @param name [Symbol] The method.
    # @param args [Array] Its arguments.
    # @return [Object] What it returns.
    def game(name, *args)
      plain = MGQ_MpHooks.plain(::Game_Interpreter, name)
      plain == name ? ::Game_Interpreter.instance_method(name).bind(self).call(*args) : send(plain, *args)
    end

    # Sets up a list as the game does, bound to the run's map.
    #
    # @param list [Array<RPG::EventCommand>] The commands.
    # @param event_id [Integer] The event, 0 for none.
    def setup(list, event_id = 0)
      game(:setup, list, event_id)
      @map_id = @replay.map_id
      @replay_site = @replay.site_of(list)
    end

    # Reports the run's map as the one the event started on.
    #
    # @return [Boolean] True.
    def same_map?
      true
    end

    # Runs the command at the interpreter's place as the game does, naming the place its inputs
    # belong to.
    def execute_command
      @replay.at(@replay_site, @list, @index, self) { game(:execute_command) }
    end

    # Tells the place of the command the interpreter stands at: the Show Choices a text set up while
    # the text waits for its answer.
    #
    # @return [Integer] The place.
    def place
      @index
    end

    # Calls a common event, bound to the run's map and event like its caller.
    def command_117
      common_event = $data_common_events[@params[0]]
      return unless common_event

      child = self.class.new(@depth + 1, @replay)
      child.setup(common_event.list, @event_id)
      child.run
    end

    # Reads a key press from the record, and the checks the replay follows the opener through: what
    # the party holds and the event's own self switches, so the receiver gets what the opener got. A
    # check of what the party holds that the record lacks passes, so a replay never waits on what
    # the receiver holds, but in a silent replay, which waits for nothing and runs for a key item
    # the bag lacks, it reads the receiver's own. A self switch of the run's step reads the
    # receiver's own, which tells whether they took the step already. Any other branch as the game
    # does, noting a check whether a companion is in the party, which a waiting run waits on.
    def command_111
      kind = BRANCH_INPUTS[@params[0]]
      unless kind
        @replay.read_own_actor(@params[1]) if @params[0] == ACTOR_BRANCH && @params[2] == IN_PARTY
        return game(:command_111)
      end

      own = own_branch
      opener = @replay.flag(kind) { (HOLDING_BRANCHES.include?(@params[0]) && !@replay.silent?) || own }
      @branch[@indent] = step_switch? ? own : opener
      command_skip unless @branch[@indent]
    end

    # Skips a branch's commands as the game does, unless the replay only reads the branch's result.
    def command_skip
      game(:command_skip) unless @deciding
    end

    # Reads what the party holds as the opener's record holds it, and any other game data as the
    # game does; a count the record lacks is the receiver's own.
    #
    # @param type [Integer] The kind of game data.
    # @param param1 [Integer] Its first parameter.
    # @param param2 [Integer] Its second parameter.
    # @return [Numeric] The value.
    def game_data_operand(type, param1, param2)
      own = game(:game_data_operand, type, param1, param2)
      MGQ_MpStoryReplay.holding_read?(type, param1) ? @replay.input("holding") { own } : own
    end

    # Reads the map at a place from the record, or from the receiver's own map without one.
    def command_285
      value = @replay.input("location") do
        game(:command_285)
        $game_variables[@params[0]]
      end
      $game_variables[@params[0]] = value
    end

    # Takes a battle's outcome from the record, a win without one: no battle opens.
    def command_301
      @branch[@indent] = @replay.input("battle") { 0 }
    end

    # Runs a script, in this class's scope, so an interpreter the script makes replays too.
    def command_355
      script = @list[@index].parameters[0] + "\n"
      while next_event_code == 655
        @index += 1
        script += @list[@index].parameters[0] + "\n"
      end
      eval(script, binding, "story replay #{@replay_site}", 0)
    end

    # Plays a novel scene's common event as a common event the event calls, without the scene.
    #
    # @param event_id [Integer] The common event.
    def call_novel_scene(event_id)
      common_event = $data_common_events[event_id]
      return unless common_event

      child = self.class.new(@depth + 1, @replay)
      child.setup(common_event.list, 0)
      child.run
    end

    # Reads the keys the opener pressed from the record, none without one.
    #
    # @param _duration [Integer] How many frames the game reads keys for.
    def input_keys(_duration)
      keys = []
      while (index = @replay.input("keys") { -1 }) >= 0
        keys << KEY_SYMBOLS[index]
      end
      $game_temp.keys_stack = keys
    end

    # Draws a random number from the record, or as the game does without one.
    #
    # @param args [Array] The game's arguments of rand.
    # @return [Numeric] The number.
    def rand(*args)
      @replay.input("rand") { game(:rand, *args) }
    end

    # The replay's character of a parameter: the player, or the stand-in of an event of the run's map.
    #
    # @param param [Integer] -1 for the player, 0 for the bound event, else an event's id.
    # @return [Character, nil] The character, nil in battle.
    def get_character(param)
      return nil if $game_party.in_battle

      param < 0 ? $game_player : @replay.character(param > 0 ? param : @event_id)
    end

    # The replay's scratch screen.
    #
    # @return [Game_Screen] The screen.
    def screen
      @replay.screen
    end

    # Waits no frame: waits are the opener's presentation.
    #
    # @param _duration [Integer] The frames.
    def wait(_duration)
    end

    private

    # Finds the receiver's own result of the conditional branch running now, as the game finds it.
    #
    # @return [Boolean] The result.
    def own_branch
      @deciding = true
      game(:command_111)
      @branch[@indent]
    ensure
      @deciding = false
    end

    # Tells whether the conditional branch running now checks a self switch of the run's step.
    #
    # @return [Boolean] Whether it does.
    def step_switch?
      @params[0] == 2 && @event_id > 0 && @replay.step_key?(2, [@map_id, @event_id, @params[1]])
    end
  end

  # One replay: its run's binding, its view and record, and where it stands.
  class Replay
    # The run's site.
    attr_reader :site

    # The map the run ran on.
    attr_reader :map_id

    # The event the run ran for, 0 for a common event.
    attr_reader :event_id

    # :running, :asking, :done or :failed.
    attr_reader :state

    # The choice the receiver is asked while :asking: "at", "labels", "values", "cancel" and
    # "lines", see ask.
    attr_reader :question

    # Every write the replay made, each [kind, key, value, viewed]: viewed for a world or work key,
    # which the view took and dropped.
    attr_reader :writes

    # The medals the replay gained, whose popup the notice takes over.
    attr_reader :medals

    # The receiver's own keys the replay read, each name with its value as the tracks write them,
    # such as {"s2045" => "0"}.
    attr_reader :reads

    # The view.
    attr_reader :view

    # The scratch screen.
    attr_reader :screen

    # The receiver's own map, which the replay's stand-in hides.
    attr_reader :real_map

    # What the receiver held as the replay's last run began, as the :holdings block reads it; nil
    # without one.
    attr_reader :had

    # Binds a run.
    #
    # @param entry [Hash] The run, see MGQ_MpStoryReplay.play.
    # @param options [Hash] The view's test, the own writes' block, the page, the commit's measure,
    #   the holdings' block and the opener's whole record, see MGQ_MpStoryReplay.play.
    def initialize(entry, options)
      site = entry["site"]
      @site = options[:page] && site[0] == "map" ? site[0, 3] + [options[:page]] : site
      @inputs = entry["inputs"] || []
      @opener = Record.new(options[:recorded] || @inputs)
      @start = entry["start"]
      @test = options[:view] || method(:kept_key?)
      @keys = {}
      Array(entry["keys"]).each { |kind, key, _value| @keys[[kind, key]] = true }
      @own_write = options[:own_write]
      @around_commit = options[:around_commit]
      @holdings = options[:holdings]
      @only = options[:only] ? Hash[options[:only].map { |id, sign| [id.to_i, sign.to_i] }] : nil
      @drawn = []
      @answers = Record.new([])
      @held = []
      @commands = 0
      @cost = Cost.new
      @committed = false
      @state = :running
      @list = bind(entry)
    end

    # Starts the replay.
    #
    # @return [Replay, nil] The replay, nil for a run whose list the game does not have or whose
    #   holdings cannot be copied.
    def start
      return MGQ_MpStoryReplay.refuse("no list to replay at #{@site}") unless @list

      Interpreter.unhook
      return MGQ_MpStoryReplay.refuse("the holdings could not be copied for #{@site}") unless begin_run

      step
    end

    # Reports whether the replay kept what it did: it finished and reached its step.
    #
    # @return [Boolean] Whether it did.
    def committed?
      @committed
    end

    # Answers the question the replay waits on, and runs the replay again from its start, which
    # takes the answer at its question.
    #
    # @param value [Object] The answer, one of the question's "values".
    # @return [Replay] The replay.
    def answer(value)
      return self unless @state == :asking

      at = @question["at"]
      opener = @opener.take(at, "choice")
      @answers.push(at, "choice", [value, opener.nil? || opener.to_s != value.to_s])
      @question = nil
      MGQ_MpStoryReplay.log("restarted #{@site} with the player's answer #{value} at #{at}")
      return step if begin_run

      @state = :failed
      self
    end

    # Notes a companion whose place in the receiver's party the replay checked, which a waiting run
    # waits on.
    #
    # @param id [Integer] The companion.
    def read_own_actor(id)
      @actors_read << id unless @actors_read.include?(id)
    end

    # Lists the companions whose place in the receiver's party the replay checked, see read_own_actor.
    #
    # @return [Array<Integer>] Their ids.
    def actors_read
      @actors_read
    end

    # Notes a companion whose join the world holds back (MGQ_MpWorldCatchup.hold_join?): they join
    # the party, so the event sees what it waits for and runs to its end, and leave it again before
    # the replay keeps its changes. The note outlasts a run that is undone, so the next run asks
    # the DLL no more.
    #
    # @param main [Integer] The companion's main persona.
    def hold_back(main)
      @held << main unless @held.include?(main)
    end

    # Reports whether the replay noted a companion as held back, see hold_back.
    #
    # @param main [Integer] The companion's main persona.
    # @return [Boolean] Whether it did.
    def held_back?(main)
      @held.include?(main)
    end

    # Reports whether the receiver answered a question of the replay otherwise than the opener did,
    # or one the opener's record lacks, so the replay goes the receiver's own way.
    #
    # @return [Boolean] Whether they did.
    def own_way?
      @own_way
    end

    # Reports whether the replay keeps only some key items, which plays silently.
    #
    # @return [Boolean] Whether it does.
    def silent?
      !@only.nil?
    end

    # Reports whether the replay ended.
    #
    # @return [Boolean] Whether it is done or failed.
    def over?
      @state == :done || @state == :failed
    end

    # Reads an input: the record's value of the command running now, else the receiver's own, which
    # a later run of the replay takes as it was (see drawn).
    #
    # @param kind [String] What is read, see MGQ_MpStoryReplay.input_at.
    # @yieldreturn [Object] The receiver's own value.
    # @return [Object] The value.
    def input(kind)
      at = at_now
      value = @record.take(at, kind)
      value.nil? ? drawn(at, kind, yield) : value
    end

    # Reads a yes or no input, which the record holds as 1 or 0.
    #
    # @param kind [String] What is read, see MGQ_MpStoryReplay.input_at.
    # @yieldreturn [Boolean] The receiver's own answer.
    # @return [Boolean] The answer.
    def flag(kind)
      at = at_now
      value = @record.take(at, kind)
      value = drawn(at, kind, yield ? 1 : 0) if value.nil?
      value != 0
    end

    # Names the command running now, the deepest one.
    #
    # @return [Array] The command, see MGQ_MpStoryReplay.input_at.
    def at_now
      site, list, index = @places.last || [@site, @list, 0]
      MGQ_MpStoryReplay.input_at(site, list, index)
    end

    # Names the input the message waits for: the Show Choices, Input Number or Select Key Item the
    # deepest command running stands at, which a text sets up after its lines, or the script
    # command of an extended choice.
    #
    # @return [Array] The command, see MGQ_MpStoryReplay.choice_at.
    def message_now
      site, list, index, interpreter = @places.last || [@site, @list, 0, nil]
      MGQ_MpStoryReplay.choice_at(site, list, interpreter ? interpreter.place : index)
    end

    # Runs a command, its inputs named by its place, and stops the step once it ran past its time
    # limit, or once a replay that keeps only some key items moved each of them.
    #
    # @param site [Array] The command's list.
    # @param list [Array<RPG::EventCommand>] The list's commands.
    # @param index [Integer] Its place.
    # @param interpreter [Interpreter] The interpreter that runs it.
    # @yield Runs the command.
    def at(site, list, index, interpreter)
      @commands += 1
      raise ItemsMoved if @only && items_moved?
      raise TimeUp, "it ran #{@limit} s without ending, at #{site} place #{index}" if @commands % CLOCK_COMMANDS == 0 && Time.now > @deadline

      @places.push([site, list, index, interpreter])
      begin
        yield
      ensure
        @places.pop
      end
    end

    # Names a list for the record: the run's own, or the common event it is.
    #
    # @param list [Array] The commands.
    # @return [Array] Such as ["map", 215, 23, 1] or ["ce", 129]; ["list"] for a list of no site.
    def site_of(list)
      return @site if list.equal?(@list)

      common = Mod_Framework::UI::Game.common_event_of(list)
      common ? ["ce", common] : ["list"]
    end

    # The stand-in of an event of the run's map.
    #
    # @param id [Integer] The event.
    # @return [Character] The stand-in.
    def character(id)
      real = @real_map && @real_map.map_id == @map_id ? @real_map.events[id] : nil
      Character.new(self, "event#{id}", real, id)
    end

    # Reads a key: a world or work key from the view, any other as the replay staged it over the
    # receiver's own object, noting what it read of the receiver's own.
    #
    # @param kind [Integer] 0 for a switch, 1 for a variable, 2 for a self switch.
    # @param key [Integer, Array] The key.
    # @yieldreturn [Object] The value of the object the stand-in holds.
    # @return [Object] The value.
    def read(kind, key)
      return @view.read(kind, key) { yield } if @view.holds?(kind, key)
      return @own[[kind, key]] if @own.key?([kind, key])
      return false if kind == 2 && @reset.include?(key[0])

      value = yield
      @reads[[kind, kind == 2 ? key.dup : key]] = MGQ_MpStoryKeys.plain_of(kind, value) unless @made[kind]
      value
    end

    # Writes a key: a world or work key to the view, any other to the replay's staged writes, which
    # it keeps in order once it is committed.
    #
    # @param kind [Integer] 0 for a switch, 1 for a variable, 2 for a self switch.
    # @param key [Integer, Array] The key.
    # @param value [Object] The value.
    # @yield Writes the key into an object the replay made anew.
    def write(kind, key, value)
      key = key.dup if kind == 2
      viewed = @view.write(kind, key, value)
      unless viewed
        @made[kind] ? yield : @own[[kind, key]] = value
        @journal << [:write, kind, key, value]
      end
      @writes << [kind, key, value, viewed]
    end

    # Tells whether a key is one of the run's step.
    #
    # @param kind [Integer] 0 for a switch, 1 for a variable, 2 for a self switch.
    # @param key [Integer, Array] The key.
    # @return [Boolean] Whether it is.
    def step_key?(kind, key)
      @keys.key?([kind, key])
    end

    # Tells how much of a change of what the receiver holds the replay makes, and notes what it
    # gained: all of a gain, and of a loss only what the replay itself gained of the same thing, but
    # all of a loss of a found item (MGQ_MpStoryKeys.found_item?), which an event used up for every
    # player who holds it (user decision 2026-11-04).
    #
    # A story reset clears the opener's own items and uses none up, so a receiver ahead of the
    # opener keeps the route's key items it takes.
    #
    # @param what [Object] What changes: :gold, or the item.
    # @param amount [Integer] The change, below 0 for a loss.
    # @return [Integer] The change to make.
    def kept_change(what, amount)
      return amount if @applying
      return only_change(what, amount) if @only

      gained = @gained[what].to_i
      change = amount >= 0 || used_up?(what) ? amount : -[-amount, gained].min
      @gained[what] = gained + change
      change
    end

    # Tells how much of a change a replay that keeps only some key items makes while it runs: the
    # first change of one of those items the way it is kept (a gain or a loss), and nothing else.
    #
    # @param what [Object] What changes: :gold, or the item.
    # @param amount [Integer] The change, below 0 for a loss.
    # @return [Integer] The change to make.
    def only_change(what, amount)
      sign = defined?(RPG::Item) && what.is_a?(RPG::Item) ? @only[what.id] : nil
      change = sign && amount * sign > 0 && @gained[what].to_i == 0 ? amount : 0
      @gained[what] = @gained[what].to_i + change
      change
    end

    # Lists the found items the replay's last run gave or used up (MGQ_MpStoryKeys.found_item?), those
    # keep_only_items kept for a replay that keeps only some, which the DLL keeps for the bag check.
    #
    # @return [Array<Array>] Each [item id, change].
    def found
      return [] unless defined?(MGQ_MpStoryKeys)

      @gained.select { |what, change| change != 0 && MGQ_MpStoryKeys.found_item?(what) }.map { |item, change| [item.id, change] }
    end

    # Reports whether a loss of what the receiver holds uses it up for every player: a found item
    # lost outside every list of a story reset (MGQ_MpStoryKeys.reset_list?).
    #
    # @param what [Object] What changes: :gold, or the item.
    # @return [Boolean] Whether it does.
    def used_up?(what)
      return false unless defined?(MGQ_MpStoryKeys) && MGQ_MpStoryKeys.found_item?(what)

      @places.none? { |_site, list, _index, _interpreter| MGQ_MpStoryKeys.reset_list?(list) }
    end

    # Resets the self switches of maps, the view's at once and the receiver's own once committed.
    #
    # @param map_ids [Array<Integer>] The maps.
    def reset_maps(map_ids)
      @view.reset_maps(map_ids)
      @own.keys.each { |kind, key| @own.delete([kind, key]) if kind == 2 && map_ids.include?(key[0]) }
      @made[2] ? @made[2].delete(map_ids) : @reset.concat(map_ids)
      @journal << [:reset, 2, map_ids.dup, nil]
    end

    # Notes the place the event sent the player to, and takes the vehicle it boarded them on there,
    # as the game's transfer takes the vehicle the player drives along.
    #
    # @param map_id [Integer] The map.
    # @param x [Integer] The place's x.
    # @param y [Integer] The place's y.
    def moved_to(map_id, x, y)
      @place = [map_id, x, y]
      park(@boarded) if @boarded
    end

    # Parks a vehicle where the event boards the player on it, the place the event sent them to, else
    # where the opener stood on the run's map, as the game's forced_get_on_vehicle does, and leaves
    # the boarding out; nil notes that the player got off, which leaves the vehicle where it stands.
    #
    # @param type [Symbol, nil] The vehicle's type, nil for none.
    def board(type)
      @boarded = nil
      vehicle = type ? @real_map.vehicle(type) : nil
      return unless vehicle

      @place ||= [$game_map.map_id, $game_player.x, $game_player.y]
      park(vehicle)
      @boarded = vehicle
    end

    # Runs a block with the receiver's own map and player in place of the stand-ins, so a vehicle
    # set there refreshes as the game refreshes it.
    #
    # @yield The block.
    # @return [Object] What it returns.
    def on_real_map
      stand_ins = [$game_map, $game_player]
      $game_map, $game_player = @real_map, @real_player
      yield
    ensure
      $game_map, $game_player = stand_ins
    end

    private

    # Sets a vehicle's place to the event's place.
    #
    # @param vehicle [Game_Vehicle] The vehicle.
    def park(vehicle)
      on_real_map { vehicle.set_location(*@place) }
    end

    # Begins a run of the replay from its start: dumps the receiver's holdings for an undo, notes
    # what they hold and their party's order, and starts the record, the view, what the run noted
    # and the interpreter anew. The record holds the opener's inputs, then every input an earlier run
    # read of the receiver's own, so a run after an answer goes the earlier run's way up to the
    # question, which takes the answer.
    #
    # @return [Boolean] Whether it began; false when the holdings cannot be dumped.
    def begin_run
      @snapshot = @cost.measure(:snapshot) do
        @had = @holdings ? @holdings.call : nil
        snapshot
      end
      return false unless @snapshot

      @party_order = $game_party.actors.to_a
      @record = Record.new(@inputs + @drawn)
      @view = View.new(start_values(@start), @test)
      @writes = []
      @medals = []
      @reads = {}
      @places = []
      @own = {}
      @journal = []
      @made = []
      @reset = []
      @gained = {}
      @actors_read = []
      @silent_answers = {}
      @place = nil
      @boarded = nil
      @own_way = false
      @keeping = false
      @screen = Game_Screen.new
      @message = Game_Message.new
      @interpreter = Interpreter.new(0, self)
      @interpreter.setup(@list, @event_id)
      true
    end

    # Dumps the receiver's holdings, see Snapshot.
    #
    # @return [Snapshot, nil] The snapshot, nil when they cannot be dumped.
    def snapshot
      Snapshot.new
    rescue => e
      MGQ_MpStoryReplay.log("copying the holdings for #{@site} failed: #{e.class}: #{e.message}")
      nil
    end

    # Notes an input the record lacks as the receiver's own value gave it, which a later run takes
    # after the record's.
    #
    # @param at [Array] The command, see MGQ_MpStoryReplay.input_at.
    # @param kind [String] What it read.
    # @param value [Object] The value, a yes or no as 1 or 0.
    # @return [Object] The value.
    def drawn(at, kind, value)
      @drawn << [at, 0, kind, value] unless value.nil?
      value
    end

    # Takes the receiver's answer to a choice from the answers they gave, and goes their own way
    # from there when it differs from the opener's.
    #
    # @param at [Array] The choice, see MGQ_MpStoryReplay.choice_at.
    # @return [Object, nil] The answer, nil for none given.
    def answered(at)
      value, own_way = @answers.take(at, "choice")
      @own_way ||= own_way == true
      value
    end

    # Undoes what the run changed of the receiver's holdings.
    #
    # @return [String] What it did, for the log.
    def roll_back
      @cost.measure(:rollback) do
        next "nothing to roll back" unless @snapshot.changed?

        @snapshot.restore
        "rolled back"
      end
    rescue => e
      MGQ_MpStoryReplay.log("rolling back the holdings of #{@site} FAILED: #{e.class}: #{e.message}")
      "its roll back failed"
    end

    # Reports whether the replay finished and wrote one of its step's keys, finished a run that names
    # none, or finished after the receiver answered a question other than the opener, whose own way
    # it is done with; a replay that keeps only some key items, whether it finished and changed one.
    #
    # @return [Boolean] Whether it did.
    def reached?
      return @state == :done && @gained.values.any? { |change| change != 0 } if @only

      @state == :done && (@keys.empty? || @own_way || @writes.any? { |kind, key, _value, _viewed| step_key?(kind, key) })
    end

    # Keeps what the replay did: the companions held back taken out of the party, then its own keys'
    # writes in order, while it still counts as running, so no run of the player's notes them.
    def commit
      MGQ_MpStoryReplay.current = self
      keep = lambda { keep_changes }
      @around_commit ? @around_commit.call(self, keep) : keep.call
      @committed = true
    ensure
      MGQ_MpStoryReplay.current = nil
    end

    # Takes the companions held back out of the party and applies the own keys' changes to the
    # receiver's objects.
    def keep_changes
      return keep_only_items if @only

      take_back_held
      @keeping = true
      @journal.each { |change| keep_change(*change) }
      $game_map.need_refresh = true unless @writes.empty?
    end

    # Keeps of a replay that keeps only some key items those items alone: the receiver's holdings go
    # back as the run began, so no experience, companion, skill, gold or other item stays, and none
    # of its key writes is kept; then each item comes or goes as the run moved it, a gain only while
    # the bag lacks the item and a loss only while it holds it, so a replay that came meanwhile
    # counts. The changes made are what found tells the DLL.
    def keep_only_items
      @keeping = true
      moved = @gained.select { |_item, change| change != 0 }
      @snapshot.restore
      @medals.clear
      @gained = {}
      @applying = true
      moved.each do |item, change|
        held = $game_party.item_number(item)
        made = change > 0 ? (held > 0 ? 0 : change) : -[held, -change].min
        next if made == 0

        $game_party.gain_item(item, made)
        @gained[item] = made
      end
      $game_map.need_refresh = true unless @gained.empty?
    ensure
      @applying = false
    end

    # Takes the companions held back (hold_back) out of the party, and puts back in their places the
    # members the run benched to make room, while one of them still stood in the party.
    def take_back_held
      return if @held.empty?

      party = $game_party
      joined = @held.any? { |main| party.exist_party_actor_id?(main) }
      @held.each { |main| party.remove_actor(main) }
      return unless joined

      @party_order.each_with_index do |id, place|
        party.actors.set(party.actors.to_a.insert(place, id)) if party.exist_stand_actor_id?(id)
      end
    end

    # Applies one change of the receiver's own keys.
    #
    # @param what [Symbol] :write a key, :reset maps' self switches, or :made an object anew.
    # @param kind [Integer] The keys' kind.
    # @param key [Object] The key, the maps, or the new object.
    # @param value [Object] The value written.
    def keep_change(what, kind, key, value)
      case what
      when :write
        own_keys(kind)[key] = value
        @own_write.call(kind, key, value) if @own_write
      when :reset then own_keys(kind).delete(key)
      when :made
        case kind
        when 0 then $game_switches = key
        when 1 then $game_variables = key
        else $game_self_switches = key
        end
      end
    end

    # The receiver's object of keys of a kind.
    #
    # @param kind [Integer] The kind.
    # @return [Object] The object.
    def own_keys(kind)
      [$game_switches, $game_variables, $game_self_switches][kind]
    end

    # Takes an object of keys the event made anew in place of the receiver's own: it is the
    # replay's until committed, and the view and the staged writes of its kind are dropped.
    #
    # @param kind [Integer] The kind.
    # @param object [Object] The new object.
    def made(kind, object)
      @made[kind] = object
      @view.drop(kind)
      @own.keys.each { |found, key| @own.delete([found, key]) if found == kind }
      @reset.clear if kind == 2
      @journal << [:made, kind, object, nil]
    end

    # Reads the run's start values.
    #
    # @param start [Array<Array>, nil] Each key's kind, key and value, see StoryPlain in the DLL.
    # @return [Hash] The values by [kind, key].
    def start_values(start)
      values = {}
      Array(start).each { |kind, key, value| values[[kind, key]] = MGQ_MpStoryKeys.game_value(kind, value) if kind.is_a?(Integer) && kind < 3 }
      values
    end

    # Tells whether a key is one the open world keeps, the view's test without one given.
    #
    # @param kind [Integer] The key's kind.
    # @param key [Integer, Array] The key.
    # @return [Boolean] Whether it is.
    def kept_key?(kind, key)
      MGQ_MpStoryKeys.class_of(kind, key) & MGQ_MpStoryKeys::KEPT != 0
    end

    # Finds the run's list and binds its map and event.
    #
    # @param entry [Hash] The run.
    # @return [Array, nil] The commands, nil for a site the game does not have.
    def bind(entry)
      case @site[0]
      when "map"
        @map_id = @site[1]
        @event_id = @site[2]
      when "ce"
        @map_id = (entry["map"] || $game_map.map_id).to_i
        @event_id = 0
      end
      MGQ_MpStoryReplay.list_at(@site)
    end

    # Runs the replay's fiber with every stand-in in place, until it ends or asks, commits it once
    # it finished and reached its step, and undoes its run of the receiver's holdings otherwise: a
    # run that missed its step, failed, or asks the receiver, which runs again once answered. Logs
    # what the replay cost once it ended, every run of it, split by part (see Cost), or that it
    # waits for the answer.
    #
    # @return [Replay] The replay.
    def step
      @state = :running
      @commands = 0
      @limit = @only ? SILENT_STEP_SECONDS : STEP_SECONDS
      @deadline = Time.now + @limit
      @cost.measure(:run) { swapped { drive } }
      if reached?
        @cost.measure(:commit) { commit }
      else
        @rolled = roll_back
      end
      if @state == :asking
        @interpreter = nil
        MGQ_MpStoryReplay.log("the replay of #{@site} waits for the player's answer, #{@rolled}")
      else
        MGQ_MpStoryReplay.log(format("replayed %s: %d writes, %d reads in %.1f ms (%s), %s", @site, @writes.size, @reads.size, @cost.total_ms, @cost, outcome))
      end
      self
    rescue => e
      @state = :failed
      kept = @keeping ? " while keeping its keys, its holdings kept" : ", nothing kept, #{roll_back}"
      MGQ_MpStoryReplay.log("the replay of #{@site} failed#{kept}: #{e.class}: #{e.message}")
      self
    end

    # Names what the replay kept, for its log line.
    #
    # @return [String] The outcome.
    def outcome
      @committed ? "kept" : "its step not reached, #{@rolled}"
    end

    # Resumes the fiber, answering the message as the message window would, until the list ends, an
    # answer is missing, or a replay that keeps only some key items moved each of them.
    def drive
      loop do
        return if $game_message.busy? && !answer_message
        return @state = :done unless @interpreter.running?
        raise TimeUp, "it waited #{@limit} s without ending, at #{@site}" if Time.now > @deadline

        @interpreter.update
      end
    rescue ItemsMoved
      @state = :done
    end

    # Reports whether a replay that keeps only some key items moved each of them the way it keeps it.
    #
    # @return [Boolean] Whether it did.
    def items_moved?
      moved = @gained.select { |what, change| change != 0 && what.is_a?(RPG::Item) }.keys.map { |item| item.id }
      @only.keys.all? { |id| moved.include?(id) }
    end

    # Answers the message as the message window does: text is shown and closed; a choice, a number,
    # an item, an extended choice or a present is answered from the record; a choice the record
    # lacks takes the receiver's answer, and is asked of them without one; any other input the
    # record lacks takes what the game's window starts with.
    #
    # @return [Boolean] Whether the message was answered; false while the receiver is asked.
    def answer_message
      message = $game_message
      kind = input_kind(message)
      lines = message.texts.dup
      unless kind
        message.clear
        return true
      end

      at = %w(choice number item).include?(kind) ? message_now : at_now
      value = @record.take(at, kind)
      if value.nil?
        value = kind == "choice" ? answered(at) : drawn(at, kind, window_start(at, kind, message))
      end
      value = silent_choice(at, message) if value.nil? && @only
      return ask(at, message, lines) if value.nil?

      apply(kind, message, value)
      message.clear
      true
    end

    # Answers an input other than a choice the record lacks as the game's window starts: a number
    # at the variable's value within its digits, no key item and no present.
    #
    # @param at [String] The command that asks.
    # @param kind [String] The input's kind.
    # @param message [Game_Message] The message.
    # @return [Integer] The answer.
    def window_start(at, kind, message)
      value = 0
      if kind == "number"
        value = [[$game_variables[message.num_input_variable_id].to_i, 0].max, 10**message.num_input_digits_max - 1].min
      end
      MGQ_MpStoryReplay.log("the replay of #{@site} answers the #{kind} at #{at} with #{value}, as the game's window starts: the record holds none")
      value
    end

    # Answers a choice the record lacks in a replay that keeps only some key items, which plays
    # silently and never asks the player: the opener's answer where their whole record holds one,
    # else the first, and each time the choice comes again the next, then the last. A path that misses
    # the item fails the replay, which the DLL gives up.
    #
    # @param at [String] The choice.
    # @param message [Game_Message] The message.
    # @return [Object] The answer.
    def silent_choice(at, message)
      value = @opener.take(at, "choice")
      return value unless value.nil?

      # A menu that asks again until its last answer, such as questions until "I have no
      # questions", would loop on its first answer for good.
      values = choices_of(message)[1]
      times = @silent_answers[at].to_i
      @silent_answers[at] = times + 1
      value = values[[times, values.size - 1].min]
      MGQ_MpStoryReplay.log("the replay of #{@site} answers the choice at #{at} with #{value}, #{times == 0 ? 'its first' : "its answer #{times + 1}, as the choice came again"}: it plays silently")
      value
    end

    # Tells which input a message waits for.
    #
    # @param message [Game_Message] The message.
    # @return [String, nil] The input's kind, nil for text alone.
    def input_kind(message)
      return "choice" if message.choice? || (message.respond_to?(:ex_choice?) && message.ex_choice?)
      return "number" if message.num_input?
      return "item" if message.item_choice?
      return "present" if message.respond_to?(:present_choice?) && message.present_choice?

      nil
    end

    # Waits for the receiver's answer to a message's choice.
    #
    # @param at [String] The command that asks.
    # @param message [Game_Message] The message.
    # @param lines [Array<String>] The message's lines.
    # @return [Boolean] False: not answered.
    def ask(at, message, lines)
      labels, values, cancel = choices_of(message)
      @question = { "at" => at, "labels" => labels, "values" => values, "cancel" => cancel, "lines" => lines }
      @state = :asking
      false
    end

    # Lists the choices of a message's choice, the answer each gives and the place cancel answers,
    # as the game's choice window cancels: a label's place, or the place after the labels for the
    # choice's own branch, whose answer goes last. Of an extended choice, it lists those its window
    # lets the player pick.
    #
    # @param message [Game_Message] The message.
    # @return [Array] The labels, the answers and the cancel's place (nil where the choice has no
    #   cancel).
    def choices_of(message)
      if message.respond_to?(:ex_choice?) && message.ex_choice?
        items = (message.ex_choice_item || []).select { |item| MGQ_MpStoryReplay.ex_choice_enabled?(item[2], $game_switches, $game_variables) }
        setting = message.ex_choice_setting
        return with_cancel(items.map { |item| item[0].to_s }, items.map { |item| item[1] }, setting && setting[0].to_i >= 0 ? setting[0] : nil)
      end
      type = message.choice_cancel_type.to_i
      with_cancel(message.choices.map { |label| label.to_s }, (0...message.choices.size).to_a, type > 0 ? type - 1 : nil)
    end

    # Finds the place of the answer cancel gives among a choice's answers, adding it last where no
    # label gives it, as a choice's own branch.
    #
    # @param labels [Array<String>] The labels.
    # @param values [Array] The answer of each label.
    # @param answer [Object, nil] What cancel answers, nil for no cancel.
    # @return [Array] The labels, the answers and the cancel's place.
    def with_cancel(labels, values, answer)
      return [labels, values, nil] if answer.nil?

      place = values.index(answer)
      place ? [labels, values, place] : [labels, values + [answer], labels.size]
    end

    # Applies an answer as the message window does.
    #
    # @param kind [String] The input's kind.
    # @param message [Game_Message] The message.
    # @param value [Object] The answer.
    def apply(kind, message, value)
      case kind
      when "choice"
        if message.respond_to?(:ex_choice?) && message.ex_choice?
          $game_variables[NWConst::Var::EX_CHOICE_RESULT] = value
          message.ex_choice_clear
        elsif message.choice_proc
          message.choice_proc.call(value)
        end
      when "number" then $game_variables[message.num_input_variable_id] = value
      when "item" then $game_variables[message.item_choice_variable_id] = value
      when "present" then give_present(message, value)
      end
    end

    # Gives a present as the present window does, or cancels with an id below 1.
    #
    # @param message [Game_Message] The message, which names the companion.
    # @param item_id [Integer] The present.
    def give_present(message, item_id)
      if item_id > 0
        actor = $game_actors[message.present_actor_id]
        actor.love += actor.present_loveup(item_id)
        $game_party.lose_item($data_items[item_id], 1)
      end
      $game_temp.choice_present_id = item_id
      message.present_actor_id = 0
    end

    # Puts the stand-ins in place while a block runs, and the receiver's
    # objects back after it, with the medals the replay gained taken off the popup.
    #
    # @yield Runs the replay.
    def swapped
      saved = [$game_switches, $game_variables, $game_self_switches, $game_message, $game_player, $game_timer, $game_map]
      medals = medal_list
      medals_before = medals ? medals.size : 0
      @real_map = saved[6]
      @real_player = saved[4]
      keys = (0..2).map { |kind| Keys.new(self, kind, @made[kind] || saved[kind]) }
      stand_ins = [Player.new(self, "player", saved[4], 0), Timer.new(self, saved[5]), Map.new(self, saved[6])]
      MGQ_MpStoryReplay.current = self
      $game_switches, $game_variables, $game_self_switches = keys
      $game_message = @message
      $game_player, $game_timer, $game_map = stand_ins
      yield
    ensure
      if MGQ_MpStoryReplay.current.equal?(self)
        MGQ_MpStoryReplay.current = nil
        put_back(keys, saved)
        take_medals(medals, medals_before) if medals
      end
    end

    # Puts the receiver's objects back. An object of keys the event made anew stays the replay's
    # until it is committed.
    #
    # @param keys [Array<Keys>] The stand-ins of the switches, variables and self switches.
    # @param saved [Array] The receiver's objects as swapped out.
    def put_back(keys, saved)
      [$game_switches, $game_variables, $game_self_switches].each_with_index do |found, kind|
        made(kind, found) unless found.equal?(keys[kind])
      end
      $game_switches, $game_variables, $game_self_switches, $game_message, $game_player, $game_timer, $game_map = saved
    end

    # The medals the game pops up, which gain_medal fills.
    #
    # @return [Array, nil] The list, nil without one.
    def medal_list
      $game_temp ? MGQ_MpGame.get($game_temp, :gain_medals) : nil
    end

    # Takes the medals the replay gained off the popup's list for the notice.
    #
    # @param medals [Array] The popup's list.
    # @param before [Integer] Its size before the replay ran.
    def take_medals(medals, before)
      return if medals.size <= before

      @medals.concat(medals.slice!(before..-1))
    end
  end
end

# Game hooks of this script alone, through core_hooks.rbx.

begin
  # No sound plays, no scene opens and no battle ends while a replay runs.
  MGQ_MpStoryReplay::CLOSED_CALLS.each do |path, own, names|
    owner = path.split("::").inject(Object) { |scope, name| scope && scope.const_defined?(name) ? scope.const_get(name) : nil }
    next unless owner

    target = own ? owner.singleton_class : owner
    names.each do |name|
      next unless target.method_defined?(name)

      MGQ_MpHooks.around(target, name, "story_replay") { |_object, _args, original| MGQ_MpStoryReplay.running? ? nil : original.call }
    end
  end
rescue => e
  MGQ_MpStoryReplay.log("hooks FAILED: #{e.class}: #{e.message}")
end

begin
  # A replay costs the receiver nothing: it takes back of the gold and the items only what it gave,
  # but the found items it uses up.
  MGQ_MpHooks.around(Game_Party, :gain_gold, "story_replay") do |_party, args, original|
    original.call(MGQ_MpStoryReplay.kept_change(:gold, args[0]), *args[1..-1])
  end
  MGQ_MpHooks.around(Game_Party, :gain_item, "story_replay") do |_party, args, original|
    original.call(args[0], MGQ_MpStoryReplay.kept_change(args[0], args[1]), *args[2..-1])
  end
rescue => e
  MGQ_MpStoryReplay.log("party hooks FAILED: #{e.class}: #{e.message}")
end

begin
  # After the map's update, the runs handed to the player are taken while they stand free.
  MGQ_Multiplayer::Bridge.on(MGQ_MpStoryReplay::WAITS_EVENT) { |waits| MGQ_MpStoryReplay.take_waits(waits) }
  MGQ_MpHooks.after(Game_Map, :update, "story_replay") { |*_args| MGQ_MpStoryReplay.update }
rescue => e
  MGQ_MpStoryReplay.log("map hook FAILED: #{e.class}: #{e.message}")
end

begin
  # The save keeps the DLL's log of the steps its game took; a loaded save or a new game hands the
  # DLL its own.
  if defined?(DataManager)
    MGQ_MpHooks.before(DataManager.singleton_class, :make_save_contents, "story_replay") { MGQ_MpStoryReplay.saving }
    MGQ_MpHooks.after(DataManager.singleton_class, :extract_save_contents, "story_replay") { |_contents| MGQ_MpStoryReplay.loaded }
    MGQ_MpHooks.after(DataManager.singleton_class, :setup_new_game, "story_replay") { MGQ_MpStoryReplay.new_game }
  end
rescue => e
  MGQ_MpStoryReplay.log("save hooks FAILED: #{e.class}: #{e.message}")
end
