#----------------------------------------------------------------
#  core_game_access.rbx
#
#  Changelog:
#      Paulinchen  2026-12-21: Dropped the map's top left windows, which the Mod Framework keeps below its boxes
#      Paulinchen  2026-12-20: Named the warp's list of places
#      Paulinchen  2026-12-14: Dropped the map spriteset's parallax, its name and its picture sprites, which the Mod Framework looks after
#      Paulinchen  2026-11-16: Named the Party Formation's party list
#      Paulinchen  2026-11-14: Named the battler of an action result
#      Paulinchen  2026-11-11: Named the map spriteset's parallax, its name and its picture sprites
#                            - Named the party's gold
#      Paulinchen  2026-11-06: Named the battle's target windows
#      Paulinchen  2026-11-05: Dropped the counters of a state, which the game's own reset and erase give
#                            - Named the frames left of the screen's fade in
#      Paulinchen  2026-10-31: Named the interpreter a map event or common event holds and the map's parallel common events
#                            - Gave the game's frame counter a base of 0 while no New Game or load set one
#      Paulinchen  2026-10-30: Named the features and effects a database entry's file holds
#      Paulinchen  2026-10-23: Named the world's story a save built on
#                            - Named whether a vehicle is driven
#      Paulinchen  2026-10-17: Named what a frozen raid boss fight keeps and puts back
#      Paulinchen  2026-10-13: Named a window's cursor check and handler call
#      Paulinchen  2026-10-12: Named an event's page that applies now
#                            - Named the map's viewports and character sprites
#                            - Named the map scene's map name and medal windows
#                            - Named the map a vehicle stands on
#      Paulinchen  2026-10-11: Named whether a forced move route moves a character
#                            - Named the event's answer a battle ends with
#      Paulinchen  2026-10-10: Dropped the party's team, temporary party and split party
#                            - Named the game's HP bar of an enemy's sprite
#      Paulinchen  2026-10-09: Named the party's team, temporary party and split party
#      Paulinchen  2026-10-08: Named whether a battle allows escaping and losing
#                            - Named a battle's phase and the troop it fights
#      Paulinchen  2026-10-07: Named the counters the game keeps per state, the turns held and the steps left
#                            - Named an interpreter's event and map, the trades a save keeps and the title screen's command closing
#      Paulinchen  2026-10-06: Left scene_changing? out of the private methods
#                            - Named a battler's counters and a battle's first strike and surprise
#                            - Named the map's menu call and the entries of switches and variables
#                            - Found database items by the letter of their kind
#                            - Named the party's own companions
#                            - Named the title screen's commands
#      Paulinchen  2026-10-04: Named a character's levels
#                            - Counted a battle's acting battler as set only once needed
#                            - Named how deep an interpreter runs
#                            - Named the command an interpreter runs
#                            - Renamed from mp_game_access.rbx
#                            - Read the map lists the game keeps, one per map folder
#      Paulinchen  2026-10-03: Created
#
#----------------------------------------------------------------

