#----------------------------------------------------------------
#  world_catchup.rbx
#
#  Changelog:
#      Paulinchen  2026-12-24: Looked at a vehicle left on no map again only once a tile beside the player takes it, instead of at every look
#      Paulinchen  2026-12-15: Took the hooks that do nothing without an open world out of the game's methods meanwhile
#      Paulinchen  2026-11-18: Put a vehicle the tables give that stands on no map beside the player on a field map instead of at its start
#                            - Set the story's switches, variables and settings as the multiplayer's own writes, which no story sends on as the player's
#                            - Looked at the vehicles once a replay was given up, and again until a vehicle the tables give stands on a map
#      Paulinchen  2026-11-14: Gave an enchanted weapon or armor at the rarity its event gives it at
#                            - Held the look while the roster's growth an earlier look gave is carried out
#                            - Carried out every action a look answers, Luka's lessons too, a slice each quiet frame among the story's changes that wait, each kind logged in one line
#                            - Followed a story laid over the player's and played the orbs' event only once the changes of the last look are carried out
#                            - Carried out the changes of a look that wait outside every Raid World too, and those of another world at once before the open world's story is laid
#                            - Looked at the player's story only once the changes the story laid over theirs gave are carried out
#      Paulinchen  2026-11-13: Left a vehicle only the world's log gave where its replay parked it, off the map too
#                            - Looked at the player's story only at the quiet moment the replay waits for too
#                            - Looked again once a replay gave a run up, whose rewards and joins the look gives
#      Paulinchen  2026-11-12: Let a companion the world holds back join a replay's party until its end, which takes them back, so an event that waits for them still ends
#      Paulinchen  2026-11-11: Left the items unlocking a job or race to the DLL, which reads them from the events database in every game language
#      Paulinchen  2026-11-10: Left out the DLL's look while its question stays the one a quiet look last answered after a look at the roster's growth, and found the counted items once per revision of the mapping
#      Paulinchen  2026-11-05: Named and read sites as plain values
#                            - Added the world's shared companions through a topic, their ids as numbers
#                            - Took the side switches and the companion of the side the player answered from the DLL's one rule of the side
#                            - Counted its waits by the bridge's frame
#                            - Waited with its looks while a screen waits, see MGQ_MpCoop.screens_wait?
#                            - Read the story's ids from story_ids.rbx
#                            - Settled a variable the game uses as a place only on the map of the event that sets it, by the one place rule
#                            - Left found key items and their uses to the story replay, and noted only a Makina as found for the world, which Makina by level reads
#                            - Told the DLL whether a replay hands out a companion, with the world's companion sharing and the companion's start level
#                            - Held a companion of a replay that went the player's own way back for the join's gate, as an own event's
#      Paulinchen  2026-11-01: Noted every key item the player gains as found for the world too, and handed the DLL the items the save held
#                            - Noted the found items the catch-up gave, whose next gain adds nothing
#                            - Noted each use of a key item by an event of the player's game for the world, and took a copy of each item another player's event used up
#                            - Left out a join of a companion of the Alice and Ilias choice the player has no right to, in the player's own events and in replays, and in a Classic party through coop_story.rbx
#                            - Took such a companion away once the DLL found the player never had a right to them
#                            - Asked a player on a route whom they take along without setting the side switches, which tell the route there
#                            - Handed the DLL the side the save notes the player took along in Iliasville, which tells a save of another player's starting save
#      Paulinchen  2026-10-31: Waited for a lost raid boss battle's defeat by the world's story's hold
#                            - Stopped handing the DLL the player's map, which only the lift of a warp ban read
#                            - Handed the DLL the world's story where its log starts, and left a vehicle only the log holds in place
#                            - Played a world chest and a Makina by level in the player's game, through story_replay.rbx
#      Paulinchen  2026-10-28: Handed the DLL a snapshot of the story, party and items and carried out the catch-up it decides
#                            - Read the rules, counts and companion values of the catch-up from the story mapping the DLL holds
#                            - Kept the tables built from the rows until the rules come anew
#      Paulinchen  2026-10-24: Gave every player the prizes another player claimed, as the Reaper's Battle Challenge's
#                            - Lifted a warp ban left on where warping is free at every check
#                            - Counted Alice's Power-up from the switches of its steps
#                            - Ran what the power-ups of the story change of the characters for a player a story carried past them
#                            - Turned a companion of the roster into the persona a join of theirs brings, unless a later change of the story set another
#      Paulinchen  2026-10-23: Followed the relay's tracks, which put a player behind on their part's checkpoint and move them on by their level, in place of fetching and laying over checkpoints
#                            - Gave job and race items another player found to every player of the world at once
#                            - Told the level a cap of another mod opens the gate at in the gate's notices
#                            - Set the game over's return point of the story only on the map of the event that sets it
#      Paulinchen  2026-10-17: Listed no companion on the Unlocks page whom a removal of the story took away
#                            - Held the catch-up while a lost raid boss battle's defeat runs
#                            - Ordered the key items one event gives and takes back by their rows, which no longer fails the catch-up
#                            - Kept the catch-up's other checks running when one fails
#                            - Gave job and race items of one-time gifts by the story's place
#                            - Gave once the rewards notes of an earlier version noted done without giving them
#                            - Gave found job and race items once a story reached where the story gives them
#                            - Asked a player whose story went past the choice of a side without one whom they take along
#      Paulinchen  2026-10-15: Held a lasting join on another page of a visit's event back until the level gate
#      Paulinchen  2026-10-14: Let a visit's own event bring its companion along before the level gate
#      Paulinchen  2026-10-13: Left the joins the story takes back in the same step out of the catch-up
#                            - Counted no companion on such a visit, nor a story's temporary party, toward the player's level
#                            - Listed and gave a Makina only once a player of the world got or held it
#      Paulinchen  2026-10-12: Gave every player's characters the classes and races the story and its quests give
#                            - Taught every player's companions the skills the story and its quests teach them
#                            - Brought a shared companion whose talk the player's story only walked past
#                            - Noted the job and race unlock items a player holds on every look
#                            - Gave every job and race unlock item any player of the world got to every other player
#                            - Logged what the catch-up gave instead of telling it
#                            - Listed what moving on from a part brings along, and each companion's and Makina's id
#                            - Left the random encounters to a map only while its current page sets them the other way
#                            - Let the story's rewards wait after a move on at a level cap only for the first story laid over the player
#                            - Put a vehicle the story gave that stands on no map back at its start
#                            - Gave companions and Makina only once the player's real level reaches theirs
#                            - Held the story's skills and items past a move on at a level cap until the real level reaches the gate
#                            - Taught a player behind the world's story no skill of it before they move on
#                            - Took a vehicle off its map while no event that gives it is behind the player's story or the world's
#                            - Turned on the chest flags of a world-wide chest with its items
#                            - Kept the Randolphs found at the number of Randolph switches on
#                            - Settled the game over's return point by the route under way and the world's story only while the player plays it
#                            - Took a vehicle off its map for a player behind the world's story whose own story has not given it yet
#                            - Kept the parts of one look by the story itself and looked anew at every audit
#      Paulinchen  2026-10-11: Listed what the catch-up hands out by level for the World overview
#                            - Gave every Makina by the area level of its easiest place and took back extra copies
#                            - Followed the story values of a watched telling as a story laid over the player's once they are free
#                            - Took a key item as taken when a row of the same step whose marks lie further takes it
#                            - Raised Amira's information network to 2 for a player who has her
#                            - Checked the story's skills, key items, companions and own values once on entering, after a load and on every level up
#                            - Moved the player's own story values on to the latest step their story passed, and lifted a leftover warp ban
#                            - Handed out every key item the story's place owes the player and they lack, whoever's game played its event
#      Paulinchen  2026-10-10: Kept what a player behind changed under a checkpoint, and took it as the story they stand on
#                            - Moved a player behind past the routes the world finished on to the world's story
#      Paulinchen  2026-10-09: Read and wrote the story and granted its rewards through story_state.rbx instead of coop_story.rbx
#                            - Gave a key item whose event is only there to play once the world's story is past it, and played the orbs' event
#                            - Held the story from a save's load until the world's story came while the save notes the player behind in their part
#                            - Kept a shared companion away whose join the player's story passed
#                            - Moved a player behind in the world's part on to the world's story instead of a route it finished
#                            - Created
#
#----------------------------------------------------------------

