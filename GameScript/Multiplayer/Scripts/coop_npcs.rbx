#----------------------------------------------------------------
#  coop_npcs.rbx
#
#  Changelog:
#      Paulinchen  2026-12-24: Took the hook on the events' own movement out of the game while no other player's game moves them
#      Paulinchen  2026-12-15: Took the hooks that do nothing without an open world out of the game's methods meanwhile
#                            - Found who shares the map before each frame and told the DLL only once it changed
#      Paulinchen  2026-11-18: Built the lines of the events left to the player's own game only when they are written, not every frame
#      Paulinchen  2026-11-12: Skipped an event's own movement through a hook that builds no arguments or lambda per event and frame
#      Paulinchen  2026-11-05: Handed the DLL the events of the map as values
#      Paulinchen  2026-10-30: Left the Map Owner's sends and the follower's checks to the DLL, and read the events to follow when they changed
#      Paulinchen  2026-10-23: Left the events to the player's own game while it runs an event the player plays, then placed them
#      Paulinchen  2026-10-17: Left the events to the player's own game while a frozen raid boss fight resumes
#      Paulinchen  2026-10-12: Sent a newcomer the whole map again until it went out
#      Paulinchen  2026-10-11: Started anew on every map and moved no event before the whole map came
#      Paulinchen  2026-10-08: Shared the map through MGQ_MpCoop::Scope
#                            - Found the members on this map through MGQ_MpOverworldSync::Peers.on_this_map?
#      Paulinchen  2026-10-07: Registered the event hooks through core_hooks.rbx and named events through coop.rbx
#                            - Logged the Map Owner, whole maps, page turns, stuck events and ignored messages
#      Paulinchen  2026-10-06: Left out the party members whose connection is down
#                            - Took the tiles an event walks to catch up from overworld.rbx
#      Paulinchen  2026-10-04: Made the party's leader the Map Owner of the Pocket Castle
#                            - Let forced routes and events during the leader's story walk through party members
#                            - Renamed from mp_coop_npcs.rbx
#      Paulinchen  2026-10-03: Called the scripts that load before this one without asking whether they loaded
#                            - Sent messages and read the world through MGQ_MpOverworldSync
#                            - Logged through MGQ_MpLog
#      Paulinchen  2026-10-02: Followed the map's update through core_hooks.rbx
#                            - Took an event's page from coop.rbx, and dropped the unused role
#      Paulinchen  2026-09-30: Sent and took the party's messages through coop.rbx
#                            - Registered with overworld_sync.rbx for its messages
#                            - Moved into Patch/Multiplayer/Scripts as coop_npcs.rbx
#                            - Renamed from mp_npcs.rb, with the module MGQ_MpCoopNpcs
#                            - Created
#
#----------------------------------------------------------------

