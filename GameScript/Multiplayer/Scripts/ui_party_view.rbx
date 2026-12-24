#----------------------------------------------------------------
#  ui_party_view.rbx
#
#  Changelog:
#      Paulinchen  2026-12-24: Drew the details of the party view in the player's look, the names of its stats and keys in its color
#                            - Drew the whole party view as one component of its scene, so its list keeps its place in the box at every screen size
#      Paulinchen  2026-12-21: Read the way to the next levels and the bars' texts through the Mod Framework
#      Paulinchen  2026-11-18: Laid the party view out as a box of the list, a pane of the character's bars and art, and a band of
#                              its stats and trait in place of the game's pane
#                            - Showed the framework's key help in the band in place of the game's line
#                            - Drew the bars as the Leader HUD draws its bars, a little darker
#                            - Named the Character menu's keys in the band while it is open, since the box's keys wait until it closes
#                            - Left the band's key help empty while another window or dialog over the party view holds the keys
#                            - Drew the HP and MP bars' border 15 % darker than the Leader HUD's, as the level bars' border
#                            - Showed each character's bars at once while browsing, not draining from the last character's
#      Paulinchen  2026-11-16: Made the frame's detail pane a key help line taller, so the key help at its corner covers no value
#                            - Showed only the formation, its list over its detail pane in a frame in the middle of the screen
#                            - Drew the Effects window's back whole and sized it to its widest line, two columns only where a group's lines fit
#                            - Drew the Effects window in the Equipment Window's look and words, sized to the character's effects, named
#                              every character by its own name and left the Character menu's title out
#                            - Logged an answer that did not go out
#                            - Showed what a character's gear, abilities, job and race add up to in the Effects window
#                            - Created
#
#----------------------------------------------------------------