# A Raid World's catch-up, on the story of world_story.rbx. What the story owes a player is decided
# in the DLL (CatchupEngine of MGQOnline.Game, topics catchup.*) over the catch-up's tables the relay
# keeps beside the story mapping; this script hands it a snapshot of the player's story, party and
# items, and carries out the actions it answers with the game's own grants, a slice each quiet
# frame (see apply).
#
# A player whose story is in an earlier part than the world's is behind (MGQ_MpWorldStory.mode
# :behind): the relay puts them on a track of their own at the checkpoint of their part, the world
# as it was right before that part's ending, and while behind they start no story event that would
# move them past that ending (coop_events.rbx asks holds_story?). Once the highest base level of
# their characters reaches their part's gate, the relay moves them straight into the next part: its
# checkpoint while the world is past it, else the world's own story. A player whom another mod caps
# below the gate is moved on once at that cap.
#
# What the story gives goes by its place in the story, never by what another player holds, once per
# save, which keeps the notes the DLL writes (ledger): the story's skills and items, its companions
# at their gates, the world's key items and chests, the skills, classes and races the story teaches
# the roster, what its power-ups change of the characters, the player's own values it sets and the
# vehicles it gave. The rows give only the history the world's story was past where its log starts;
# the world's track replays the runs after it. Makina by level and the companions a player missed once a route finished come by playing their
# page in the player's game (story_replay.rbx). A key item or an item unlocking a job or a race that
# any player's event gave or used up comes with the replay of that run (story_keys.rbx).
#
# It must never interrupt the game, so every entry point rescues.
module MGQ_MpWorldCatchup
  # The topic that lists what the snapshot reads, see CatchupTopics in the DLL.
  KEYS_TOPIC = "catchup.keys"

  # The topic of one look at the player's story.
  CHECK_TOPIC = "catchup.check"

  # The topic of a note of the world's story for the save's notes.
  NOTE_TOPIC = "catchup.note"

  # The topic that tells whether a companion the player's own event hands out waits for its gate.
  HOLD_TOPIC = "catchup.hold_join"

  # The topic of what the catch-up hands out by level, for the World overview.
  UNLOCKS_TOPIC = "catchup.unlocks"

  # The event command that turns random encounters off (its parameter 0) or on.
  ENCOUNTER_CODE = 136

  # The game's vehicles by the number the DLL's answers name them.
  VEHICLE_TYPES = [:boat, :ship, :airship]

  # The map's check of a tile a vehicle can stand on, by the vehicle: water for the boat and the
  # ship, a landing place for Galda.
  VEHICLE_GROUND = { :boat => :boat_passable?, :ship => :ship_passable?, :airship => :airship_land_ok? }.freeze

  # How many tiles away from the player a vehicle the story gave may stand beside them.
  BESIDE_REACH = 3

  # Frames between two looks at the player's story, half a second.
  CHECK_FRAMES = 30

  # The actions that change nothing when they give nothing: the end of a tell of gifts, and a skill,
  # class or race the DLL names again for each look at the roster's growth, which the game holds.
  QUIET_ACTIONS = ["gifts", "teach", "class"]

  # What the one log line of a kind of action a look gives says once its changes are carried out
  # (see MGQ_MpStoryState.log_carried), %d for the count.
  CARRIED_TEXTS = {
    "give" => "gave or took %d item(s) and skill(s)", "learn" => "taught Luka %d skill(s)", "join" => "brought %d companion(s) into the roster",
    "raise" => "raised %d companion(s)", "form" => "turned %d companion(s) into the persona a join brings", "leave" => "took %d companion(s) away with the story",
    "dismiss" => "dismissed %d companion(s) of a side the player never took along", "change" => "followed %d actor change(s) of the story",
    "set" => "set %d variable(s) of the story", "switch" => "set %d switch(es) of the story",
  }

  # The actions of a look that log themselves, which this script carries out too (see carry).
  SELF_LOGGED = ["gifts", "log", "setting", "vehicles", "replay"]

  # The field of $game_system that keeps the world whose look gave the changes that wait (see
  # apply), saved beside them.
  WAITING_WORLD_FIELD = :@mgq_mp_catchup_world

  # Frames between two reads of the DLL's state while an addition of shared companions runs, a
  # quarter of a second.
  STATE_FRAMES = 15

  # Frames before a request that failed is tried again, thirty seconds.
  RETRY_FRAMES = 1800

  # Frames before a request the DLL did not start is tried again, a second.
  START_FRAMES = 60

  # Frames between two additions to the world's shared companions, ten seconds, so a few new
  # companions go in one write: the relay is on Cloudflare's free plan.
  SHARE_FRAMES = 600

  # Shared companions one addition names at most, as the relay takes them.
  SHARE_BATCH = 500

  # Frames a notice of the catch-up shows, five seconds.
  NOTICE_FRAMES = 300

  # Luka, who never joins nor leaves.
  HERO = 1

  # The kinds of what the catch-up hands out by level, in the order the World overview lists them
  # within a level.
  UNLOCK_KINDS = [:story, :companion, :makina]

  # What the catch-up hands out at a level, for the World overview's Unlocks page.
  #
  # @!attribute level [Integer] The level.
  # @!attribute kind [Symbol] :story (moving on from a part), :companion or :makina.
  # @!attribute name [String] What it is: the part moved on from, the companion's or the Makina's name.
  # @!attribute icon [Integer, nil] The Makina's icon, nil for the others.
  # @!attribute got [Boolean] Whether the player has it already.
  # @!attribute due [Boolean] Whether the player's level reached it, so it comes at the next check.
  # @!attribute id [Integer, nil] The companion's actor or the Makina's item.
  # @!attribute gains [Array<Gain>] What moving on from a part brings along.
  Unlock = Struct.new(:level, :kind, :name, :icon, :got, :due, :id, :gains)

  # Something moving on from a part brings along.
  #
  # @!attribute kind [Symbol] :key (a key item, items unlocking a job or race among them), :skill or
  #   :item.
  # @!attribute id [Integer] The item or skill.
  # @!attribute item_kind [String, nil] "i", "w" or "a" for an item, nil for a skill.
  # @!attribute amount [Integer] How many.
  # @!attribute name [String] Its name.
  # @!attribute icon [Integer] Its icon.
  Gain = Struct.new(:kind, :id, :item_kind, :amount, :name, :icon)

  # The order the gains of a move on are listed in.
  GAIN_ORDER = [:key, :skill, :item]

  # The game's script calls an actor change of the DLL's answers may name, which alone run.
  ACTOR_CALLS = [:persona_change, :level_adjust, :change_actor_ability, :force_change_equip, :change_actor_equip_stone, :set_actor_had]

  # The kinds of worn items force_change_equip names, by its number, as MGQ_MpGame.item names them.
  EQUIP_KINDS = { 1 => "w", 2 => "a" }

  # Whole numbers a call shows at most in the log; the abilities of a power-up run to dozens.
  LOGGED_NUMBERS = 6

  # The field of $game_system the save keeps the DLL's notes in, see ledger.
  LEDGER = :@mgq_mp_catchup

  # The map of the self switches [FOUND_MAP, item, FOUND_LETTER] that tell which Makina a player of
  # the world got, which every player gets by level (check_makina in the DLL).
  #
  # No map has the id 0, so no event reads them, and they go with the world's story as any other
  # self switch.
  FOUND_MAP = 0

  # The letter of the self switches that tell which items a player of the world got, see FOUND_MAP.
  FOUND_LETTER = "F"

  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "catch-up"

  # Forgets what this session knew of the world: the shared companions, the world's story and the
  # looks due. The notes in the save stay, and go to the DLL again with the next call.
  def self.forget
    @world_id = nil
    @world_told = nil
    @known_roster = nil
    @growth = nil
    @share_queue = []
    @adding = nil
    @share_at = 0
    @orbs_due = false
    @orbs_now = false
    @orbs_played = false
    @asking_side = false
    @audit_due = true
    @riding_early = false
    @vehicles_due = false
    @left_off = []
    @left_off_at = nil
    @given_up_seen = nil
    @watched = nil
    @visiting = []
    @ledger_sent = false
    @quiet_look = nil
    @gifts = []
    @checked = MGQ_Multiplayer::Bridge.frame_number
    @state_read = MGQ_Multiplayer::Bridge.frame_number
  end

  forget

  # Lists what a snapshot reads, as the DLL wrote it from the story mapping's catch-up tables, once
  # per revision of the mapping: "switches", "variables" and "selves" (the keys of the story),
  # "items" (each "i<id>", "w<id>" or "a<id>"), "makina" (their items), "parts" ([id, name, gate]
  # each) and "orb_event".
  #
  # @return [Hash, nil] The keys; nil before the story mapping came.
  def self.keys
    table = MGQ_MpStoryKeys.raid_table
    return nil unless table
    return @keys if @keys && @keys_rev == table.rev

    found = MGQ_Multiplayer::Bridge.call(KEYS_TOPIC)
    return @keys unless found.is_a?(Hash)

    @keys = found
    @keys_rev = table.rev
    @tested = nil
    @counted = nil
    log("read what the catch-up reads at revision #{table.rev}: #{found['switches'].size} switch(es), #{found['variables'].size} variable(s), " \
        "#{found['selves'].size} self switch(es), #{found['items'].size} item(s)")
    @keys
  end

  # Reports whether the catch-up applies: a Raid World's story is followed, see
  # MGQ_MpWorldStory.active?.
  #
  # @return [Boolean] Whether it does.
  def self.active?
    MGQ_MpWorldStory.active?
  end

  # Reports whether the player's story is held to their part: their story is behind the world's, or
  # their save noted them behind in their part while the world's story has not come since the save
  # loaded or the world opened, so a part's ending held on the map never starts before the relay
  # answers. coop_events.rbx then keeps every story event that would end the part from starting.
  #
  # @return [Boolean] Whether they are.
  def self.holds_story?
    return false unless active?

    mode = MGQ_MpWorldStory.mode
    mode == :behind || (mode.nil? && noted_behind?)
  rescue
    false
  end

  # Reports whether the save notes the player behind in the part their story is in: they took its
  # checkpoint, or keep their own story there for want of one.
  #
  # @return [Boolean] Whether it does.
  def self.noted_behind?
    noted = ledger["checkpoint"]
    !noted.nil? && noted == own_part
  end

  # Tells the player why their story event did not start.
  #
  # @return [String] The notice.
  def self.refusal_text
    "Reach level #{level_to_reach(own_part)} to continue the story."
  end

  # Tells the player they are behind the world's story.
  #
  # @param part [String] The part of their track.
  # @return [String] The notice.
  def self.behind_text(part)
    "The world's story is further than yours. You see the world as it was before the end of #{part_name(part)}; reach level #{level_to_reach(part)} to move on."
  end

  # Follows the catch-up for one frame: the relay's answer to shared companions and the orbs' event
  # that waits, then every CHECK_FRAMES at a quiet moment (MGQ_MpStoryReplay.quiet?) one look of the
  # DLL at their story (see look), once the changes an earlier look or the story laid over theirs
  # gave are carried out (MGQ_MpStoryState.waiting?), so the DLL never decides on a half-carried
  # look. Called after the map's update. Nothing goes on while a lost raid boss battle's defeat
  # runs, which takes items its undo gives back: a restock meanwhile would give them twice (see
  # MGQ_MpWorldStory.holding?).
  def self.tick
    return close unless active?
    return if MGQ_MpWorldStory.holding?

    note_world
    read_shared if @adding && MGQ_Multiplayer::Bridge.frame_number - @state_read >= STATE_FRAMES
    play_orb_event if @orbs_due && !MGQ_MpStoryState.waiting?
    return if MGQ_Multiplayer::Bridge.frame_number - @checked < CHECK_FRAMES || !MGQ_MpStoryReplay.quiet? || MGQ_MpStoryState.waiting?

    @checked = MGQ_Multiplayer::Bridge.frame_number
    return if MGQ_MpWorldStory.mode.nil?
    return log_once(:keys, "the catch-up waits for the story mapping") if keys.nil?

    carry_watched
    @audit_due = true if got_off_early?
    look unless MGQ_MpStoryState.waiting?
    send_shared
  rescue => e
    log_once(:tick, "following the catch-up failed: #{e.class}: #{e.message}")
  end

  # Has the DLL look at the player's story once and carries out its answer: everything the story
  # owes once when an audit is due (on entering, after a load, on a level up), the vehicles after a
  # story written into the player's, a replay given up or once a vehicle left on no map finds a tile
  # beside the player (see tile_for_left_off?), else the rows new since, the rewards waiting for
  # their gate, the roster's skills, classes and races, the shared companions, the Makina, the missed
  # companions and the counts. Left out while the question stays the one kept (see keep_quiet).
  def self.look
    note_held_items if @audit_due
    given_up = MGQ_MpStoryReplay.given_up
    @vehicles_due = true if (@given_up_seen && given_up > @given_up_seen) || tile_for_left_off?
    @given_up_seen = given_up
    audit = @audit_due
    vehicles = !audit && @vehicles_due
    request = snapshot.merge("look" => "tick", "audit" => audit, "vehicles" => vehicles)
    stamp = [MGQ_MpWorldStory.world_id, @keys_rev, MGQ_MpStoryReplay.given_up, request]
    return if @ledger_sent && @quiet_look == stamp

    answer = call(CHECK_TOPIC, request.merge("growth" => @growth))
    return unless answer

    @audit_due = false
    @vehicles_due = false if audit || vehicles
    @growth = answer["growth"]
    apply(answer)
    ask_side(answer["ask_side"])
    note_roster(Array(answer["sharable"]))
    note_orbs(answer["orbs"])
    keep_quiet(stamp, answer)
  end

  # Keeps a look's question when its answer changes nothing in the game (see QUIET_ACTIONS), as no
  # change of it waits, and came from a look at the roster's growth too, so the same question would
  # bring the same answer again: the DLL decides by the question, its tables, the save's notes, the
  # runs the replays gave up and the runs that wait in the save's log, which a look leaves out, alone,
  # and every other call of the catch-up forgets the question kept (see call).
  #
  # @param stamp [Array] The world, the mapping's revision, how many runs the replays gave up
  #   (MGQ_MpStoryReplay.given_up) and the question without the growth.
  # @param answer [Hash] The look's answer.
  def self.keep_quiet(stamp, answer)
    growth = answer["growth"]
    quiet = !MGQ_MpStoryState.waiting? && Array(answer["actions"]).all? { |action| QUIET_ACTIONS.include?(action[0]) } && !answer["ask_side"] &&
            !answer["orbs"] && answer["ledger"].nil?
    @quiet_look = quiet && growth.is_a?(Hash) && growth["count"] == 0 ? stamp : nil
  end

  # Forgets the world's catch-up once the world closed or is no Raid World.
  def self.close
    return unless @world_id

    log("the Raid World closed: forgetting its catch-up")
    forget
  end

  # Notes the open world, forgetting what this session knew of another.
  def self.note_world
    id = MGQ_MpWorldStory.world_id
    return if id == @world_id

    forget
    @world_id = id
  end

  # Forgets what this session knew, as a loaded save or a new game bring their own story and notes.
  def self.loaded
    id = @world_id
    forget
    @world_id = id
  end

  # Has the save's notes go to the DLL again with its next call, as after a load.
  def self.hand_ledger
    @ledger_sent = false
  end

  # The story the game keeps now, read in place.
  #
  # @return [Array] The switches, variables and self switches, the game's own data.
  def self.story_now
    [MGQ_MpStoryState.data_of($game_switches), MGQ_MpStoryState.data_of($game_variables), MGQ_MpStoryState.data_of($game_self_switches)]
  end

  # The notes the save keeps of the open world, as the DLL wrote them (CatchupLedger): the rows
  # done, the companions held back, the checkpoint taken, the side chosen before the Great Decision,
  # the gate a cap of another mod opened and the rewards waiting for it.
  #
  # @return [Hash] The notes; empty for none of the open world.
  def self.ledger
    notes = $game_system.instance_variable_get(LEDGER)
    notes.is_a?(Hash) && notes["world"] == MGQ_MpWorldStory.world_id ? notes : {}
  end

  # The part the player's story is in.
  #
  # @return [String] See MGQ_MpWorldStory.part_of.
  def self.own_part
    MGQ_MpWorldStory.part_of(MGQ_MpWorldStory.local_counters(story_now))
  end

  # Finds a part of the story mapping's catch-up tables.
  #
  # @param id [String] The part, as the relay names it.
  # @return [Array, nil] Its id, name and gate; nil for none.
  def self.part(id)
    found = keys
    found ? found["parts"].find { |entry| entry[0] == id } : nil
  end

  # The level that moves a player on from a part.
  #
  # @param id [String] The part.
  # @return [Integer, nil] Its gate, the last part's for one the tables lack; nil before the mapping.
  def self.gate_of(id)
    entry = part(id) || (keys && keys["parts"].last)
    entry && entry[2]
  end

  # The level a part's gate asks of the player: the gate, or the cap another mod holds them at
  # below it, which opens the gate too.
  #
  # @param id [String] The part.
  # @return [Integer] The level.
  def self.level_to_reach(id)
    gate = gate_of(id)
    cap = roster_view[:cap]
    gate && cap.is_a?(Integer) && cap < gate ? cap : gate
  rescue
    gate_of(id)
  end

  # What the notices call a part.
  #
  # @param id [String] The part.
  # @return [String] Its name.
  def self.part_name(id)
    entry = part(id)
    entry ? entry[1] : "Part #{id}"
  end

  # Takes the player behind the world's story, on a track of their own at the checkpoint of their
  # part, which the relay put them on (see world_story.rbx): the save notes it, see noted_behind?.
  #
  # @param part [String] The part of their track.
  # @param gate [Integer, nil] The level gate of that part, as the relay tells it.
  def self.behind(part, gate)
    note("checkpoint" => part)
    log("the player plays a track of their own in #{part_name(part)} until level #{gate || gate_of(part)} moves them on")
  end

  # Keeps the world's story written into the player's, for the key items and chests it gave, and
  # clears the save's note that the player is behind, see noted_behind?. Called by world_story.rbx.
  #
  # @param told [Array, nil] The world's story, nil while the player plays a track of their own.
  def self.world_told(told)
    @world_told = told && keys ? values(told) : nil
    note("checkpoint" => nil) if told && active? && ledger["checkpoint"]
  end

  # Follows the relay moving the player on from their part by their level: the notice, the rewards
  # that wait while only a cap of another mod opened the gate, and the personal half of the world's
  # return to the Great Decision when they leave a route the world finished. Called by
  # world_story.rbx before the track the move led to is followed.
  #
  # @param move [Hash] "from", "to" (a part or "world"), "gate" and "by" ("level" or "cap").
  # @param world [Hash, nil] The world's summary, see MGQ_MpWorldStory.world.
  def self.moved(move, world)
    from = move["from"].to_s
    to = move["to"].to_s
    gate = (move["gate"] || gate_of(from)).to_i
    name = to == MGQ_MpWorldStory::WORLD_TRACK ? "the world's story" : part_name(to)
    log("level #{gate} reached in #{part_name(from)}#{move['by'] == 'cap' ? ' by the level cap' : ''}: the relay moved the player on to #{name}")
    notice(:gate, "Level #{move['by'] == 'cap' ? level_to_reach(from) : gate} reached: catching up to #{name}.")
    note("capped" => gate)
    return_from_route(from, world) if world
  end

  # Gives a player on a route the world finished the personal half of the world's return to the
  # Great Decision before they move on, see MGQ_MpWorldStory.returned.
  #
  # @param from [String] The player's part.
  # @param world [Hash] The world's counters.
  def self.return_from_route(from, world)
    return unless MGQ_MpWorldStory::ROUTES.include?(from) && world["done"].to_a.include?(from)

    MGQ_MpWorldStory.returned(MGQ_MpWorldStory.local_counters(story_now))
  end

  # Follows a story written into the player's: the DLL counts what their own game played before as
  # theirs and gives what the story carried them past, and the next look follows the vehicles.
  # While changes of an earlier look wait (MGQ_MpStoryState.waiting?), the story before is kept and
  # followed once they are carried out (see carry_watched), so the DLL never decides on a
  # half-carried look. Called by world_story.rbx and coop_choices.rbx.
  #
  # @param before [Array, nil] The player's story before: switches, variables and self switches;
  #   nil for the one kept.
  def self.carried(before)
    return unless active? && keys

    # The story before a telling the player watched is older, and the telling's values count as laid
    # over too, see watched.
    before = @watched || values(before)
    @vehicles_due = true
    if MGQ_MpStoryState.waiting?
      @watched = before
      return log("following the story laid over the player's waits until the changes of the last look are carried out")
    end

    @watched = nil
    answer = call(CHECK_TOPIC, snapshot.merge("look" => "carried", "before" => before))
    apply(answer) if answer
  rescue => e
    log("following a story laid over the player's failed: #{e.class}: #{e.message}")
  end

  # Keeps the player's story from before a teller's story values first moved it while they watch a
  # telling, until the player is free again (see carry_watched). Called before the values are
  # written, see MGQ_MpCoopScene.apply_values.
  #
  # @yieldreturn [Array] A copy of the player's story now.
  def self.watched
    @watched ||= values(yield) if active? && keys
  end

  # Follows the story kept from before (see watched and carried) as a story laid over the player's:
  # the values a watched telling laid over theirs, since only the teller's game ran the scene's
  # commands, or a story laid over theirs while changes of a look waited.
  def self.carry_watched
    return unless @watched

    log("following the story laid over the player's while they watched a telling or the changes of a look waited")
    carried(nil)
  end

  # What the DLL's catch-up reads of the player's game: the story's values it reads, the world's
  # story laid over theirs, the roster, the items and what the game's data tells of them.
  #
  # @return [Hash] The snapshot, see CatchupTopics in the DLL.
  def self.snapshot
    world = MGQ_MpWorldStory.world
    sharing = MGQ_MpWorld.companion_sharing
    comps = world ? world["comps"].to_a : []
    {
      "mode" => MGQ_MpWorldStory.mode ? MGQ_MpWorldStory.mode.to_s : nil, "own" => keys ? values(story_now) : nil, "told" => @world_told, "roster" => roster_entries,
      "items" => item_counts, "worn" => worn_items, "pick" => pick_now,
      "encounters" => !$game_system.encounter_disabled, "summary" => world, "sharing" => sharing.to_s, "starts" => comps.map { |id| [id, start_level(id)] },
      "log" => (log = MGQ_MpWorldStory.log_story) && keys ? values(log) : nil,
    }
  end

  # Reads the side the save notes the player took along in Iliasville, noting it from the story they
  # play first, see MGQ_MpStoryState.own_pick.
  #
  # @return [String, nil] See MGQ_MpStoryState::PICK_FIELD.
  def self.pick_now
    story = story_now
    MGQ_MpStoryState.own_pick(story[0], story[1])
    MGQ_MpStoryState.pick_note
  end

  # Reads the values of a story the DLL's catch-up reads (see keys): the switches and self switches
  # on and the variables set to a number, with the self switches of the Makina found.
  #
  # @param story [Array] The switches, variables and self switches.
  # @return [Hash] "s" (the switches on), "v" ([id, value] each) and "ss" (the self switches on).
  def self.values(story)
    tested = tested_keys
    switches = tested[0].select { |id| story[0][id] }
    # A Float goes as its floor, which holds a mark at a whole number exactly when the Float does.
    variables = tested[1].map { |id| (value = whole(story[1][id])) ? [id, value] : nil }.compact
    selves = tested[2].select { |key| story[2][key] }
    story[2].each { |key, on| selves << key if on && key[0] == FOUND_MAP && !tested[3][key] }
    { "s" => switches, "v" => variables, "ss" => selves }
  end

  # The keys the snapshot reads, kept per revision of the mapping.
  #
  # @return [Array] The switches, the variables, the self switches and the self switches by key.
  def self.tested_keys
    @tested ||= begin
      found = keys
      selves = {}
      found["selves"].each { |key| selves[key] = true }
      [found["switches"], found["variables"], found["selves"], selves]
    end
  end

  # Reads a story value as a whole number for the DLL.
  #
  # @param value [Object] The value.
  # @return [Integer, nil] The number; nil for one that is none.
  def self.whole(value)
    return value if value.is_a?(Integer)

    value.is_a?(Float) && value.finite? ? value.floor : nil
  end

  # Lists the roster as the DLL's catch-up reads it.
  #
  # @return [Array<Array>] Each companion's id, persona, base level and the highest level the game
  #   lets them reach (nil for none).
  def self.roster_entries
    MGQ_MpStoryState.roster_ids.map do |id|
      actor = $game_actors[id]
      next nil unless actor

      cap = actor.respond_to?(:max_level) ? actor.max_level(:base) : nil
      [id, actor.id, actor.base_level, cap.is_a?(Integer) ? cap : nil]
    end.compact
  end

  # Counts the items the DLL's catch-up reads (see keys).
  #
  # @return [Hash{String => Integer}] The counts by "i<id>", "w<id>" or "a<id>".
  def self.item_counts
    counts = {}
    counted_items.each { |key, item| counts[key] = $game_party.item_number(item) }
    counts
  end

  # Finds the items item_counts counts, once per revision of the mapping.
  #
  # @return [Array<Array(String, RPG::BaseItem)>] Each key, frozen, with its item.
  def self.counted_items
    return @counted if @counted && @counted_rev == @keys_rev

    found = {}
    (keys ? keys["items"] : []).each do |key|
      item = found.key?(key) ? nil : MGQ_MpGame.item(key[0, 1], key[1..-1].to_i)
      found[key.dup.freeze] = item if item
    end
    @counted_rev = @keys_rev
    @counted = found.to_a
  end

  # Lists the weapons and armors the party wears.
  #
  # @return [Array<String>] Each "w<id>" or "a<id>".
  def self.worn_items
    $game_party.all_members.flat_map do |actor|
      actor.respond_to?(:equips) ? actor.equips.compact.map { |item| worn_key(item) } : []
    end.compact.uniq
  end

  # Names a worn item as the counts do.
  #
  # @param item [RPG::EquipItem] The item.
  # @return [String, nil] "w<id>" or "a<id>"; nil for neither.
  def self.worn_key(item)
    return "w#{item.id}" if defined?(RPG::Weapon) && item.is_a?(RPG::Weapon)
    return "a#{item.id}" if defined?(RPG::Armor) && item.is_a?(RPG::Armor)

    nil
  end


  # Calls a catch-up topic of the DLL with the open world and, once after a load, the save's notes,
  # and keeps the notes it answers; forgets the question a quiet look kept, since the call may change
  # the notes the DLL decides by (see keep_quiet).
  #
  # @param topic [String] The topic.
  # @param request [Hash] The request.
  # @return [Hash, nil] The answer; nil when the DLL failed.
  def self.call(topic, request)
    @quiet_look = nil
    request = request.merge("world" => MGQ_MpWorldStory.world_id)
    request["ledger"] = $game_system.instance_variable_get(LEDGER) unless @ledger_sent
    answer = MGQ_Multiplayer::Bridge.call(topic, request)
    return nil unless answer.is_a?(Hash)

    @ledger_sent = true
    $game_system.instance_variable_set(LEDGER, answer["ledger"]) if answer["ledger"]
    answer
  end

  # Writes a note of the world's story into the save's notes, through the DLL.
  #
  # @param request [Hash] The note, see CatchupTopics in the DLL.
  def self.note(request)
    answer = call(NOTE_TOPIC, snapshot.merge(request))
    run(answer["actions"]) if answer
  end

  # Puts what a look answered among the story's changes that wait (MGQ_MpStoryState.wait), carried
  # out a slice each quiet frame in their order, and keeps the companions on a visit it names.
  #
  # @param answer [Hash] The answer.
  def self.apply(answer)
    waited = Array(answer["actions"]).map { |action| MGQ_MpStoryState.wait(action) }
    $game_system.instance_variable_set(WAITING_WORLD_FIELD, MGQ_MpWorldStory.world_id) if waited.include?(true)
    @visiting = Array(answer["visiting"]) if answer.key?("visiting")
  end

  # The world whose look gave the changes that wait, see apply.
  #
  # @return [String, nil] Its id, nil for none.
  def self.waiting_world
    $game_system && $game_system.instance_variable_get(WAITING_WORLD_FIELD)
  end

  # Carries out at once the changes another world's look gave that still wait, before the open
  # world's story is laid over the player's, so none of them is written over it. Called by
  # world_story.rbx.
  def self.settle_other_world
    from = waiting_world
    return if from.nil? || from == MGQ_MpWorldStory.world_id

    $game_system.instance_variable_set(WAITING_WORLD_FIELD, nil)
    MGQ_MpStoryState.carry_all("they came from the look of another world (#{from[0, 12]}), whose story the open world's replaces")
  end

  # Carries out the actions the DLL answered at once, in their order, each with the game's own
  # grant, each logged: the few log lines a note or a join's hold answers, which follow their call.
  #
  # @param actions [Array<Array>] The actions, see CatchupTopics in the DLL.
  def self.run(actions)
    Array(actions).each do |action|
      begin
        done = carry(action)
        log("#{action[0]}: #{done}") if done
      rescue => e
        log_once([:carry, action[0], e.class], "carrying out #{action[0]} failed: #{e.class}: #{e.message}")
      end
    end
  end

  # Reports whether an action of a look changes anything now, see MGQ_MpStoryState.carries: a skill
  # Luka lacks, a tell of gifts while changes wait before it, and every other.
  #
  # @param action [Array] The action: its name, then its fields.
  # @return [Boolean] Whether it does.
  def self.due?(action)
    case action[0]
    when "learn" then !MGQ_MpStoryState.knows?($game_actors[HERO], action[1])
    when "gifts" then MGQ_MpStoryState.waiting?
    else true
    end
  end

  # Reports whether the actions of a look may be carried out now: in the world whose look gave them
  # and outside every Raid World, but not over the story of another world (see settle_other_world),
  # see MGQ_MpStoryState.carries.
  #
  # The ledger counts them as given already, so leaving the world must not leave them undone.
  #
  # @return [Boolean] Whether they may.
  def self.ready?
    from = waiting_world
    !active? || from.nil? || from == MGQ_MpWorldStory.world_id
  end

  # Carries out one action of a look, see MGQ_MpStoryState.carries.
  #
  # @param action [Array] The action: its name, then its fields.
  # @return [String, nil] What it did, for the log, with its ids; nil for nothing, and for an
  #   action that logs itself (see CARRIED_TEXTS).
  def self.carry(action)
    done = carry_action(action)
    CARRIED_TEXTS.key?(action[0]) ? done : nil
  end

  # Carries out one action of a look, see carry.
  #
  # @param action [Array] The action: its name, then its fields.
  # @return [Object] What it did.
  def self.carry_action(action)
    case action[0]
    when "give" then give_row(action[1], action[2], action[3], action[4], action[5], action[6])
    when "learn" then give_row("skill", action[1], 1, action[2], true)
    when "gifts" then tell_gifts
    when "log" then log(action[1].gsub(/\{actor:(\d+)\}/) { actor_label($1.to_i) })
    when "join" then bring_in(action[1], action[2], action[3])
    when "raise" then raise_level(action[1], action[2])
    when "form" then take_form(action[1], action[2])
    when "leave" then take_away(action[1], action[2])
    when "dismiss" then dismiss(action[1])
    when "change" then change_actors(action[1], action[2], action[3])
    when "set" then set_value(:v, action[1], action[2])
    when "switch" then set_value(:s, action[1], action[2])
    when "setting" then settle(action[1], action[2], action[3], action[4])
    when "vehicles" then place_vehicles(action[1])
    when "replay" then MGQ_MpStoryReplay.derive(action[1], action[2])
    end
  end

  # Gives or takes what a row names, keeping what it gave for the next tell of gifts.
  #
  # @param kind [String] "skill", or "i", "w" or "a" for an item.
  # @param id [Integer] The skill or item.
  # @param amount [Integer] How many, below 0 to take.
  # @param key [String] The row, for the log.
  # @param gift [Boolean] Whether it counts among the gifts the next tell lists.
  # @param rarity [Integer, nil] The rarity its event makes a weapon or armor at, nil for none.
  # @return [String, nil] What was given or taken, with the row; nil for nothing.
  def self.give_row(kind, id, amount, key, gift, rarity = nil)
    given = give(kind == "skill" ? :skill : kind, id, amount, key, rarity)
    return nil unless given

    @gifts << given if gift && amount > 0
    "#{amount < 0 ? 'took ' : ''}#{given} (#{key})"
  end

  # Sets a switch or variable of the story as the DLL answered, as the multiplayer's own write, which
  # no story sends on as the player's.
  #
  # @param kind [Symbol] :s for a switch, :v for a variable.
  # @param id [Integer] Its id.
  # @param value [Object] The value.
  # @return [String] What was set, for the log.
  def self.set_value(kind, id, value)
    MGQ_MpStoryKeys.applying { kind == :s ? $game_switches[id] = value : $game_variables[id] = value }
    "#{kind}#{id} = #{value.inspect}"
  end

  # Moves a value of the player's own the story set to what the DLL found the latest step left, as the
  # multiplayer's own write, unless the map sets the encounters the other way now or the value tells
  # a place elsewhere.
  #
  # @param kind [String] "encounters", "v" or "s".
  # @param id [Integer] The variable, 0 for the encounters.
  # @param value [Object] The value.
  # @param site [String] The event that sets it.
  def self.settle(kind, id, value, site)
    encounters = kind == "encounters"
    now = encounters ? !$game_system.encounter_disabled : $game_variables[id]
    label = encounters ? "the random encounters" : "variable #{id}"
    return log_once([:own_encounters, $game_map.map_id], "left the random encounters to map #{$game_map.map_id}, whose event sets them the other way now") if encounters && map_sets_encounters?(value)
    return log_once([:elsewhere, site, $game_map.map_id], "left #{label} at #{now.inspect}: #{site} sets it where the player does not stand") unless at_site?(kind, id, site)

    MGQ_MpStoryKeys.applying { encounters ? $game_system.encounter_disabled = !value : $game_variables[id] = value }
    log("set #{label} from #{now.inspect} to #{value.inspect}, as #{site} of the story left it")
  end

  # Reports whether a setting may apply where the player stands: the random encounters anywhere, a
  # variable the game uses as a place (MGQ_MpStoryIds.place?) only on the map of the event that
  # sets it.
  #
  # A place the world's story set elsewhere, as where a game over returns the player, could send
  # them into another player's scene with no way out.
  #
  # @param kind [String] "encounters", "v" or "s".
  # @param id [Integer] The variable.
  # @param site [Array] The event that sets it, such as ["map", 6, 30, 2].
  # @return [Boolean] Whether it may.
  def self.at_site?(kind, id, site)
    return true unless kind == "v" && MGQ_MpStoryIds.place?(id)

    site.is_a?(Array) && site[0] == "map" && site[1] == $game_map.map_id ? true : false
  end

  # Reports whether an event of the player's map sets random encounters the other way: on the page
  # that applies now, as the story's values stand.
  #
  # Pages of an earlier step, such as the opening's, would otherwise keep the story's value away
  # for good.
  #
  # @param on [Boolean] Whether the story turns them on.
  # @return [Boolean] Whether one does.
  def self.map_sets_encounters?(on)
    $game_map.events.values.any? do |event|
      page = MGQ_MpGame.call(event, :find_proper_page)
      page && (page.list || []).any? { |command| command.code == ENCOUNTER_CODE && (command.parameters[0] != 0) != on }
    end
  end

  # Keeps the vehicles to the story as the DLL found it: one no event that gives it is behind the
  # player's story or the world's leaves its map (park_vehicle), one the tables give, the story
  # gave it before the world's log or its run was given up, that stands on no map comes to stand
  # beside the player (return_vehicle), and one only the log gave stays where its replay parked it,
  # off the map too where a later event of the log took it away.
  #
  # A vehicle the tables give that still stands on no map is kept for tile_for_left_off?.
  #
  # @param given [Array<Boolean, nil>] Whether the story gave each vehicle, by VEHICLE_TYPES: nil
  #   where only the world's log did.
  def self.place_vehicles(given)
    @left_off = []
    @left_off_at = player_spot
    VEHICLE_TYPES.each_with_index do |type, id|
      vehicle = $game_map.vehicle(type)
      next unless vehicle

      map_id = MGQ_MpGame.get(vehicle, :map_id).to_i
      if given[id]
        @left_off << type if map_id == 0 && !return_vehicle(type, vehicle)
      elsif given[id] == false && map_id != 0
        park_vehicle(type, vehicle, map_id)
      end
    end
  end

  # Takes a vehicle the story has not given yet off its map. A new game whose setup never ran keeps
  # the ship and Galda where the database parks them, on the field, and Galda flies anywhere. A
  # vehicle the player rides stays until they got off (got_off_early?), since taking it away midair
  # strands them.
  #
  # @param type [Symbol] The vehicle's type.
  # @param vehicle [Game_Vehicle] The vehicle.
  # @param map_id [Integer] The map it stands on.
  def self.park_vehicle(type, vehicle, map_id)
    if $game_player.vehicle.equal?(vehicle)
      @riding_early = true
      return log_once([:riding_early, type], "left the #{type} the story has not given yet while the player rides it")
    end
    vehicle.set_location(0, 0, 0)
    log("took the #{type} off map #{map_id}: no event that gives it is behind the story")
  end

  # Puts a vehicle the story gave that stands on no map beside the player (user decision
  # 2026-11-18, "Beside the player"), as the tables give it without the event that lands the player
  # on it; while no tile beside them takes it, it stays off (see tile_for_left_off?).
  #
  # @param type [Symbol] The vehicle's type.
  # @param vehicle [Game_Vehicle] The vehicle.
  # @return [Boolean] Whether it stands on a map now.
  def self.return_vehicle(type, vehicle)
    return true if $game_player.vehicle.equal?(vehicle)

    map_id = $game_map.map_id
    spot = spot_beside_player(type)
    unless spot
      log_once([:no_spot, type, map_id], "left the #{type} the story gave on no map: no tile beside the player on map #{map_id} takes it, a later look tries again")
      return false
    end

    vehicle.set_location(map_id, spot[0], spot[1])
    log("put the #{type} the story gave beside the player on map #{map_id} (#{spot[0]},#{spot[1]}): it stood on no map")
    true
  end

  # Reports whether the player came to a place where a tile beside them takes a vehicle place_vehicles
  # left on no map, so the next look follows the vehicles. A place is judged once.
  #
  # @return [Boolean] Whether one does.
  def self.tile_for_left_off?
    return false if @left_off.empty? || @left_off_at == player_spot

    @left_off_at = player_spot
    @left_off.any? { |type| spot_beside_player(type) }
  end

  # Tells where the player stands.
  #
  # @return [Array<Integer>] The map, x and y.
  def self.player_spot
    [$game_map.map_id, $game_player.x, $game_player.y]
  end

  # Finds the nearest tile around the player a vehicle can stand on, with no event on it, on a
  # field map, where the game's vehicles go.
  #
  # @param type [Symbol] The vehicle's type.
  # @return [Array<Integer>, nil] The tile's x and y, nil for none.
  def self.spot_beside_player(type)
    map = $game_map
    ground = VEHICLE_GROUND[type]
    return nil unless map.respond_to?(:field?) && map.field? && map.respond_to?(ground)

    (1..BESIDE_REACH).each do |reach|
      (-reach..reach).each do |dy|
        (-reach..reach).each do |dx|
          next unless [dx.abs, dy.abs].max == reach

          x = $game_player.x + dx
          y = $game_player.y + dy
          return [x, y] if map.valid?(x, y) && map.send(ground, x, y) && map.events_xy(x, y).empty?
        end
      end
    end
    nil
  end

  # Reports whether the player got off a vehicle that park_vehicle left while they rode it, which
  # the next look then takes away.
  #
  # @return [Boolean] Whether they did.
  def self.got_off_early?
    return false unless @riding_early && !$game_player.vehicle

    @riding_early = false
    true
  end

  # Asks for one look at everything once the player is free again: as their level rose.
  def self.level_up
    @audit_due = true if active?
  end

  # Runs an actor change in the player's game as the story's event does, through the game's
  # interpreter: each call in order, one only a first playthrough runs on a first playthrough
  # alone, and none whose change the character shows already (shows?).
  #
  # @param actor_id [Integer] The character's main persona.
  # @param site [String] The event that changes them.
  # @param calls [Array<Array>] Each call's name, whole numbers and whether only a first playthrough
  #   runs it.
  # @return [String] What it changed, for the log.
  def self.change_actors(actor_id, site, calls)
    interpreter = Game_Interpreter.new
    first = $game_variables[MGQ_MpStoryIds.playthrough].to_i == 0
    ran = calls.map do |name, ids, once|
      name = name.to_sym
      next if once && !first
      next log("skipped #{name} of #{site}: no call of the game the catch-up runs") unless ACTOR_CALLS.include?(name) && interpreter.respond_to?(name)
      next if shows?(name, ids)

      MGQ_MpCoopEvents.granting { interpreter.public_send(name, *ids) }
      shown = ids.size > LOGGED_NUMBERS ? ids.first(LOGGED_NUMBERS).join(", ") + ", ... (#{ids.size})" : ids.join(", ")
      "#{name}(#{shown})"
    end.compact
    ran.empty? ? "#{actor_label(actor_id)} shows what #{site} changes already" : "#{actor_label(actor_id)} took what #{site} changes: #{ran.join(', ')}"
  end

  # Reports whether a character shows what a call of an actor change does already, so it would
  # change nothing or give its items twice: the persona taken, the level reached, the item worn,
  # the stones set or the abilities equipped. Marks of the compendium never show, as setting one
  # twice changes nothing.
  #
  # @param name [Symbol] The call, one of ACTOR_CALLS.
  # @param ids [Array<Integer>] Its whole numbers, the character's persona first.
  # @return [Boolean] Whether it does; true for a character the game lacks.
  def self.shows?(name, ids)
    actor = $game_actors[ids[0]]
    return true unless actor

    case name
    when :persona_change then actor.id == ids[0]
    when :level_adjust then ids[1] ? actor.base_level >= ids[1] : false
    when :force_change_equip
      item = MGQ_MpGame.item(EQUIP_KINDS[ids[2]], ids[3])
      worn = actor.equips[ids[1] - 1]
      item && worn ? worn.class == item.class && worn.id == item.id : false
    when :change_actor_equip_stone
      worn = (actor.respond_to?(:base_equips) ? actor.base_equips : actor.equips)[ids[1]]
      worn && worn.respond_to?(:stones) ? worn.stones.compact.map(&:id) == ids[2..-1] : false
    when :change_actor_ability
      equipped = MGQ_MpGame.get(actor, :equip_abilities)
      equipped.is_a?(Hash) && equipped.values.flatten.sort == ids[1..-1].sort
    else false
    end
  end

  # Gives or takes what a row of the tables names.
  #
  # @param kind [Symbol, String] :skill, or "i", "w" or "a" for an item.
  # @param id [Integer] The skill or item.
  # @param amount [Integer] How many, below 0 to take.
  # @param key [String] The row, for the log.
  # @param rarity [Integer, nil] The rarity its event makes a weapon or armor at, nil for none.
  # @return [String, nil] What was given or taken, as shown, nil for nothing.
  def self.give(kind, id, amount, key, rarity = nil)
    if kind == :skill
      name = MGQ_MpStoryState.learn(id, false)
      return name.is_a?(String) ? name : nil
    end

    item = MGQ_MpGame.item(kind, id)
    unless item
      log("skipped #{kind}#{id} of #{key}: not in the game")
      return nil
    end

    if amount < 0
      $game_party.lose_item(item, -amount)
      return "#{item.name} x#{-amount}"
    end
    at_rarity(item, rarity) { MGQ_MpCoopEvents.granting { $game_party.gain_item(item, amount) } }
    amount > 1 ? "#{item.name} x#{amount}" : item.name
  end

  # Gives an enchanted weapon or armor at the rarity its event sets before giving it, which the game
  # reads as it makes the item: at any other the game finds no enchantments for it and fails.
  #
  # @param item [RPG::BaseItem] The item.
  # @param rarity [Integer, nil] The rarity, nil for none.
  # @yield Gives the item.
  def self.at_rarity(item, rarity)
    variable = defined?(NWConst::Var::ENCHANT_RARELITY_ID) ? NWConst::Var::ENCHANT_RARELITY_ID : nil
    return yield unless rarity && variable && item.respond_to?(:need_enchant?) && item.need_enchant?

    before = $game_variables[variable]
    MGQ_MpStoryKeys.applying { $game_variables[variable] = rarity }
    begin
      yield
    ensure
      MGQ_MpStoryKeys.applying { $game_variables[variable] = before }
    end
  end

  # Lists what the catch-up hands out by level that the world already unlocked, for the World
  # overview's Unlocks page: moving on from each part the world is past, the companions the world's
  # story got past or the world shares, and every Makina, which only a level unlocks.
  #
  # @return [Array<Unlock>] By level, then kind and name; none outside a Raid World.
  def self.unlocks
    return [] unless active? && keys

    answer = call(UNLOCKS_TOPIC, snapshot)
    return [] unless answer

    list = Array(answer["unlocks"]).map { |level, kind, id, name, got, due, gains| unlock_of(level, kind, id, name, got, due, gains) }.compact
    list.sort_by { |unlock| [unlock.level.to_i, UNLOCK_KINDS.index(unlock.kind), unlock.name] }
  rescue => e
    log_once(:unlocks, "listing what the catch-up hands out failed: #{e.class}: #{e.message}")
    []
  end

  # Names an unlock the DLL listed.
  #
  # @param level [Integer] Its level.
  # @param kind [String] "story", "companion" or "makina".
  # @param id [Integer, nil] The companion or the Makina.
  # @param name [String, nil] The part's name.
  # @param got [Boolean] Whether the player has it.
  # @param due [Boolean] Whether it comes at the next check.
  # @param gains [Array<Array>] What moving on brings along: kind, id and amount each.
  # @return [Unlock, nil] The unlock; nil for a Makina the game lacks.
  def self.unlock_of(level, kind, id, name, got, due, gains)
    case kind
    when "story" then Unlock.new(level, :story, name, nil, got, due, nil, gains_of(gains))
    when "companion" then Unlock.new(level, :companion, actor_name(id), nil, got, due, id, [])
    else
      item = MGQ_MpGame.item("i", id)
      item ? Unlock.new(level, :makina, item.name, item.respond_to?(:icon_index) ? item.icon_index : nil, got, due, id, []) : nil
    end
  end

  # Names what moving on from a part brings along.
  #
  # @param gains [Array<Array>] Each kind ("skill", "i", "w" or "a"), id and amount.
  # @return [Array<Gain>] Key items and unlocks first, then skills and items.
  def self.gains_of(gains)
    found = Array(gains).map do |kind, id, amount|
      gain = gain_of(kind == "skill" ? :skill : kind, id)
      gain && gain.tap { |named| named.amount = amount }
    end
    found.compact.sort_by { |gain| [GAIN_ORDER.index(gain.kind), gain.name] }
  end

  # Reads what an item or skill is, for gains_of.
  #
  # @param kind [Symbol, String] :skill, or the item's kind "i", "w" or "a".
  # @param id [Integer] The item or skill.
  # @return [Gain, nil] Without its amount; nil for one the game lacks.
  def self.gain_of(kind, id)
    if kind == :skill
      skill = $data_skills && $data_skills[id]
      return skill ? Gain.new(:skill, id, nil, 0, skill.name.to_s, skill.icon_index.to_i) : nil
    end

    item = MGQ_MpGame.item(kind, id)
    return nil unless item

    sort = kind == "i" && item.respond_to?(:key_item?) && item.key_item? ? :key : :item
    Gain.new(sort, id, kind, 0, item.name.to_s, item.icon_index.to_i)
  end

  # Reads the level the catch-up counts: the highest base level among the player's characters.
  #
  # @return [Integer, nil] The level, nil without characters.
  def self.counted_level
    roster_view[:best]
  rescue
    nil
  end

  # The highest base level among the roster's companions not on a visit (see counts?), with that
  # character's own highest level.
  #
  # @return [Hash] :best and :cap (nil without one).
  def self.roster_view
    best = MGQ_MpStoryState.roster.reject { |actor| visiting?(MGQ_MpStoryState.main_id(actor.id)) }.max_by { |actor| actor.base_level }
    { :best => best && best.base_level, :cap => best && best.max_level(:base) }
  end

  # Reports whether a companion is in the roster on a visit only, as the DLL's last look found.
  #
  # @param id [Integer] The companion's main persona.
  # @return [Boolean] Whether they are.
  def self.visiting?(id)
    @visiting.include?(id)
  end

  # Reports whether a character counts in the catch-up, toward the player's level and in the
  # catch-up experience: one of their own roster, not a story's temporary party, and not on a visit.
  #
  # @param actor [Game_Actor] The character.
  # @return [Boolean] Whether they do.
  def self.counts?(actor)
    main = MGQ_MpStoryState.main_id(actor.id)
    MGQ_MpStoryState.roster_ids.include?(main) && !visiting?(main)
  rescue
    true
  end

  # Reports whether a player of the world got an item, as gained notes it.
  #
  # @param id [Integer] The item.
  # @return [Boolean] Whether one did.
  def self.found?(id)
    $game_self_switches[[FOUND_MAP, id, FOUND_LETTER]] ? true : false
  end

  # Notes a Makina the player gained as found for the world, so every other player gets it by level.
  #
  # @param item [RPG::BaseItem, nil] The item.
  # @param amount [Integer] How many.
  def self.gained(item, amount)
    return unless amount.to_i > 0 && active? && item.is_a?(RPG::Item) && keys && keys["makina"].include?(item.id)

    key = [FOUND_MAP, item.id, FOUND_LETTER]
    return if $game_self_switches[key]

    $game_self_switches[key] = true
    log("noted #{item.name} as found for the world")
  rescue => e
    log_once(:found, "noting a found item failed: #{e.class}: #{e.message}")
  end

  # Notes every Makina the player holds as found for the world, as gained does for one they get, so
  # one got before the world noted it still reaches the other players by level. Runs before every
  # look at everything.
  def self.note_held_items
    return unless keys

    keys["makina"].each { |id| gained($data_items[id], 1) if $data_items[id] && $game_party.item_number($data_items[id]) > 0 }
  end


  # Logs what the story gave the player since the last tell, as shown (see give_row).
  #
  # No notice tells it, as one look can give more than a notice lists.
  def self.tell_gifts
    gifts = @gifts
    @gifts = []
    log("the story gave the player #{gifts.join(', ')}") unless gifts.empty?
  end

  # Asks the player whom they take along once they are free, when the DLL found their story went
  # past the choice of a side before the Great Decision without one, until they chose.
  #
  # A teller's scene ends the player's own choice before it sets the side when both play it at once,
  # and the side switches are each player's own in a Raid World, so the teller's choice is no help.
  #
  # @param lost [Boolean] Whether the story went past the choice without one.
  def self.ask_side(lost)
    # A battle's invite clears the message window, and the question with it.
    @asking_side = false if @asking_side && !$game_message.busy?
    return if @asking_side || !lost || !MGQ_MpOverworldSync.map_free? || MGQ_MpCoopEvents.mirroring? || $game_message.busy?

    @asking_side = true
    log("asking the player whom they take along: their story went past the choice of a side without one")
    $game_message.add("Your story went past the choice of whom you take along. Whom do you take along on your journey?")
    $game_message.choices.push("Alice", "Ilias")
    $game_message.choice_cancel_type = 0
    $game_message.choice_proc = Proc.new { |index| take_side(index == 0 ? :alice : :ilias) }
  end

  # Keeps the side the player chose in the save's notes and sets the side switches and brings the
  # companion the DLL's rule of the side names, as the choice in Iliasville does before the Great
  # Decision; the next look gives what the side's rows owe, as the Pocket Castle.
  #
  # @param side [Symbol] :alice or :ilias.
  def self.take_side(side)
    @asking_side = false
    name = side == :alice ? "Alice" : "Ilias"
    log("the player took #{name} along")
    story = story_now
    answer = MGQ_MpStoryState.side_answer("own" => MGQ_MpStoryState.side_story(story[0], story[1]), "chose" => side.to_s)
    MGQ_MpStoryState.note_pick(side)
    note("side" => side.to_s)
    @audit_due = true
    return log("set no side switches: the DLL answered nothing about the side") unless answer

    switches = Array(answer["switches"])
    return log("the player's story is on a route, whose side switches stay") if switches.empty?

    switches.each { |id, on| $game_switches[id] = on }
    joined = answer["companion"] && bring_in(answer["companion"], nil, "you took #{name} along")
    log("#{joined} joined the player's roster") if joined
  rescue => e
    log("taking a side failed: #{e.class}: #{e.message}")
  end

  # Notes that the orbs' event waits to play once the DLL found the player holds every orb before
  # the story moved on, once per session: the orbs the catch-up gave came without the call of an
  # orb's event, which only the player who plays it gets.
  #
  # @param due [Boolean] Whether the DLL found it due.
  def self.note_orbs(due)
    @orbs_now = due ? true : false
    return if @orbs_due || @orbs_played || !@orbs_now

    @orbs_due = true
    log("the player holds every orb of Part 2 at #{$game_variables[MGQ_MpStoryIds.main_progress]}: common event #{keys['orb_event']} waits to play once the player is free")
  end

  # Plays the orbs' event once the player is free on the map, unless the story moved on meanwhile.
  def self.play_orb_event
    return unless MGQ_MpOverworldSync.map_free? && !MGQ_MpWorldStory.queued?

    @orbs_due = false
    return unless MGQ_MpWorldStory.mode == :world && @orbs_now && keys && keys["orb_event"]

    @orbs_played = true
    event = keys["orb_event"]
    log("playing common event #{event} now")
    $game_map.interpreter.setup([MGQ_MpWorldStory.command(117, [event]), MGQ_MpWorldStory.command(0, [])], 0)
  end

  # Brings a companion into the player's roster as the game's own join does: the persona (unless
  # keeps_form?), recovered, into the team, or on standby through the game's own cut when it is full
  # or a story's temporary party plays; then raised to the join's level.
  #
  # @param persona [Integer] The persona that joins.
  # @param level [Integer, nil] The level they come at least at, nil for their own.
  # @param reason [String] Why, for the notice.
  # @return [String, nil] Who joined, at which level and why, for the log; nil when they were in
  #   the roster or the game lacks them.
  def self.bring_in(persona, level, reason)
    return nil unless $data_actors[persona]
    return nil if MGQ_MpStoryState.in_roster?(persona)

    @granting = true
    begin
      $game_party.persona_change(persona) if $game_party.respond_to?(:persona_change) && !keeps_form?(persona)
      actor = $game_actors[persona]
      actor.recover_all if actor && actor.respond_to?(:recover_all)
      temp = $game_party.respond_to?(:temp_actors_use?) && $game_party.temp_actors_use?
      temp ? $game_party.add_stand_actor(persona) : $game_party.add_actor(persona)
    ensure
      @granting = false
    end
    raise_level(persona, level)
    notice([:joined, persona], "#{actor_name(persona)} joined you.")
    actor = $game_actors[persona]
    "#{actor_label(persona)}#{actor ? " at level #{actor.base_level}" : ''} (#{reason})"
  end

  # Raises a companion to a level, as the story's level floors do; never lowers them.
  #
  # @param persona [Integer] The companion, in any persona.
  # @param level [Integer, nil] The level, nil for none.
  # @return [String, nil] Who rose to which level, for the log; nil when they were at it.
  def self.raise_level(persona, level)
    actor = level && $game_actors[persona]
    return nil unless actor && actor.base_level < level

    actor.change_level(level, false, :base)
    "#{actor_label(persona)} to level #{actor.base_level}"
  end

  # Turns a companion of the roster into the persona a join of theirs brings, as the game's own
  # join does.
  #
  # @param persona [Integer] The persona the join brings.
  # @param site [String] The join's site, for the log.
  # @return [String] Who took which persona, for the log.
  def self.take_form(persona, site)
    $game_party.persona_change(persona)
    "#{actor_label(persona)} (#{site})"
  end

  # Takes away a companion a story carried the player past the lasting removal of.
  #
  # @param actor [Integer] The companion's main persona.
  # @param sites [String] The removals' sites, for the log.
  # @return [String] Who left and by which removals, for the log.
  def self.take_away(actor, sites)
    $game_party.remove_actor(actor)
    notice([:left, actor], "#{actor_name(actor)} left with the story.")
    "#{actor_label(actor)} (#{sites})"
  end

  # Takes away a companion of the Alice and Ilias choice the player never had a right to, as the DLL
  # found: of the side they did not take along, or of a route they never played.
  #
  # @param actor [Integer] The companion's main persona.
  # @return [String] Who left, for the log.
  def self.dismiss(actor)
    $game_party.remove_actor(actor)
    notice([:left, actor], "#{actor_name(actor)} left you.")
    actor_label(actor)
  end

  # Reports whether a persona is one of a companion's other personas than the main one.
  #
  # @param persona [Integer] The persona.
  # @return [Boolean] Whether it is.
  def self.form?(persona)
    MGQ_MpStoryState.main_id(persona) != persona
  end

  # Reports whether a join of a companion's main persona keeps the other persona they are in, which
  # an actor change gave them before the join's gate let them in.
  #
  # @param persona [Integer] The persona the join brings.
  # @return [Boolean] Whether it does.
  def self.keeps_form?(persona)
    actor = $game_actors[persona]
    actor && !form?(persona) && actor.id != persona ? true : false
  end

  # Leaves out the game's own join of a companion of the Alice and Ilias choice the player has no
  # right to, in a Raid World as the DLL finds it and in a Classic party through coop_story.rbx;
  # and in a Raid World holds back a companion a story event of the player's own hands out before
  # the player's level reaches the join's gate, as the DLL finds it: the join waits for it instead.
  # A replay's join in a Raid World waits for the world's companion sharing and the join's level,
  # which the world's shared companions bring later (the one companion filter in the DLL); one of a
  # replay that went the player's own way is the player's own and waits for its gate.
  # During a replay, a held join counts after the run: the companion joins the party, so an event
  # that loops until they are in the party still ends, and the replay takes them back before it
  # keeps its changes (MGQ_MpStoryReplay::Replay#hold_back), asking the DLL once per replay.
  # Called before the game adds a companion to the party.
  #
  # @param actor_id [Integer] The companion, in any persona.
  # @return [Boolean] Whether the game's own join is left out.
  def self.hold_join?(actor_id)
    return false if @granting

    main = MGQ_MpStoryState.main_id(actor_id)
    return false if MGQ_MpStoryState.in_roster?(main)

    replay = defined?(MGQ_MpStoryReplay) && MGQ_MpStoryReplay.respond_to?(:running?) && MGQ_MpStoryReplay.running? ? MGQ_MpStoryReplay.current : nil
    return false if replay && replay.held_back?(main)
    return false unless join_held?(actor_id, main, replay)
    return true unless replay

    replay.hold_back(main)
    false
  rescue => e
    log("holding back a companion failed: #{e.class}: #{e.message}")
    false
  end

  # Decides whether a join is held, see hold_join?: refused, waiting for its gate, or refused for a
  # member of a Classic party.
  #
  # @param actor_id [Integer] The companion, in any persona.
  # @param main [Integer] The companion's main persona.
  # @param replay [MGQ_MpStoryReplay::Replay, nil] The replay that runs, nil for none.
  # @return [Boolean] Whether it is.
  def self.join_held?(actor_id, main, replay)
    return defined?(MGQ_MpCoopStory) && MGQ_MpCoopStory.refuses_join?(main, joining_site) ? true : false unless active?
    return false if keys.nil?

    own_way = replay && replay.own_way? ? true : false
    own_event = own_way || (!replay && MGQ_MpWorldStory.mode == :world && defined?(MGQ_MpCoopEvents) && MGQ_MpCoopEvents.telling?)
    answer = call(HOLD_TOPIC, "actor" => main, "site" => joining_site, "scope_only" => !own_event, "own" => values(story_now), "roster" => roster_entries,
                              "replay" => replay ? true : false, "own_way" => own_way, "sharing" => MGQ_MpWorld.companion_sharing.to_s, "start" => start_level(main))
    return false unless answer

    run(answer["actions"])
    return true if answer["refused"]

    gate = answer["gate"]
    return false unless gate

    notice([:held, main], "#{actor_name(actor_id)} joins you once you reach level #{gate}.")
    true
  end

  # Names the list a join comes from: the run a replay plays, else the map's page that runs.
  #
  # @return [Array, nil] The site, such as ["map", 134, 34, 4] or ["ce", 380]; nil while none runs.
  def self.joining_site
    replay = defined?(MGQ_MpStoryReplay) && MGQ_MpStoryReplay.respond_to?(:current) ? MGQ_MpStoryReplay.current : nil
    replay ? replay.site : running_page_site
  end

  # Names the map event page the map's interpreter runs as the catch-up tables' sites do.
  #
  # The page is found by its list, which the interpreter keeps while the event's shown page changes.
  #
  # @return [Array, nil] The site, such as ["map", 134, 34, 4], nil while no map event runs.
  def self.running_page_site
    interpreter = $game_map && $game_map.interpreter
    event_id = interpreter ? interpreter.event_id.to_i : 0
    event = event_id > 0 ? $game_map.events[event_id] : nil
    return nil unless event

    list = MGQ_MpGame.get(interpreter, :list)
    page = event.mgq_mp_pages.index { |candidate| candidate.list.equal?(list) }
    page ? ["map", $game_map.map_id, event_id, page + 1] : nil
  end

  # Notes the companions new in the player's roster that the world's shared list takes, as the DLL
  # found them: the story's companions, every one with battle recruits shared too. A companion on a
  # visit is noted only once they stay.
  #
  # @param sharable [Array<Integer>] The roster's companions the world's list takes.
  def self.note_roster(sharable)
    ids = MGQ_MpStoryState.roster_ids.reject { |id| visiting?(id) }
    fresh = ids - (@known_roster || [])
    @known_roster = ids
    return if MGQ_MpWorld.companion_sharing == :off || MGQ_MpWorldStory.world.nil?

    fresh.each { |id| @share_queue << id if sharable.include?(id) && !@share_queue.include?(id) }
  end

  # Writes the companions noted to the world's shared list, a few together.
  def self.send_shared
    return if @share_queue.empty? || @adding || MGQ_Multiplayer::Bridge.frame_number < @share_at

    ids = @share_queue.first(SHARE_BATCH)
    unless Relay.add(MGQ_MpWorldStory.world_id, ids)
      @share_at = MGQ_Multiplayer::Bridge.frame_number + START_FRAMES
      return log_once([:share_start, ids.size], "the DLL did not start adding #{ids.size} shared companions, trying again")
    end

    @adding = ids
    @share_queue -= ids
    @share_at = MGQ_Multiplayer::Bridge.frame_number + SHARE_FRAMES
    log("sharing #{ids.size} companions with the world: #{ids.join(', ')}")
  end

  # Takes the addition to the world's shared companions once it ended: failed, it goes again later.
  def self.read_shared
    outcome = MGQ_MpWorldStory::Relay.headers["companions"]
    return if outcome.nil? || outcome == "busy"

    ids = @adding
    @adding = nil
    return if outcome == "done"

    @share_queue = (ids + @share_queue).uniq
    @share_at = MGQ_Multiplayer::Bridge.frame_number + RETRY_FRAMES
    log("sharing companions with the world failed (#{outcome}): trying again later")
  end

  # Finds a companion's start level, the database's.
  #
  # @param id [Integer] The companion.
  # @return [Integer] The level.
  def self.start_level(id)
    data = $data_actors[id]
    data && data.respond_to?(:initial_level) ? data.initial_level.to_i : 1
  end

  # Names a companion for the log.
  #
  # @param id [Integer] The companion, in any persona.
  # @return [String] Such as "525 Sonya".
  def self.actor_label(id)
    MGQ_MpLog.named($data_actors, id)
  end

  # Names a companion for a notice.
  #
  # @param id [Integer] The companion, in any persona.
  # @return [String] Their name.
  def self.actor_name(id)
    data = $data_actors[id]
    data ? data.name.to_s : "A companion"
  end

  # Shows a notice of the catch-up in the mod's notification box.
  #
  # @param key [Object] What it is about, which a newer one replaces.
  # @param text [String] What it says.
  def self.notice(key, text)
    return MGQ_MpNotices.message([:catch_up, key], text, NOTICE_FRAMES) if defined?(MGQ_MpNotices)

    MGQ_MpOverworldSync.notice(text)
  end

  # The shared companions of the world at the relay, which the DLL adds to.
  module Relay
    # The topic that starts adding companions.
    ADD_TOPIC = "raid.companions.add"

    # Starts adding companions to the world's shared list.
    #
    # @param world [String] The world's id.
    # @param ids [Array<Integer>] The companions' actor ids.
    # @return [Boolean] Whether it started.
    def self.add(world, ids)
      MGQ_Multiplayer::Bridge.call(ADD_TOPIC, "world" => world.to_s, "ids" => ids) == true
    rescue => e
      MGQ_MpWorldCatchup.log("sharing companions failed: #{e.class}: #{e.message}")
      false
    end
  end

  MGQ_MpStoryState.carries(CARRIED_TEXTS.keys + SELF_LOGGED, self)
