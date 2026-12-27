#----------------------------------------------------------------
#  Multiplayer.rb
#
#  Changelog:
#      Paulinchen  2026-12-27: Loaded core_hand_over.rbx after core_hotkeys.rbx
#                            - Required the Mod Framework 0.2.4
#      Paulinchen  2026-12-21: Left the Leader HUD to the Mod Framework's UI Additions
#                            - Left the Bar and its quickslots to the Mod Framework's UI Additions
#      Paulinchen  2026-12-15: Took the hooks of a sleeping mod out of the game's methods as it falls asleep, instead of asking at each of their calls
#                            - Loaded only what asks for its update under an older Mod Framework than the mod needs
#                            - Staged what the DLL reads every frame only once it changed
#      Paulinchen  2026-11-18: Loaded core_frames.rbx after overworld_sync.rbx
#                            - Stated its Title tag and the Mod Framework as its requirement in its code
#                            - Dropped the Discord invite carried through the restart, since going back to the title no longer
#                              starts the game again
#      Paulinchen  2026-11-16: Loaded ui_party_view.rbx before ui_target_frame.rbx
#                            - Loaded ui_target_frame.rbx last
#      Paulinchen  2026-11-15: Loaded ui_party_frames.rbx after ui_party_box.rbx
#                            - Loaded ui_quickslots.rbx after ui_bar.rbx
#                            - Loaded ui_bar.rbx after ui_actions.rbx
#      Paulinchen  2026-11-14: Required the Mod Framework 0.2.0, whose WASD layout and hotkeys per layout the mod uses
#      Paulinchen  2026-11-12: Offered the Mod Framework update on Multiplayer when only the framework is older than the mod needs
#      Paulinchen  2026-11-11: Required the Mod Framework 0.1.1, whose memory reading the live map weighs by
#                            - Dropped the action after a restart that went on from the game kept for the single player settings
#      Paulinchen  2026-11-07: Greyed the title's Multiplayer command while the mod cannot run, through the Mod Framework's disabled:
#                            - Dropped the hand-over of the 0.6.9 settings to the Mod Framework, which players pick again once
#      Paulinchen  2026-11-06: Told the player in the game's message box where to get the Mod Framework when it is not installed
#                            - Kept the mod off for the game session once any of its scripts did not load, telling the player once
#                            - Took the release the relay's refusal of this version names, and the version the DLL runs
#                            - Dropped world_overview_mods.rbx, since other mods add their overview pages through UI.patch
#      Paulinchen  2026-11-05: Kept true or false and whole numbers in Player.ini as the DLL writes them, the rest as text
#                            - Held the events of a topic no script takes yet until its handler comes
#                            - Logged a DLL that does not load by what happened, calling it older only where an export is missing
#                            - Dropped Link and every export but the bridge's four, the DLL starting as the bridge opens and the update check, the player's id and the rest going through topics
#                            - Loaded battles_battlers.rbx after battles.rbx
#                            - Loaded coop_flow.rbx after coop_scene.rbx
#                            - Loaded story_ids.rbx after core_async.rbx
#                            - Dropped story_found.rbx, whose items the story replay hands over
#                            - Made the bridge's frame the clock of every timer and named the frames of a second
#      Paulinchen  2026-11-01: Stopped loading ui_boxes.rbx, whose boxes the Mod Framework's components replaced
#                            - Dropped the bug report exports, which the bridge's report topics replace
#                            - Stopped loading world_text.rbx, whose text screen the Mod Framework's text fields replace
#                            - Loaded story_found.rbx after coop_castle.rbx
#      Paulinchen  2026-10-31: Named the lowest Mod Framework the mod runs with, and stayed off without it, logging why when it is older or runs without its DLL
#                            - Took the keys, the mouse, the typing and the game running behind other windows from the Mod Framework
#                            - Loaded ui_online.rbx and ui_boxes.rbx where ui.rbx and the interface scripts the Mod Framework took over stood
#                            - Handed the look, the places and the Accept and Decline keys over to the Mod Framework's settings
#                            - Loaded story_replay.rbx after story_keys.rbx
#                            - Dropped the PvP link, the trade, raid boss report and directory refresh exports and mp_report_snap, which no script calls
#                            - Stopped handing the PvP link's state to the Discord mod
#      Paulinchen  2026-10-30: Loaded the world screens under the Mod Framework only as the player picks Multiplayer, a Discord invite or a restart opens them
#                            - Took a Discord invite from the game again at the title after the restart
#                            - Opened the world screen and went on from a game kept for a restart after the Mod Framework started the game again
#                            - Dropped mp_update_game and mp_restart_game, since the Mod Framework installs updates and starts the game again
#                            - Stopped loading world_mods_parking.rbx and entered a world with only the mods its session keeps
#                            - Told whether the Mod Framework counts the game as entered
#                            - Entered a world again after the Mod Framework started the game again for its mods
#                            - Stopped loading ui_mod_browser.rbx and dropped the mp_mod_browser_* exports, since the Mod Framework browses the mods
#                            - Loaded as a Title mod of the Mod Framework, the rest of the scripts as the player enters the game
#                            - Caught, logged and showed the errors of its own load
#                            - Dropped the byte order mark
#      Paulinchen  2026-10-28: Stopped loading coop_story_rewards.rbx, world_catchup_data.rbx and battles_raid_freeze_data.rbx, which the events database and the relay replace
#                            - Handed the story's last writes over and waited for the world room to send them as the game closes
#                            - Wrote how the game closes once its scenes end, since its Main section ends the process before at_exit
#                            - Named the text encodings, since the game has no Encoding constants
#      Paulinchen  2026-10-24: Loaded world_overview_mods.rbx after world_overview_pages.rbx
#                            - Loaded world_gates.rbx after world_difficulty.rbx
#                            - Loaded ui_mod_browser.rbx after ui_bug_report.rbx and named the mp_mod_browser_* exports
#                            - Stopped loading the removed battles_pvp_lobby.rbx
#      Paulinchen  2026-10-23: Dropped the directory exports of the requests and actions the DLL now sends itself, and mp_copy_text
#                            - Dropped the directory exports of the requests and actions the DLL now sends itself
#                            - Dropped the mp_mods_* exports of parked mods, which the parking topics replace
#                            - Dropped mp_mod_hash, mp_mods_install and mp_mods_options, which world_mods.rbx reaches through the bridge
#                            - Dropped mp_world_id and mp_world_directory_id, whose folder ids and invites the DLL keeps
#                            - Read the DLL's texts as text, which the bridge takes
#                            - Dropped Link.take_typed and mp_take_typed, since the text box in C# takes what is typed
#                            - Dropped mp_world_say, mp_world_receive and mp_world_status, since the world room goes through the bridge
#                            - Loaded story_keys.rbx after story_state.rbx, and no longer world_affection.rbx, whose affection the story tracks keep
#                            - Dropped the Raid World story's write, state, checkpoints and route lock, which play on the story tracks
#                            - Told the bridge's frame
#                            - Read and wrote Player.ini and the other ini files through the DLL, which keeps the player key
#                            - Dropped mp_new_id and mp_set_player
#                            - Wrote the scripts' log into the DLL's log of the day through the bridge, and into that file directly while the mod stays off
#                            - Wrote the log's last lines before the game's error box and as the game closes
#                            - Loaded the battle server's core library through Fiddle in Bridge::FiddleBackend
#                            - Dropped mp_mods_list, whose catalog world_mods.rbx takes through the bridge
#                            - Added Bridge, the bridge to C# through mp_bridge_open, mp_call, mp_reply and mp_drain
#                            - Turned the mod on only once the bridge opened
#                            - Sent the staged bridge entries and took the bridge events once a frame
#                            - Stopped loading the deleted battles_pvp_mirror.rbx
#                            - Deleted the log rules of a game started for the options dump
#                            - Deleted the switch that never turned the mod off
#                            - Named mp_memory_usage
#      Paulinchen  2026-10-22: Named mp_dir_open and mp_dir_read
#                            - Named mp_update_rollback, told whether the release to install is a step back and said the version to play for one
#      Paulinchen  2026-10-17: Loaded battles_raid_freeze_data.rbx, battles_raid_freeze.rbx and world_freeze.rbx after battles_raid_pool.rbx
#                            - Loaded ui_raid_freeze.rbx after ui_raid_bar.rbx
#      Paulinchen  2026-10-15: Loaded battles_served.rbx after battles_sync_live.rbx and named the mp_battle_* exports
#                            - Named mp_dir_create with a world's options in one number
#                            - Wrote one log per day and deleted the logs of earlier days
#      Paulinchen  2026-10-13: Loaded ui_single_player.rbx after ui_leader_hud.rbx
#                            - Loaded battles_raid_tiers.rbx after battles_raid_pool.rbx
#                            - Named mp_dir_create and mp_dir_edit with a Classic world's raid bosses
#                            - Named mp_dir_create and mp_dir_edit with a Raid World's squad rules
#      Paulinchen  2026-10-12: Loaded world_affection.rbx after world_catchup_exp.rbx
#                            - Loaded world_overview_pages.rbx after world_overview.rbx
#                            - Read the mouse wheel's notches once a frame through mp_mouse_wheel
#                            - Loaded world_catchup_exp.rbx after world_catchup.rbx
#                            - Loaded ui_leader_hud.rbx after ui_raid_bar.rbx
#                            - Kept a Player.ini that exists but could not be read
#                            - Read ini files with a byte order mark, in UTF-16 or in Latin-1
#                            - Wrote an ini file through a file next to it that replaces it in one step
#                            - Kept and removed several settings of Player.ini in one write and listed settings by prefix
#      Paulinchen  2026-10-11: Cut the session's log to its newest 2 MB once it passes 4 MB
#                            - Loaded ui_bug_report.rbx last and named the mp_report_* exports
#                            - Loaded world_opening.rbx after world_catchup.rbx
#                            - Loaded ui_theme.rbx and ui_layout.rbx after ui.rbx
#                            - Kept the mouse's clicks from the mod's screens while the left Alt is held
#                            - Loaded ui_edge_arrows.rbx after ui_party_box.rbx
#      Paulinchen  2026-10-10: Named mp_dev_build
#                            - Loaded ui_raid_bar.rbx after ui_party_box.rbx
#                            - Loaded coop_teleport.rbx after coop_gather.rbx
#                            - Retried a text export with a larger buffer when the text grew meanwhile
#      Paulinchen  2026-10-09: Named the mp_mods_* exports of parked mods and mp_dir_create and mp_dir_edit with mod parking
#                            - Loaded world_mods_parking.rbx after world_mods.rbx
#                            - Loaded story_state.rbx before coop_story.rbx
#                            - Loaded world_difficulty.rbx after world_catchup.rbx
#                            - Named mp_dir_create and mp_dir_edit with a Raid World's difficulty
#                            - Named the mp_raid_boss* exports
#                            - Loaded battles_raid_pool.rbx after battles_coop_hotjoin.rbx
#                            - Loaded world_catchup_data.rbx before world_story.rbx
#                            - Loaded world_catchup.rbx after world_story.rbx
#                            - Loaded battles_coop_join.rbx after battles_coop_hotjoin.rbx
#      Paulinchen  2026-10-08: Loaded coop_scope.rbx after coop.rbx
#                            - Loaded world_story.rbx after coop_story.rbx and world.rbx and named the mp_raid_* exports
#                            - Loaded battles_raid_bosses.rbx before battles_coop.rbx and battles_coop_hotjoin.rbx after it
#                            - Named mp_dir_create with the world's type and companion sharing
#                            - Told whether a key or the left mouse button is held
#                            - Took a key nobody asked about in the frame before as let go
#                            - Named mp_update_game and told the player to pick Multiplayer to update
#                            - Told a watched key's press frame by frame
#                            - Counted the frames for Key.pressed? at Graphics.update
#                            - Counted the sessions kept by the scripts' logs alone
#                            - Deleted no logs in a game started for the options dump
#                            - Counted only the old logs actually deleted, and logged those that could not be
#      Paulinchen  2026-10-07: Named mp_world_say
#                            - Kept the logs of the last five game sessions
#                            - Logged the hooks as one line per script
#                            - Logged how the game closes and each F12 reset
#                            - Kept the press that closes a screen of the mod from reaching the game
#                            - Gave the background wrap its script
#                            - Named every export of the DLL with its signature once in Link
#                            - Loaded coop_choices.rbx after the world screen
#                            - Wrote the in-game log into a file per game session
#                            - Logged the start, scripts, Discord mod, update gate, buttons, name and PvP link steps
#                            - Forgot the chosen name when the player clears it
#      Paulinchen  2026-10-06: Kept the buttons held while any screen of the mod holds them
#                            - Guarded Input through core_hooks.rbx
#                            - Kept up to 3000 log lines per session, counted repeated lines and moved a large log aside
#                            - Loaded coop_story_rewards.rbx before coop_story.rbx
#                            - Handed a Discord invite into a world to world.rbx instead of the PvP connection
#                            - Kept the last name Discord told
#                            - Wrote the in-game log as Multiplayer InGame.log into the game folder's Logs folder
#                            - Loaded trade.rbx and ui_trade.rbx after battles_team.rbx
#                            - Told whether a button is held past the capture
#                            - Loaded ui_wheel.rbx before ui_actions.rbx
#                            - Loaded world_mods.rbx after world.rbx
#      Paulinchen  2026-10-04: Loaded battles_coop_level_sync.rbx after battles_coop.rbx
#                            - Loaded ui_party_box.rbx after world_overview.rbx
#                            - Loaded ui_emotes.rbx after ui_chat.rbx
#                            - Loaded coop_scene.rbx after coop_gather.rbx
#                            - Loaded coop_gather.rbx and coop_castle.rbx, split out of coop_events.rbx
#                            - Loaded the scripts by their new names
#                            - Loaded ui_text_box.rbx after ui.rbx, and world_save_distribution.rbx after world.rbx
#      Paulinchen  2026-10-03: Loaded battles_pvp_backline.rbx after battles_pvp.rbx
#                            - Loaded battles_balance_pvp.rbx before battles_pvp.rbx
#                            - Loaded core_game_access.rbx after core_hooks.rbx
#                            - Loaded ui.rbx, and the scripts split off the world, battle sync and PvP scripts
#                            - Loaded core_log.rbx first
#                            - Loaded ui_notices.rbx last
#                            - Loaded core_hotkeys.rbx, renamed from mp_keys.rbx
#      Paulinchen  2026-10-02: Loaded mp_keys.rbx after core_hooks.rbx, and kept other settings in Player.ini besides the name
#                            - Loaded world_save_export.rbx after world.rbx
#                            - Loaded core_hooks.rbx first and followed Graphics.update and SceneManager.run through it
#      Paulinchen  2026-10-01: Loaded coop_squad.rbx after coop.rbx
#                            - Loaded battles_duel.rbx and battles_team.rbx after the PvP battles, and world_overview.rbx last
#                            - Added Mouse
#      Paulinchen  2026-09-30: Loaded the other scripts from Patch/Multiplayer/Scripts
#                            - Loaded ui_chat.rbx after the action wheel
#                            - Loaded coop.rbx before the party scripts that register with it
#                            - Loaded overworld_sync.rbx before the scripts that register with it
#                            - Moved the mod folder into Patch/Multiplayer and loaded the scripts in a fixed order
#                            - Called the battle and party scripts by their new names
#                            - Named the mod Monster Girl Quest! Online in the update message
#                            - Asked GitHub for a newer release and disabled worlds and PvP once one is out
#                            - Read held buttons past the capture too
#      Paulinchen  2026-09-29: Said in $mgq_text_input while the player types
#                            - Added Capture
#                            - Told whether the game's window is hooked
#                            - Told the DLL the player's key and name for worlds, and read typing from the keyboard through it
#                            - Added Player, the player's id and name
#                            - Found the mod folder relative to the game's folder
#                            - Hosted without a port, since games meet at the relay
#                            - Added Link.status
#      Paulinchen  2026-09-28: Created
#
#----------------------------------------------------------------

