#----------------------------------------------------------------
#  ui_target_frame.rbx
#
#  Changelog:
#      Paulinchen  2026-12-24: Logged why a player's menu did not open
#      Paulinchen  2026-12-21: Drew the frame as the Mod Framework's unit frame in the steps and look of its Leader HUD, 8 px clear of a box of another zone
#                            - Asked the Mod Framework's party frames whether a face file is there
#      Paulinchen  2026-11-18: Stopped ending the selection by the removed Mouse on Game Windows option
#      Paulinchen  2026-11-16: Opened the Interaction menu at the pointer for the mouse alone, without a title, closed once the pointer
#                              stays off it, on a click outside or as the map is left
#                            - Kept the right click of a greyed frame
#                            - Created
#
#----------------------------------------------------------------

# The Target frame and the Interaction menu: a left click on another player's ghost or one of its
# followers selects that player, and a small HUD under the Mod Framework's Leader HUD shows them as
# the Leader HUD shows the player's own leader: their picture, name, level and the HP and MP of
# their lead character. Only a left click on empty ground ends the selection among the player's own actions;
# a player who leaves the world stays in the frame greyed. A right click on another player's
# character or on the frame opens the Interaction menu: the player menu, then "Whisper". The rules
# of the selection are MGQOnline.Game's TargetSelection; this script gathers the facts, draws and
# logs.
#
# It must never interrupt the game, so every entry point rescues.
module MGQ_MpTargetFrame
  # The Mod Framework's interface.
  UI = Mod_Framework::UI

  # The topic that checks the selection, see TargetFrameTopics.Check.
  CHECK_TOPIC = "target_frame.check"

  # The frame's place id, which names its place in the Mod Framework's settings.
  ID = :mgq_online_target_frame

  # The frame's name while the player arranges the boxes.
  PLACE_NAME = "Target frame"

  # Its place among the parts at the top left: right under the Mod Framework's Leader HUD.
  ORDER = Mod_Framework::Additions::LeaderHud::ORDER + 1

  # How often it reads the selected player's state and checks the selection, as the party frames.
  READ_FRAMES = 15

  # The frames the pointer may stay off the Interaction menu before it closes: 1.5 seconds, long
  # enough to come back after overshooting its edge, short enough that a menu the player left does
  # not stay over the map.
  LEAVE_FRAMES = 90

  # Why the Interaction menu closes as the map stops being free or the world closes.
  MAP_LEFT = "the map was left"

  # The fields of a character a game tells: [actor id, name, face file, face index, level, HP
  # percent, MP percent].
  CHARACTER_FIELDS = 7

  # How the tooltip's level line reads.
  TOOLTIP_LEVEL = "Level %d"

  # The tooltip's place line while the map has no name.
  NO_PLACE = "Unnamed place"

  # The tooltip's last line while the player's connection is down.
  AWAY_TEXT = "Away"

  # The tooltip's line once the player left the world.
  LEFT_TEXT = "Left the world"

  # What the frame shows of the selected player.
  #
  # @!attribute name [String] Their name.
  # @!attribute color [Symbol] Their color: the party's or the text color.
  # @!attribute sprite [Array, nil] Their map sprite's file and index.
  # @!attribute face [Array, nil] Their lead character's face file and index, kept once they left.
  # @!attribute lead [Array, nil] Their lead character, see CHARACTER_FIELDS; nil while their state
  #   lists none.
  # @!attribute place [String] The name of their map.
  # @!attribute away [Boolean] Whether their connection is down.
  # @!attribute left [Boolean] Whether they left the world.
  Shown = Struct.new(:name, :color, :sprite, :face, :lead, :place, :away, :left)

  # The player selected, the same Peer while they stay in the world; nil for none.
  @peer = nil

  # Whether the selected player left the world.
  @left = false

  # The seat the selected player was last seen on, which tells a seat move.
  @seat = nil

  # What the frame showed last, and the frame of the game it was read in.
  @shown = nil
  @read_at = nil

  # The frame of the last check.
  @checked_at = nil

  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "target frame"

  # Takes a click of the framework's map characters on another player's ghost or follower, or a
  # left click beside them all.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer, nil] Whose character it is, nil for a miss.
  # @param how [Symbol] :click, :right_click or :miss.
  # @param character [Game_Character, nil] The character, nil for a miss.
  def self.take(peer, how, character = nil)
    case how
    when :click then select(peer, character) if peer
    when :right_click then open_menu(peer, character) if peer
    when :miss then check("miss")
    end
  rescue => e
    log_once([:take, how], "a #{how} failed: #{e.class}: #{e.message}")
  end

  # Selects another player, or keeps them when they are selected already.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  # @param character [Game_Character, nil] The character clicked, their ghost or a follower.
  def self.select(peer, character)
    return if peer.equal?(@peer)

    answer = ask(peer, "select", !@peer.nil?)
    return unless answer

    log("target #{who} ended: #{answer['ended']}") if @peer && answer["ended"]
    @peer = peer
    @left = false
    @seat = peer.seat
    @shown = nil
    on = character && !character.equal?(peer.ghost) ? "on a follower of theirs" : "on their character"
    log("selected #{who} by a left click #{on}")
  end

  # Checks the selection through MGQOnline.Game's TargetSelection: a miss or leaving the world ends
  # it, and a player who left stays greyed.
  #
  # @param why [String] "miss" or "check".
  def self.check(why)
    return unless @peer

    answer = ask(@peer, why, false)
    return unless answer

    if answer["seat"].nil?
      log("target #{who} ended: #{answer['ended']}")
      @peer = nil
      @left = false
      @shown = nil
      return
    end
    follow_seat
    return if @left || !answer["left"]

    @left = true
    log("target #{who} left the world: frame greyed until a click on empty ground or another player")
  end

  # Asks C# about the selection.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player selected or picked.
  # @param why [String] Why it is asked.
  # @param replacing [Boolean] For a select, whether another player is selected.
  # @return [Hash, nil] "seat", "ended" and "left", nil while the DLL answers none.
  def self.ask(peer, why, replacing)
    request = { "seat" => peer.seat, "why" => why, "replacing" => replacing, "listed" => listed?(peer),
                "left" => why == "select" ? false : @left, "in_world" => MGQ_MpOverworldSync.in_world? }
    answer = MGQ_Multiplayer::Bridge.call(CHECK_TOPIC, request)
    return answer if answer.is_a?(Hash)

    log_once(:no_answer, "the DLL did not check the selection, so it stays as it is")
    nil
  end

  # Tells whether a player is still in the world: at their seat, or kept aside while away.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  # @return [Boolean] Whether they are.
  def self.listed?(peer)
    peers = MGQ_MpOverworldSync::Peers
    return true if peers.at(peer.seat).equal?(peer)

    peers.kept_aside(peer.state && peer.state["id"]).equal?(peer)
  end

  # Tells the name that tells a player apart, their own name once they left the world, since their
  # seat's name may then be another player's.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  # @return [String] The name.
  def self.name_of(peer)
    label = listed?(peer) ? MGQ_MpOverworldSync::Peers.label_of(peer) : nil
    label || peer.state["name"].to_s
  end

  # Logs once the selected player tells from another seat.
  def self.follow_seat
    return if @left || @peer.seat == @seat

    log("target #{@peer.state['name']} moved from seat #{@seat} to seat #{@peer.seat}")
    @seat = @peer.seat
  end

  # Checks the selection every READ_FRAMES frames: ended once the player left the world. Called
  # every frame in every scene.
  def self.tick
    return unless @peer

    now = MGQ_Multiplayer::Bridge.frame_number
    return if @checked_at && now - @checked_at < READ_FRAMES && now >= @checked_at

    @checked_at = now
    check("check")
  rescue => e
    log_once(:tick, "checking the selection failed: #{e.class}: #{e.message}")
  end


  # The player selected.
  #
  # @return [MGQ_MpOverworldSync::Peers::Peer, nil] The player, nil for none.
  def self.peer
    @peer
  end

  # Tells whether the selected player left the world.
  #
  # @return [Boolean] Whether they did.
  def self.left?
    @left
  end

  # Names the selected player for the log, with the seat they were last seen on.
  #
  # @return [String] Such as "Tester B (seat 3)".
  def self.who
    "#{@peer.state['name']} (seat #{@seat || @peer.seat})"
  rescue
    "?"
  end

  # Tells whether the frame shows this frame: a player is selected and neither the game's top
  # message nor a CG covers the map.
  #
  # @return [Boolean] Whether it does.
  def self.shows?
    @peer && !UI::Game.top_message? && !UI::Game.cutscene? ? true : false
  rescue => e
    log_once(:shows, "telling whether the Target frame shows failed: #{e.class}: #{e.message}")
    false
  end

  # Tells what the frame shows, read again every READ_FRAMES frames; once the player left the
  # world, the name and picture read last, greyed, with no lead character.
  #
  # @return [Shown, nil] What it shows, nil while nobody is selected.
  def self.shown
    return nil unless @peer
    return @shown = left_look if @left && !(@shown && @shown.left)

    now = MGQ_Multiplayer::Bridge.frame_number
    return @shown if @shown && (@shown.left || (@read_at && now - @read_at < READ_FRAMES && now >= @read_at))

    @read_at = now
    @shown = read
  rescue => e
    log_once(:shown, "reading the selected player failed: #{e.class}: #{e.message}")
    @shown
  end

  # Reads what the frame shows of the selected player's state.
  #
  # @return [Shown] What it shows.
  def self.read
    peer = @peer
    state = peer.state || {}
    name = name_of(peer)
    listed = state["front"].is_a?(Array) ? state["front"].find { |each| each.is_a?(Array) && each.size == CHARACTER_FIELDS } : nil
    log_once([:no_front, state["id"].to_s], "#{name}'s state lists no characters yet") unless listed
    place = state["place"].to_s
    Shown.new(name, MGQ_MpPlayerColor.role(peer, peer.member), MGQ_MpOverworld.sprite(state["sprite"].to_s, state["index"].to_i),
              listed && listed.values_at(2, 3), listed, place.empty? ? NO_PLACE : place, !peer.away.nil?, false)
  end

  # Turns what the frame showed last into the look of a player who left the world: their name and
  # picture greyed, no lead character.
  #
  # @return [Shown] What it shows.
  def self.left_look
    last = @shown || read
    Shown.new(last.name, last.color, last.sprite, last.face, nil, nil, false, true)
  end

  # Lists the tooltip's lines: the player's name in their color, their lead character's name and
  # level, their map, and Away while their connection is down; once they left, their name and
  # "Left the world".
  #
  # @return [Array<Array>] Each line's text and color.
  def self.tooltip_lines
    shown = self.shown
    return [] unless shown
    return [[shown.name, shown.color], [LEFT_TEXT, :dim]] if shown.left

    lines = [[shown.name, shown.color]]
    lines.push([shown.lead[1].to_s, :text], [format(TOOLTIP_LEVEL, shown.lead[4].to_i), :text]) if shown.lead
    lines << [shown.place, :text]
    lines << [AWAY_TEXT, :dim] if shown.away
    lines
  end

  # Tells what renders the frame anew: who is selected, whether they left, their picture and lead
  # character's look, and the look the Leader HUD Look row picked.
  #
  # @return [Array] The signature, the same object while it stays.
  def self.look
    shown = self.shown
    looks = [@peer && @peer.object_id, shown && [shown.name, shown.color, shown.sprite, shown.face, !shown.lead.nil?, shown.away, shown.left],
             Mod_Framework::Additions.leader_hud_look]
    @look = looks unless @look == looks
    @look
  end

  # Tells the width the frame starts at: the unit frame's first step.
  #
  # @return [Integer, nil] The pixels, nil without the DLL.
  def self.first_width
    first = UI.unit_frame_steps.first
    first && first[0]
  end

  # Tells whether the Interaction menu may open now, and why not: in a world, on a free map, the
  # chat not typing, no wheel, window or menu holding the game's buttons, and the player selected
  # still in the world.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  # @return [String, nil] Why not, nil while it may.
  def self.menu_refusal(peer)
    return "you are in no world" unless MGQ_MpOverworldSync.in_world?
    return "they left the world" if peer.equal?(@peer) && @left
    return "an event or a message runs" unless UI::Game.map_free?
    return "the chat box types" if MGQ_MpChat.typing?
    return "a wheel is open" if MGQ_MpActions.wheel_open?
    return "a window or menu is open" if UI::Game.buttons_held?

    nil
  end

  # Takes a right click on the frame: the Interaction menu of the selected player at the pointer,
  # or a buzz when it may not open.
  def self.frame_right_click
    return unless @peer

    open_menu(@peer, nil)
  rescue => e
    log_once(:frame_right_click, "a right click on the frame failed: #{e.class}: #{e.message}")
  end

  # Opens the Interaction menu of a player at the pointer, from their character and from the frame
  # alike, for the mouse alone: the keys stay the game's, so cancel opens the game's menu, and it
  # closes on a choice, once the pointer stayed off it LEAVE_FRAMES frames, on a click outside or
  # as the map is left. A choice that cannot be taken now is greyed with why as its tooltip.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  # @param character [Game_Character, nil] Their ghost or follower, nil from the frame.
  def self.open_menu(peer, character)
    name = name_of(peer)
    reason = menu_refusal(peer)
    if reason
      UI.buzz
      return log("menu of #{name} did not open: #{reason}")
    end

    options = MGQ_MpActions.menu_of(peer)
    choices = options.map { |option| { :text => option.text.to_s, :disabled => option.run.nil?, :tooltip => option.run ? nil : option.refusal } }
    refuse = lambda { |choice, place_or_why| log(MGQ_MpActions.menu_refusal(name, options, choice, place_or_why)) }
    menu = UI.menu(choices, :at => :pointer, :opens => :down, :mouse_only => true, :close_on_leave => LEAVE_FRAMES,
                            :if => lambda { MGQ_MpTargetFrame.menu_gate }, :on_refuse => refuse) do |_choice, index, why|
      taken(name, options, index, why)
    end
    return unless menu

    log("menu of #{MGQ_MpOverworldSync.who(peer)} opened #{character ? 'at their character' : 'from the Target frame'}: #{describe(options)}")
  end

  # Names a menu's choices for the log, the greyed ones apart with why.
  #
  # @param options [Array<MGQ_MpActions::Option>] The choices.
  # @return [String] Such as "Trade, Whisper (Challenge to a duel greyed: not near)".
  def self.describe(options)
    open = options.select(&:run).map(&:text)
    greyed = options.reject(&:run).map { |option| "#{option.text} greyed: #{option.refusal || 'no reason given'}" }
    greyed.empty? ? open.join(", ") : "#{open.join(', ')} (#{greyed.join('; ')})"
  end

  # Tells whether the Interaction menu may stay open: in a world, on the free map.
  #
  # @return [String, true] Why not, or true while it may.
  def self.menu_gate
    MGQ_MpOverworldSync.in_world? && SceneManager.scene.is_a?(Scene_Map) && UI::Game.map_free? ? true : MAP_LEFT
  end

  # Takes a choice of the Interaction menu, or its close without one.
  #
  # @param name [String] The player's name.
  # @param options [Array<MGQ_MpActions::Option>] The menu's choices.
  # @param index [Integer, nil] The choice taken, nil when it closed without one.
  # @param why [String, nil] Why it closed without a choice, such as "the pointer left it".
  def self.taken(name, options, index, why = nil)
    option = index && options[index]
    return log("menu of #{name} closed: #{why || 'no choice taken'}") unless option

    log("menu of #{name} closed: chose #{option.text}")
    MGQ_MpActions.choose(option)
  rescue => e
    log("a choice of the menu of #{name} FAILED: #{e.class}: #{e.message}")
  end

  # The frame on the map: a hud of the Mod Framework's UI layer under its Leader HUD, a unit frame
  # in one of the Leader HUD's steps and in its look, without the level bars. It fades out while
  # nobody is selected, and greys while the player is away or left the world.
  class TargetFrame < UI::Component
    # Renders it anew for another selection, look or look option.
    watch(:every => READ_FRAMES) { MGQ_MpTargetFrame.look }

    # Describes the frame: the selected player's unit frame, its HP and MP in percent.
    def render
      size = own_size
      first = MGQ_MpTargetFrame.first_width
      shown = MGQ_MpTargetFrame.shown
      lead = shown && shown.lead
      hud id: ID, place_name: PLACE_NAME, anchor: :top_left, order: ORDER, shown_in: [Scene_Map], width: first, resizable: :width,
          sizes: UI.unit_frame_steps, neighbor_gap: Mod_Framework::Additions::LeaderHud::NEIGHBOR_GAP, hide_while: -> { !MGQ_MpTargetFrame.shows? } do
        tooltip content: -> { MGQ_MpTargetFrame.tooltip_lines.each { |line, color| text line, color: color } } do
          paper padding: 0, border: false, background: false, on_right_click: -> { MGQ_MpTargetFrame.frame_right_click } do
            # A disabled part would buzz the right click away, so the greyed look lets the pointer
            # through to the paper and the script refuses a player who left the world itself.
            stack disabled: shown && (shown.away || shown.left), inert: true do
              unit_frame step_width: size && size[0] > 0 ? size[0] : first, look: Mod_Framework::Additions.leader_hud_look, picture: picture(shown),
                         name: shown ? shown.name : "", name_color: shown ? shown.color : :text, level: lead && lead[4].to_i,
                         hp: lead && [percent(lead[5]), 100], mp: lead && [percent(lead[6]), 100], texts: :percent
            end
          end
        end
      end
    end

    private

    # Tells the picture: the player's map sprite, and their lead character's face while the game has
    # its file; an empty plate for either it lacks.
    #
    # @param shown [Shown, nil] What the frame shows.
    # @return [Hash] The unit frame's picture: of a player without an actor.
    def picture(shown)
      face = shown && shown.face
      { :face => face && Mod_Framework::Additions::PartyFrames.face?(face[0].to_s) ? [face[0].to_s, face[1].to_i] : nil,
        :sprite => shown && shown.sprite && [shown.sprite[0], shown.sprite[1]] }
    end

    # Holds a percent the player's state tells between 0 and 100.
    #
    # @param value [Object] The percent.
    # @return [Integer] It, 0 to 100.
    def percent(value)
      [[value.to_i, 0].max, 100].min
    end
  end

  # Shows the frame as the map is first seen, and again once F12 took it away.
  def self.keep_shown
    MGQ_MpShown.keep(ID, TargetFrame)
  end
end

# The map clicks on the players come through overworld.rbx's registration; the selection is
# checked with the frames.

begin
  MGQ_MpOverworldSync.on_tick { |_in_world| MGQ_MpTargetFrame.tick }
rescue => e
  MGQ_MpTargetFrame.log("overworld sync FAILED: #{e.class}: #{e.message}")
end

# Game hooks, through core_hooks.rbx.

begin
  # After the map's sprites, the frame, never on the map behind a menu.
  MGQ_MpHooks.after(Spriteset_Map, :update, "ui_target_frame") do
    next unless mgq_mp_hud?

    MGQ_MpTargetFrame.keep_shown
  end
rescue => e
  MGQ_MpTargetFrame.log("hooks FAILED: #{e.class}: #{e.message}")
end
