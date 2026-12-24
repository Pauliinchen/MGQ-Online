#----------------------------------------------------------------
#  ui_party_frames_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-24: Gave the characters HP and MP, whose shares the Mod Framework tells
#      Paulinchen  2026-12-21: Checked the frontline as the party source of the Mod Framework's Bar, every place with the own lead marked
#      Paulinchen  2026-12-15: Read the player's state by its values
#      Paulinchen  2026-11-16: Checked the frontline of a joined battle the frames show, the player's own lead character left out
#                            - Expected the lead character's name alone in the tooltip
#      Paulinchen  2026-11-15: Created
#
#----------------------------------------------------------------

# Covers the party source MGQ Online hands the Mod Framework's Bar, ui_party_frames.rbx: the first
# characters each game tells in its state, the places of a joined battle's frontline alone, in a
# party of two and in a party of four, the player's own lead marked, a member away and a member
# whose game listed no characters yet, and the Bar's frames, which leave the own lead to the Leader
# HUD. How the frontline is formed is FrontlinePreview's (C#'s FrontlinePreviewTests); here the DLL
# answers as it does for each party. How the Bar picks and draws the frames is the framework's.

require_relative "hud_support"

# Stands in for the world, named Test World.
module MGQ_MpWorld
  # Answers the world, named Test World.
  def self.world; Struct.new(:name).new("Test World"); end
  # Answers that the world is a Classic world.
  def self.raid?; false; end
end
# Stands in for the world's story, which the overview reads the part of the Great Decision from.
module MGQ_MpWorldStory
  # The part the Great Decision lies in.
  DECISION_PART = "3"
end
load_script "world_overview"

# A character of the player's party, hidden while hidden is set.
Character = Struct.new(:id, :name, :face_name, :face_index, :base_level, :hp, :mp, :hidden)
# Answers whether the character takes part, as the game's exist? does.
Character.send(:define_method, :exist?) { !hidden }
# Answers the max HP and MP, 1000 for everyone.
[:mhp, :mmp].each { |name| Character.send(:define_method, name) { 1000 } }
# The player's party: Granberia leads, hurt and short of MP, then Sara, a hidden Erubetie, Alice
# and Tamamo.
$game_party.all_members = [Character.new(16, "Granberia", "Granberia_face", 2, 312, 315, 996, false),
                           Character.new(20, "Sara", "Sara_face", 0, 140, 1000, 500, false), Character.new(30, "Erubetie", "Erubetie_face", 0, 200, 1000, 1000, true),
                           Character.new(6, "Alice", "Alice_face", 0, 540, 1000, 1000, false), Character.new(9, "Tamamo", "Tamamo_face", 1, 99, 500, 250, false)]
check("the player's state tells their first four characters in their order, the hidden one left out, each with its face, level, HP and MP",
      MGQ_MpPartyFrames.state_fields[0].map { |character| character.values_at(1, 4, 5, 6) },
      [["Granberia", 312, 32, 100], ["Sara", 140, 100, 50], ["Alice", 540, 100, 100], ["Tamamo", 99, 50, 25]])

# Stands in for the DLL's FrontlinePreview: the requests in $asked, the answer in $frontline.
$asked = []
$world_bridge.answer("squad.frontline") { |request| $asked << request; $frontline }
# Stands in for the party: the rows of $party, led by $leader.
$party = []
MGQ_MpCoop.define_singleton_method(:in_party?) { !$party.empty? }
MGQ_MpCoop.define_singleton_method(:party_leader) { $party.empty? ? nil : $leader }
MGQ_MpWorldOverview.define_singleton_method(:party_rows) { $party }
# Reads the places as the Bar does through its party source, and logs what it read.
read = lambda { shown = nil; [logged_lines { shown = Mod_Framework::Additions::Bar.party_places }.grep(/party frames/), shown] }
# Names each place by its player and character, with its HP, whether its player is away and whether it is the own lead.
named = lambda { |shown| shown.map { |place| place.values_at(:player, :name, :hp, :away, :own_lead) } }

