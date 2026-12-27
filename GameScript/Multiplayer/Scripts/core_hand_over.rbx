#----------------------------------------------------------------
#  core_hand_over.rbx
#
#  Changelog:
#      Paulinchen  2026-12-27: Created
#
#----------------------------------------------------------------

# Hands what the player set for the Quests window from Player.ini to the Mod Framework, whose window
# it is: the key of its keybind in each layout and the pick of Quest Portraits. A value the player
# never changed, or set in the framework already, is dropped. Player.ini loses each once the
# framework wrote its file, so the hand-over runs once. The keybind the framework remembers for the
# window's old place in this mod is forgotten.
module MGQ_MpHandOver
  # The framework's keybind that opens the Quests window.
  QUESTS = Mod_Framework::Additions::Quests::HOTKEY

  # The keybind this mod defined for the window.
  OLD_KEYBIND = :mgq_online_overview_quests

  # The settings of the keybind's key in each layout: Player.ini's and the framework's.
  KEYS = { :classic => ["key_overview_quests", "key_#{QUESTS}"], :wasd => ["key_overview_quests_wasd", "key_#{QUESTS}_wasd"] }

  # The key the keybind had in both layouts until the player bound another, L.
  DEFAULT_KEY = 0x4C

  # The settings of Quest Portraits: Player.ini's and the framework's.
  PORTRAITS = ["quest_portraits", Mod_Framework::Additions::PORTRAITS_SETTING]

  # What each keeps for the characters' faces.
  FACES = ["faces", 0]

  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "hand-over"

  # Hands the values over and takes them out of Player.ini; while either file cannot be written they
  # stay there until the next start.
  def self.run
    Mod_Framework::Hotkeys.forget(OLD_KEYBIND)
    player = MGQ_Multiplayer::Player
    settings = Mod_Framework::Settings
    kept = (KEYS.values + [PORTRAITS]).map(&:first).select { |setting| player.setting(setting) }
    return if kept.empty?
    return log("the Mod Framework's settings cannot be read, so Player.ini keeps #{kept.join(', ')}") unless settings.readable?

    KEYS.each { |layout, (from, to)| hand_key(layout, player.setting(from).to_s, to) }
    hand_portraits(player.setting(PORTRAITS[0]).to_s)
    return log("the Mod Framework's settings cannot be written, so Player.ini keeps #{kept.join(', ')}") unless settings.flush(true)

    taken = player.change(Hash[kept.map { |setting| [setting, nil] }])
    log("#{taken ? 'took' : 'could not take'} #{kept.join(', ')} out of Player.ini")
  rescue => e
    log("handing the Quests window's settings over FAILED: #{e.class}: #{e.message}")
  end

  # Hands the keybind's key in a layout over, unless the player bound that key to another keybind
  # since.
  #
  # @param layout [Symbol] :classic or :wasd.
  # @param kept [String] What Player.ini keeps: the key's code, Hotkeys::NONE for no key, or empty.
  # @param setting [String] The framework's setting.
  def self.hand_key(layout, kept, setting)
    keybinds = Mod_Framework::Hotkeys
    return if kept.empty? || kept.to_i == DEFAULT_KEY
    return log("the Quests keybind keeps #{keybinds.label(QUESTS, layout)}, set in the Mod Framework (#{layout})") if Mod_Framework::Settings.setting(setting)
    return keybinds.unbind(QUESTS, layout) if kept == keybinds::NONE

    holder = keybinds.names.find { |other| other != QUESTS && bound?(other, kept.to_i, layout) }
    return keybinds.bind(QUESTS, kept.to_i, layout) unless holder

    log("the Quests keybind does not take #{keybinds.label(holder, layout)}, the key of #{keybinds.title(holder)} now (#{layout})")
  end

  # Tells whether the player bound a key to a keybind.
  #
  # @param keybind [Symbol] The keybind.
  # @param code [Integer] Windows' code of the key.
  # @param layout [Symbol] :classic or :wasd.
  # @return [Boolean] Whether they did; false for the keybind's default.
  def self.bound?(keybind, code, layout)
    Mod_Framework::Hotkeys.code(keybind, layout) == code && Mod_Framework::Hotkeys.default_code(keybind, layout) != code
  end

  # Hands the pick of Quest Portraits over, whose default is the map sprites.
  #
  # @param kept [String] What Player.ini keeps, empty for nothing.
  def self.hand_portraits(kept)
    return unless kept.downcase == FACES[0]
    return log("Quest Portraits stay as set in the Mod Framework") if Mod_Framework::Settings.setting(PORTRAITS[1])

    Mod_Framework::Settings.store(PORTRAITS[1], FACES[1])
    log("handed Quest Portraits over: faces")
  end
end

MGQ_MpHandOver.run