# The NPCs players share on a map: a party's members in a Classic world, everyone on it in a Raid
# World (see MGQ_MpCoop::Scope). Of those on a map, the one who entered it first is its Map Owner:
# their game moves the map's events as the game does, and tells the others where each stands, which
# way it faces and which page it shows. The others' games stop moving events on their own and walk
# them where the Map Owner's are. In a Classic world players outside the party, or on other maps,
# share nothing: each moves their own NPCs. Every map has its own Map Owner, which changes as
# players come and go; the world's creator plays no part in this. Who shares the map and who its
# Map Owner is this script finds; what the Map Owner sent and to whom, and what a follower takes, are
# the DLL's (MGQOnline.Game's NpcSync), which this script tells once it changed.
#
# It must never interrupt the game, so every entry point rescues.
module MGQ_MpCoopNpcs
  # The topic that tells the DLL who shares the map and its Map Owner, once it changed.
  UPDATE_TOPIC = "npcs.update"

  # The event of whether the Map Owner's events are needed now and of the revision of those to
  # follow, once one changed.
  DUE_EVENT = "npcs.due"

  # The topic that hands the DLL the Map Owner's events when the frame asks for them.
  SNAPSHOT_TOPIC = "npcs.snapshot"

  # The topic that reads the Map Owner's events the player's game follows.
  TARGETS_TOPIC = "npcs.targets"

  # Frames an event may fail to walk to its place before it moves there at once.
  STUCK_FRAMES = 60

  # Tiles within which an approaching event notices another player sharing the map, as the game's
  # own check does for the player.
  NEAR_TILES = 20

  # The player's part on the map: :owner, :follower, or nil while nobody shares it.
  @role = nil
  # The Map Owner of the player's map, :me for the player, nil while nobody shares it.
  @map_owner = nil
  # What the DLL told of the events last, see DUE_EVENT; nil before the first.
  @due = nil
  # The revision of the Map Owner's events the player's game read last.
  @revision = 0
  # The Map Owner's events the player's game follows, see targets.
  @targets = {}
  # Frames each event failed to walk to its place, by its id.
  @stuck = {}
  # The ghosts of the others sharing the map, which block events and draw approaching ones.
  @blockers = []
  # The map the player's part belongs to.
  @map_id = nil
  # Whether the follower's own event ran on the last frame, see playing?.
  @playing = false

  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "co-op npcs"

  # Reports whether another player's game moves this map's events: never while the player resumes
  # a frozen raid boss fight, whose scene put the events where they stood at its battle (see
  # battles_raid_freeze.rbx), nor while an event the player plays runs (see playing?).
  #
  # @return [Boolean] Whether it does.
  def self.following?
    @role == :follower && !resuming? && !@playing
  end

  # Reports whether the map's interpreter runs an event the player plays in their own game, such
  # as their own story or an autorun, and not another player's story they watch.
  #
  # Its move routes wait for events the Map Owner's places would hold elsewhere for good.
  #
  # @return [Boolean] Whether it does.
  def self.playing?
    $game_map.interpreter.running? && !(defined?(MGQ_MpCoopScene) && MGQ_MpCoopScene.watching?)
  end

  # Reports whether the player resumes a frozen raid boss fight, see MGQ_MpRaidFreeze.resuming?.
  #
  # @return [Boolean] Whether they do.
  def self.resuming?
    defined?(MGQ_MpRaidFreeze) && MGQ_MpRaidFreeze.resuming? ? true : false
  end

  # Lists the others the player shares the map with whose connection stands, see
  # MGQ_MpCoop::Scope.peers_here.
  #
  # A Map Owner whose connection is down would hold every NPC still until they are forgotten.
  #
  # @return [Array<MGQ_MpOverworldSync::Peers::Peer>] The players.
  def self.peers_here
    MGQ_MpCoop::Scope.peers_here
  end

  # Finds the Map Owner among the players sharing the map: its sync host (see
  # MGQ_MpCoop::Scope.sync_host), or on the Pocket Castle's maps of a Classic world the party's
  # leader while they are there (see coop_castle.rbx).
  #
  # @param members [Array<MGQ_MpOverworldSync::Peers::Peer>] The others sharing the map.
  # @return [MGQ_MpOverworldSync::Peers::Peer, Symbol] The player, or :me for the player.
  def self.owner(members)
    castle = defined?(MGQ_MpCoopCastle) && MGQ_MpCoopCastle.owner(members)
    return castle if castle

    MGQ_MpCoop::Scope.sync_host(members)
  end

  # Finds who shares the map and its Map Owner and tells the DLL once that changed. Called before
  # every frame in a world, so the DLL judges the frame's messages by the map the player is on. A
  # new map starts anew, as a new part does: what the last map's events did means nothing for this
  # one's.
  def self.tell_frame
    return unless $game_map && $game_player

    members = peers_here
    @map_owner = members.empty? ? nil : owner(members)
    role = @map_owner.nil? ? nil : (@map_owner == :me ? :owner : :follower)
    note_owner(@map_owner, members)
    start_anew(role) if role != @role || $game_map.map_id != @map_id
    @blockers = members.map(&:ghost).compact
    arrivals = {}
    members.each { |peer| arrivals[peer.seat] = peer.state["since"].to_s } if role == :owner
    seat = role == :owner ? -1 : (@map_owner && @map_owner.seat)
    MGQ_Multiplayer::Bridge.tell(UPDATE_TOPIC, [@map_id, seat, arrivals]) { { "map" => @map_id, "owner" => seat, "arrivals" => arrivals } }
  end

  # Takes what the DLL found over the map and its Map Owner, see DUE_EVENT.
  #
  # @param due [Hash] "snapshot" and "revision".
  def self.take_due(due)
    @due = due
  end

  # Follows the map for one frame: hands the DLL the events when it needs them, reads those to
  # follow once they changed, and as a follower walks them. Called after the map's own update,
  # behind other screens too.
  def self.update
    return unless @due && $game_map.map_id == @map_id

    send_events if @due["snapshot"]
    read_targets(@map_owner) if @due["revision"] != @revision
    follow if @role == :follower
  rescue => e
    log_once(:update, "update failed: #{e.class}: #{e.message}")
  end

  # Starts a new part, or the same on a new map, forgetting the old one's events and how they walked.
  #
  # @param role [Symbol, nil] The new part.
  def self.start_anew(role)
    @role = role
    MGQ_MpHooks.as_follower(role == :follower)
    @map_id = $game_map.map_id
    @targets = {}
    @stuck = {}
    @playing = false
  end

  # Hands the DLL every event of the map, which sends them to a newcomer and on its beat what
  # changed to everyone, and logs the events whose page changed, which means the story moved on.
  def self.send_events
    map = $game_map.map_id
    events = $game_map.events.map { |id, event| [id] + event.mgq_mp_npc_state }
    answer = MGQ_Multiplayer::Bridge.call(SNAPSHOT_TOPIC, "map" => map, "events" => events)
    return unless answer.is_a?(Hash)

    answer["turned"].each do |id, from, to|
      log("event #{id}#{MGQ_MpCoop.event_name(id)} on map #{map} turned to page #{to} from #{from}, told the others")
    end
  end

  # Reads the Map Owner's events the player's game follows, and places every event at once when a
  # whole map came while the player follows.
  #
  # @param map_owner [MGQ_MpOverworldSync::Peers::Peer, Symbol, nil] The Map Owner.
  def self.read_targets(map_owner)
    answer = MGQ_Multiplayer::Bridge.call(TARGETS_TOPIC)
    return unless answer.is_a?(Hash)

    @revision = answer["revision"]
    @targets = answer["targets"]
    return unless answer["whole"] && following?

    log("took all #{@targets.size} event(s) of map #{$game_map.map_id} from #{MGQ_MpOverworldSync.who(map_owner)}, placing them")
    @targets.each { |id, state| place($game_map.events[id], state) }
  end

  # Logs the Map Owner of the player's map once it, or the map, changed, with why it is them.
  #
  # @param owner [MGQ_MpOverworldSync::Peers::Peer, Symbol, nil] The Map Owner, :me for the player,
  #   nil while nobody shares the map.
  # @param members [Array<MGQ_MpOverworldSync::Peers::Peer>] The others sharing the map.
  def self.note_owner(owner, members)
    key = [$game_map.map_id, owner == :me ? :me : (owner && owner.state["id"])]
    return if key == @logged_owner

    had_owner = @logged_owner && @logged_owner[1]
    @logged_owner = key
    unless owner
      return had_owner ? log("map #{$game_map.map_id}: each game moves its own NPCs, nobody shares the map") : nil
    end

    castle = defined?(MGQ_MpCoopCastle) && MGQ_MpCoopCastle.owner(members) ? "the party's leader in the Pocket Castle" : "entered the map first"
    log("map #{$game_map.map_id}: the Map Owner is #{MGQ_MpOverworldSync.who(owner)} (#{castle}), so the player's game #{owner == :me ? 'moves the NPCs and tells' : 'follows the NPCs of'} #{members.map { |peer| peer.state['name'] }.join(', ')}")
  rescue => e
    log_once(:note_owner, "naming the Map Owner failed: #{e.class}: #{e.message}")
  end

  # The Map Owner's events the player's game follows.
  #
  # @return [Hash{Integer => Array<Integer>}] Each event's x, y, facing and page by its id.
  def self.targets
    @targets
  end

  # Finds a page of an event, as the Map Owner's game shows it.
  #
  # @param event [Game_Event, nil] The event.
  # @param index [Integer] The page's index, below 0 for none.
  # @return [RPG::Event::Page, nil] The page, nil for none.
  def self.page_of(event, index)
    event && index >= 0 ? event.mgq_mp_pages[index] : nil
  end

  # Walks every event toward where the Map Owner's stands, unless the player resumes a frozen raid
  # boss fight or an event the player plays runs (see playing?), after which every event moves to
  # its place at once.
  def self.follow
    return log_once([:resuming, $game_map.map_id], "left the events of map #{$game_map.map_id} where they are: the player resumes a frozen raid boss fight") if resuming?

    if playing?
      @playing = true
      event_id = $game_map.interpreter.event_id
      return log_once([:playing, $game_map.map_id, event_id]) { "left the events of map #{$game_map.map_id} to the player's own game: it runs event #{event_id}" }
    end
    return snap if @playing

    @targets.each { |id, state| walk($game_map.events[id], id, state) }
  end

  # Moves every event to where the Map Owner's stands at once, as the event the player played ended.
  def self.snap
    @playing = false
    log("the player's own event on map #{$game_map.map_id} ended: moved #{@targets.size} event(s) to the Map Owner's places")
    @targets.each { |id, state| place($game_map.events[id], state) }
  end

  # Walks an event a step toward its place, or moves it there at once when it is far or stuck.
  #
  # An event talking to the player or moved by one of the player's own events stays where it is,
  # and so does an event on another page than the Map Owner's, which means another story state.
  #
  # @param event [Game_Event, nil] The event.
  # @param id [Integer] Its id.
  # @param state [Array<Integer>] Its place: x, y, facing and page.
  def self.walk(event, id, state)
    return unless event && event.mgq_mp_npc_free?
    unless event.mgq_mp_page == state[3]
      return log_once([:page, $game_map.map_id, id, event.mgq_mp_page, state[3]]) do
        "event #{id}#{MGQ_MpCoop.event_name(id)} on map #{$game_map.map_id} stays the player's own: page #{event.mgq_mp_page} here, #{state[3]} at the Map Owner's"
      end
    end
    return if event.moving?

    x, y, direction = state
    dx = x - event.x
    dy = y - event.y
    if dx == 0 && dy == 0
      @stuck.delete(id)
      event.mgq_mp_npc_face(direction)
    elsif dx.abs + dy.abs > MGQ_MpOverworld::CATCH_UP_TILES || (@stuck[id] = @stuck[id].to_i + 1) > STUCK_FRAMES
      log_once([:stuck, $game_map.map_id, id], "event #{id}#{MGQ_MpCoop.event_name(id)} on map #{$game_map.map_id} was stuck for #{STUCK_FRAMES} frames, moved it at once") if @stuck[id].to_i > STUCK_FRAMES
      @stuck.delete(id)
      place(event, state)
    else
      event.move_straight(dx.abs >= dy.abs ? (dx > 0 ? 6 : 4) : (dy > 0 ? 2 : 8))
    end
  end

  # Moves an event to its place at once.
  #
  # @param event [Game_Event, nil] The event.
  # @param state [Array<Integer>] Its place: x, y, facing and page.
  def self.place(event, state)
    return unless event && event.mgq_mp_npc_free? && event.mgq_mp_page == state[3]

    event.moveto(state[0], state[1])
    event.mgq_mp_npc_face(state[2])
  end

  # Reports whether another player sharing the map stands on a tile, which an event cannot walk onto.
  #
  # @param x [Integer] The tile's x.
  # @param y [Integer] The tile's y.
  # @return [Boolean] Whether one does.
  def self.member_at?(x, y)
    @blockers.any? { |ghost| ghost.x == x && ghost.y == y }
  end

  # Finds whom an approaching event goes for on the Map Owner's map: the nearest of the player and
  # the others sharing the map.
  #
  # @param event [Game_Event] The event.
  # @return [Game_Character, nil] The other's ghost when one is nearer than the player, else nil.
  def self.nearest_member(event)
    return nil unless @role == :owner

    distance = lambda { |character| event.distance_x_from(character.x).abs + event.distance_y_from(character.y).abs }
    nearest = @blockers.min_by { |ghost| distance.call(ghost) }
    nearest && distance.call(nearest) < distance.call($game_player) ? nearest : nil
  end

  # Reports whether another player sharing the map is near enough for an approaching event to notice them.
  #
  # @param event [Game_Event] The event.
  # @return [Boolean] Whether one is.
  def self.member_near?(event)
    @role == :owner && @blockers.any? { |ghost| event.distance_x_from(ghost.x).abs + event.distance_y_from(ghost.y).abs < NEAR_TILES }
  end