# Alone: the player's own first four characters, the lead marked, no player's name.
$frontline = { "shares" => [[0, 4]], "frames" => [[0, 0], [0, 1], [0, 2], [0, 3]] }
lines, shown = read.call
check("alone, the Bar's party source hands the player's first four characters, the lead marked, with face and level",
      [named.call(shown), shown[1].values_at(:face, :level, :color), $asked.last],
      [[[nil, "Granberia", 32, false, true], [nil, "Sara", 100, false, false], [nil, "Alice", 100, false, false], [nil, "Tamamo", 50, false, false]],
       [["Sara_face", 0], 140, :mgq_online_member], { "rules" => nil, "players" => [["me", false, 4]] }])
check("the log names the frontline", lines, ["party frames: frontline of 1 player: Me 4"])

# A party of two, Tester B leading: Tester B's first two, then the player's.
$inbox << entry("seat", 0)
states = {
  2 => { "id" => "lead", "name" => "Tester B", "front" => [[6, "Alice", "Alice_face", 0, 540, 80, 25], [1, "Luka", "Luka_face", 1, 99, 100, 50]] },
  3 => { "id" => "cleric", "name" => "Cleric", "front" => [[3, "Promestein", "Promestein_face", 0, 120, 100, 100]] },
  4 => { "id" => "old", "name" => "Old Client" },
}
states.each { |seat, state| $inbox << entry("in", seat) << entry("message", seat, told({ "map" => 5, "x" => 1, "y" => 1, "d" => 2 }.merge(state))) }
MGQ_MpOverworldSync.tick
peers = states.keys.map { |seat| MGQ_MpOverworldSync::Peers.at(seat) }
row = MGQ_MpWorldOverview::Row
lead_row = row.new(peers[0], "Tester B", "", "", "", nil, nil, true, nil, nil)
own_row = row.new(:me, "Me", "", "", "", nil, nil, true, nil, nil)
$party = [lead_row, own_row]
$leader = peers[0]
$frontline = { "shares" => [[0, 2], [1, 2]], "frames" => [[0, 0], [0, 1], [1, 0], [1, 1]] }
lines, shown = read.call
check("in a party of two the DLL is asked with each player's id, who leads and how many characters they listed",
      $asked.last, { "rules" => nil, "players" => [["lead", true, 2], ["me", false, 4]] })
check("Tester B's first two, then the player's two, each named with the player, as their states and the party tell",
      named.call(shown), [["Tester B", "Alice", 80, false, false], ["Tester B", "Luka", 100, false, false], ["Me", "Granberia", 32, false, true], ["Me", "Sara", 100, false, false]])
check("the log names the new frontline", lines, ["party frames: frontline of 2 players: Tester B 2, Me 2"])

# A party of four, one each: every player's lead character; the member whose game listed none yet
# hands a place without a character, and one whose connection dropped is away.
$party = [lead_row, own_row, row.new(peers[1], "Cleric", "", "", "", nil, nil, true, nil, nil), row.new(peers[2], "Old Client", "", "", "", nil, nil, true, nil, nil)]
peers[1].away = 60
$frontline = { "shares" => [[0, 1], [2, 1], [1, 1], [3, 1]], "frames" => [[0, 0], [2, 0], [1, 0], [3, 0]] }
lines, shown = read.call
check("in a party of four every player's lead character, the unlisted member's count unknown",
      [named.call(shown), $asked.last["players"].last],
      [[["Tester B", "Alice", 80, false, false], ["Cleric", "Promestein", 100, true, false], ["Me", "Granberia", 32, false, true], ["Old Client", nil, nil, false, false]],
       ["old", false, nil]])
check("the log names the unlisted member once and the new frontline", lines,
      ["party frames: Old Client's state lists no characters yet", "party frames: frontline of 4 players: Tester B 1, Cleric 1, Me 1, Old Client 1"])
bar_frames = Mod_Framework::Additions::PartyFrames
bar_frames.instance_variable_set(:@read_at, nil)
check("the Bar's frames take the places, the own lead left to the Leader HUD",
      bar_frames.frames.map { |frame| [frame.player, frame.name, frame.away] }, [["Tester B", "Alice", false], ["Cleric", "Promestein", true], ["Old Client", nil, false]])
