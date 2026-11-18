#----------------------------------------------------------------
#  core_frames.rbx
#
#  Changelog:
#      Paulinchen  2026-11-18: Created
#
#----------------------------------------------------------------

# Tells the DLL about once a second what the slow frames it counts happen under: the scene, the
# game's garbage collections, the party members on the player's map and elsewhere, and the players
# away or gone. The DLL times each frame by its drain and writes one line a minute with slow frames
# (MGQOnline.Game's SlowFrames).
module MGQ_MpFrames
  # The DLL's topic that takes the facts.
  FACTS_TOPIC = "frames.facts"

  # Frames between two tellings of the facts, a second at 60 frames a second.
  FACTS_FRAMES = 60

  # The players who left the world since the last facts.
  @gone = 0

  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "frames"

  # Tells the facts once FACTS_FRAMES passed. Called after every Graphics.update.
  def self.tick
    frame = MGQ_Multiplayer::Bridge.frame_number
    return unless frame % FACTS_FRAMES == 0 && MGQ_Multiplayer::Bridge.has?(FACTS_TOPIC)

    MGQ_Multiplayer::Bridge.stage(FACTS_TOPIC, facts)
    @gone = 0
  rescue => e
    log_once(:facts, "telling the frames' facts failed: #{e.class}: #{e.message}")
  end

  # Reads the facts the DLL counts slow frames under.
  #
  # @return [Hash] "scene", "collections", "members_here", "members_elsewhere", "away" and "gone".
  def self.facts
    members = MGQ_MpOverworldSync.in_world? ? MGQ_MpOverworldSync::Peers.all.select(&:member) : []
    here = $game_map ? members.count { |peer| peer.state["map"].to_i == $game_map.map_id } : 0
    { "scene" => SceneManager.scene ? SceneManager.scene.class.name : nil, "collections" => GC.count,
      "members_here" => here, "members_elsewhere" => members.size - here,
      "away" => MGQ_MpOverworldSync.in_world? ? MGQ_MpOverworldSync::Peers.all.count(&:away) : 0, "gone" => @gone }
  end

  # Counts a player who left the world.
  #
  # @param change [Symbol] The change of their presence, see MGQ_MpOverworldSync.on_presence.
  def self.presence(change)
    @gone += 1 if change == :gone
  end
end

begin
  MGQ_MpOverworldSync.on_presence { |_peer, change| MGQ_MpFrames.presence(change) }
  MGQ_MpHooks.after(Graphics.singleton_class, :update, "core_frames") { MGQ_MpFrames.tick }
rescue => e
  MGQ_MpFrames.log("hooks FAILED: #{e.class}: #{e.message}")
end