end

# What the party's NPCs ask of an event.

class Game_Event
  # Tells where the event stands, which way it faces and which page it shows.
  #
  # @return [Array<Integer>] x, y, facing and the page's index, -1 for none, as when erased.
  def mgq_mp_npc_state
    [@x, @y, @direction, mgq_mp_page]
  end

  # Reports whether the Map Owner may move the event here: not while it talks to the player or
  # one of the player's own events moves it.
  #
  # @return [Boolean] Whether it may.
  def mgq_mp_npc_free?
    !@locked && !@move_route_forcing
  end

  # Turns the event to a facing, as far as the event lets itself be turned.
  #
  # @param direction [Integer] The facing.
  def mgq_mp_npc_face(direction)
    set_direction(direction) if direction > 0 && direction != @direction
  end
end

# Game hooks, through core_hooks.rbx.

begin
  # An event moves on its own, unless the Map Owner's game moves it.
  MGQ_MpHooks.around(Game_Event, :update_self_movement, "coop_npcs", :follower => true, :lend => true) { |_event, _args, original| original.call unless MGQ_MpCoopNpcs.following? }

  # Whether an event collides with a character on a tile, another player sharing the map included
  # while the event walks on its own. A story moves its events on routes it waits for, which a
  # player standing in the way would hold up for good, so the others never block a forced route or
  # an event while the player tells the story.
  MGQ_MpHooks.around(Game_Event, :collide_with_characters?, "coop_npcs", :world => true, :lend => true) do |event, args, original|
    next true if original.call
    next false if event.move_route_forcing || !event.normal_priority? || (MGQ_MpCoopEvents.telling? rescue false)

    MGQ_MpCoopNpcs.member_at?(args[0], args[1])
  end

  # Whether the player, or on the Map Owner's map another player sharing it, is near enough for an
  # approaching event to go for them.
  MGQ_MpHooks.around(Game_Event, :near_the_player?, "coop_npcs", :world => true, :lend => true) { |event, _args, original| original.call || MGQ_MpCoopNpcs.member_near?(event) }

  # An approaching event walks toward the nearest player sharing the map, the player unless another
  # is nearer.
  MGQ_MpHooks.around(Game_Event, :move_toward_player, "coop_npcs", :world => true) do |event, _args, original|
    member = MGQ_MpCoopNpcs.nearest_member(event)
    member ? event.move_toward_character(member) : original.call
  end
rescue => e
  MGQ_MpCoopNpcs.log("event hooks FAILED: #{e.class}: #{e.message}")
end

begin
  MGQ_MpOverworldSync.on_frame { |in_world| MGQ_MpCoopNpcs.tell_frame if in_world }
  MGQ_Multiplayer::Bridge.on(MGQ_MpCoopNpcs::DUE_EVENT) { |due| MGQ_MpCoopNpcs.take_due(due) }

  # After the map's update, its events for the party.
  MGQ_MpHooks.after(Game_Map, :update, "coop_npcs", :world => true) { MGQ_MpCoopNpcs.update }
rescue => e
  MGQ_MpCoopNpcs.log("map hook FAILED: #{e.class}: #{e.message}")
end
