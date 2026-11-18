#----------------------------------------------------------------
#  core_frames_test.rb
#
#  Changelog:
#      Paulinchen  2026-11-18: Created
#
#----------------------------------------------------------------

# Covers core_frames.rbx: once a second it tells the DLL the scene, the game's garbage collections,
# where the party members stand and who is away or gone, which the DLL's count of slow frames sums
# up (MGQOnline.Game's SlowFrames, tested in C#).

require_relative "support"

# Stands in for the game's screen update, which the script follows.
module Graphics; def self.update; end; end
# Stands in for the scene manager, holding the scene in $scene.
module SceneManager; def self.scene; $scene; end; end
# Stands in for the map the player stands on.
Game_Map = Struct.new(:map_id)
# Stands in for the world room's players in $peers, its presence changes kept in $presence.
module MGQ_MpOverworldSync
  def self.in_world?; true; end
  def self.on_presence(&block); $presence = block; end
  module Peers
    Peer = Struct.new(:seat, :state, :ghost, :member, :away)
    def self.all; $peers; end
  end
end
# Stands in for a scene of the game.
class Scene_Map; end

$frame = 0
clock_from { $frame }
load_script "core_frames"
$staged = []
MGQ_Multiplayer::Bridge.define_singleton_method(:has?) { |_topic| true }
MGQ_Multiplayer::Bridge.define_singleton_method(:stage) { |topic, payload| $staged << [topic, payload] }

$scene = Scene_Map.new
$game_map = Game_Map.new(7)
member = lambda { |seat, map, away = nil| MGQ_MpOverworldSync::Peers::Peer.new(seat, { "map" => map.to_s }, nil, true, away) }
$peers = [member.call(1, 7), member.call(2, 9, true), MGQ_MpOverworldSync::Peers::Peer.new(3, { "map" => "7" }, nil, false, nil)]
$presence.call(nil, :gone)
$frame = 59
Graphics.update
check("nothing is told between the seconds", $staged, [])
$frame = 60
Graphics.update
facts = $staged.last
check("a second's end tells the scene, the party members here and elsewhere, the players away and gone",
      [facts[0], facts[1].values_at("scene", "members_here", "members_elsewhere", "away", "gone")], ["frames.facts", ["Scene_Map", 1, 1, 1, 1]])
check("and the game's garbage collections", facts[1]["collections"].is_a?(Integer), true)
$frame = 120
Graphics.update
check("a player gone counts once", $staged.last[1]["gone"], 0)