# What every way of playing together shares: the connection with a friend through
# Patch/Multiplayer/Multiplayer.dll and the Discord mod, when it is installed. It also loads the
# mod's other scripts, see SCRIPTS and Stages; their input, look and places come from the Mod
# Framework, which the player installs on its own.
module MGQ_Multiplayer
  # The Mod Framework's tag, which it reads from this line: the mod loads at the title.
  MOD_TAG = :title

  # The mods it needs, which the Mod Framework reads from this line.
  MOD_REQUIRES = ["Mod_Framework"]

  # The lowest Mod Framework the mod runs with, defined before any script loads.
  MOD_FRAMEWORK_REQUIRED = "0.2.4"

  # Folder inside the game's Patch folder that holds the DLL, the other scripts and everything the
  # mod writes but its logs.
  MOD_DIR = "Patch\\Multiplayer"

  # Folder in the game folder that holds the logs, shared with the user's other mods.
  LOG_DIR = "Logs"

  # Folder of the other scripts inside the mod folder.
  SCRIPTS_DIR = "Scripts"

  # The mod's other scripts in SCRIPTS_DIR, in the order they load.
  #
  # A script may use only what loaded before it while it loads, such as core_log.rbx, which gives
  # every script its log, core_actors.rbx's Game_MpActor, or core_hooks.rbx, overworld_sync.rbx and
  # coop.rbx, which the scripts after them register with. The battle scripts install their battle
  # hooks once the game runs, the last loaded first, so their order decides how those hooks wrap
  # each other.
  SCRIPTS = %w[
    core_log core_hooks core_game_access core_hotkeys core_hand_over ui_online core_actors core_async story_ids overworld_sync core_frames ui_actions ui_chat ui_emotes overworld
    coop coop_scope coop_squad coop_events coop_gather coop_teleport coop_scene coop_flow coop_npcs story_state story_keys story_replay coop_story coop_castle
    world world_mods world_story world_catchup world_catchup_exp world_opening world_difficulty world_gates world_save_distribution world_screen world_save_export coop_choices
    battles battles_battlers battles_raid_bosses battles_coop battles_coop_hotjoin battles_coop_join battles_raid_pool battles_raid_freeze world_freeze battles_raid_tiers battles_coop_level_sync
    battles_sync battles_sync_wire battles_sync_recorder battles_sync_playback battles_sync_live battles_served
    battles_balance_pvp battles_pvp battles_pvp_backline battles_duel battles_team
    trade ui_trade
    world_overview world_overview_pages ui_party_box ui_party_frames ui_edge_arrows ui_raid_bar ui_raid_freeze ui_single_player ui_notices ui_bug_report
    ui_party_view ui_target_frame
  ]

  # The scripts that load under the Mod Framework as the game starts: the log, the hooks, the
  # hotkeys, the settings the Mod Framework takes and the boxes the title screen shows too. The first
  # of SCRIPTS, in their order.
  BOOT_SCRIPTS = %w[core_log core_hooks core_game_access core_hotkeys core_hand_over ui_online]

  # The scripts an older Mod Framework than the mod needs gets in place of all others: the log and
  # what asks for the framework's update.
  UPDATE_SCRIPTS = %w[core_log core_game_access]

  # The scripts of the world screens, which list, create and join worlds, loaded under the Mod
  # Framework once the player picks Multiplayer, or a Discord invite or a restart opens them. With
  # BOOT_SCRIPTS they are the title part; the rest of SCRIPTS loads as the player enters the game.
  WORLD_SCRIPTS = %w[world world_mods world_save_distribution world_screen world_save_export]

  # Extension of the scripts, which the mod loader skips, since only this script may load them.
  SCRIPT_EXTENSION = ".rbx"

  # File name of the DLL inside the mod folder.
  DLL = "Multiplayer.dll"

  # Frames between two looks for a Discord invite, half a second at 60 frames per second.
  DISCORD_FRAMES = 30

  # Longest player name shown.
  MAX_NAME_LENGTH = 32

  # What the game says wherever the player tries to use the mod once a newer release is out.
  UPDATE_MESSAGE = "A Monster Girl Quest! Online update is out. Pick Multiplayer on the title screen to update."

  # What the game says there instead once the release to play is older than this one, its version
  # filled in.
  ROLLBACK_MESSAGE = "Monster Girl Quest! Online %s is the version to play now. Pick Multiplayer on the title screen to install it."

  # What the game says once when some of the mod's scripts did not load, which keeps it off.
  HALF_LOADED_MESSAGE = "Monster Girl Quest! Online did not load, so multiplayer is off. Reinstall or update the mod."

  # Seconds HALF_LOADED_MESSAGE shows while the notices show.
  HALF_LOADED_SECONDS = 15

  # The bridge topic that waits until the world room sent what the scripts handed it, as the game
  # closes (WorldRoomTopics in the DLL).
  ROOM_DRAIN_TOPIC = "world.drain"

  # Tells whether the mod can run.
  #
  # @return [Boolean] Whether the mod is on, none of its scripts failed to load, its DLL is in the
  #   mod folder and the bridge to it opened, which a stand-in DLL, an older one or one of another
  #   bridge version never lets happen, and the Mod Framework of at least MOD_FRAMEWORK_REQUIRED
  #   runs with its DLL.
  def self.available?
    @available == true && !half_loaded? && framework_ready?
  end

  # Tells whether the Mod Framework the mod needs runs with its DLL.
  #
  # @return [Boolean] Whether one of at least MOD_FRAMEWORK_REQUIRED does.
  def self.framework_ready?
    framework_gap.nil?
  end

  # Tells why the Mod Framework the mod needs does not run, for the log.
  #
  # @return [String, nil] The reason, nil when one of at least MOD_FRAMEWORK_REQUIRED runs with its
  #   DLL.
  def self.framework_gap
    return "the Mod Framework is not installed" unless defined?(::Mod_Framework)

    framework = ::Mod_Framework
    if framework_too_old?
      booted = framework.const_defined?(:VERSION, false) ? framework::VERSION : "of an unknown version"
      return "it needs the Mod Framework #{MOD_FRAMEWORK_REQUIRED} or newer, and the one installed is #{booted}"
    end
    return "the Mod Framework #{framework::VERSION} runs without its DLL" unless framework.respond_to?(:available?) && framework.available?

    nil
  end

  # Tells whether a booted Mod Framework is older than the mod needs.
  #
  # @return [Boolean] Whether it is older than MOD_FRAMEWORK_REQUIRED, false without the framework.
  def self.framework_too_old?
    return false unless defined?(::Mod_Framework)

    !(::Mod_Framework.respond_to?(:at_least?) && ::Mod_Framework.at_least?(MOD_FRAMEWORK_REQUIRED))
  end

  # Tells whether updating the Mod Framework is all the mod needs to run, which picking Multiplayer
  # then offers.
  #
  # @return [Boolean] Whether the mod's DLL started, every script loaded and the framework is older
  #   than MOD_FRAMEWORK_REQUIRED.
  def self.framework_update_needed?
    @available == true && !half_loaded? && framework_too_old?
  end

  # Writes why the mod stays off though its DLL started: the Mod Framework it needs does not run.
  def self.log_framework_gap
    gap = @available == true ? framework_gap : nil
    Log.write("Monster Girl Quest! Online is off: #{gap}") if gap
  end

  # Starts the DLL and opens the bridge to it, once per game session.
  def self.start
    return if @started
    @started = true
    Log.write("Monster Girl Quest! Online starting on Ruby #{RUBY_VERSION}")
    @available = open_dll
    Log.settle(@available)
    return unless @available

    UpdateCheck.start
  rescue => e
    Log.write("start failed: #{e.class}: #{e.message}")
    Log.settle(available?)
  end

  # Starts the DLL and opens the bridge to it.
  #
  # @return [Boolean] Whether the bridge opened; the log tells why not.
  def self.open_dll
    unless File.exist?(path(DLL))
      Log.write("not started: #{path(DLL)} is missing")
      return false
    end

    return false unless Bridge.start(path(DLL))

    Log.write("started #{path(DLL)}")
    true
  rescue => e
    Log.write("start failed: #{e.class}: #{e.message}")
    false
  end

  # Writes how the game closes, once per ending, hands the story's last writes over and waits for
  # the world room to send them, and has the DLL write every line at once, so neither the game's
  # error box nor its end loses the last ones.
  #
  # @param error [Exception, nil] What ends the game, nil when it ends without one.
  def self.closing(error)
    Log.write(closing_text(error)) unless @closed_by && @closed_by[0].equal?(error)
    @closed_by = [error]
    MGQ_MpStoryKeys.flush if defined?(MGQ_MpStoryKeys) && !half_loaded?
    Log.hand_over
    Bridge.call(ROOM_DRAIN_TOPIC)
    Log.flush
  end

  # Tells whether another release of the mod is the one to play, a newer one or a step back the
  # relay asks for, which worlds, duels and trades turn themselves off for, so two games speaking a
  # protocol a refactor changed never meet.
  #
  # @return [Boolean] Whether one was found.
  def self.outdated?
    !UpdateCheck.version.nil?
  end

  # Tells how the game closes, for the log's last line, without which a log that just stops cannot
  # tell a game closed from one that crashed.
  #
  # @param error [Exception, nil] What ends the game, $! as it closes; nil when it ends without one.
  # @return [String] The line.
  def self.closing_text(error)
    return "the game closes" if error.nil?
    return "the game closes: it was quit (exit status #{error.status})" if error.is_a?(SystemExit)

    "the game closes after an error: #{error.class}: #{error.message.to_s[0, 200]} at #{Array(error.backtrace).first}"
  end

  # Reads the version of the release to install, once the check found one.
  #
  # @return [String, nil] The version, nil until one was found.
  def self.newer_version
    UpdateCheck.version
  end

  # Tells whether the release to install is older than this one, a step back the relay asks for.
  #
  # @return [Boolean] Whether it is.
  def self.rollback?
    UpdateCheck.rollback?
  end

  # Tells what the game says wherever the player tries to use the mod while another release is the
  # one to play.
  #
  # @return [String] UPDATE_MESSAGE, or ROLLBACK_MESSAGE for a step back.
  def self.update_message
    rollback? ? format(ROLLBACK_MESSAGE, newer_version) : UPDATE_MESSAGE
  end

  # Builds the path of a file inside the mod folder, relative to the game's folder.
  #
  # An absolute path breaks in a folder named with characters outside ASCII, such as the
  # untranslated game's, since File takes it only as UTF-8 and Win32API loads a DLL only from the
  # system's code page; the game always runs in its own folder, so a relative one works for both.
  #
  # @param name [String] The file name, relative to the mod folder.
  # @return [String] The path.
  def self.path(name)
    "#{MOD_DIR}\\#{name}"
  end

  # Builds the path of a log file in the game folder's Logs folder, which holds the logs of every
  # mod, and makes the folder when it is missing.
  #
  # @param name [String] The log's file name.
  # @return [String] The path, relative to the game folder.
  def self.log_path(name)
    Dir.mkdir(LOG_DIR) unless File.directory?(LOG_DIR)
    "#{LOG_DIR}\\#{name}"
  end

  # Loads some of the mod's other scripts in the order of SCRIPTS, each once per game session. One
  # that is missing or fails is logged, and the others load all the same, but the mod then stays off
  # (stay_off).
  #
  # @param names [Array<String>] The scripts, all of SCRIPTS by default.
  # @param part [Boolean] Whether they belong to the title part, which the Mod Framework loads and
  #   counts as in use (Mods.load_part).
  # @return [Boolean] Whether every one of them loaded.
  def self.load_scripts(names = SCRIPTS, part = false)
    @loaded ||= []
    wanted = SCRIPTS.select { |name| names.include?(name) && !@loaded.include?(name) }
    @loaded.concat(wanted)
    failed = wanted.reject { |name| load_script(name, part) }
    Log.write("loaded #{wanted.size - failed.size} of #{wanted.size} scripts#{failed.empty? ? '' : ", not #{failed.join(', ')}"}")
    stay_off unless failed.empty?
    failed.empty?
  end

  # Tells whether some of the mod's scripts did not load, which keeps the mod off for the game
  # session: its hooks sleep (Stages.asleep?) and available? answers false.
  #
  # @return [Boolean] Whether some did not load.
  def self.half_loaded?
    @half_loaded == true
  end

  # Turns the mod off for the rest of the game session once some of its scripts did not load, and
  # tells the player once through the Mod Framework's notices.
  #
  # A mod running half loaded calls into the missing scripts and ends the game.
  def self.stay_off
    return if @half_loaded

    @half_loaded = true
    MGQ_MpHooks.set_gates if defined?(MGQ_MpHooks)
    Log.write("Monster Girl Quest! Online is off for this game session, since some of its scripts did not load")
    Log.flush
    ::Mod_Framework.toast(HALF_LOADED_MESSAGE, :severity => :error, :seconds => HALF_LOADED_SECONDS)
  rescue => e
    Log.write("telling the player that the mod is off failed: #{e.class}: #{e.message}")
  end

  # Loads one of the mod's other scripts at the top level.
  #
  # @param name [String] The script, as SCRIPTS names it.
  # @param part [Boolean] Whether the Mod Framework loads it, see load_scripts.
  # @return [Boolean] Whether it loaded; the log tells why not.
  def self.load_script(name, part)
    if part
      loaded = ::Mod_Framework::Mods.load_part("#{SCRIPTS_DIR}/#{name}#{SCRIPT_EXTENSION}")
      Log.write("#{name}#{SCRIPT_EXTENSION} did not load, the Mod Framework's log tells why") unless loaded
      return loaded
    end

    file = path("#{SCRIPTS_DIR}\\#{name}#{SCRIPT_EXTENSION}")
    eval(File.read(file, encoding: "BOM|UTF-8"), TOPLEVEL_BINDING, file)
    true
  # A script that does not parse raises a SyntaxError, which is no StandardError.
  rescue Exception => e
    Log.write("#{name}#{SCRIPT_EXTENSION} did not load: #{e.class}: #{e.message} (#{e.backtrace.to_a.first})")
    false
  end

  # Registers the mod's own hooks once its first scripts loaded, through core_hooks.rbx: after every
  # frame, sends what the scripts staged for the bridge and takes its events, tells the Discord mod
  # how the connection stands and polls for an update. Graphics.update runs every frame in every
  # scene, so all happen wherever the player is. An older Mod Framework than the mod needs, which
  # loads no core_hooks.rbx, takes the hook itself.
  def self.install_hooks
    hooks = framework_too_old? ? ::Mod_Framework::Hooks : MGQ_MpHooks
    hooks.after(Graphics.singleton_class, :update, "Multiplayer") do
      MGQ_Multiplayer::Bridge.frame
      MGQ_Multiplayer::Discord.tick
      MGQ_Multiplayer::UpdateCheck.tick
    end
  rescue Exception => e
    load_failed("hooks", e)
  end

  # Writes what failed as this file loaded into the log at once and shows it in the game's message
  # box, the first time only.
  #
  # Nothing else would write the log: the start may not have settled it, and the hooks that write
  # it each frame and as the game closes may be missing.
  #
  # @param stage [String] What failed, such as "loading".
  # @param error [Exception] The error.
  def self.load_failed(stage, error)
    line = "#{stage} FAILED: #{error.class}: #{error.message} (#{Array(error.backtrace).first})"
    Log.write(line)
    Log.settle(available?)
    Log.flush
    return if @load_failed

    @load_failed = true
    msgbox("Monster Girl Quest! Online failed to load.") if respond_to?(:msgbox, true)
  rescue Exception
    nil
  end

  # Keeps a name someone else chose short, on one line and free of message codes.
  #
  # @param name [String, nil] The name.
  # @param fallback [String] What stands in when nothing is left of it.
  # @return [String] The name, the fallback when nothing is left of it.
  def self.clean(name, fallback = "A friend")
    cleaned = name.to_s.gsub(/[\x00-\x1f\\]/, "").strip[0, MAX_NAME_LENGTH]
    cleaned.empty? ? fallback : cleaned
  rescue
    fallback
  end

  # How the mod loads: a Title mod of the Mod Framework in three stages: as the game starts the
  # DLL, the boxes and hotkeys (BOOT_SCRIPTS) and the title's Multiplayer command; the world screens
  # (WORLD_SCRIPTS) once the player picks it, or a Discord invite or a restart opens them; the rest
  # of SCRIPTS as the player enters the game, New Game, a save's load or a world. Without the
  # framework the mod stays off, since every script draws and reads its keys through it.
  module Stages
    # Who the mod's registrations with the Mod Framework name.
    TAG = "MGQ Online"

    # The title screen's command that opens the world screen.
    COMMAND = "Multiplayer"

    # The Mod Framework's action after a restart that enters a world again, its id the value.
    REJOIN_ACTION = "multiplayer.rejoin"

    # The Mod Framework's action after a restart that opens the world screen, such as after an
    # update of the mod.
    OPEN_ACTION = "multiplayer.open"

    # The Mod Framework's slug on the website, by which it finds its own update.
    FRAMEWORK_SLUG = "mod-framework"

    # The Mod Framework's name in its question while its lists do not know it.
    FRAMEWORK_TITLE = "Mod Framework"

    # The sentence before the Mod Framework's question about its own update.
    OLD_FRAMEWORK_REASON = "Multiplayer needs a newer Mod Framework."

    # What the title shows while the Mod Framework fetches its lists before it can ask.
    FRAMEWORK_LOOKUP_TEXT = "Looking up the Mod Framework update on the website."

    # What the log says once, when the Mod Framework is missing.
    NO_FRAMEWORK = "Monster Girl Quest! Online needs the Mod Framework #{MOD_FRAMEWORK_REQUIRED} or newer, which is not installed"

    # What the game's message box tells the player once, when the Mod Framework is missing.
    NO_FRAMEWORK_MESSAGE = "Monster Girl Quest! Online needs the Mod Framework, which is not installed. " \
                           "Get it from https://mgqonline.org/mods, then start the game again."

    # The blocks that wait for every script to load, each [tag, block].
    @waiting = []

    # Tells whether the Mod Framework loads the mod.
    #
    # @return [Boolean] Whether it is installed and booted with the calls this file uses.
    def self.framework?
      defined?(::Mod_Framework::Mods) && defined?(::Mod_Framework::Run) && ::Mod_Framework::Mods.respond_to?(:title_command) ? true : false
    end

    # Tells whether the mod loads in stages, under the Mod Framework.
    #
    # @return [Boolean] Whether it does.
    def self.staged?
      @staged == true
    end

    # Loads the mod as the Mod Framework runs this file, in stages; without the framework the mod
    # stays off.
    def self.boot
      return load_all unless framework?

      @staged = true
      Log.write("loading as a Title mod of the Mod Framework: the title part as the game starts, the rest as the player enters the game")
      ::Mod_Framework::Mods.title_command(COMMAND, :after => :continue, :disabled => lambda { |_window| !MGQ_Multiplayer.available? && !MGQ_Multiplayer.framework_update_needed? }) { |_window| MGQ_Multiplayer::Stages.open_worlds }
      ::Mod_Framework::Mods.on_enter(TAG) { MGQ_Multiplayer::Stages.load_rest }
      ::Mod_Framework::Run.on_close(TAG) { MGQ_Multiplayer.closing($!) }
      ::Mod_Framework::Mods.after_restart(REJOIN_ACTION, TAG) { |world| MGQ_Multiplayer::Stages.rejoin(world) }
      ::Mod_Framework::Mods.after_restart(OPEN_ACTION, TAG) { |_value| MGQ_Multiplayer::Stages.open_worlds }
      ::Mod_Framework::Run.on_start(TAG, :first => true) { MGQ_Multiplayer::Stages.load_title }
    end

    # Stays off without the Mod Framework, which every script needs, says why in the log and tells
    # the player in the game's message box, which needs nothing of the framework.
    def self.load_all
      Log.write(NO_FRAMEWORK)
      Log.settle(false)
      msgbox(NO_FRAMEWORK_MESSAGE) if respond_to?(:msgbox, true)
    end

    # Loads the first stage as the game starts running, before its first scene: starts the DLL,
    # logs why the mod stays off when the Mod Framework cannot carry it, keeps the game running
    # behind other windows and loads BOOT_SCRIPTS. Every hook then sleeps while the player is in a
    # game entered without the mod, such as one turned off at the title, or once a script did not
    # load. Under an older framework than the mod needs only UPDATE_SCRIPTS load.
    def self.load_title
      MGQ_Multiplayer.start
      MGQ_Multiplayer.log_framework_gap
      ::Mod_Framework.keep_running = true if MGQ_Multiplayer.available?
      loaded = MGQ_Multiplayer.load_scripts(MGQ_Multiplayer.framework_too_old? ? UPDATE_SCRIPTS : BOOT_SCRIPTS, true)
      if defined?(MGQ_MpHooks)
        MGQ_MpHooks.sleep_while { MGQ_Multiplayer::Stages.asleep? }
        ::Mod_Framework::Mods.on_entered(TAG) { |_entered| MGQ_MpHooks.set_gates }
      end
      MGQ_Multiplayer.install_hooks if loaded
    end

    # Loads the rest of SCRIPTS as the player enters the game with the mod, none once the mod is
    # off or under an older framework than it needs. The Mod Framework runs it inside its entering, which lets the hooks the scripts put on
    # SceneManager.run set up.
    def self.load_rest
      return if MGQ_Multiplayer.half_loaded? || MGQ_Multiplayer.framework_too_old?

      everything_loaded if MGQ_Multiplayer.load_scripts
    end

    # Loads the world screens once, which the title part brings to the title, and writes this
    # game's data for whoever reads it from outside the game.
    #
    # @return [Boolean] Whether the world screens may open, false once the mod is off and under an
    #   older framework than it needs.
    def self.load_world
      return false if MGQ_Multiplayer.framework_too_old?

      if staged? && !@world_loaded && !MGQ_Multiplayer.half_loaded?
        @world_loaded = true
        loaded = ::Mod_Framework::Hooks.loading { MGQ_Multiplayer.load_scripts(WORLD_SCRIPTS, true) }
        MGQ_MpWorld::GameData.write_file if loaded && defined?(MGQ_MpWorld::GameData)
      end
      !MGQ_Multiplayer.half_loaded?
    end

    # Opens the world screen from the title's Multiplayer command, or after the restart an update
    # of the mod made; asks for the Mod Framework's update instead while only the framework is too
    # old.
    #
    # @return [Symbol, nil] :off while the framework's update is asked, see update_framework;
    #   otherwise what the world screen answers.
    def self.open_worlds
      return update_framework(SceneManager.scene) if MGQ_Multiplayer.framework_update_needed?

      MGQ_MpWorld.open_world_screen(SceneManager.scene) if load_world
    end

    # Asks the Mod Framework to update itself to MOD_FRAMEWORK_REQUIRED and start the game again
    # into the world screen, the title's commands waiting for the answer.
    #
    # Framework 0.1.0 gives a command's window the keys back at once unless its block answers :off,
    # since its question is no root that would hold them.
    #
    # @param scene [Scene_Title] The title screen.
    # @return [Symbol] :off, so the framework leaves the title's commands to the answer.
    def self.update_framework(scene)
      commands = MGQ_MpGame.get(scene, :command_window)
      commands.deactivate if commands && !commands.disposed?
      have = ::Mod_Framework::VERSION
      Log.write("asking the Mod Framework to update itself from #{have} to #{MOD_FRAMEWORK_REQUIRED}, which Multiplayer needs")
      asked = ::Mod_Framework::Mods.require(FRAMEWORK_SLUG, MOD_FRAMEWORK_REQUIRED, :have => have, :title => FRAMEWORK_TITLE,
                                            :reason => OLD_FRAMEWORK_REASON, :action => OPEN_ACTION) do |result|
        Log.write("the Mod Framework update to #{MOD_FRAMEWORK_REQUIRED}: #{result}")
        commands.activate if result != :restarting && commands && !commands.disposed?
      end
      ::Mod_Framework.toast(FRAMEWORK_LOOKUP_TEXT, :severity => :info) if asked == :waiting
      :off
    end

    # Enters a world again after the restart the Mod Framework made for its mods.
    #
    # @param world [String] The world's id.
    def self.rejoin(world)
      MGQ_MpWorldMods.restarted_for(world) if load_world
    end

    # Tells whether the Mod Framework counts the game as entered, which the next title that comes
    # back undoes.
    #
    # @return [Boolean] Whether it does, false without the framework.
    def self.entered?
      staged? && ::Mod_Framework::Mods.entered? ? true : false
    end

    # Tells the Mod Framework that the player enters the game through the mod, for a world, before
    # its game is set up or loaded, so the mods of the session load first. New Game and a save's
    # load tell it themselves.
    #
    # @param reason [String] What enters, for the log.
    # @param only [Array<String>, nil] The names of the mods of the session, such as those a world
    #   that turns other mods off keeps; nil for every mod that is on.
    # @return [Boolean] Whether this entered, false without the framework or once entered.
    def self.enter(reason, only = nil)
      staged? ? ::Mod_Framework::Mods.enter(reason, only ? { :only => only } : {}) : false
    end

    # Tells whether the hooks sleep: some of the mod's scripts did not load, or the player entered
    # the game without the mod, whose title part loaded as the game started.
    #
    # @return [Boolean] Whether they do.
    def self.asleep?
      MGQ_Multiplayer.half_loaded? || (staged? && !@everything_loaded && ::Mod_Framework::Mods.entered?)
    end

    # Runs a block once every script loaded, at once when they did: a script of the title part
    # that joins a later script's registry, such as the open world's messages.
    #
    # @param tag [String] Who waits, for the log.
    # @yield Runs once.
    def self.when_loaded(tag, &block)
      return call(tag, block) if @everything_loaded

      @waiting << [tag, block]
    end

    # Notes that every script loaded and runs the blocks that waited for it.
    def self.everything_loaded
      @everything_loaded = true
      MGQ_MpHooks.set_gates
      waiting = @waiting
      @waiting = []
      waiting.each { |tag, block| call(tag, block) }
    end

    # Runs a block that waited, logging its failure.
    #
    # @param tag [String] Who waited.
    # @param block [Proc] The block.
    def self.call(tag, block)
      block.call
    rescue => e
      Log.write("#{tag} failed once every script loaded: #{e.class}: #{e.message}")
    end
  end

  # The scripts' log: each line goes to the DLL's log of the day, Logs/Multiplayer <day>.log, which
  # holds the DLL's lines too, through the bridge, staged with the rest of the frame. Lines written
  # before the bridge opens wait for it; while the mod stays off, the scripts write them into that
  # file themselves, so the reason shows.
  module Log
    # The topic of one line, [time of day, line], see ScriptLog.cs.
    TOPIC = "log.write"

    # The topic that writes every line handed over at once.
    FLUSH_TOPIC = "log.flush"

    # How the time of day starts each line.
    TIME = "%H:%M:%S"

    # The most lines kept while the bridge has not opened yet.
    EARLY_LINES = 1000

    # The file the scripts write while the mod stays off, named after the day as the DLL names it.
    OWN_FILE = "Multiplayer %s.log"

    # How the day shows in OWN_FILE.
    STAMP = "%Y-%m-%d"

    # What starts each line in OWN_FILE, as the DLL starts the scripts' lines (ScriptLog.Mark).
    MARK = "[script] "

    # The encodings a line crosses the bridge in as text; any other crosses as its bytes.
    # Named, since the Encoding constants are missing in the game.
    TEXT_ENCODINGS = [Encoding.find("UTF-8"), Encoding.find("US-ASCII")]

    # The lines written before the bridge opened, each [time, line]; nil once handed over.
    @early = []

    # The path of OWN_FILE once the mod stays off, nil while the lines go to the DLL.
    @own_file = nil

    # Appends a line, stamped with the time of day.
    #
    # @param message [String] The line to append.
    def self.write(message)
      line = [Time.now.strftime(TIME), plain(message.to_s)]
      if @early
        @early << line if @early.size < EARLY_LINES
      elsif @own_file
        append(line)
      else
        Bridge.stage(TOPIC, line)
      end
      nil
    rescue
      nil
    end

    # Hands the lines written so far over once the start decided: to the DLL when the bridge
    # opened, else into OWN_FILE, where every later line goes too. Only the first call acts.
    #
    # @param open [Boolean] Whether the bridge opened.
    def self.settle(open)
      lines = @early
      return unless lines

      @early = nil
      if open
        lines.each { |line| Bridge.stage(TOPIC, line) }
      else
        @own_file = MGQ_Multiplayer.log_path(format(OWN_FILE, Time.now.strftime(STAMP)))
        lines.each { |line| append(line) }
      end
    rescue
      nil
    end

    # Hands every line over at once and has the DLL write them, with how often the last line
    # repeated, as the game closes or stops on an error.
    def self.flush
      return settle(false) if @early
      return if @own_file

      hand_over
      Bridge.call(FLUSH_TOPIC)
      nil
    rescue
      nil
    end

    # Hands the lines written so far to the DLL at once instead of with the frame, such as before
    # a bug report reads the log.
    def self.hand_over
      Bridge.flush unless @early || @own_file
      nil
    rescue
      nil
    end

    # Appends a line to OWN_FILE.
    #
    # @param line [Array<String>] The time and the line.
    def self.append(line)
      File.open(@own_file, "ab") { |file| file.write("#{line[0]}  #{MARK}#{line[1]}\r\n") }
    end

    # Makes a line one that crosses the bridge.
    #
    # @param text [String] The line.
    # @return [String] The line, or its bytes when it is no valid text, such as one built from bytes
    #   the DLL handed over.
    def self.plain(text)
      TEXT_ENCODINGS.include?(text.encoding) && text.valid_encoding? ? text : text.dup.force_encoding("ASCII-8BIT")
    end
  end

  # Files of key=value lines other than Player.ini, such as a world's world.ini, which the DLL reads
  # and writes (IniFile.cs).
  module Ini
    # The topic that reads a file.
    READ_TOPIC = "ini.read"

    # The topic that writes a file.
    WRITE_TOPIC = "ini.write"

    # Reads a file.
    #
    # @param path [String] The file, relative to the game's folder.
    # @return [Hash] The values by key, empty when the file is missing or unreadable.
    def self.read(path)
      load(path) || {}
    end

    # Reads a file, telling one that could not be read from one that is missing.
    #
    # @param path [String] The file, relative to the game's folder.
    # @param quiet [Boolean] Whether a file that could not be read goes unlogged, as when it failed
    #   just before.
    # @return [Hash, nil] The values by key, empty when the file is missing; nil when it exists but
    #   could not be read, or while the bridge is closed.
    def self.load(path, quiet = false)
      values = Bridge.call(READ_TOPIC, "path" => path.to_s, "quiet" => quiet ? true : false)
      values.is_a?(Hash) ? values : nil
    end

    # Writes a file, replacing it in one step, so a crash or a full disk never leaves it half
    # written.
    #
    # @param path [String] The file, relative to the game's folder.
    # @param values [Hash] The values by key, each kept on its line.
    # @return [Boolean] Whether the file was written.
    def self.write(path, values)
      lines = {}
      values.each { |key, value| lines[key.to_s] = value.to_s }
      Bridge.call(WRITE_TOPIC, "path" => path.to_s, "values" => lines) == true
    end
  end

  # Who plays this game, kept in Patch/Multiplayer/Player.ini with every setting of the scripts,
  # which only the DLL reads and writes (PlayerIni.cs); the player key never leaves it. This keeps
  # the settings as the DLL last answered them, since some are read every frame.
  module Player
    # Seconds before the settings are asked again while Player.ini cannot be read, which a lock by
    # an antivirus or a cloud sync is usually gone after.
    RETRY_SECONDS = 1

    # Setting that keeps the last name Discord told.
    DISCORD_NAME = "discord_name"

    # The topic that answers the settings as they stand.
    STATE_TOPIC = "player.state"

    # The topic that keeps and removes settings.
    CHANGE_TOPIC = "player.change"

    # The topic that takes the name Discord tells.
    DISCORD_TOPIC = "player.discord"

    # The topic that takes the name the player chose.
    NAME_TOPIC = "player.name"

    # The topic that tells the worlds who plays.
    SHARE_TOPIC = "player.share"

    # What the settings are while the DLL has not answered: none, and Player.ini not read.
    NONE = { "values" => {}.freeze, "readable" => false, "notice" => nil, "name" => nil }.freeze

    # Reads the name the others see: the one the player chose for Multiplayer, or else their name on
    # Discord, or the last one Discord told while it has not told one yet.
    #
    # @return [String, nil] The name, nil while the player chose none and Discord never told one.
    def self.name
      tell_discord_name
      state["name"]
    end

    # Keeps the name the player chose, which replaces their name on Discord; an empty one forgets
    # the chosen name, so the name on Discord stands again. The worlds are told who plays then.
    #
    # @param name [String] The name.
    def self.name=(name)
      take(Bridge.call(NAME_TOPIC, name.to_s))
    end

    # Reads a setting of Player.ini, such as a key the player bound.
    #
    # @param key [String] The setting.
    # @return [String, nil] Its value, nil while it is not set.
    def self.setting(key)
      state["values"][key]
    end

    # Lists the settings whose keys start with a prefix, such as the favourite worlds.
    #
    # @param prefix [String] What their keys start with.
    # @return [Array<String>] The rest of each key after the prefix, in the order Player.ini keeps
    #   them.
    def self.keys_under(prefix)
      state["values"].keys.select { |key| key.start_with?(prefix) }.map { |key| key[prefix.size..-1] }
    end

    # Keeps a setting in Player.ini.
    #
    # @param key [String] The setting.
    # @param value [Object] Its value: true or false, which the DLL writes as 1 or 0, a whole number,
    #   or a text.
    # @return [Boolean] Whether Player.ini was written.
    def self.store(key, value)
      change(key => value.nil? ? "" : value)
    end

    # Removes a setting from Player.ini.
    #
    # @param key [String] The setting.
    # @return [Boolean] Whether Player.ini was written.
    def self.forget(key)
      change(key => nil)
    end

    # Keeps and removes settings of Player.ini in one write. A setting kept moves to the end of the
    # file, so a list such as the hidden worlds added reads back the oldest first.
    #
    # @param changes [Hash] The values by setting, nil for one to remove, see store.
    # @return [Boolean] Whether Player.ini was written.
    def self.change(changes)
      plain = {}
      changes.each { |key, value| plain[key.to_s] = value.nil? || value == true || value == false || value.is_a?(Integer) ? value : value.to_s }
      answer = take(Bridge.call(CHANGE_TOPIC, plain))
      answer ? answer["written"] == true : false
    end

    # Tells whether Player.ini was read, or is missing, so its settings are known.
    #
    # @return [Boolean] Whether they are.
    def self.readable?
      state["readable"] == true
    end

    # Takes the notice that Player.ini cannot be read, once a session and only while a write was
    # turned down for it.
    #
    # @return [String, nil] The notice, nil when there is none to show.
    def self.take_notice
      notice = state["notice"]
      return nil if @noticed || notice.nil?

      @noticed = true
      notice
    end

    # The topic that tells the id everyone sees for the player.
    ID_TOPIC = "world.player_id"

    # Reads the id everyone sees for the player, as the world directory lists it.
    #
    # @return [String] The id, "" before the player was set.
    def self.id
      Bridge.call(ID_TOPIC).to_s
    end

    # Tells the worlds who plays, once the player has a name.
    #
    # @return [Boolean] Whether the DLL knows who plays.
    def self.share
      answer = take(Bridge.call(SHARE_TOPIC))
      answer ? answer["shared"] == true : false
    end

    # Hands the DLL the name Discord tells, when it changed.
    def self.tell_discord_name
      discord = Discord.player_name.to_s
      return if discord.empty? || discord == @discord_name

      @discord_name = discord
      take(Bridge.call(DISCORD_TOPIC, discord))
    end

    # Gives the settings as the DLL last answered them, asking it the first time and again at most
    # every RETRY_SECONDS while Player.ini cannot be read.
    #
    # @return [Hash] "values", "readable", "notice" and "name", see PlayerIni.cs; NONE while the DLL
    #   has not answered.
    def self.state
      return @state if @state && @state["readable"]
      return @state || NONE if @asked_at && Time.now - @asked_at < RETRY_SECONDS

      @asked_at = Time.now
      take(Bridge.call(STATE_TOPIC))
      @state || NONE
    end

    # Keeps what a topic answered as the settings.
    #
    # @param answer [Hash, nil] The answer, nil while the bridge is closed.
    # @return [Hash, nil] The answer.
    def self.take(answer)
      @state = answer if answer.is_a?(Hash)
      answer
    end
  end

  # The bridge to C# (MGQOnline.Bridge): named topics the DLL answers, with plain values crossing
  # as Marshal through four exports. A script calls a topic for its value, stages what it hands
  # over during a frame, tells what the DLL reads every frame once it changed, and takes the DLL's
  # events in the handlers it registered; once a frame the
  # staged entries go over in one batch call and the events come back in one drain. Plain values
  # are nil, true, false, Integer, String (UTF-8, US-ASCII or binary), Array and Hash with String
  # or Integer keys; the DLL refuses anything else, such as a Symbol or a game object.
  module Bridge
    # The bridge version these scripts speak, BridgeHost.Version in C#; a DLL of another refuses
    # the handshake.
    VERSION = 1

    # Bytes of the reply buffer at first; a larger reply grows it for good.
    REPLY_SIZE = 4_096

    # Bytes of the drain buffer at first; a larger drain grows it for good.
    DRAIN_SIZE = 16_384

    # The topic the DLL runs a frame's staged entries through, in order.
    BATCH = "batch"

    # The frames the game runs a second, which turns the milliseconds C# names into the bridge's
    # frames.
    FRAMES_PER_SECOND = 60

    # The largest frame the drain passes, the most a Win32API long holds; the count starts again
    # from 0 past it.
    MAX_FRAME = 0x7fff_ffff

    # What a call without a request hands over: an empty request, which C# reads as nil.
    NO_REQUEST = ""

    # The events of a topic no script takes yet that are held, the newest, such as the world
    # room's views that come before the in-world scripts load.
    HELD_EVENTS = 256

    # What the game's Win32API names in its error when the DLL lacks an export.
    MISSING_EXPORT = "GetProcAddress"

    # What call! raises for a topic that answered an error, or while the bridge is closed.
    class Error < StandardError; end

    # Reaches the DLL through the game's Win32API.
    class Win32Backend
      # The four exports with their arguments in Win32API notation; each returns a long.
      SIGNATURES = {
        'mp_bridge_open' => 'lpl',
        'mp_call' => 'lpplpl',
        'mp_reply' => 'lpl',
        'mp_drain' => 'llpl',
      }

      # Loads the four exports.
      #
      # @param path [String] The DLL's path, relative to the game's folder.
      # @raise [RuntimeError] The DLL lacks one of them, as an older build does.
      def initialize(path)
        @functions = {}
        SIGNATURES.each { |name, arguments| @functions[name] = Win32API.new(path, name, arguments, 'l') }
      end

      # Shakes hands (mp_bridge_open).
      #
      # @param version [Integer] The scripts' VERSION.
      # @param reply [String] The reply buffer.
      # @param size [Integer] Its size in bytes.
      # @return [Integer] The reply's length, 0 for none, or the size needed negated.
      def open(version, reply, size)
        @functions['mp_bridge_open'].call(version, reply, size)
      end

      # Runs a topic (mp_call).
      #
      # @param context [Integer] The context from the handshake.
      # @param topic [String] The topic, null-terminated.
      # @param request [String] The request as Marshal, empty for nil.
      # @param length [Integer] The request's length in bytes.
      # @param reply [String] The reply buffer.
      # @param size [Integer] Its size in bytes.
      # @return [Integer] The reply's length, 0 for none, or the size needed negated.
      def call(context, topic, request, length, reply, size)
        @functions['mp_call'].call(context, topic, request, length, reply, size)
      end

      # Hands out a parked reply (mp_reply).
      #
      # @param context [Integer] The context from the handshake.
      # @param reply [String] The reply buffer, now large enough.
      # @param size [Integer] Its size in bytes.
      # @return [Integer] The reply's length, 0 for none.
      def reply(context, reply, size)
        @functions['mp_reply'].call(context, reply, size)
      end

      # Takes the queued events (mp_drain).
      #
      # @param context [Integer] The context from the handshake.
      # @param frame [Integer] The bridge's frame.
      # @param buffer [String] The drain buffer.
      # @param size [Integer] Its size in bytes.
      # @return [Integer] The events' length, 0 for none, or the size needed negated.
      def drain(context, frame, buffer, size)
        @functions['mp_drain'].call(context, frame, buffer, size)
      end
    end

    # The battle server's way to its core library (MGQOnline.ServerCore) through Fiddle, with the
    # same four functions, called as Win32Backend calls them. The game never makes one: RGSS3 has
    # no Fiddle.
    class FiddleBackend < Win32Backend
      # Fiddle's type for each letter of SIGNATURES.
      TYPES = { 'l' => :TYPE_INT, 'p' => :TYPE_VOIDP }

      # Loads the library and binds the four functions without calling one, since the core's
      # runtime starts at the first call.
      #
      # @param path [String] The core library's path.
      # @raise [Fiddle::DLError] The library cannot be loaded or lacks one of the functions.
      def initialize(path)
        require 'fiddle'
        # Kept, so the library stays loaded while the functions live.
        @library = Fiddle.dlopen(path)
        @functions = {}
        SIGNATURES.each do |name, arguments|
          types = arguments.chars.map { |letter| Fiddle.const_get(TYPES[letter]) }
          @functions[name] = Fiddle::Function.new(@library[name], types, Fiddle::TYPE_INT)
        end
      end
    end

    # Opens the bridge to the DLL.
    #
    # @param path [String] The DLL's path, relative to the game's folder.
    # @return [Boolean] Whether it opened; the log tells why not.
    def self.start(path)
      backend =
        begin
          Win32Backend.new(path)
        rescue => e
          return refuse(load_failure(path, e))
        end
      open(backend)
    end

    # Words why the DLL or its bridge exports did not load, calling it older only where an export
    # is missing.
    #
    # @param path [String] The DLL's path.
    # @param error [Exception] What loading raised.
    # @return [String] The reason.
    def self.load_failure(path, error)
      reason = "could not load #{path} or find its bridge exports: #{error.class}: #{error.message}"
      error.message.include?(MISSING_EXPORT) ? "#{reason}, so it is older than these scripts" : reason
    end

    # Shakes hands with C# through a backend. Until one succeeds, every call answers nil and a
    # frame does nothing.
    #
    # @param backend [#open, #call, #reply, #drain] The four exports, see Win32Backend.
    # @return [Boolean] Whether the bridge opened; the log tells why not.
    def self.open(backend)
      close
      @backend = backend
      @reply = buffer(REPLY_SIZE)
      length = backend.open(VERSION, @reply, @reply.bytesize)
      if length < 0
        # The DLL parked its answer, which the next handshake hands out.
        @reply = buffer(-length)
        length = backend.open(VERSION, @reply, @reply.bytesize)
      end
      return refuse("the DLL answered no handshake, as a stand-in DLL does") if length <= 0

      answer = Marshal.load(@reply[0, length])
      return refuse("the DLL refused the handshake: #{answer['text']}") unless answer["ok"]

      value = answer["value"]
      return refuse("the DLL speaks bridge version #{value['bridge']}, these scripts #{VERSION}") if value["bridge"] != VERSION

      @topics = value["topics"]
      @events = buffer(DRAIN_SIZE)
      @frame = 0
      @context = value["context"]
      Log.write("bridge: opened context #{@context} with the DLL of build #{value['build']}, #{@topics.size} topic(s)")
      true
    rescue => e
      refuse("the handshake failed: #{e.class}: #{e.message}")
    end

    # Closes the bridge and forgets what was staged and told and which failures were logged; the
    # handlers stay.
    def self.close
      @context = nil
      @staged = []
      @told = {}
      @failures = {}
      @held = {}
    end

    # Tells whether the handshake succeeded.
    #
    # @return [Boolean] Whether the bridge is open.
    def self.open?
      !@context.nil?
    end

    # Tells whether the DLL answers a topic.
    #
    # @param topic [String] The topic.
    # @return [Boolean] Whether the handshake named it.
    def self.has?(topic)
      open? && @topics.include?(topic)
    end

    # Calls a topic and takes its value. An error it answers is logged once per topic and code.
    #
    # @param topic [String] The topic, such as "story.mapping".
    # @param request [Object] A plain value, nil for none.
    # @return [Object, nil] The topic's value; nil for none, for an error and while the bridge is
    #   closed.
    def self.call(topic, request = nil)
      answer = exchange(topic, request)
      return nil if answer.nil?
      return answer["value"] if answer["ok"]

      failed(topic, answer["error"], answer["text"])
      nil
    rescue => e
      failed(topic, "script", "#{e.class}: #{e.message}")
      nil
    end

    # Calls a topic, for a caller that must know whether it answered.
    #
    # @param topic [String] The topic.
    # @param request [Object] A plain value, nil for none.
    # @return [Object, nil] The topic's value, nil for none.
    # @raise [Error] The topic answered an error, or the bridge is closed.
    def self.call!(topic, request = nil)
      raise Error, "the bridge is closed, so #{topic} was not called" unless open?

      answer = exchange(topic, request)
      return nil if answer.nil?
      return answer["value"] if answer["ok"]

      raise Error, "#{topic} answered #{answer['error']}: #{answer['text']}"
    end

    # Stages what a script hands over during a frame, which the next frame sends in one batch with
    # the rest, in order. Nothing is staged while the bridge is closed.
    #
    # @param topic [String] The topic, such as "story.write".
    # @param payload [Object] A plain value.
    def self.stage(topic, payload = nil)
      @staged << [topic, payload] if @context
      nil
    end

    # Stages what a script tells of the game once it differs from what it told last, which the DLL
    # works on until then.
    #
    # @param topic [String] The topic, such as "duel.frame".
    # @param facts [Object] What to compare, nothing changed in place afterwards.
    # @yieldreturn [Object] The plain value to stage, made only once the facts changed; the facts
    #   themselves without a block.
    def self.tell(topic, facts)
      return if !@context || (@told.key?(topic) && @told[topic] == facts)

      @told[topic] = facts
      stage(topic, block_given? ? yield : facts)
    end

    # Registers a handler for a topic's events, which a frame's drain hands to every handler of
    # the topic in order.
    #
    # @param topic [String] The topic, such as "story.push".
    # @yieldparam payload [Object] The event's plain value.
    def self.on(topic, &handler)
      ((@handlers ||= {})[topic] ||= []) << handler
    end

    # Sends what was staged and takes the DLL's events, once a frame after Graphics.update.
    #
    # The bridge counts its own frames, which never go back as Graphics.frame_count does when a
    # save loads, since every timer runs on them, the scripts' and C#'s.
    def self.frame
      return unless @context

      @frame = @frame >= MAX_FRAME ? 0 : @frame + 1
      send_staged
      drain
    end

    # Tells the bridge's frame, the one the last drain passed: the clock every timer counts by, the
    # scripts' and C#'s.
    #
    # @return [Integer] The frame, 0 before the first.
    def self.frame_number
      @frame.to_i
    end

    # Sends what was staged at once, outside the frame, such as the log's last lines as the game
    # closes.
    def self.flush
      send_staged if @context
    end

    # Sends the staged entries as one batch and logs each entry that failed, once per topic and
    # code.
    def self.send_staged
      return if @staged.empty?

      failures = call(BATCH, @staged)
      @staged.clear
      failures.each { |entry| failed(entry["topic"], entry["error"], entry["text"]) } if failures.is_a?(Array)
    end

    # Takes the DLL's events and hands each to its topic's handlers, after the events held for a
    # topic whose handler came since.
    def self.drain
      hand_held
      length = @backend.drain(@context, @frame, @events, @events.bytesize)
      if length < 0
        # The DLL parked the events, which the next drain of the frame hands out.
        @events = buffer(-length)
        length = @backend.drain(@context, @frame, @events, @events.bytesize)
      end
      return if length <= 0

      Marshal.load(@events[0, length]).each { |topic, payload| dispatch(topic, payload) }
    rescue => e
      failed("(drain)", "script", "#{e.class}: #{e.message}")
    end

    # Hands an event to its topic's handlers; one that fails is logged and the others still run.
    # An event of a topic no script takes yet is held for the drain after its handler came.
    #
    # @param topic [String] The event's topic.
    # @param payload [Object] The event's plain value.
    def self.dispatch(topic, payload)
      handlers = @handlers && @handlers[topic]
      return hold(topic, payload) unless handlers

      handlers.each do |handler|
        begin
          handler.call(payload)
        rescue => e
          failed(topic, "handler", "#{e.class}: #{e.message}")
        end
      end
    end

    # Holds an event of a topic no script takes yet, keeping the newest HELD_EVENTS of it; the first
    # one dropped is logged.
    #
    # @param topic [String] The event's topic.
    # @param payload [Object] The event's plain value.
    def self.hold(topic, payload)
      held = (@held[topic] ||= [])
      held << payload
      return if held.size <= HELD_EVENTS

      held.shift
      failed(topic, "no_handler", "no script takes its events, so only the newest #{HELD_EVENTS} are held")
    end

    # Hands the events held for each topic that has a handler now to it, in order.
    def self.hand_held
      return if @held.empty? || @handlers.nil?

      (@held.keys & @handlers.keys).each { |topic| @held.delete(topic).each { |payload| dispatch(topic, payload) } }
    end

    # Calls a topic through the backend: the request dumped, a parked reply taken into a grown
    # buffer, and the reply loaded at once, since the next call writes into the same buffer.
    #
    # @param topic [String] The topic.
    # @param request [Object] A plain value, nil for none.
    # @return [Hash, nil] The reply's envelope, nil for no reply or while the bridge is closed.
    def self.exchange(topic, request)
      return nil unless @context

      dump = request.nil? ? NO_REQUEST : Marshal.dump(request)
      length = @backend.call(@context, name_of(topic), dump, dump.bytesize, @reply, @reply.bytesize)
      if length < 0
        @reply = buffer(-length)
        length = @backend.reply(@context, @reply, @reply.bytesize)
      end
      length > 0 ? Marshal.load(@reply[0, length]) : nil
    end

    # Names a topic as the DLL reads it, made once per topic.
    #
    # @param topic [String] The topic.
    # @return [String] The topic, null-terminated.
    def self.name_of(topic)
      (@names ||= {})[topic] ||= "#{topic}\0"
    end

    # Makes a buffer the DLL writes into.
    #
    # @param size [Integer] Its size in bytes.
    # @return [String] The buffer, binary, so its length counts bytes.
    def self.buffer(size)
      ("\0" * size).force_encoding("ASCII-8BIT")
    end

    # Logs a failure, once per topic and code.
    #
    # @param topic [String] The topic.
    # @param code [String] The error code, such as "bad_request", or what failed in the scripts.
    # @param text [String] What went wrong.
    def self.failed(topic, code, text)
      key = "#{topic} #{code}"
      return if @failures[key]

      @failures[key] = true
      Log.write("bridge: #{topic} failed with #{code}: #{text}")
    end

    # Keeps the bridge closed and logs why, which turns the mod off.
    #
    # @param reason [String] Why it did not open.
    # @return [Boolean] false.
    def self.refuse(reason)
      close
      Log.write("bridge: the mod stays off, #{reason}")
      false
    end
  end

  # Asks the relay for the release to play once per game session, on a thread of the DLL's own,
  # see MGQ_Multiplayer.outdated?; MGQ_MpWorld::Update has the Mod Framework install it.
  module UpdateCheck
    # Frames between two looks at the DLL, half a second at 60 frames per second.
    CHECK_FRAMES = 30

    # The topic that starts the check.
    CHECK_TOPIC = "update.check"

    # The topic that tells the release to play once the check found one.
    OFFER_TOPIC = "update.offer"

    # Starts the check on the DLL's own thread, once per game session. A development build never
    # asks.
    def self.start
      return if @started
      @started = true
      return unless MGQ_Multiplayer.available?

      Bridge.call(CHECK_TOPIC)
      Log.write("asked the DLL for the release to play; its answer follows in its own lines")
    end

    # Polls the DLL for the release to install. Called every frame, acts every CHECK_FRAMES, and
    # stops asking once one was found.
    def self.tick
      return if @version

      @frames = (@frames || 0) + 1
      return if @frames < CHECK_FRAMES

      @frames = 0
      offer = Bridge.call(OFFER_TOPIC)
      return unless offer.is_a?(Hash)

      @version = offer["version"].to_s
      @rollback = offer["rollback"] == true
      @have = offer["have"]
      Log.write("update gate closed: release #{@version} is #{@rollback ? 'the one to play, a step back' : 'out'}, so worlds and PvP battles stay shut until it is installed")
    rescue => e
      Log.write("update check failed: #{e.class}: #{e.message}")
    end

    # Reads the version of the release to install, once the check found one other than the
    # installed one.
    #
    # @return [String, nil] The version, nil while none was found.
    def self.version
      @version
    end

    # Tells whether the release to install is older than the installed one.
    #
    # @return [Boolean] Whether it is, false while none was found.
    def self.rollback?
      @rollback == true
    end

    # Reads the version the DLL runs, as it told it with the release to install.
    #
    # @return [String, nil] The version, nil while none was found.
    def self.have
      @have
    end

    # Takes the release the relay's refusal of this version names, unless the check found one
    # already, which closes the update gate at once.
    #
    # @param version [String] The release to install.
    # @param have [String, nil] The version the DLL runs.
    def self.refused(version, have)
      @have ||= have
      return if @version

      @version = version.to_s
      @rollback = false
      Log.write("update gate closed: the relay turned this version away and needs release #{@version}, so worlds stay shut until it is installed")
    end
  end

  # Takes the world invites the player accepted and the player's name from the Discord mod through
  # MGQ_Discord::Bridge when it is installed. Everything here does nothing without it.
  module Discord
    # The bridge version this script speaks, see MGQ_Discord::Bridge.
    BRIDGE_VERSION = 1

    # Tells whether the Discord mod can be asked.
    #
    # @return [Boolean] Whether the Discord mod is installed and speaks this script's bridge version.
    def self.available?
      defined?(MGQ_Discord::Bridge) && MGQ_Discord::Bridge::VERSION == BRIDGE_VERSION && MGQ_Discord::Bridge.available? ? true : false
    end

    # Takes an invite into a world the player accepted in Discord. Called every frame, acts every
    # DISCORD_FRAMES.
    def self.tick
      @frames = (@frames || 0) + 1
      return if @frames < DISCORD_FRAMES

      @frames = 0
      return unless MGQ_Multiplayer.available? && bridge_found?

      invite = MGQ_Discord::Bridge.take_invite
      if invite
        # An invite into a world opens the world screen, which may not have loaded yet at the title.
        Stages.load_world
        world = defined?(MGQ_MpWorld) && MGQ_MpWorld::Invite.receive(invite)
        Log.write(world ? "took a Discord invite into a world" : "dropped a Discord invite that names no world")
      end
    rescue => e
      Log.write("taking a Discord invite failed: #{e.class}: #{e.message}")
    end

    # Tells whether the Discord mod can be asked, logging when that changes.
    #
    # @return [Boolean] Whether it can, see available?.
    def self.bridge_found?
      found = available?
      status = bridge_status(found)
      Log.write(status) if status != @bridge_status
      @bridge_status = status
      found
    end

    # Describes how the Discord mod stands, for the log.
    #
    # @param found [Boolean] Whether it can be asked.
    # @return [String] The description.
    def self.bridge_status(found)
      return "Discord mod found, bridge version #{BRIDGE_VERSION}" if found
      return "Discord mod not installed" unless defined?(MGQ_Discord::Bridge)

      version = MGQ_Discord::Bridge::VERSION rescue nil
      return "Discord mod speaks bridge version #{version.inspect}, this mod #{BRIDGE_VERSION}: not used" if version != BRIDGE_VERSION

      "Discord mod installed but not connected to Discord yet"
    rescue
      "Discord mod could not be asked"
    end

    # Reads the player's name on Discord.
    #
    # @return [String, nil] The name, nil without the Discord mod or until Discord told it.
    def self.player_name
      available? ? MGQ_Discord::Bridge.player_name : nil
    rescue
      nil
    end
  end
end

# The Russian translation's own loader catches no error a mod raises, so this file catches its own,
# which would otherwise end the game.
begin
  MGQ_Multiplayer::Stages.boot
  # The last resort for a game whose Main section lets Ruby end: the log writes how it closes and
  # every line left. The game's own Main section never gets here; the Mod Framework's Run.on_close
  # writes it there.
  at_exit { MGQ_Multiplayer.closing($!) }
rescue Exception => e
  MGQ_Multiplayer.load_failed("loading", e)
end
