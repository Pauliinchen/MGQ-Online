#----------------------------------------------------------------
#  world_overview.rbx
#
#  Changelog:
#      Paulinchen  2026-12-24: Logged why a player's menu did not open
#      Paulinchen  2026-12-21: Named the Players keybind in the action wheel through the key name the Bar shows
#                            - Put the four windows on the Mod Framework's Bar and closed the open one by the action wheel's keybind
#                            - Opened each window by its own keybind while the Bar is off, where its page is there
#      Paulinchen  2026-12-20: Started the Bar's windows at the Mod Framework's default place in place of a place of their own
#      Paulinchen  2026-12-15: Told the state's fields as bare values in the names' order
#                            - Told the DLL where the player is only once it changed and took the state's fields as it tells them
#      Paulinchen  2026-11-16: Opened the Players window on a player's row, as after their party view
#                            - Started the Bar's windows in the room the docks leave
#      Paulinchen  2026-11-15: Dropped the key steps between the Bar's windows and their key help, as the Bar is mouse only
#                            - Marked the Players button from the players the scripts know, without asking the DLL every frame
#                            - Logged the pages by their names and a close by a hotkey as through it, as the WASD controls name them
#                            - Split the overview into the Players, World, Quests and Unlocks windows, which the Bar opens
#                            - Named the action wheel's middle Players with the Players window's icon, opening it through the Bar
#      Paulinchen  2026-11-14: Opened the overview on a page, turned to it or closed it there by that page's own hotkey, refusing a page that is not there
#      Paulinchen  2026-11-11: Dropped the shortening of places, which no box calls any more
#      Paulinchen  2026-11-09: Let another mod's tab set the key help through its id and the tab showing
#      Paulinchen  2026-11-08: Removed the Looks struct, the pages showing characters as avatars
#                            - Showed each player's leader before their name on the Players page
#                            - Showed a stand-in for a leader whose sprite this game lacks, as the map does
#                            - Wrote the world's type and difficulty right after its name in the title
#                            - Gave its UI ids the mgq_online_ prefix
#                            - Left the quest walk's events and markers to the DLL
#      Paulinchen  2026-11-07: Greyed a player menu choice that cannot be taken through disabled:
#      Paulinchen  2026-11-06: Dropped the opacity of the picture behind the Quests page
#                            - Marked the Players tab from the players listed last, only while another page shows
#                            - Rebuilt the overview as a window of the UI layer with its pages as tabs that wrap
#                            - Took other mods' pages as tabs they append through UI.patch, without a cap
#                            - Showed why a greyed choice of a player's menu cannot be taken as its tooltip
#      Paulinchen  2026-11-05: Read the story's ids from story_ids.rbx
#      Paulinchen  2026-11-01: Named the Mod Framework's interface by its own name
#                            - Built the overview on the Mod Framework's window, tabs, list, page views and menus
#                            - Closed with the action wheel's hotkey itself and asked the Mod Framework's wheels whether one is open
#                            - Read the lists of players and kept what the player tells the others in the DLL
#      Paulinchen  2026-10-31: Read the keys and the mouse, named the cancel key and placed its box through the Mod Framework
#      Paulinchen  2026-10-28: Read the progress, the routes and the sides by their ids in place of their names
#      Paulinchen  2026-10-24: Listed the pages of other mods after the own pages and made room for two of their tabs
#                            - Placed the menu of a page with a head, a list and a pane over the pane or under its buttons
#                            - Opened the overview outside a world too, as Single player with the Quests page
#      Paulinchen  2026-10-23: Asked the DLL for the story's texts and the title
#                            - Asked the world story for the part the player is in
#                            - Read the world's part from the relay's summary of its story tracks
#                            - Removed the unused EXP_VALUE, BOSSES_HEADING and World page labels, and the repeated page hints
#                            - Kept the overview off the live map behind menus
#      Paulinchen  2026-10-13: Removed the unused YOUR_LEVEL
#      Paulinchen  2026-10-12: Moved the World, Quests and Unlocks pages into world_overview_pages.rbx
#                            - Renamed the Levels page Unlocks
#                            - Drew the Players page's scrollbar and moved its pick with the mouse wheel
#                            - Added the Quests page with a Quest Portraits setting
#                            - Kept Amira's side quests out of the objective
#                            - Narrowed the tabs
#                            - Showed the catch-up experience on the Levels page
#                            - Logged a refused hotkey through MGQ_MpHotkeys.log_refusal
#                            - Counted Part 2 from progress 19 and Part 3 from 34
#                            - Read the map's viewport through MGQ_MpGame
#      Paulinchen  2026-10-11: Added the Levels page of a Raid World
#                            - Told the others the highest level of the player's formation, Luka included
#                            - Showed a Raid World's objective on the World page under the story
#                            - Listed a Raid World's party for the party box with each member's Frontline level
#                            - Made the box movable and resizable with the left Alt held as the World overview
#                            - Gave a larger box's extra width and height to the longer texts and more lines
#                            - Read the box's place for the clicks on its lines, tabs and menu and for a click outside it
#                            - Drew the box and its menu in the interface preset's colors
#                            - Kept the menu inside the box when neither below nor above the picked player has room
#                            - Drew the hint whole through the shared style
#                            - Grouped the World page's raid bosses by the story's sections
#                            - Took the box's place, the title's insets and the picked row's from the list box
#                            - Added the World page with the world's name, type, difficulty, players, story and raid bosses
#                            - Marked the Players tab in gold while a player's call waits there and the World page shows
#                            - Showed the world's type and difficulty after its name in the title
#                            - Named Left and Right in the hint, shortened the Players page's hint, and named the close keys
#                            - Skipped the keys while the confirm box asks over the overview
#                            - Took the colors, font sizes, column gap, players' colors, ping column, party title and icons from the shared UI scripts
#      Paulinchen  2026-10-08: Listed everyone on the player's map for the map box of a Raid World, and told the others the Frontline's highest level there
#                            - Forgot the level and story told the others when the world closes
#                            - Closed with the numpad's 0 through MGQ_MpUi.cancel?
#                            - Took the choices of a player's menu from MGQ_MpActions
#                            - Named the numpad's 0 in the hint of how to close
#      Paulinchen  2026-10-07: Logged once when the game has no variable or switch of a name
#                            - Named players through MGQ_MpOverworldSync.who, cut places through MGQ_MpUi.cut, and took icons, white and the depth from MGQ_MpUi
#                            - Logged the overview opening and closing, each menu, the choice taken or refused, and the level and story told to the others
#                            - Left the place of a map the game names nowhere empty, and headed it Unnamed place in the list
#      Paulinchen  2026-10-06: Kept the overview shut while the emote wheel is open
#                            - Left out what a script offers as nothing, and said Nothing to do in an empty menu of another player
#                            - Took the box's measures, its headings' color and its background from the list box and the action wheel
#                            - Named trades in the hint
#                            - Dropped the menu reader only the tests used
#                            - Filled the action wheel's middle through wheel_center
#      Paulinchen  2026-10-04: Moved the party box into ui_party_box.rbx
#                            - Renamed from mp_world_overview.rbx
#      Paulinchen  2026-10-03: Filled the wheel's middle, and built the menus and calls from what the scripts offer through MGQ_MpActions
#                            - Called the scripts that load before this one without asking whether they loaded
#                            - Asked MGQ_MpOverworldSync whether the map is quiet or the player free on it
#                            - Logged through MGQ_MpLog
#                            - Read the bound hotkeys through MGQ_MpHotkeys, renamed from MGQ_MpKeys
#      Paulinchen  2026-10-02: Opened and closed the overview with the hotkey the player bound, which its hint names
#                            - Followed the map and its sprites through core_hooks.rbx
#                            - Dropped the unused scroll reader and the wrapper around another player's choices
#      Paulinchen  2026-10-01: Created
#
#----------------------------------------------------------------
# The windows MGQ Online puts on the Mod Framework's Bar: Players, World, Quests and Unlocks, each a
# window of the Mod Framework's UI layer over the map (OverviewWindow), opened by its button on the
# Bar, its keybind (by its own opener while the Bar is off) or, for Players, the action wheel's middle, moved and resized with the left Alt held, its place
# kept under its own id. The Players window lists every player of the world online, grouped by
# where they are, with their leader's map sprite before their name, their formation's highest
# level, their place in the story and their ping; a player picked opens a menu of what the scripts
# offer, such as party invites, duels and trades. The other windows are page views, see
# world_overview_pages.rbx. It also lists the player's party for the party box of ui_party_box.rbx
# and, in a Raid World, everyone on the player's map for the map box, and tells the others where
# the player is, their levels and their place in the story in the state overworld_sync.rbx sends.
module MGQ_MpWorldOverview
  # The framework's components, short.
  UI = Mod_Framework::UI

  # Frames between two readings of a page's model, three seconds.
  READ_FRAMES = 180

  # The DLL's event that has the game read the player's levels and story, see tell.
  READ_EVENT = "overview.read"

  # The topic that keeps what the game read of the player's levels and story, and says what changed.
  TELL_TOPIC = "overview.tell"

  # The topic that takes where the player is, and the event of the fields of the state the player tells.
  FIELDS_TOPIC = "overview.fields"

  # The fields of the state: where the player is, their formation's highest level, their place in
  # the story, and in a Raid World their Frontline's highest level.
  FIELDS = %w(place lv progress flv)

  # The topic that hands out the lists of players: the Players page, the party, a Raid World's party
  # and the players on the map, each row [seat, name, place, level, story, ping, scene, member,
  # badge], the lines ["place", heading] or ["player", place among the players]; nil while the lists
  # are the same as by the serial held.
  ROWS_TOPIC = "overview.rows"

  # The seat a row of the DLL's lists names the player by.
  ME_SEAT = -1

  # The lists while the DLL told none.
  NO_LISTS = { "players" => [], "lines" => [], "party" => [], "raid_party" => [], "map" => [] }

  # The routes of the final chapter as the DLL's overview names them, in the order of
  # MGQ_MpStoryIds.route_variables, whose counters the route not being played holds at 0.
  ROUTES = %w(destroyer judgment chaos)

  # The topic that writes what the title and the World page say of the world's type and difficulty.
  TITLE_TOPIC = "overview.title"

  # Texts the story's and the title's caches keep before they forget them all.
  TEXTS_KEPT = 256

  # The pages, each a window of the Bar with its name and its id: the players online, the world
  # itself, the quests under way, and in a Raid World what the catch-up hands out by level.
  PAGES = [[:players, "Players", :mgq_online_players], [:world, "World", :mgq_online_world], [:quests, "Quests", :mgq_online_quests],
           [:unlocks, "Unlocks", :mgq_online_unlocks]]

  # What the title says outside a world.
  SOLO_TITLE = "Single player"

  # How the Unlocks page heads what comes at a level.
  LEVEL_HEADING = "Level %d"

  # What the Unlocks page says of an unlock the player has.
  DONE = "Done"

  # What the Unlocks page says of an unlock whose level the player reached, which comes at the
  # catch-up's next check.
  DUE = "Due"

  # What the title says while no world is open.
  NO_WORLD = "World"

  # Amira's actor, who heads the Quests page.
  AMIRA = 540

  # How the reading pane joins a quest's title and who tells it.
  TITLE_JOIN = " · "

  # The setting in Player.ini that keeps how the Quests page shows Amira and the companions.
  PORTRAIT_SETTING = "quest_portraits"

  # The choice that shows them by their map sprite.
  SPRITES = "Sprites"

  # The choice that shows them by their face.
  FACES = "Faces"

  # The setting's choices, the first the one until the player picks another.
  PORTRAITS = [SPRITES, FACES]

  # The key of the setting's Settings > Mods row.
  PORTRAIT_OPTION = :mp_quest_portraits

  # The name of the setting's Settings > Mods row.
  PORTRAIT_OPTION_NAME = "Quest Portraits"

  # The help of the setting's Settings > Mods row.
  PORTRAIT_OPTION_HELP = "How the Quests window shows Amira and the companions asking for help:\n" \
                         "Sprites by their map sprite, Faces by their face."

  # A speaker's name at a message's start: the translation's "\n<Name>" and the untranslated
  # game's "【Name】".
  SPEAKER = /\\n<[^>]*>|\A\s*【[^】]*】/

  # The text codes of a message, which the World page leaves out: a code with its argument, such as
  # "\C[3]", one of letters, such as "\fb", and one of a sign, such as "\*".
  TEXT_CODES = [/\\[A-Za-z]+\[[^\]]*\]/, /\\[A-Za-z]+/, /\\./]

  # A player of the list.
  #
  # @!attribute player [MGQ_MpOverworldSync::Peers::Peer, Symbol] The player, :me for the player.
  # @!attribute name [String] Their name.
  # @!attribute place [String] Where they are.
  # @!attribute level [String] Their formation's highest level, in the map box their Frontline's, empty
  #   while unknown.
  # @!attribute story [String] Their place in the story.
  # @!attribute ping [Array, nil] Their ping's text and color.
  # @!attribute icon [Integer, nil] The icon of what they do.
  # @!attribute member [Boolean] Whether they are in the player's party; for the player, whether
  #   they are in a party at all.
  # @!attribute badge [Array, nil] Their party's size and whether they lead it.
  # @!attribute call [Array, nil] Their invite, challenge or offer that reaches the player, as text
  #   and color, shown in place of their place in the story.
  Row = Struct.new(:player, :name, :place, :level, :story, :ping, :icon, :member, :badge, :call)

  # The id of the Players window's list.
  PLAYERS_ID = :mgq_online_overview_players

  # The widths of the Players page's columns: the icons, the name, the party, the level, the place
  # in the story (the rest) and the ping.
  PLAYER_CELLS = [52, 172, 52, 56, nil, 64]

  # The side of the leader's picture before a player's name, which makes the Players page's rows
  # 32 px high.
  LEADER_SIDE = 28

  # Width of a player's menu.
  MENU_WIDTH = 210

  # Frames between two looks at what a window shows, such as the players' lists.
  WATCH_FRAMES = 10

  # Why a window closes while it may no longer stay open, see open_reason.
  TAKEN_OVER = "an event, a message or the chat box took over"

  # The key help's entry that closes.
  CLOSE_ENTRY = { :button => :B, :text => "close" }

  # The page of the window open, see PAGES; nil while none is.
  @page = nil

  # The key of the row the Players window opens on next, see open_on; nil for its own start.
  @start_key = nil

  # The Players window's icon, a blue person, which it shows on the Bar and in the action wheel's
  # middle.
  PLAYERS_ICON = 187

  # The game's globe icon, which heads the World window and stands for it on the Bar.
  WORLD_ICON = 3988

  # The Quests window's icon on the Bar, a list with a quill.
  QUESTS_ICON = 3234

  # The Unlocks window's icon on the Bar, a golden key.
  UNLOCKS_ICON = 3156

  # Why a window's own keybind does not open it while the Bar is off: its page is not there, such as
  # the Players window outside a world.
  NOT_HERE = "not in this world"

  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "overview"

  # The action wheel's middle choice, which opens the Players window through the Bar.
  #
  # @return [MGQ_MpActions::Option] The choice, such as "Players (O)"; "Players" while no key is bound.
  def self.wheel_option
    key = MGQ_MpHotkeys.bound_key(MGQ_MpHotkeys.action(:overview_players))
    text = key.empty? ? "Players" : "Players (#{key})"
    MGQ_MpActions::Option.new(text, lambda { Mod_Framework::Additions::Bar.press(PlayersWindow, "the action wheel") }, nil, PLAYERS_ICON)
  end

  # Opens the Players window through the Bar with its cursor on a player's row, such as after the
  # party view of that player.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The player.
  # @param via [String] How, for the log.
  def self.open_on(peer, via)
    @start_key = peer.seat
    Mod_Framework::Additions::Bar.press(PlayersWindow, via)
    @start_key = nil unless Mod_Framework::Additions::Bar.open_window == PlayersWindow
  end

  # Tells the row the Players window's cursor starts on, once after open_on.
  #
  # @return [Integer, nil] The row's place in the list, nil for the list's own start.
  def self.start_row
    key = @start_key
    @start_key = nil
    key.nil? ? nil : player_rows.index { |row| row[:key] == key }
  end

  # Closes the window of the Bar open now, such as after a choice that leaves it.
  #
  # @param reason [String] Why, for the log.
  def self.close(reason = "closed from outside")
    Mod_Framework::Additions::Bar.close(reason)
  end

  # Closes the window of the Bar open now as the action wheel's keybind goes down, which the window
  # does not hear while it holds the game's buttons. Called by the map every frame.
  def self.on_map
    close("the action wheel's keybind") if Mod_Framework::Additions::Bar.open_window && MGQ_MpHotkeys.pressed?(:wheel)
  end

  # Puts the four windows on the Mod Framework's Bar, each with its keybind.
  def self.add_buttons
    bar = Mod_Framework::Additions::Bar
    bar.button(:mgq_online_players_button, "Players", PLAYERS_ICON, PlayersWindow, MGQ_MpHotkeys.action(:overview_players))
    bar.button(:mgq_online_world_button, "World", WORLD_ICON, WorldWindow, MGQ_MpHotkeys.action(:overview_world))
    bar.button(:mgq_online_quests_button, "Quests", QUESTS_ICON, QuestsWindow, MGQ_MpHotkeys.action(:overview_quests))
    bar.button(:mgq_online_unlocks_button, "Unlocks", UNLOCKS_ICON, UnlocksWindow, MGQ_MpHotkeys.action(:overview_unlocks))
  end

  # Tells why a window may not stay open now: off the map, a world opened or closed under it, or an
  # event, a message or the chat box taking over. The Bar refuses to open one in these cases.
  #
  # @return [String, nil] Why, nil while it may.
  def self.open_reason
    return "the map was left" unless SceneManager.scene.is_a?(Scene_Map)
    return (in_world? ? "a world opened" : "the world closed") if @page && in_world? != @in_world
    return TAKEN_OVER unless MGQ_MpOverworldSync.map_quiet? && !MGQ_MpChat.typing?

    nil
  end

  # Notes a window open as it shows, and has its page read afresh.
  #
  # @param page [Symbol] Its page, see PAGES.
  def self.opened(page)
    @page = page
    @in_world = in_world?
    forget_model(page) if SPLIT_PAGES.include?(page)
    log("the Players window lists #{player_rows.count { |row| row.key?(:cells) }} player(s) online") if page == :players
  end

  # Follows a window closing.
  #
  # @param page [Symbol] Its page, see PAGES.
  def self.closed(page)
    @page = nil if @page == page
  end

  # Tells whether a world is open.
  #
  # @return [Boolean] Whether it is.
  def self.in_world?
    MGQ_MpOverworldSync.in_world? ? true : false
  end

  # Tells whether the open world is a Raid World, which has the Unlocks window.
  #
  # @return [Boolean] Whether it is.
  def self.raid?
    in_world? && MGQ_MpCoop::Scope.raid? ? true : false
  end

  # The page of the window open.
  #
  # @return [Symbol, nil] :players, :world, :quests or :unlocks; nil while none is open.
  def self.page
    @page
  end

  # The open world's name, for the title and the World page.
  #
  # @return [String] The name; SOLO_TITLE outside a world, NO_WORLD while one opens.
  def self.world_name
    return SOLO_TITLE unless MGQ_MpOverworldSync.in_world?

    world = MGQ_MpWorld.world
    world ? world.name.to_s : NO_WORLD
  end

  # What follows the world's name in the title: its type, and its difficulty when it sets one.
  #
  # @return [String] Such as " | Raid | Hard"; empty outside a world.
  def self.title_tail
    return "" unless MGQ_MpOverworldSync.in_world?

    title["tail"]
  end

  # What the World page notes of the world: its type, and its difficulty or that each player keeps
  # their own.
  #
  # @return [String] Such as "Raid | Per player".
  def self.world_note
    title["note"]
  end

  # Writes the title's and the note's texts through the DLL (OverviewText in MGQOnline.Game), once
  # per type and difficulty, since the title is drawn every frame.
  #
  # @return [Hash] "tail" and "note", both empty when the DLL did not answer.
  def self.title
    request = { "raid" => MGQ_MpCoop::Scope.raid? ? true : false, "difficulty" => MGQ_MpWorldDifficulty.value }
    cached(:title, request) { MGQ_Multiplayer::Bridge.call(TITLE_TOPIC, request) } || { "tail" => "", "note" => "" }
  end

  # Keeps what the DLL answered for a request, so a text drawn every frame is asked once; an
  # answer of nil is asked again.
  #
  # @param kind [Symbol] What is cached, such as :title.
  # @param key [Object] The request.
  # @return [Object, nil] The answer.
  def self.cached(kind, key)
    @texts ||= {}
    kept = (@texts[kind] ||= {})
    return kept[key] if kept.key?(key)

    answer = yield
    return nil if answer.nil?

    kept.clear if kept.size >= TEXTS_KEPT
    kept[key] = answer
  end

  # Reads the formation's highest level, in a Raid World the Frontline's too, and the place in the
  # story, and hands them to the DLL, which keeps what the player tells the others and says what
  # changed. Called on the DLL's READ_EVENT, every three seconds in a world.
  def self.tell
    raid = MGQ_MpCoop::Scope.raid?
    battle = defined?(MGQ_MpBattlesCoop) && MGQ_MpBattlesCoop.active? ? true : false
    told = MGQ_Multiplayer::Bridge.call(TELL_TOPIC, "lv" => formation_level, "flv" => raid ? front_level : nil, "story" => story_request, "battle" => battle)
    log(told) if told
  rescue => e
    log("telling the others failed: #{e.class}: #{e.message}")
  end

  # The fields the overview adds to the state the player's game tells the others, as the DLL told
  # them last.
  #
  # @return [Array] The values of FIELDS; the place alone before the DLL told any.
  def self.state_fields
    @fields || [place]
  end

  # Tells the DLL where the player is once it changed. Called before every frame in a world.
  def self.tell_place
    MGQ_Multiplayer::Bridge.tell(FIELDS_TOPIC, place) if $game_map
  end

  # Takes the fields the DLL tells, once they changed.
  #
  # @param fields [Hash] The values by the names of FIELDS.
  def self.take_fields(fields)
    @fields = fields.values_at(*FIELDS)
  end

  # Names where the player is: the map's name as the game shows it, empty on a map the game names
  # nowhere, since the editor's names are internal and untranslated.
  #
  # @return [String] The name.
  def self.place
    $game_map.display_name.to_s
  end

  # Reads the highest base level of the player's formation, Luka included; during a co-op battle
  # the DLL keeps the level read before it.
  #
  # @return [Integer] The level, 0 without characters.
  def self.formation_level
    $game_party.battle_members.map { |actor| base_level_of(actor) }.max.to_i
  rescue => e
    log("reading the level failed: #{e.class}: #{e.message}")
    0
  end

  # Reads the highest base level of the player's share of the Frontline, Luka included: the squad's
  # share through coop_squad.rbx, else the first character; during a co-op battle the DLL keeps the
  # level read before it.
  #
  # @return [Integer] The level, 0 without characters.
  def self.front_level
    share = MGQ_MpCoopSquad.own_share
    front = MGQ_MpCoopSquad.own_order.first(share ? share[0] : 1)
    front.map { |actor| base_level_of(actor) }.max.to_i
  rescue => e
    log("reading the Frontline's level failed: #{e.class}: #{e.message}")
    0
  end

  # Reads a character's base level.
  #
  # @param actor [Game_Actor] The character.
  # @return [Integer] The level.
  def self.base_level_of(actor)
    # The game keeps a character's levels as a Hash of base, class and race level.
    actor.respond_to?(:base_level) ? actor.base_level : actor.level
  end

  # Reads what the DLL finds the player's place in the story from: the progress, the routes'
  # variables and the sides' switches.
  #
  # @return [Hash] "p", "routes" and "sides", see ROUTES.
  def self.story_request
    ids = MGQ_MpStoryIds
    routes = {}
    ROUTES.each_with_index { |key, index| routes[key] = $game_variables[ids.route_variables[index].to_i].to_i }
    sides = { "alice" => $game_switches[ids.alice_chosen] == true, "ilias" => $game_switches[ids.ilias_chosen] == true }
    { "p" => $game_variables[ids.main_progress].to_i, "routes" => routes, "sides" => sides }
  end

  # The lists of players as the DLL last built them, which it hands over only once they changed
  # (see ROWS_TOPIC) and builds once a frame however often it is asked.
  #
  # @return [Hash] "players", "lines", "party", "raid_party" and "map" as the DLL wrote them; empty
  #   lists while the DLL told none.
  def self.lists
    answer = MGQ_Multiplayer::Bridge.call(ROWS_TOPIC, "serial" => @serial, "name" => MGQ_Multiplayer::Player.name.to_s)
    if answer
      @serial = answer["serial"]
      @lists = answer
    end
    @lists ||= NO_LISTS
  rescue => e
    log_once(:lists, "reading the players failed: #{e.class}: #{e.message}")
    @lists ||= NO_LISTS
  end

  # Builds a row of a list the DLL wrote: the player behind its seat, the ping and the icon of what
  # they do as the overworld shows them, and the call another player makes to the player.
  #
  # @param told [Array] [seat (ME_SEAT for the player), name, place, level, story, ping, scene,
  #   member, badge], see ROWS_TOPIC.
  # @return [Row, nil] The row; nil for a player who left since.
  def self.row_from(told)
    seat, name, place, level, story, ping, scene, member, badge = told
    player = seat == ME_SEAT ? :me : MGQ_MpOverworldSync::Peers.at(seat)
    return nil unless player

    Row.new(player, name.to_s, place.to_s, level.to_s, story.to_s, MGQ_MpOverworld.ping_label(ping), MGQ_MpOverworld::STATE_ICONS[scene.to_s],
            member ? true : false, badge, player == :me ? nil : call_of(player))
  end

  # Builds the rows of a list the DLL wrote.
  #
  # @param name [String] The list, such as "players".
  # @return [Array<Row>] The rows, without players who left since.
  def self.rows_of(name)
    Array(lists[name]).map { |told| row_from(told) }.compact
  end

  # Lists the player's party for the box at the top right of the map: the leader first, then the
  # others by name.
  #
  # @return [Array<Row>] The players, the player included; none outside a party of two or more.
  def self.party_rows
    rows_of("party")
  end

  # Lists the player's party for the party box of a Raid World, as party_rows does, but with each
  # player's Frontline's highest level, as the map box shows it.
  #
  # @return [Array<Row>] The players, the player included; none outside a party of two or more.
  def self.raid_party_rows
    rows_of("raid_party")
  end

  # Lists everyone on the player's map for the map box of a Raid World: the party's members first,
  # its leader before the others by name, then the other players by name, each with their
  # Frontline's highest level. Only the party's leader keeps a crown.
  #
  # @return [Array<Row>] The players, the player included; none while nobody else is on the map.
  def self.map_rows
    rows_of("map")
  end

  # Lists the players of the world online, the player first.
  #
  # @return [Array<Row>] The players.
  def self.rows
    rows_of("players")
  end

  # Tells what another player calls the player to, such as their party invite or their duel
  # challenge, when it reaches the player.
  #
  # @param peer [MGQ_MpOverworldSync::Peers::Peer] The other player.
  # @return [Array, nil] The text and its color, nil for none.
  def self.call_of(peer)
    MGQ_MpActions.offers.map { |offers| offers.call_of(peer) }.compact.first
  end

  # Lays the Players page out as the DLL did: a heading per place, the player's own first and the
  # others by name, each followed by its players by name, the player first.
  #
  # @param rows [Array<Row>] The players, see rows.
  # @return [Array<Array>] Each line: [:place, name] or [:player, row].
  def self.lines(rows)
    players = Array(lists["players"])
    by_seat = {}
    rows.each { |row| by_seat[key_of(row)] = row }
    Array(lists["lines"]).map do |kind, value|
      next [:place, value.to_s] if kind == "place"

      told = players[value.to_i]
      row = told && by_seat[told[0] == ME_SEAT ? :me : told[0]]
      row ? [:player, row] : nil
    end.compact
  end

  # Tells which player a row is, which keeps the selection on them while the list changes.
  #
  # @param row [Row] The row.
  # @return [Object] :me, or the other player's seat.
  def self.key_of(row)
    row.player == :me ? :me : row.player.seat
  end

  # The menu's choices for a player: what every script offers with them, see MGQ_MpActions.offer,
  # or a choice that says there is nothing to do.
  #
  # @param row [Row] The player.
  # @return [Array<MGQ_MpActions::Option>] The choices, at least one.
  def self.menu_options(row)
    if row.player == :me
      options = MGQ_MpActions.own_options
      refusal = "Pick another player to invite them."
    else
      options = MGQ_MpActions.peer_options(row.player)
      refusal = "Nothing can be done with #{row.name} right now."
    end
    options.empty? ? [MGQ_MpActions::Option.new("Nothing to do", nil, refusal)] : options
  end

  # Writes the player's party for the title row.
  #
  # @return [String, nil] Such as "Party 2 / 4"; nil outside a party.
  def self.party_text
    badge = MGQ_MpOverworld.party_badge(:me)
    badge ? MGQ_MpOverworld.party_title(badge) : nil
  end

  # Tells whether another player's call waits for the player, which marks the Players button: of the
  # players whose connection stands, as the scripts know them.
  #
  # The Bar asks every frame, so this never asks the DLL for the players' lists.
  #
  # @return [Boolean] Whether one does.
  def self.call_waiting?
    MGQ_MpOverworldSync::Peers.present.any? { |peer| call_of(peer) }
  end

  # Tells what the window shows that the framework cannot see change: the players' lists, the calls
  # that wait, the title and the world's type.
  #
  # @return [Array] The signature.
  def self.signature
    [rows.map { |row| [key_of(row), row.call, leader_of(row)] }, @serial, title_tail, party_text, in_world?, raid?]
  end

  # Writes the Players page's rows: a heading per place and a row per player, see player_row.
  #
  # @return [Array<Hash>] The list's rows.
  def self.player_rows
    lines(rows).map { |kind, value| kind == :place ? { :heading => value } : player_row(value) }
  end

  # Makes a player's row of the list: the icon of what they do and a party leader's crown, their
  # leader's map sprite and their name in their color, their party's size, their level, their place
  # in the story or their call in its color, and their ping in its color at the right.
  #
  # @param row [Row] The player.
  # @return [Hash] The row, keyed by the player, see key_of.
  def self.player_row(row)
    color = MGQ_MpPlayerColor.role(row.player, row.member)
    icons = [row.icon, row.badge && row.badge[1] ? MGQ_MpOverworld::CROWN_ICON : nil].compact
    text, text_color = row.call || [row.story, :text]
    ping, ping_color = row.ping
    leader = { :character => leader_of(row), :image => :sprite, :shape => :box, :width => LEADER_SIDE, :height => LEADER_SIDE }
    cells = [{ :icons => icons }, { :avatar => leader, :text => row.name, :color => color }, { :text => row.badge ? row.badge[0] : "", :typo => :caption, :color => color },
             { :text => row.level, :typo => :caption }, { :text => text.to_s, :typo => :caption, :color => text_color },
             { :text => ping.to_s, :typo => :caption, :color => ping_color || :text, :align => :end }]
    { :key => key_of(row), :data => row, :cells => cells }
  end

  # Tells whose map sprite a player's row shows before their name: the player's own party leader,
  # or the sprite their ghost on the map shows for the one their game last told.
  #
  # @param row [Row] The player.
  # @return [Symbol, Hash] :party_leader, or the sprite's file and its index in the file.
  def self.leader_of(row)
    return :party_leader if row.player == :me

    state = row.player.state || {}
    name, index = MGQ_MpOverworld.sprite(state["sprite"].to_s, state["index"].to_i)
    { :sprite => name, :index => index }
  end

  # Opens the menu of the player in a row of the Players page beside it, its choices from what the
  # scripts offer, those that cannot be taken now greyed with why as their tooltip.
  #
  # @param row [Hash] The list's row.
  # @param place [Integer, nil] Its place in the list.
  def self.open_menu(row, place)
    player = row.is_a?(Hash) ? row[:data] : nil
    return unless player.is_a?(Row)

    options = menu_options(player)
    log("menu of #{who(player)}: #{options.map { |option| option.run ? option.text : "#{option.text} (refused: #{option.refusal})" }.join(', ')}")
    choices = options.map do |option|
      choice = { :text => option.text.to_s, :disabled => option.run.nil? }
      choice[:tooltip] = option.refusal if option.refusal && !option.run
      choice
    end
    refuse = lambda { |choice, place_or_why| log(MGQ_MpActions.menu_refusal(who(player), options, choice, place_or_why)) }
    UI.menu(choices, :beside => "##{PLAYERS_ID}", :row => place, :width => MENU_WIDTH, :on_refuse => refuse) do |_choice, index|
      index ? choose(options[index], player) : log("menu closed")
    end
  end

  # Names a player of the list for the log.
  #
  # @param row [Row, nil] The player.
  # @return [String] Their name and seat, or "the player" for the player.
  def self.who(row)
    return "nobody" unless row

    MGQ_MpOverworldSync.who(row.player)
  end

  # Takes a choice of a player's menu; a choice that leaves, such as a teleport, closes the
  # overview.
  #
  # @param option [MGQ_MpActions::Option] The choice.
  # @param row [Row] The player whose menu it is.
  def self.choose(option, row)
    log("chose #{option.text} for #{who(row)}")
    MGQ_MpActions.choose(option) { close("the choice leaves it") if option.leaves }
  end

  # Lists the key help's entries of a window: the Players window's or a page view's; the framework
  # adds the cancel keys to the close entry.
  #
  # @param page [Symbol] The window's page, see PAGES.
  # @return [Array<Hash>] The entries.
  def self.key_entries(page)
    return [{ :button => :C, :text => "invite, duel or trade" }, CLOSE_ENTRY] if page == :players

    [{ :key => "Up or down", :text => "pick" }, { :key => "Page Up or Down", :text => "read on" }, CLOSE_ENTRY]
  end

  # A window of the Bar: its title row, its page, and the key help. Each page is a class of its own
  # (PlayersWindow, WorldWindow, QuestsWindow, UnlocksWindow), which the Bar opens by its class.
  class OverviewWindow < UI::Component
    # Where the window starts, read as it opens: the Mod Framework's default place, clear of the Bar.
    state(:first_place) { UI.default_place }

    # The row of the Players window's cursor, at its start the one open_on asked for.
    state(:picked_row) { MGQ_MpWorldOverview.start_row }

    watch(:every => WATCH_FRAMES) { MGQ_MpWorldOverview.signature }

    # Tells whether the window's page is there now, as its button shows on the Bar.
    #
    # @return [Boolean] Whether it is.
    def self.here?
      !respond_to?(:on_bar?) || on_bar? ? true : false
    end

    # Describes the window.
    def render
      overview = MGQ_MpWorldOverview
      page, name, id = PAGES.assoc(self.class::PAGE)
      window nil, first_place.merge(id: id, place_name: name, close_outside: true, resizable: true,
                                    if: -> { overview.open_reason || (self.class.here? ? true : NOT_HERE) }, on_open: -> { overview.opened(page) }, on_close: ->(_why) { overview.closed(page) }) do
        stack row: true do
          text page == :world ? overview.world_name + overview.title_tail : name, color: :title, most_lines: 1, grow: 1
          party = page == :players ? overview.party_text : nil
          text(party, color: :mgq_online_member) if party
        end
        page == :players ? players_page : component(OverviewPage, kind: page, key: page)
        key_help entries: overview.key_entries(page)
      end
    end

    # Describes the Players window's list: the players by place, a heading per place and a row per
    # player.
    def players_page
      overview = MGQ_MpWorldOverview
      shown = overview.player_rows
      list shown, id: PLAYERS_ID, rows_shown: :fill, height: :fill, autofocus: true, cells: PLAYER_CELLS, bind_index: :picked_row,
                  on_submit: ->(row) { overview.open_menu(row, shown.index(row)) }
    end
  end

  # The Players window: the players online in the world, by place. In a world.
  class PlayersWindow < OverviewWindow
    # Its page, see PAGES.
    PAGE = :players

    hotkey MGQ_MpHotkeys.action(:overview_players)

    # Tells whether its button is on the Bar: in a world.
    #
    # @return [Boolean] Whether it is.
    def self.on_bar?
      MGQ_MpWorldOverview.in_world?
    end

    # Tells whether its button carries the badge: while another player's call waits.
    #
    # @return [Boolean] Whether it does.
    def self.badge?
      MGQ_MpWorldOverview.in_world? && MGQ_MpWorldOverview.call_waiting? ? true : false
    end
  end

  # The World window: the world's name, type, players and story, its objective and its raid
  # bosses. In a world.
  class WorldWindow < OverviewWindow
    # Its page, see PAGES.
    PAGE = :world

    hotkey MGQ_MpHotkeys.action(:overview_world)

    # Tells whether its button is on the Bar: in a world.
    #
    # @return [Boolean] Whether it is.
    def self.on_bar?
      MGQ_MpWorldOverview.in_world?
    end
  end

  # The Quests window: the main quest, the side quests and the companions' requests.
  class QuestsWindow < OverviewWindow
    # Its page, see PAGES.
    PAGE = :quests

    hotkey MGQ_MpHotkeys.action(:overview_quests)
  end

  # The Unlocks window: what catching up gives by level. In a Raid World.
  class UnlocksWindow < OverviewWindow
    # Its page, see PAGES.
    PAGE = :unlocks

    hotkey MGQ_MpHotkeys.action(:overview_unlocks)

    # Tells whether its button is on the Bar: in a Raid World.
    #
    # @return [Boolean] Whether it is.
    def self.on_bar?
      MGQ_MpWorldOverview.raid?
    end
  end
end

# What the overview takes part in of the world's messages, through overworld_sync.rbx.

begin
  MGQ_MpOverworldSync.on_frame { |in_world| MGQ_MpWorldOverview.tell_place if in_world }
  MGQ_MpOverworldSync.state_fields(*MGQ_MpWorldOverview::FIELDS) { MGQ_MpWorldOverview.state_fields }
  MGQ_Multiplayer::Bridge.on(MGQ_MpWorldOverview::FIELDS_TOPIC) { |fields| MGQ_MpWorldOverview.take_fields(fields) }
  MGQ_Multiplayer::Bridge.on(MGQ_MpWorldOverview::READ_EVENT) { |_read| MGQ_MpWorldOverview.tell }
rescue => e
  MGQ_MpWorldOverview.log("overworld sync FAILED: #{e.class}: #{e.message}")
end

# What the overview adds to the action wheel, through ui_actions.rbx.

begin
  MGQ_MpActions.wheel_center { MGQ_MpWorldOverview.wheel_option }
rescue => e
  MGQ_MpWorldOverview.log("action wheel FAILED: #{e.class}: #{e.message}")
end

# The four windows on the Mod Framework's Bar, and the action wheel's keybind that closes the open one
# after the map's update, where the Bar reads its keybinds.

begin
  MGQ_MpWorldOverview.add_buttons
  MGQ_MpHooks.after(Scene_Map, :update_scene, "world_overview") { MGQ_MpWorldOverview.on_map unless scene_changing? }
rescue => e
  MGQ_MpWorldOverview.log("the Bar's buttons FAILED: #{e.class}: #{e.message}")
end
