#----------------------------------------------------------------
#  ui_party_frames.rbx
#
#  Changelog:
#      Paulinchen  2026-12-24: Read the HP and MP of the player's characters from the Mod Framework's kept values
#      Paulinchen  2026-12-21: Filled the HP and MP bars in the colors the Mod Framework names for the Leader HUD
#                            - Handed the Mod Framework's Bar every place of the frontline as its party source, the own lead marked, and left the frames to it
#                            - Wrote HP and MP in percent through the Mod Framework's party frames
#      Paulinchen  2026-12-15: Told the state's fields as bare values in the names' order
#      Paulinchen  2026-11-16: Showed the frontline of a joined battle without the player's own lead character
#                            - Wrapped the frames in rows as wide as the Bar's shape gives them
#                            - Named the lead character alone in the tooltip
#      Paulinchen  2026-11-15: Created
#
#----------------------------------------------------------------

# The party source of the Mod Framework's Bar (Additions::Bar.party_source): the Frontline of a
# normal battle (in a Raid World a regular fight) as a co-op battle would form it if every member of
# the player's party joined, the player's own lead marked, which the Bar leaves out while its Leader
# HUD shows it; alone, or in single player, the player's own first characters. Each place names the
# player while in a party, in the party's color, and greys a member whose connection is down.
#
# MGQOnline.Game's FrontlinePreview (topic squad.frontline) orders the players and splits the
# Frontline's places between them, as the co-op battle does. Each game tells its first characters
# in its state (state_fields): "front", up to four, in a Raid World up to its squad's regular
# Frontline, each [actor id, name, face file, face index, level, HP percent, MP percent]. The
# player's own characters come from their game's party. Until a member's state lists theirs, the
# member brings their whole share, shown as empty frames.
#
# It must never interrupt the game, so every entry point rescues.
module MGQ_MpPartyFrames
  # The Frontline's places, the most characters a game tells.
  FRONTLINE = 4

  # The topic that forms the frontline, see SquadTopics.Frontline.
  FRONTLINE_TOPIC = "squad.frontline"

  # The fields of a character a game tells: [actor id, name, face file, face index, level, HP
  # percent, MP percent].
  CHARACTER_FIELDS = 7

  # The color of a player's name in a frame's tooltip.
  PLAYER_COLOR = :mgq_online_member

  # The frontline logged last.
  @shown = nil

  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "party frames"

  # A player whose characters the frontline takes.
  #
  # @!attribute id [String] Their id, which orders the players.
  # @!attribute name [String] Their name.
  # @!attribute leads [Boolean] Whether they lead the party.
  # @!attribute characters [Array<Array>, nil] Their first characters, see CHARACTER_FIELDS; nil while their state lists none.
  # @!attribute away [Boolean] Whether their connection is down.
  # @!attribute own [Boolean] Whether it is the player.
  Member = Struct.new(:id, :name, :leads, :characters, :away, :own)

  # The fields this script adds to the state the player's game tells the others: their first
  # characters, as the frontline takes them.
  #
  # @return [Array, nil] The field "front", nil without a party.
  def self.state_fields
    return nil unless $game_party

    [own_front]
  rescue => e
    log_once(:state_fields, "telling the first characters failed: #{e.class}: #{e.message}")
    nil
  end

  # Lists the player's first characters as the frontline takes them: in their squad's order, up to
  # four, in a Raid World up to the squad's Frontline of a regular fight.
  #
  # @return [Array<Array>] The characters, see CHARACTER_FIELDS.
  def self.own_front
    squad = MGQ_MpCoopSquad
    limit = squad.raid? ? squad.raid_share($game_party.party_member_max, false)[0].to_i : FRONTLINE
    limit = FRONTLINE if limit <= 0
    squad.own_order.first(limit).map { |actor| character_of(actor) }
  end

  # Tells a character as a game tells it.
  #
  # @param actor [Game_Actor] The character.
  # @return [Array] See CHARACTER_FIELDS.
  def self.character_of(actor)
    frames = Mod_Framework::Additions::PartyFrames
    game = Mod_Framework::UI::Game
    [actor.id, actor.name.to_s, actor.face_name.to_s, actor.face_index, actor.base_level.to_i, frames.percent(game.hp_rate(actor)), frames.percent(game.mp_rate(actor))]
  end
  private_class_method :character_of

  # Lists the frontline's places for the Bar, which reads them every 15 frames; logs the players'
  # shares once they change, and a member whose state lists no characters yet once per player.
  #
  # @return [Array<Hash>, nil] The places in battle order, see Additions::Bar.party_source; nil when
  #   reading them failed, which shows the own party.
  def self.places
    members = members_now
    in_party = members.size > 1
    answer = ask(members)
    note(members, answer["shares"])
    answer["frames"].map { |index, place| place_of(members[index], place, in_party) }
  rescue => e
    log_once(:places, "reading the frontline failed: #{e.class}: #{e.message}")
    nil
  end

  # Lists the players the frontline takes: the party's, the player among them, else the player alone.
  #
  # @return [Array<Member>] The players.
  def self.members_now
    me = MGQ_MpOverworldSync::Me.id.to_s
    leader = MGQ_MpCoop.party_leader
    rows = MGQ_MpCoop.in_party? ? MGQ_MpWorldOverview.party_rows : []
    members = rows.map { |row| member_of(row, leader, me) }.compact
    members << Member.new(me, MGQ_Multiplayer::Player.name.to_s, false, nil, false, true) unless members.any? { |member| member.own }
    members.each { |member| member.characters = own_front if member.own }
    members
  end
  private_class_method :members_now

  # Makes a member of a row of the party.
  #
  # @param row [MGQ_MpWorldOverview::Row] The row.
  # @param leader [Object, nil] The party's leader, :me for the player.
  # @param me [String] The player's id.
  # @return [Member, nil] The member, nil for a row of nobody.
  def self.member_of(row, leader, me)
    peer = row.player
    return Member.new(me, row.name.to_s, leader == :me, nil, false, true) if peer == :me
    return nil unless peer

    state = peer.state || {}
    id = state["id"].to_s
    listed = state["front"]
    characters = listed.is_a?(Array) ? listed.select { |each| each.is_a?(Array) && each.size == CHARACTER_FIELDS } : nil
    log_once([:no_front, id], "#{row.name}'s state lists no characters yet") unless characters
    leads = leader.respond_to?(:state) && leader.state && leader.state["id"].to_s == id
    Member.new(id, row.name.to_s, leads ? true : false, characters, !peer.away.nil?, false)
  end
  private_class_method :member_of

  # Asks MGQOnline.Game's FrontlinePreview for the frontline; while the DLL answers none, the
  # player's own characters.
  #
  # @param members [Array<Member>] The players.
  # @return [Hash] "shares" and "frames", see SquadTopics.Frontline.
  def self.ask(members)
    squad = MGQ_MpCoopSquad
    request = { "rules" => squad.raid? ? squad.rules_request(squad.rules) : nil,
                "players" => members.map { |member| [member.id, member.leads, member.characters && member.characters.size] } }
    answer = MGQ_Multiplayer::Bridge.call(FRONTLINE_TOPIC, request)
    return answer if answer.is_a?(Hash) && answer["frames"].is_a?(Array)

    own = members.index { |member| member.own }
    count = members[own].characters.size
    { "shares" => [[own, count]], "frames" => (0...count).map { |place| [own, place] } }
  end
  private_class_method :ask

  # Makes the place of a member's character.
  #
  # @param member [Member] The member.
  # @param place [Integer] The character's place in their order.
  # @param in_party [Boolean] Whether the player plays in a party, whose places name the player.
  # @return [Hash] The place, see Additions::Bar.party_source.
  def self.place_of(member, place, in_party)
    character = member.characters && member.characters[place]
    found = { :key => "#{member.id}/#{place}", :player => in_party ? member.name : nil, :color => PLAYER_COLOR, :away => member.away,
              :own_lead => member.own && place.zero? }
    return found unless character

    found.merge(:name => character[1].to_s, :face => [character[2].to_s, character[3].to_i], :level => character[4].to_i,
                :hp => character[5].to_i, :mp => character[6].to_i)
  end
  private_class_method :place_of

  # Logs the players' shares of the frontline once they change.
  #
  # @param members [Array<Member>] The players.
  # @param shares [Array<Array>] Each player's place among them and their share, in the battle's order.
  def self.note(members, shares)
    players = shares.size == 1 ? "1 player" : "#{shares.size} players"
    line = "frontline of #{players}: #{shares.map { |index, front| "#{members[index].name} #{front}" }.join(', ')}"
    log(line) unless line == @shown
    @shown = line
  end
  private_class_method :note
end

# The first characters in the state each game tells the others, and the frontline as the Bar's party
# source.

begin
  MGQ_MpOverworldSync.state_fields("front") { MGQ_MpPartyFrames.state_fields }
  Mod_Framework::Additions::Bar.party_source { MGQ_MpPartyFrames.places }
rescue => e
  MGQ_MpPartyFrames.log("registering the state's fields and the party source FAILED: #{e.class}: #{e.message}")
end