# The party view: "See party" in another player's menu asks their game for its party, a small wait
# box shows while it answers, then the game's own Party Formation screen opens on their rebuilt
# characters, only to look at, as a box of their formation alone in the middle of the screen: the
# game's list at its top left, beside it the character's name, bars and art, and across the bottom
# their stats and trait (see Details). A click on a character there opens the Character menu, whose
# choices open the game's Status, Equip and Abilities screens of that character, also only to look
# at, or the Effects window of what its gear, abilities, job and race add up to. The owner's game
# answers every ask in any scene without showing anything. The rules of the ask and the answer are
# MGQOnline.Game's PartyView; this script gathers the party, routes, rebuilds, draws and logs.
#
# It must never interrupt the game, so every entry point rescues.
module MGQ_MpPartyView
  # The Mod Framework's interface.
  UI = Mod_Framework::UI

  # The field that marks the party view's messages, with "ask" or the answer's kind.
  FIELD = "party_view"

  # The topics of the ask and the answer, see PartyViewTopics.
  ASK_TOPIC = "party_view.ask"
  REPLY_TOPIC = "party_view.reply"
  TAKE_TOPIC = "party_view.take"
  STATE_TOPIC = "party_view.state"

  # The answer that carries the party.
  PARTY = "party"

  # The wait box's id, its name while the player arranges the boxes, and its size.
  WAIT_ID = :mgq_online_party_view
  WAIT_PLACE = "Wait box"
  WAIT_SIZE = [360, 120]

  # The wait box's title.
  WAIT_TITLE = "Party of %s"

  # How often the wait box reads the view's state.
  READ_FRAMES = 15

  # Frames the Players window waits for a free map to open again after the party view.
  REOPEN_FRAMES = 120

  # The Frontline's places, the characters that fight without squads.
  FRONTLINE = 4

  # The name of the choice in another player's menu.
  SEE_PARTY = "See party"

  # The game's party list of the Party Formation, which the party view patches.
  PARTY_LIST = "Foo::PTEdit::Window_PartyMember"

  # The game's windows of the Party Formation the box leaves out: the detail pane, the companion
  # list and the sort line.
  LEFT_OUT = ["Foo::PTEdit::Window_ActorStatus", "Foo::PTEdit::Window_WaitMember", "Foo::PTEdit::Window_SortEval"]

  # The box's width and height: the map shows around it as behind every game menu.
  BOX = [512, 384]

  # The party list's width and height at the box's top left: a quarter of its width, six of the
  # game's rows of 28 px, a longer party scrolling.
  LIST = [128, 200]

  # The width of the list's rows inside its frame, 8 px at either side, to which the framework sizes
  # the game's window: a row's line above it draws only where it fits the list whole.
  LIST_ROWS = LIST[0] - 2 * 8

  # The base level's bar's name.
  LEVEL_NAME = "Level"

  # The game's parameters the band's stats show, Attack to Dexterity; Max HP and Max MP are the
  # numbers of the HP and MP bars.
  STAT_PARAMS = [2, 3, 4, 5, 6, 7]

  # The names of the band's own stats, as the Party Sheet and the Status screen name them.
  MAX_SP = "Max SP"
  AFFECTION = "Affection"

  # What Luka's Affection reads, as the game's pane writes it.
  NO_AFFECTION = "-----"

  # How a trait's title reads.
  TRAIT_TITLE = "Trait: %s"

  # The Character menu's choices and the game's scene each opens; Effects opens the Effects window.
  CHARACTER_SCENES = [["Status", :Scene_Status], ["Equipment", :Scene_Equip], ["Abilities", :Scene_Ability], ["Effects", nil]]

  # The Effects window's id.
  EFFECTS_ID = :mgq_online_party_effects

  # The Effects window's title: the companion.
  EFFECTS_TITLE = "Effects of %s"

  # The Effects window's tabs: each one's id and name, the count after it.
  EFFECTS_TABS = [[:skill_types, "Skill Types"], [:effects, "Effects"], [:boosts, "Boosts"]]

  # What a tab without entries says.
  NONE = "None."

  # What follows a sealed skill type.
  SEALED = " (sealed)"

  # What follows an effect the game applies several times.
  TIMES = " ×%d"

  # The game's keybinds that step the character, Q and W in Classic.
  CHARACTER_HOTKEYS = [:game_previous_page, :game_next_page]

  # The Effects window's key help, in the Equipment Window's words.
  EFFECTS_KEYS = [{ :key => "Tab", :text => "Next tab" }, { :hotkey => CHARACTER_HOTKEYS, :text => "Character" }, { :button => :B, :text => "Close" }]

  # The group each place of the player's squad answers.
  GROUPS = { :front => "front", :bench => "back", :cut => "out" }

  # What the wait box says in each state, the player's name for %s.
  WAIT_TEXTS = {
    "reading" => "Reading the party . . .",
    "silent" => "%s's game did not answer.",
    "battle" => "%s is in a battle.",
    "story" => "%s is in a story scene with another party.",
    "data" => "%s's game data differs from yours.",
    "away" => "%s's connection is down.",
    "gone" => "%s left the world.",
    "none" => "%s's party could not be shown.",
  }

  # What the log says of a state without a party.
  STATE_LOGS = { "battle" => "in a battle", "story" => "a story party", "data" => "game data differs", "silent" => "no answer after 5 s", "gone" => "left the world" }

  # Why "See party" may not run while an event, a message or the chat box takes over.
  TAKEN_OVER = "an event, a message or the chat box took over"

  # How the log names where "See party" was chosen.
  SOURCES = { :map => "their menu on the map", :players => "the Players window", :chat => "the chat" }

  # A party asked for: the player, the seat asked, their name and whether the Players window
  # offered it.
  Asked = Struct.new(:peer, :seat, :name, :players)

  # The party view while it shows: the party asked for, the rebuilt characters and their groups.
  Shown = Struct.new(:asked, :characters, :groups)

  # The party asked for, while the wait box waits on it.
  @asked = nil

  # The wait box's handle, nil while it is closed.
  @wait = nil

  # The view's state the wait box read last, and the frame it read it in.
  @state = nil
  @read_at = nil

  # Why the script closed the wait box, for the log.
  @closing = nil

  # The party view while it shows.
  @shown = nil

  # The character the Effects window shows, and what its gear, abilities, job and race add up to.
  @effects_of = nil
  @effects = nil

  # The player whose row the Players window opens on again, and the frame the party view ended in.
  @reopen = nil

  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "party view"

  # Hands a party view message to the side it is for: an ask to the owner's answer, an answer to
  # the viewer.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer, nil] Who sent it.
  # @param message [Hash] Its fields, the body under :payload.
  def self.routed(peer, message)
    return log_once(:no_peer, "dropped a party view message from a game that told no state yet") unless peer
    return log_once(:server, "dropped a party view message: the battle server has no party") if defined?(MGQ_MpBattlesServed) && MGQ_MpBattlesServed.server?

    message[FIELD] == "ask" ? answer(peer, message) : take(peer, message)
  rescue => e
    log("a party view message of #{MGQ_MpOverworldSync.who(peer)} FAILED: #{e.class}: #{e.message}")
  end

  # Answers another player's ask with the player's real party, or why none, as MGQOnline.Game's
  # PartyView decides; an ask too soon after the last of that seat is dropped.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] Who asked.
  # @param message [Hash] The ask.
  def self.answer(peer, message)
    story = $game_party.respond_to?(:temp_actors_use?) && $game_party.temp_actors_use? ? true : false
    kind = MGQ_Multiplayer::Bridge.call(REPLY_TOPIC, "seat" => peer.seat, "battle" => $game_party.in_battle ? true : false, "story" => story)
    return unless kind.is_a?(String)

    fields = { FIELD => kind, "ask" => message["ask"].to_i }
    return tell_answer(peer, fields, "", "answered: #{STATE_LOGS[kind] || kind}") unless kind == PARTY

    characters = own_characters
    fields.update("game" => MGQ_MpActors::Builds.game, "groups" => groups_of(characters), "now" => characters.map { |actor| now_of(actor) })
    body = MGQ_MpActors::Builds.write(characters)
    tell_answer(peer, fields, body, "sent #{characters.size} characters, #{body.bytesize} bytes")
  rescue => e
    log("answering #{MGQ_MpOverworldSync.who(peer)} FAILED: #{e.class}: #{e.message}")
  end

  # Sends an answer to the asking seat and logs it, or that it did not go out.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] Who asked.
  # @param fields [Hash] The answer's fields.
  # @param body [String] The build text, empty without a party.
  # @param what [String] What it answered, for the log.
  def self.tell_answer(peer, fields, body, what)
    sent = MGQ_MpOverworldSync.tell(peer.seat, fields, body)
    asked = "#{MGQ_MpOverworldSync.who(peer)} asked for the party (ask #{fields['ask']})"
    log(sent ? "#{asked}: #{what}" : "#{asked}: the answer did not go out, see the bridge's log")
  end

  # Lists the player's characters as their Party Formation orders them: those that exist, at most
  # as many as a battle takes, Luka included.
  #
  # @return [Array<Game_Actor>] The characters.
  def self.own_characters
    $game_party.all_members.select(&:exist?).first(MGQ_MpBattlesCoop::MOST_CHARACTERS)
  end

  # Tells where each character stands in the formation: with squads by the player's squad, else
  # the first four in the Frontline and the rest in the Backline.
  #
  # @param characters [Array<Game_Actor>] The characters, in order.
  # @return [Array<String>] "front", "back" or "out" each.
  def self.groups_of(characters)
    squad = MGQ_MpCoopSquad
    characters.each_with_index.map do |actor, index|
      squad.squads? ? GROUPS.fetch(squad.place_of(actor), "out") : (index < FRONTLINE ? "front" : "back")
    end
  end

  # Tells what a character has now that its build lacks: current HP and MP and the base, job and
  # race exps.
  #
  # @param actor [Game_Actor] The character.
  # @return [Array<Integer>] The five numbers.
  def self.now_of(actor)
    [actor.hp, actor.mp, actor.base_exp, actor.class_exp, actor.tribe_exp].map(&:to_i)
  end

  # The "See party" offer in another player's menus, after every other script's, through
  # ui_actions.rbx.
  module Offer
    # Tells no invite of another player, which the party view has none of.
    #
    # @param _peer [MGQ_MpOverworldSync::Peers::Peer] The player.
    # @return [nil] None.
    def self.call_of(_peer)
      nil
    end

    # Tells no notice, which the party view has none of.
    #
    # @param _peer [MGQ_MpOverworldSync::Peers::Peer] The player.
    # @return [nil] None.
    def self.notice_of(_peer)
      nil
    end

    # Offers "See party", never greyed: why it cannot run shows as a buzz and in the log.
    #
    # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
    # @return [MGQ_MpActions::Option] The choice.
    def self.peer_option(peer)
      MGQ_MpActions::Option.new(SEE_PARTY, lambda { MGQ_MpPartyView.see(peer) }, nil, nil, false)
    end

    # Offers nothing in the player's own menu.
    #
    # @return [Array] None.
    def self.own_options
      []
    end
  end

  # Takes "See party": asks the player's game for their party and opens the wait box. From the
  # chat it stops the chat's typing first.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  def self.see(peer)
    from = source
    MGQ_MpChat.stop_typing("#{SEE_PARTY} leaves the chat") if from == :chat
    reason = see_refusal(true)
    if reason
      UI.buzz
      return log("did not ask #{MGQ_MpOverworldSync.who(peer)}: #{reason}")
    end

    log("asked for the party of #{MGQ_MpOverworldSync.who(peer)} through #{SOURCES[from]}")
    ask(peer)
    @asked = Asked.new(peer, peer.seat, name_of(peer), from == :players)
    @state = nil
    @read_at = nil
    @wait = UI.open(WaitBox) { |_result, why| MGQ_MpPartyView.wait_closed(why) }
    return if @wait

    log("the wait box of #{@asked.name} did not open, see the Mod Framework's log")
    @asked = nil
  rescue => e
    log("asking for the party of #{MGQ_MpOverworldSync.who(peer)} FAILED: #{e.class}: #{e.message}")
  end

  # Asks the player's game through MGQOnline.Game's PartyView, which sends nothing while their
  # connection is down or while an ask of less than a second ago waits.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  def self.ask(peer)
    answer = MGQ_Multiplayer::Bridge.call(ASK_TOPIC, "seat" => peer.seat, "away" => !peer.away.nil?)
    return log_once(:no_ask, "the DLL did not ask, so no party view opens") unless answer.is_a?(Hash)

    who = MGQ_MpOverworldSync.who(peer)
    if answer["fields"]
      MGQ_MpOverworldSync.tell(peer.seat, answer["fields"])
      log("asked #{who} for their party (ask #{answer['ask']})")
    elsif answer["ask"]
      log("kept waiting on ask #{answer['ask']} of #{who}: asked less than a second ago")
    else
      log("#{who}: connection down, not asked")
    end
  end

  # Tells where "See party" was chosen: the Players window open, the chat typing, else the map.
  #
  # @return [Symbol] :players, :chat or :map.
  def self.source
    return :players if MGQ_MpWorldOverview.page == :players
    return :chat if MGQ_MpChat.typing?

    :map
  end

  # Tells why "See party" may not run now, as the Players window's rule: in a world, on the map,
  # the map quiet, the chat not typing, no wheel and, unless asked for the wait box itself, no
  # wait box open.
  #
  # @param box [Boolean] Whether an open wait box refuses.
  # @return [String, nil] Why not, nil while it may.
  def self.see_refusal(box)
    return "the map was left" unless SceneManager.scene.is_a?(Scene_Map)
    return "the world closed" unless MGQ_MpOverworldSync.in_world?
    return TAKEN_OVER unless MGQ_MpOverworldSync.map_quiet? && !MGQ_MpChat.typing?
    return "a wheel is open" if MGQ_MpActions.wheel_open?
    return "a party view is open" if box && @wait && @wait.open?

    nil
  end

  # Tells the name that tells a player apart, their own name once they left the world.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  # @return [String] The name.
  def self.name_of(peer)
    label = listed?(peer) ? MGQ_MpOverworldSync::Peers.label_of(peer) : nil
    label || peer.state["name"].to_s
  end

  # Tells whether a player is still in the world: at their seat, or kept aside while away.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  # @return [Boolean] Whether they are.
  def self.listed?(peer)
    peers = MGQ_MpOverworldSync::Peers
    peers.at(peer.seat).equal?(peer) || peers.kept_aside(peer.state && peer.state["id"]).equal?(peer)
  end

  # Takes an answer of another player's game, kept by MGQOnline.Game's PartyView for the ask it
  # answers however late, and logs what it read.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] Who answered.
  # @param message [Hash] The answer.
  def self.take(peer, message)
    fields = { FIELD => message[FIELD].to_s, "ask" => message["ask"].to_i, "game" => message["game"], "groups" => message["groups"], "now" => message["now"] }
    state = MGQ_Multiplayer::Bridge.call(TAKE_TOPIC, "seat" => peer.seat, "fields" => fields, "body" => message[:payload].to_s,
                                                     "game" => MGQ_MpActors::Builds.game)
    return unless state.is_a?(Hash)

    log(read_line(peer, fields["ask"], state))
    waiting = @wait && @asked && @asked.seat == peer.seat
    log("answer of #{name_of(peer)} read after the wait box closed: not shown") unless waiting
  end

  # Writes the log's line of an answer read.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] Who answered.
  # @param ask [Integer] The ask it answers.
  # @param state [Hash] The view's state, see PartyViewTopics.State.
  # @return [String] The line.
  def self.read_line(peer, ask, state)
    return "#{MGQ_MpOverworldSync.who(peer)}: #{STATE_LOGS[state['state']] || state['state']}" unless state["state"] == PARTY

    groups = GROUPS.values.map do |group|
      names = state["members"].each_with_index.select { |_facts, index| state["groups"][index] == group }.map { |facts, _index| actor_name(facts["actor"]) }
      names.empty? ? nil : "#{group} #{names.join(', ')}"
    end
    "read #{peer.state['name']}'s party (ask #{ask}, #{state['bytes']} bytes): #{groups.compact.join('; ')}"
  end

  # Names a character for the log, such as "Alice (actor 2)".
  #
  # @param id [Integer] The actor's id.
  # @return [String] The name.
  def self.actor_name(id)
    actor = $data_actors && id.is_a?(Integer) ? $data_actors[id] : nil
    actor ? "#{actor.name} (actor #{id})" : "actor #{id}"
  rescue
    "actor #{id}"
  end

  # Tells why the wait box may not stay open, the rule of "See party" without the wait box itself.
  #
  # @return [String, nil] Why, nil while it may.
  def self.wait_reason
    see_refusal(false)
  end

  # Tells the wait box's title.
  #
  # @return [String] Such as "Party of Tester B".
  def self.wait_title
    format(WAIT_TITLE, @asked ? @asked.name : "")
  end

  # Tells what the wait box says in the view's state read last.
  #
  # @return [String] The line.
  def self.wait_text
    format(WAIT_TEXTS.fetch(@state || "reading", WAIT_TEXTS["reading"]), @asked ? @asked.name : "")
  end

  # Follows the wait box's close, whatever closed it.
  #
  # @param why [Symbol, String] The framework's reason, or the gate's answer.
  def self.wait_closed(why)
    reason = @closing || why.to_s
    @closing = nil
    log("wait box of #{@asked ? @asked.name : 'nobody'} closed: #{reason}")
    @wait = nil
    @asked = nil
  rescue => e
    log("following the wait box's close FAILED: #{e.class}: #{e.message}")
  end

  # Reads the view's state for the wait box every READ_FRAMES frames, and opens the party view
  # once the party is there; the state read last shows at once. Called every frame.
  def self.follow_wait
    return unless @asked && @wait
    return if @state == "none"

    now = MGQ_Multiplayer::Bridge.frame_number
    return if @read_at && now - @read_at < READ_FRAMES && now >= @read_at

    @read_at = now
    answer = MGQ_Multiplayer::Bridge.call(STATE_TOPIC, "seat" => @asked.seat, "gone" => !listed?(@asked.peer))
    return unless answer.is_a?(Hash)

    state = answer["state"].to_s
    log("#{MGQ_MpOverworldSync.who(@asked.peer)}: #{STATE_LOGS[state]}") if state != @state && %w[silent gone].include?(state)
    @state = state
    show_party(answer) if state == PARTY
  end

  # Rebuilds every character of a party taken, closes the wait box and opens the party view: the
  # game's Party Formation on them, only to look at. Without a character rebuilt, the wait box
  # says so.
  #
  # @param answer [Hash] The view's state, see PartyViewTopics.State.
  def self.show_party(answer)
    asked = @asked
    started = Time.now
    characters, groups = rebuild(asked.name, answer)
    log("rebuilt #{asked.name}'s party: #{characters.size} characters in #{((Time.now - started) * 1000).round} ms")
    return @state = "none" if characters.empty?

    @closing = "the party view opened"
    @wait.close
    opened = UI::Game.open_scene(Scene_PartyEdit, :actors => characters, :party => true, :look_only => true) do |shown|
      MGQ_MpPartyView.back_from_formation(shown)
    end
    unless opened
      UI.buzz
      return log("the party view of #{asked.name} did not open, see the Mod Framework's log")
    end

    @shown = Shown.new(asked, characters, groups)
    log("opened the party view of #{asked.name}: #{characters.size} characters")
  end

  # Rebuilds the characters of an answer through the battler factory, each kept with its group; a
  # character this game lacks or whose rebuild fails is left out with its group.
  #
  # @param owner [String] The player's name, which each character's name carries.
  # @param answer [Hash] The view's state.
  # @return [Array(Array<Game_MpActor>, Array<String>)] The characters and their groups.
  def self.rebuild(owner, answer)
    characters = []
    groups = []
    Array(answer["members"]).each_with_index do |facts, index|
      member = MGQ_MpActors::Builds.member_of(facts)
      next unless member

      now = Array(answer["now"])[index]
      log("now of #{actor_name(member.actor_id)} unreadable, kept as rebuilt") unless now
      character = MGQ_MpBattlers.viewed(member, owner, now)
      next unless character

      characters << character
      groups << Array(answer["groups"])[index]
    end
    [characters, groups]
  end

  # Follows the party view's end: from the Players window it opens again on that player's row once
  # the map is free; once the world closed nothing opens.
  #
  # @param _shown [Game_Actor] The character shown last.
  def self.back_from_formation(_shown)
    view = @shown
    @shown = nil
    return unless view

    name = view.asked.name
    return log("back from the party view of #{name}: the world closed") unless MGQ_MpOverworldSync.in_world?

    @reopen = [view.asked.peer, MGQ_Multiplayer::Bridge.frame_number] if view.asked.players
    log("back from the party view of #{name}: to the #{view.asked.players ? 'Players window' : 'map'}")
  rescue => e
    log("following the party view's end FAILED: #{e.class}: #{e.message}")
  end

  # Opens the Players window on the row of the player whose party was viewed, once the map is
  # free again after the party view. Called every frame.
  def self.follow_reopen
    return unless @reopen

    peer, since = @reopen
    now = MGQ_Multiplayer::Bridge.frame_number
    if now - since > REOPEN_FRAMES || now < since
      @reopen = nil
      return log("the Players window did not open again: the map was not free")
    end
    return unless SceneManager.scene.is_a?(Scene_Map) && UI::Game.map_free?

    @reopen = nil
    MGQ_MpWorldOverview.open_on(peer, "the party view")
  end

  # Follows the frames: the wait box's state and the Players window after the party view. Called
  # every frame in every scene.
  def self.tick
    follow_wait
    follow_reopen
  rescue => e
    log_once(:tick, "following the party view failed: #{e.class}: #{e.message}")
  end

  # Tells whether the party view's Party Formation is the scene running.
  #
  # @return [Boolean] Whether it is.
  def self.formation?
    @shown && UI::Game.look_only? && SceneManager.scene.is_a?(Scene_PartyEdit) ? true : false
  end

  # Finds the character under the party list's cursor in the party view.
  #
  # @return [Game_MpActor, nil] The character, nil outside the party view or on no row.
  def self.selected
    return nil unless formation?

    list = MGQ_MpGame.get(SceneManager.scene, :party_member_window)
    list ? @shown.characters[list.index.to_i] : nil
  end

  # Tells a character's HP or MP bar: its value, its max and its numbers.
  #
  # @param character [Game_Actor] The character.
  # @param kind [Symbol] :hp or :mp.
  # @return [Array] The value, the max and the text, such as "137 / 151".
  def self.points(character, kind)
    now, most = kind == :hp ? [character.hp, character.mhp] : [character.mp, character.mmp]
    [now.to_i, [most.to_i, 1].max, UI::Game.points_text(now, most)]
  end

  # Lists a character's level bars: the base level, the job and the race, each with its name, its
  # level and the way to its next level; a character without a job or a race lacks that bar.
  #
  # @param character [Game_Actor] The character.
  # @return [Array<Array>] Each bar's kind, name, "Lv N" and share done, 0.0 to 1.0.
  def self.levels(character)
    named = { :base => LEVEL_NAME, :class => character.class, :tribe => character.tribe }
    named.map do |kind, of|
      next nil if of.nil?

      level = kind == :base ? character.base_level : character.level[kind]
      [kind, of.is_a?(String) ? of : of.name.to_s, UI::Game.level_text(level), UI::Game.level_progress(character, kind)]
    end.compact
  end

  # Lists a character's stats for the band: Attack to Dexterity as the game names them, Max SP and
  # Affection, which reads "-----" for Luka as the game's pane writes it.
  #
  # @param character [Game_Actor] The character.
  # @return [Array<Hash>] The rows of a stat grid.
  def self.stat_rows(character)
    love = character.actor.luca? ? NO_AFFECTION : character.love.to_i
    UI::Game.stat_rows(character, :params => STAT_PARAMS, :rates => []) +
      [{ :key => :max_tp, :name => MAX_SP, :value => character.max_tp.to_i }, { :key => :love, :name => AFFECTION, :value => love }]
  end

  # Tells a character's trait as the game's Library holds it: its title and its text, whose lines,
  # broken for the Status screen, join into one to wrap anew. A character without one is logged
  # once.
  #
  # @param character [Game_Actor] The character.
  # @return [Array<String>, nil] The title, such as "Trait: Petite Monster Lord", and the text; nil
  #   without a trait.
  def self.trait(character)
    found = defined?(NWConst::Library::ACTOR_FIX_ABILITY) ? NWConst::Library::ACTOR_FIX_ABILITY[character.id] : nil
    unless found.is_a?(Array) && !found.empty?
      log_once([:trait, character.id], "#{actor_name(character.id)} has no trait: the party view leaves it out")
      return nil
    end

    [format(TRAIT_TITLE, found[0]), found[1..-1].map { |line| line.to_s.strip }.join(" ")]
  end

  # Notes a character without Library art, whose face the party view shows instead, once.
  #
  # @param character [Game_Actor] The character.
  def self.note_art(character)
    art = defined?(NWConst::Library::ACTOR_IMAGE) ? NWConst::Library::ACTOR_IMAGE[character.id] : nil
    log_once([:art, character.id], "#{actor_name(character.id)} has no Library art: the party view shows the face") unless art
  end

  # Tells the groups of the characters the party view shows, which the squad's row patch reads in
  # its place of the player's own squad (coop_squad.rbx).
  #
  # @return [Array<String>, nil] "front", "back" or "out" each, nil while no party view shows.
  def self.shown_groups
    @shown ? @shown.groups : nil
  end


  # Takes a pick in the party list: in the party view the Character menu of the row's character
  # beside its row, in the player's own formation the game's own pick.
  #
  # @param edit [Object] The patch's view of the list, which reads its cursor.
  # @param original [Proc] Runs the game's pick.
  # @return [Object] What the game's pick returns; nil in the party view.
  def self.pick(edit, original)
    return original.call unless formation?

    index = edit.read(:index).to_i
    character = @shown.characters[index]
    list = MGQ_MpGame.get(SceneManager.scene, :party_member_window)
    # The game's pick deactivated the list before it asked for the handler.
    list.activate if list
    return UI.buzz("a row without a character in the party view") unless character

    open_character_menu(character, index)
    nil
  rescue => e
    log("a pick in the party view FAILED: #{e.class}: #{e.message}")
    nil
  end

  # Opens the Character menu of a character of the party view beside its row.
  #
  # @param character [Game_MpActor] The character.
  # @param index [Integer] Its row.
  def self.open_character_menu(character, index)
    log("Character menu of #{@shown.asked.name}'s #{actor_name(character.id)}")
    choices = character_choices
    @character_menu = UI.menu(choices, :beside => PARTY_LIST, :row => index) do |choice, _index|
      MGQ_MpPartyView.character_chosen(character, choice)
    end
    log("the Character menu did not open: another menu is open") unless @character_menu
  end

  # Tells whether the Character menu is open, which holds the keys until it closes.
  #
  # @return [Boolean] Whether it is.
  def self.character_menu_open?
    @character_menu && @character_menu.open? ? true : false
  end

  # Tells the keys the band names, only those that work: the box's while nothing holds the keys,
  # the Character menu's while it is open, since it names none of its own, and none while another
  # window or dialog holds them, such as the Effects window, which names its own.
  #
  # @return [Array<Hash>] The key help's entries.
  def self.band_keys
    return Details::MENU_KEYS if character_menu_open?

    UI::Game.buttons_held? ? [] : Details::KEYS
  end

  # Lists the Character menu's choices.
  #
  # @return [Array<String>] The choices.
  def self.character_choices
    CHARACTER_SCENES.map(&:first)
  end

  # Takes a choice of the Character menu: the game's screen of that character, only to look at,
  # as the game's own Status key does there, so its cancel comes back to the same row.
  #
  # @param character [Game_MpActor] The character.
  # @param choice [String, nil] The choice, nil when the menu closed without one.
  def self.character_chosen(character, choice)
    return log("Character menu closed: no choice taken") unless choice

    log("chose #{choice}")
    scene_name = CHARACTER_SCENES.assoc(choice)
    return open_effects(character) if scene_name && scene_name[1].nil?
    return unless scene_name && Object.const_defined?(scene_name[1])

    scene = SceneManager.scene
    scene.send(:save_window_settings) if scene.respond_to?(:save_window_settings, true)
    $game_party.menu_actor = character
    SceneManager.call(Object.const_get(scene_name[1]))
  rescue => e
    log("#{choice} of the Character menu FAILED: #{e.class}: #{e.message}")
  end

  # Opens the Effects window of a character of the party view over it.
  #
  # @param character [Game_MpActor] The character.
  def self.open_effects(character)
    show_effects(character)
    handle = UI.open(EffectsWindow) { |_result, why| MGQ_MpPartyView.effects_closed(why) }
    log("the Effects window did not open, see the Mod Framework's log") unless handle
  end

  # Reads what a character's gear, abilities, job and race add up to through the framework, for
  # the Effects window, and logs the counts.
  #
  # @param character [Game_MpActor] The character.
  def self.show_effects(character)
    @effects_of = character
    @effects = UI::Game.applied_effects(character) || { :skill_types => [], :effects => [], :boosts => [] }
    counts = EFFECTS_TABS.map { |key, name| "#{@effects[key].size} #{name.downcase}" }
    log("Effects of #{@shown ? @shown.asked.name : '?'}'s #{actor_name(character.id)}: #{counts.join(', ')}")
  end

  # Steps the Effects window to the character before or after in the party view's list, wrapping,
  # as Q and W step the game's character screens.
  #
  # @param step [Integer] -1 for the one before, 1 for the next.
  def self.step_effects(step)
    characters = @shown ? @shown.characters : []
    return if characters.size < 2 || @effects_of.nil?

    at = characters.index { |character| character.equal?(@effects_of) }.to_i
    other = characters[(at + step) % characters.size]
    Sound.play_cursor
    log("stepped to #{actor_name(other.id)}")
    show_effects(other)
  rescue => e
    log("stepping the Effects window FAILED: #{e.class}: #{e.message}")
  end

  # Follows the Effects window's close.
  #
  # @param why [Symbol, String] The framework's reason, or the gate's answer.
  def self.effects_closed(why)
    log("Effects window closed: #{why}")
    @effects_of = nil
    @effects = nil
  end

  # Tells the Effects window's title.
  #
  # @return [String] Such as "Effects of Alice".
  def self.effects_title
    format(EFFECTS_TITLE, @effects_of ? @effects_of.base_name : "")
  end

  # Tells what renders the Effects window anew: its character and each tab's name with its count.
  #
  # @return [Array] The character and the tabs' names.
  def self.effects_look
    [@effects_of && @effects_of.object_id, effects_tab_titles]
  end

  # Names the Effects window's tabs with their counts, such as "Effects 42".
  #
  # @return [Array<String>] The names.
  def self.effects_tab_titles
    EFFECTS_TABS.map { |key, name| "#{name} #{@effects ? @effects[key].size : 0}" }
  end

  # Lists the skill types the character can use, a sealed one marked.
  #
  # @return [Array<Array>] Each chip's text and whether it is sealed.
  def self.skill_type_chips
    (@effects ? @effects[:skill_types] : []).map { |name, sealed| [sealed ? name.to_s + SEALED : name.to_s, sealed ? true : false] }
  end

  # Groups the effects or boosts by their category, in the reader's order, each entry a line of the
  # framework's lines with how several sources combine as its tooltip.
  #
  # @param key [Symbol] :effects or :boosts.
  # @return [Array<Array>] Each category's title and its lines.
  def self.grouped(key)
    groups = []
    (@effects ? @effects[key] : []).each do |category, text, formula, times|
      groups << [category.to_s, []] unless groups.last && groups.last[0] == category.to_s
      line = { :text => times.to_i > 1 ? text.to_s + format(TIMES, times) : text.to_s }
      line[:tooltip] = formula.to_s if formula
      groups.last[1] << line
    end
    groups
  end

  # Tells why the Effects window may not stay open: only while the party view's screen runs.
  #
  # @return [String, nil] Why not, nil while it may.
  def self.effects_reason
    formation? ? nil : "the party view ended"
  end

  # The Effects window over the party view, in the Equipment Window's look: what a character's
  # gear, abilities, job and race add up to in three tabs, as large as its fullest tab, so a tab
  # never resizes it; past the screen its pages scroll. Its back is whole, so the party view's names
  # never read through it. Q and W step the character, the pad's shoulders the tabs.
  class EffectsWindow < UI::Component
    # The font sizes of the window's title, its lines and its key help, the framework's.
    TITLE_PX = 20
    TEXT_PX = 18
    SMALL_PX = 16

    # The pixels of its parts that hold no line of a page: the frame's padding on each side and
    # the room its frame's outline keeps, the title row, the tab row with the room under it, and
    # the key help line with the room over it.
    PADDING = 12
    OUTLINE = 4
    TITLE_ROW = 28
    TAB_ROW = 30
    KEYS_ROW = 28

    # The pixels of a line of a page, of a chip's row, the room a chip's text keeps on its sides,
    # and the room between two columns of lines and between two chips.
    LINE = 24
    CHIP_ROW = 30
    CHIP_ROOM = 24
    COLUMN_GAP = 24
    CHIP_GAP = 4

    # The room kept from each edge of the screen.
    MARGIN = 16

    # The key help as it reads, for its width.
    KEYS_TEXT = "Tab: Next tab   Q/W: Character   X or Numpad 0: Close"

    # The tab shown.
    state(:shown_tab) { :skill_types }

    # Renders it anew for another character.
    watch { MGQ_MpPartyView.effects_look }

    # Describes the window.
    def render
      view = MGQ_MpPartyView
      titles = view.effects_tab_titles
      width, height, scrolls = size_of(view, titles)
      dialog view.effects_title, id: EFFECTS_ID, anchor: :center, width: width, height: height, close_outside: true, movable: false, opaque: true,
                                 if: -> { view.effects_reason || true }, on_page: ->(step) { view.step_effects(step) },
                                 page_hotkeys: CHARACTER_HOTKEYS, shoulders: :tabs do
        tabs bind: :shown_tab, id: :mgq_online_effects_tabs, grow: 1 do
          tab(titles[0], id: :skill_types) { page(scrolls) { skill_types(view.skill_type_chips) } }
          tab(titles[1], id: :effects) { page(scrolls) { categories(view.grouped(:effects)) } }
          tab(titles[2], id: :boosts) { page(scrolls) { categories(view.grouped(:boosts)) } }
        end
        key_help entries: EFFECTS_KEYS, auto: false
      end
    end

    private

    # Describes a tab's page: its lines as they are, or a list that scrolls by the arrows, Page Up
    # and Down, the wheel and its scrollbar where the fullest tab does not fit on the screen.
    #
    # @param scrolls [Boolean] Whether the pages scroll.
    def page(scrolls, &block)
      return stack(spacing: 2.5, &block) unless scrolls

      paper scroll: :vertical, focusable: true, height: :fill, border: false, padding: 0, &block
    end

    # Measures the window: as wide as the widest of its title, its tabs, its key help and its widest
    # line, as tall as its fullest tab, at most the screen less MARGIN on every side; kept for the
    # character until another shows.
    #
    # A group's lines take two columns only where they fit two in that width, so one long line of
    # one tab never widens the window for the short lines of the others.
    #
    # @param view [Module] The party view.
    # @param titles [Array<String>] The tabs' names.
    # @return [Array] The width, the height and whether the pages scroll.
    def size_of(view, titles)
      return @size[1] if @size && @size[0] == view.effects_look

      text = UI.font_bitmap(TEXT_PX)
      effects = widths_of(view.grouped(:effects), text)
      boosts = widths_of(view.grouped(:boosts), text)
      widest = (effects + boosts).flatten.max.to_i
      tabs = titles.map { |title| UI.text_width(text, title) + CHIP_ROOM + CHIP_GAP }.inject(0, :+)
      inside = [UI.text_width(UI.font_bitmap(TITLE_PX), view.effects_title), tabs, UI.text_width(UI.font_bitmap(SMALL_PX), KEYS_TEXT), widest].max
      width = [inside + 2 * PADDING + OUTLINE, Graphics.width - 2 * MARGIN].min
      room = width - 2 * PADDING - OUTLINE
      chips = view.skill_type_chips.map { |name, _sealed| UI.text_width(text, name) + CHIP_ROOM }
      fullest = [chip_rows(chips, room) * CHIP_ROW, group_lines(effects, room) * LINE, group_lines(boosts, room) * LINE].max
      most = Graphics.height - 2 * MARGIN
      height = [PADDING * 2 + TITLE_ROW + TAB_ROW + fullest + KEYS_ROW, most].min
      @size = [view.effects_look, [width, height, PADDING * 2 + TITLE_ROW + TAB_ROW + fullest + KEYS_ROW > most]]
      @size[1]
    end

    # Counts the rows the skill types' chips take, one line where there is none.
    #
    # @param chips [Array<Integer>] Each chip's width.
    # @param room [Integer] The width of a row.
    # @return [Integer] The rows.
    def chip_rows(chips, room)
      rows = chips.empty? ? 0 : 1
      used = 0
      chips.each do |chip|
        if used > 0 && used + chip > room
          rows += 1
          used = 0
        end
        used += chip + CHIP_GAP
      end
      [rows, 1].max
    end

    # Measures the lines of a tab of groups.
    #
    # @param groups [Array<Array>] Each category's title and its lines.
    # @param bitmap [Bitmap] The font of the lines.
    # @return [Array<Array<Integer>>] Each group's lines' widths.
    def widths_of(groups, bitmap)
      groups.map { |_title, entries| entries.map { |entry| UI.text_width(bitmap, entry[:text]) } }
    end

    # Counts the lines of a tab of groups: each group's title, then its lines two in a row where all
    # of that group's lines fit a column, as the framework's lines lay them out, one line where there
    # is no group.
    #
    # @param groups [Array<Array<Integer>>] Each group's lines' widths.
    # @param room [Integer] The width of a line.
    # @return [Integer] The lines.
    def group_lines(groups, room)
      lines = groups.map do |widths|
        across = widths.size > 1 && 2 * widths.max + COLUMN_GAP <= room ? 2 : 1
        1 + (widths.size + across - 1) / across
      end
      [lines.inject(0, :+), 1].max
    end

    # Describes the skill types, one chip each.
    #
    # @param chips [Array<Array>] Each chip's text and whether it is sealed.
    def skill_types(chips)
      return text(NONE, color: :dim) if chips.empty?

      chip_set most: chips.size do
        chips.each { |name, sealed| sealed ? chip(name, variant: :text, color: :dim, key: name) : chip(name, key: name) }
      end
    end

    # Describes effects or boosts, a group per category titled as the Equipment Window titles
    # "Special Effects", its lines in two columns; the tab carries the count.
    #
    # @param groups [Array<Array>] Each category's title and its lines.
    def categories(groups)
      return text(NONE, color: :dim) if groups.empty?

      groups.each do |title, entries|
        group(title, dense: true, spacing: 0, key: title) { lines(entries, columns: :room) }
      end
    end
  end

  # The party view's Party Formation as one box in the middle of the screen: the game's party list
  # at its top left, beside it a pane of the character's name, HP and MP bars, level bars and Library
  # art, and across the bottom a band of the stats, the trait and the key help. The bars take the
  # Leader HUD's look in its colors 15 % darker. The keys stay the game's list's; a trait longer than
  # its room scrolls by the wheel.
  class Details < UI::Component
    # The box's id.
    ID = :mgq_online_party_view_details

    # The art's square beside the bars.
    PICTURE_WIDTH = 156

    # The height of the HP and MP bars and of the level bars.
    POINTS_HEIGHT = 20
    LEVEL_HEIGHT = 16

    # The steps of a bar's value, so a bar of any max fills smoothly.
    STEPS = 1000

    # The HP and MP bars' colors from their left end to their right end.
    POINTS_COLORS = { :hp => [:mgq_online_view_hp_left, :mgq_online_view_hp_right], :mp => [:mgq_online_view_mp_left, :mgq_online_view_mp_right] }

    # The HP and MP bars' border: the theme's frame the Leader HUD's bars take, 15 % darker.
    POINTS_BORDER = [163, 133, 78]

    # The level bars' colors from their left end to their right end and their border, by their kind,
    # each the Leader HUD's 15 % darker.
    LEVEL_COLORS = { :base => [[:mgq_online_view_base_left, :mgq_online_view_base_right], [136, 102, 27]],
                     :class => [[:mgq_online_view_job_left, :mgq_online_view_job_right], [27, 102, 48]],
                     :tribe => [[:mgq_online_view_race_left, :mgq_online_view_race_right], [88, 48, 129]] }

    # The key help: the game's Status key, the Character menu and the close key, all the box takes.
    KEYS = [{ :button => :X, :text => "Status" }, { :button => :C, :text => "Character menu" }, { :button => :B, :text => "Close" }]

    # The key help while the Character menu is open: the menu's own keys, since the box's wait.
    MENU_KEYS = [{ :button => :C, :text => "Pick" }, { :button => :B, :text => "Back" }]

    # Renders it anew as the keys the band names change, as a window or dialog opens or closes over it.
    watch { MGQ_MpPartyView.band_keys }

    # Describes the box: the game's list and the pane beside it, the band under both, for the
    # character under the list's cursor, anew each time the list changes. The list keeps the look of
    # the game's windows, the details take the player's.
    def render
      list = scene_window(:party_member_window)
      view = MGQ_MpPartyView
      character = view.selected
      view.note_art(character) if character
      window nil, id: ID, width: BOX[0], height: BOX[1], frame: false, movable: false do
        stack spacing: 0, height: :fill do
          stack row: true, spacing: 0, height: LIST[1] do
            paper(width: LIST[0], height: :fill) { contents game_window: list, width: LIST_ROWS, whole_rows: true, grow: 1 }
            paper(grow: 1, theme: :player) { head(character) if character }
          end
          paper(grow: 1, theme: :player) { band(character) if character }
        end
      end
    end

    private

    # Describes the pane: the name, the HP and MP bars and the level bars at the left, the Library
    # art in a framed square at the right, standing on its bottom.
    #
    # @param character [Game_Actor] The character.
    def head(character)
      stack row: true, spacing: 2, height: :fill do
        # A key per character makes its bars new parts, so browsing shows them at once, not draining.
        stack grow: 1, spacing: 1, key: character.id do
          text character.name.to_s, typo: :h6, fit: :narrow
          [:hp, :mp].each { |kind| points(character, kind) }
          stack spacing: 1, key: :levels do
            MGQ_MpPartyView.levels(character).each do |kind, name, level, rate|
              colors, edge = LEVEL_COLORS[kind]
              progress value: (rate * STEPS).round, max: STEPS, colors: colors, border: edge, height: LEVEL_HEIGHT, size: :small,
                       label: name, value_text: level, key: kind
            end
          end
        end
        paper(width: PICTURE_WIDTH, height: :fill) { image portrait: character, trim: true, fit: :contain, anchor: :bottom, height: :fill }
      end
    end

    # Describes the HP or the MP bar with its name and its numbers.
    #
    # @param character [Game_Actor] The character.
    # @param kind [Symbol] :hp or :mp.
    def points(character, kind)
      value, most, numbers = MGQ_MpPartyView.points(character, kind)
      progress value: value, max: most, colors: POINTS_COLORS[kind], border: POINTS_BORDER, height: POINTS_HEIGHT, size: :medium,
               label: UI::Game.points_name(kind), value_text: numbers, key: kind
    end

    # Describes the band: the stats in four columns, a line, the trait's title and its text, which
    # scrolls by the wheel where it is longer than its room, and the key help of what holds the keys.
    #
    # @param character [Game_Actor] The character.
    def band(character)
      trait = MGQ_MpPartyView.trait(character)
      stack spacing: 1, height: :fill do
        stat_grid MGQ_MpPartyView.stat_rows(character), columns: 4, size: :small, dense: true
        divider
        if trait
          text trait[0], color: :heading, fit: :narrow
          paper(scroll: :vertical, border: false, padding: 0, grow: 1, key: character.id) { text trait[1], wrap: true }
        else
          stack(grow: 1) {}
        end
        key_help entries: MGQ_MpPartyView.band_keys, auto: false
      end
    end
  end

  # The wait box: "Party of <name>" in the middle of the screen, saying what the owner's game
  # answered so far.
  class WaitBox < UI::Component
    # Renders it anew once the state read changes.
    watch(:every => READ_FRAMES) { MGQ_MpPartyView.wait_text }

    # Describes the box.
    def render
      view = MGQ_MpPartyView
      dialog view.wait_title, id: WAIT_ID, place_name: WAIT_PLACE, anchor: :center, width: WAIT_SIZE[0], height: WAIT_SIZE[1], close_outside: true,
                              if: -> { view.wait_reason || true } do
        text view.wait_text, grow: 1
        key_help entries: [{ button: :B, text: "close" }], auto: false
      end
    end
  end

  # Takes the party list's pick, and while the party view shows draws the game's Party Formation
  # through Details, without the windows it leaves out and the game's key help line, for which
  # Details has its own. The player's own Party Formation keeps its look.
  def self.install
    UI.patch(PARTY_LIST) do |edit|
      edit.on("#ok", :click) { |original| MGQ_MpPartyView.pick(edit, original) }
      edit.set(:key_help => false) if MGQ_MpPartyView.formation?
    end
    LEFT_OUT.each { |window| UI.patch(window) { |patch| patch.hide if MGQ_MpPartyView.formation? } }
    UI.redraw_scene(Scene_PartyEdit, Details, :if => lambda { MGQ_MpPartyView.formation? }, :size => BOX)
  rescue => e
    log("Party Formation patches FAILED: #{e.class}: #{e.message}")
  end
end

# The ask and the answer between the games, with no gate: any player of the world may see a party.

begin
  MGQ_MpOverworldSync.route(MGQ_MpPartyView::FIELD) { |peer, message| MGQ_MpPartyView.routed(peer, message) }
  MGQ_MpOverworldSync.on_tick { |_in_world| MGQ_MpPartyView.tick }
rescue => e
  MGQ_MpPartyView.log("overworld sync FAILED: #{e.class}: #{e.message}")
end

# "See party" in another player's menus, through ui_actions.rbx.

begin
  MGQ_MpActions.offer(MGQ_MpPartyView::Offer)
rescue => e
  MGQ_MpPartyView.log("offer FAILED: #{e.class}: #{e.message}")
end

# The Party Formation's patches.

MGQ_MpPartyView.install