# Reads and writes what the game keeps private, fields without accessors and private methods, each
# named once here so a game update that renames one has a single place to follow.
#
# The game's classes are not reopened with accessors of the mod's own, which another mod's could
# clash with.
module MGQ_MpGame
  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "game"

  # The game's private fields the mod uses, by the name the mod calls each.
  FIELDS = {
    # Game_Actor: what a build writes of a character.
    :param_plus => :@param_plus,
    :skills => :@skills,
    :abilities => :@abilities,
    :equip_abilities => :@equip_abilities,
    :equips => :@equips,

    # Game_Actor: its personal, job and race level, which a co-op battle's level sync lowers for a
    # moment to read its stats at the battle's level.
    :level => :@level,

    # Game_Battler: what the host's battle sets on the guest's battlers. Written past the game's
    # setters, which would refresh the battler and add or remove its death by themselves.
    :hp => :@hp,
    :mp => :@mp,
    :tp => :@tp,
    :states => :@states,
    :state_turns => :@state_turns,
    :buffs => :@buffs,
    :actions => :@actions,
    :result => :@result,

    # Game_ActionResult: the battler it belongs to, which its damage texts read.
    :result_battler => :@battler,

    # Game_Battler: its battle counters, which hold its barriers.
    :counters => :@cnt,

    # A database entry: the features and effects its file holds, without those of its note.
    :features => :@features,
    :effects => :@effects,

    # An enchanted item, and an enemy's extra data.
    :plus_num => :@plus_num,
    :socket_num => :@socket_num,
    :enchants => :@enchants,
    :stones => :@stones,
    :prefix => :@prefix,
    :data_ex => :@data_ex,

    # Scene_Battle.
    :subject => :@subject,
    :log_window => :@log_window,
    :spriteset => :@spriteset,
    :status_window => :@status_window,
    :party_command_window => :@party_command_window,
    :actor_command_window => :@actor_command_window,
    :enemy_window => :@enemy_window,
    :actor_window => :@actor_window,
    :info_viewport => :@info_viewport,
    :battle_actor_status_windows => :@battle_actor_status_windows,
    :battle_actor_status_windows_show => :@battle_actor_status_windows_show,

    # Sprite_Battler: the game's HP bar of an enemy (Basic Enemy HP Bars Lite).
    :hp_bar => :@hp_bar,

    # Scene_Title and Scene_Menu: their commands.
    :command_window => :@command_window,

    # Scene_PartyEdit: the party list, which the party view activates again after its own pick.
    :party_member_window => :@party_member_window,

    # Spriteset_Map: its viewports, of the map with its characters, of the weather and pictures, and
    # the topmost; and the characters' sprites.
    :viewport1 => :@viewport1,
    :viewport2 => :@viewport2,
    :viewport3 => :@viewport3,
    :character_sprites => :@character_sprites,

    # $game_troop, $game_party and $game_temp.
    :enemies => :@enemies,
    :troop_id => :@troop_id,
    :names_count => :@names_count,
    :turn_count => :@turn_count,
    :in_battle => :@in_battle,
    :gain_medals => :@gain_medals,

    # $game_party: the companions of the player's own party and castle, which its include_actors
    # replaces with a story's temporary party while one plays.
    :include_actors => :@include_actors,

    # $game_party: its gold, which a co-op battle's host sets to another player's for a moment, so
    # the game's own conversion of damage into gold reads theirs.
    :gold => :@gold,

    # BattleManager, SceneManager and DataManager.
    :retry_data => :@retry_data,
    :preemptive => :@preemptive,
    :surprise => :@surprise,
    :can_escape => :@can_escape,
    :can_lose => :@can_lose,
    :event_proc => :@event_proc,
    :phase => :@phase,
    :stack => :@stack,
    :system_save_count => :@system_save_count,

    # Window_Command, and Game_Interpreter with the command it runs, the event and the map it runs for;
    # the map is also the one a Game_Vehicle stands on.
    :list => :@list,
    :index => :@index,
    :depth => :@depth,
    :event_id => :@event_id,
    :map_id => :@map_id,

    # Game_Event and Game_CommonEvent: the interpreter of a parallel page or common event; Game_Map:
    # its parallel common events.
    :interpreter => :@interpreter,
    :common_events => :@common_events,

    # $game_system: the trades applied in this save, a field of the mod's own that its saves keep.
    :trades => :@mgq_mp_trades,

    # $game_system: the world's story a save built on (world_story.rbx), a field of the mod's own.
    :world_story => :@mgq_mp_world_story,

    # Scene_Map: whether the game's menu was asked for.
    :menu_calling => :@menu_calling,

    # Game_Character: whether a forced move route moves the character instead of its own.
    :move_route_forcing => :@move_route_forcing,

    # Scene_Warp: its list of places, whose chosen place the warp takes the player to.
    :warp_places => :@select_place_window,

    # Game_Screen: the frames left of a fade in.
    :fadein_duration => :@fadein_duration,

    # $data_mapinfos: the map lists, the main one and one per further map folder.
    :map_lists => :@data,

    # $game_switches, $game_variables and $game_self_switches: their entries, written past the game's
    # setters, which refresh the map and act on some switches by themselves.
    :data => :@data,

    # A frozen raid boss fight (battles_raid_freeze.rbx): the fights $game_system keeps, a field of
    # the mod's own; an interpreter's branches, indent and common event; how an event, the player
    # or a follower shows and moves; where the player's transfer goes and their vehicle, and whether a
    # vehicle is driven; the party's temporary members and split parties; and the map's tileset and
    # parallax.
    :raid_freeze => :@mgq_mp_raid_freeze,
    :branch => :@branch,
    :indent => :@indent,
    :common_event_id => :@common_event_id,
    :erased => :@erased,
    :pattern => :@pattern,
    :original_pattern => :@original_pattern,
    :tile_id => :@tile_id,
    :opacity => :@opacity,
    :blend_type => :@blend_type,
    :through => :@through,
    :priority_type => :@priority_type,
    :direction_fix => :@direction_fix,
    :walk_anime => :@walk_anime,
    :step_anime => :@step_anime,
    :move_speed => :@move_speed,
    :new_map_id => :@new_map_id,
    :vehicle_type => :@vehicle_type,
    :driving => :@driving,
    :temp_actors => :@temp_actors,
    :multi_party_flag => :@multi_party_flag,
    :multi_party => :@multi_party,
    :tileset_id => :@tileset_id,
    :parallax_loop_x => :@parallax_loop_x,
    :parallax_loop_y => :@parallax_loop_y,
    :parallax_sx => :@parallax_sx,
    :parallax_sy => :@parallax_sy,

    # Graphics: the base the game's frame counter adds to the frames RGSS counted, which only a New
    # Game or a load sets.
    :frame_count_base => :@frame_count,
  }

  # The fields the game sets only once it needs them, so one that is missing is no reason to log:
  # a battle has no acting battler before its first action, which a guest's playback reads first.
  LAZY = [:stones, :enchants, :retry_data, :system_save_count, :subject, :trades, :world_story, :raid_freeze, :common_event_id, :multi_party, :multi_party_flag]

  # The game's private methods the mod calls.
  METHODS = [
    :auto_state_with_switch, :make_unique_names, :refresh_status, :update_for_wait, :wait_for_message,
    :battle_show_skip?, :close_command_window, :find_proper_page, :cursor_movable?, :call_handler,
  ]

  # Reads a private field of one of the game's objects, logging once when the game has no such
  # field.
  #
  # @param object [Object] The game's object.
  # @param field [Symbol] A key of FIELDS.
  # @return [Object, nil] The field's value, nil when the game has no such field.
  def self.get(object, field)
    name = FIELDS.fetch(field)
    unless LAZY.include?(field) || object.instance_variable_defined?(name)
      log_once([object.class, field], "#{object.is_a?(Module) ? object : object.class} has no #{name}")
    end
    object.instance_variable_get(name)
  end

  # Writes a private field of one of the game's objects.
  #
  # @param object [Object] The game's object.
  # @param field [Symbol] A key of FIELDS.
  # @param value [Object] The value.
  # @return [Object] The value.
  def self.set(object, field, value)
    object.instance_variable_set(FIELDS.fetch(field), value)
  end

  # Calls a private method of one of the game's objects.
  #
  # @param object [Object] The game's object.
  # @param method [Symbol] One of METHODS.
  # @param args [Array] Its arguments.
  # @return [Object] What the method returns.
  def self.call(object, method, *args)
    raise ArgumentError, "#{method} is none of the game's methods the mod calls" unless METHODS.include?(method)

    object.send(method, *args)
  end

  # Finds an item of the game's database by the letter of its kind.
  #
  # @param kind [String] "i" for an item, "w" for a weapon, "a" for an armor.
  # @param id [Integer] Its id in the database.
  # @return [RPG::BaseItem, nil] The item, nil for another letter, an id the database lacks or an
  #   unnamed entry.
  def self.item(kind, id)
    table = { "i" => $data_items, "w" => $data_weapons, "a" => $data_armors }[kind]
    return nil unless table && id > 0 && id < table.size

    item = table[id]
    item && !item.name.to_s.empty? ? item : nil
  end

  # Gives the game's frame counter a base of 0 while no New Game or load set one, so that
  # Graphics.frame_count counts from the game's start instead of raising.
  #
  # The scripts read the counter as a world's New Game starts the first events, before the game
  # sets the base.
  def self.start_frame_count
    Graphics.frame_count if defined?(Graphics) && Graphics.respond_to?(:frame_count)
  rescue TypeError
    set(Graphics, :frame_count_base, 0)
    log("gave the game's frame counter a base of 0, which no New Game or load set yet")
  end
end

MGQ_MpGame.start_frame_count