end

# Game hooks shared with other scripts, through core_hooks.rbx.

begin
  # After the map's update, the catch-up.
  MGQ_MpHooks.after(Game_Map, :update, "world_catchup", :world => true) { MGQ_MpWorldCatchup.tick }

  # A loaded save or a new game bring their own story and notes. Not after extract_save_contents,
  # which a duel's end calls too to put the game back.
  MGQ_MpHooks.after(DataManager.singleton_class, :load_game_without_rescue, "world_catchup") { |_index| MGQ_MpWorldCatchup.loaded }
  MGQ_MpHooks.after(DataManager.singleton_class, :setup_new_game, "world_catchup") { MGQ_MpWorldCatchup.loaded }

  # A level up may reach a gate: the catch-up looks at everything once.
  MGQ_MpHooks.after(Game_Actor, :level_up, "world_catchup", :world => true) { MGQ_MpWorldCatchup.level_up }
rescue => e
  MGQ_MpWorldCatchup.log("hooks FAILED: #{e.class}: #{e.message}")
end

# Game hooks of this script alone, through core_hooks.rbx.

begin
  # A Makina the player gets is found for the world.
  MGQ_MpHooks.after(Game_Party, :gain_item, "world_catchup", :world => true) { |item, amount, *_| MGQ_MpWorldCatchup.gained(item, amount) }

  # A companion a story event of the player's own hands out before the join's gate waits for it.
  MGQ_MpHooks.around(Game_Party, :add_actor, "world_catchup", :world => true) do |_party, args, original|
    MGQ_MpWorldCatchup.hold_join?(args[0]) ? nil : original.call
  end
  MGQ_MpHooks.around(Game_Party, :add_stand_actor, "world_catchup", :world => true) do |_party, args, original|
    MGQ_MpWorldCatchup.hold_join?(args[0]) ? nil : original.call
  end
rescue => e
  MGQ_MpWorldCatchup.log("party hooks FAILED: #{e.class}: #{e.message}")
end
