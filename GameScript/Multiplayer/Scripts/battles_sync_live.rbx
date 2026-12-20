#----------------------------------------------------------------
#  battles_sync_live.rbx
#
#  Changelog:
#      Paulinchen  2026-12-21: Read the rule of fleeing from the Mod Framework's crash guard, the game's Escape rule without it
#      Paulinchen  2026-12-20: Left the live battle the crash guard ends as fleeing it does
#                            - Told how leaving a live battle ended, which the crash guard's dialog names
#                            - Left a live battle once only, and as lost for this player when the game says it cannot be fled
#                            - Lost a co-op battle the game says cannot be fled for the player who leaves it, bound or in a challenge too
#                            - Told the host that a guest left whose escape the crash guard finished
#      Paulinchen  2026-12-15: Took the hooks that do nothing without an open world out of the game's methods meanwhile
#      Paulinchen  2026-11-14: Read the held message skip from the Mod Framework's Skip Messages hotkey
#      Paulinchen  2026-11-11: Handed every change of the gold and items of another player's character in a co-op battle to its owner's bag
#                            - Forgot the gold the players sent as a command phase opens
#                            - Had the owner play the Slots and Poker of their character in a co-op battle and took their result
#      Paulinchen  2026-11-06: Kept the target windows on the battlers left and closed one that lists nobody
#      Paulinchen  2026-11-05: Started a guest's party and troop as the game starts them, through MGQ_MpBattlers
#      Paulinchen  2026-10-30: Kept the host's waits for its guests and the battle's endings in the DLL
#      Paulinchen  2026-10-23: Deleted the action and turn end events only the recording on file kept
#                            - Went back to the host's own commands on Cancel during the wait for the guests' commands
#                            - Told a guest who never got into the battle why instead of the battle breaking off
#                            - Named the player by their seat in the battle
#      Paulinchen  2026-10-17: Set the party's battle counters at a guest's start, so a guest's characters gain EXP
#      Paulinchen  2026-10-12: Took the host's defeat scene and enemy only when valid here
#                            - Won the battle when its enemies fall during the wait for commands
#                            - Picked a defeat scene for a guest who leaves a story's battle
#                            - Put the host's skip settings back as the battle ends
#                            - Moved battle messages on while the message skip is held
#      Paulinchen  2026-10-11: Named the guests the host still waits for in the waiting box
#                            - Lost a story's battle for the co-op player who leaves it
#                            - Told the guests whom the host still waits for
#                            - Told the guests who chooses again after a swap, the host itself included
#      Paulinchen  2026-10-08: Closed a command phase the battle ended in as the battle ends
#                            - Started a host who became another battle's guest as that battle's guest
#      Paulinchen  2026-10-07: Left an earlier battle's command phase out of the log
#                            - Let a battle message outside a fiber move on at once
#                            - Logged the live battle's start, command phases, commands, escapes, leaving and end
#                            - Left out the commands a guest sent before leaving the battle
#      Paulinchen  2026-10-06: Asked a scene directly whether it changes
#                            - Told the guest how the battle began
#                            - Recorded the consumable items a guest's character used
#                            - Settled who fights on also once the computer plays for those who left
#                            - Recorded the speaker the game's message names instead of one of the mod's own
#                            - Recorded the battle log's waits only as the scene's
#                            - Listed the battle log's methods the guest calls itself as texts
#                            - Sent the guest's ready word without names
#      Paulinchen  2026-10-05: Started the newer translation's battle log anew at the guest's battle and turn start
#      Paulinchen  2026-10-04: Settled who fights on only as a command phase opens
#                            - Sent players whose commands lost their target to a swap back to choose
#                            - Renamed from mp_battles_sync_live.rbx
#                            - Gave the guest of a lost co-op battle the host's defeat scene
#      Paulinchen  2026-10-03: Told a PvP battle's guest a changed order of places
#                            - Asked the running battle's mode instead of naming co-op battles and team duels
#                            - Reached the game's private fields and methods through MGQ_MpGame
#                            - Created
#
#----------------------------------------------------------------

# A live battle's hooks into the game's battle, and its steps that differ between host and
# guest: the start both wait for, the commands, the end and leaving. It builds on
# battles_sync.rbx and its recorder and playback.

module MGQ_MpBattlesSync
  # The game hooks, which run the original and return its result unless a live battle's side takes
  # the method over.
  #
  # The game's plugins load after the Patch folder and some define battle methods anew, which drops
  # a hook installed before them, so the hooks go in once the first scene starts.
  module Hooks
    # The battle log's primitives, which every battle log line goes through. Its waits call the
    # scene's, see SCENE_WAITS.
    LOG_METHODS = [:add_text, :replace_text, :back_one, :back_to, :clear, :clear_popup]

    # What pictures do, such as a cut-in.
    PICTURE_METHODS = [:show, :move, :rotate, :start_tone_change, :erase]

    # What the screen does, such as a flash, and the darkening while time stands still.
    SCREEN_METHODS = [:start_shake, :start_flash, :start_tone_change, :start_fadeout, :start_fadein, :od_fadein, :od_fadeout]

    # Every sound and piece of music, and the music fading while time stands still.
    AUDIO_METHODS = [:se_play, :me_play, :bgm_play, :bgs_play, :se_stop, :me_stop, :bgm_stop, :bgs_stop,
                     :me_fade, :bgm_fade, :bgs_fade, :start_over_drive, :end_over_drive]

    # The animation a battler starts on its sprite. The sprite clears it again once taken, which is
    # not recorded.
    ANIMATION_SETTERS = [:animation_id=, :animation_mirror=]

    # Where the game starts a hit's and a defeat's sprite effect, by writing the battler's field
    # directly, which the setter's hook never sees.
    EFFECT_METHODS = [:perform_damage_effect, :perform_collapse_effect]

    # The scene's waits, which set the battle's pace.
    SCENE_WAITS = [:wait, :abs_wait, :wait_for_animation, :wait_for_effect, :wait_for_message]

    # The battle log's methods that write a line of their own, which the guest calls itself.
    LOG_CALL = /\Adisplay_\w+\z/

    # The battle's methods the guest calls itself: the line a character says with a skill, with its
    # cut-in, and the skill's name at the top.
    SCENE_CALLS = [:process_skill_word, :display_skill_name]

    # The scene's waits a call the guest makes itself skips while the guest catches up.
    SKIPPABLE_WAITS = [:wait, :abs_wait]

    # SCENE_CALLS as texts, which the names in the host's stream are compared with.
    SCENE_CALL_NAMES = SCENE_CALLS.map(&:to_s)

    # Lists the battle log's methods the hooks record as calls, as texts.
    #
    # @return [Array<String>] The methods' names, none before the hooks are in.
    def self.log_calls
      @log_calls || []
    end

    # Installs the hooks, a failing group alone left out. Calling it again does nothing.
    def self.install
      return if @installed
      @installed = true

      installed = [:battle_log, :messages, :pictures, :audio, :battlers, :bag, :course, :ending, :live, :calls, :targets, :minigames].select do |group|
        begin
          send(group)
          true
        rescue => e
          MGQ_MpBattlesSync.log("#{group} hooks FAILED: #{e.class}: #{e.message}")
          false
        end
      end
      MGQ_MpBattlesSync.log("battle hooks installed: #{installed.empty? ? 'none' : installed.join(', ')}; #{log_calls.size} battle log calls the guest makes itself")
    end

    # Records the battle log's lines and the popups over them.
    def self.battle_log
      LOG_METHODS.each { |name| record_before(Window_BattleLog, name) { |_log, args| ["log.#{name}", *args] } }
      record_before(PopupResults, :push) { |_popups, args| ["popup", *args] }
    end

    # Records messages with their face and speaker, see Game_Message#speaker, such as the lines
    # characters say when they use a skill or fall, and moves them on by themselves in a live battle.
    def self.messages
      record_before(Game_Message, :add) do |message, args|
        ["message", message.speaker, message.face_name, message.face_index, message.background, message.position, *args]
      end
      MGQ_MpHooks.around(Window_Message, :input_pause, "battles_sync_live messages", :world => true) do |window, _args, original|
        MGQ_MpBattlesSync.live? && $game_party.in_battle ? Live.pass_message(window) : original.call
      end
    end

    # Records pictures and the battle screen's effects.
    def self.pictures
      PICTURE_METHODS.each do |name|
        record_before(Game_Picture, name) do |picture, args|
          ["picture.#{name}", picture.number, *args] unless name == :erase && picture.name.empty?
        end
      end
      SCREEN_METHODS.select { |name| Game_Screen.method_defined?(name) }.each do |name|
        record_before(Game_Screen, name) { |screen, args| ["screen.#{name}", *args] if screen.equal?($game_troop.screen) }
      end
    end

    # Records every call of Audio, including the sounds the battle log plays directly.
    def self.audio
      owner = Audio.singleton_class
      AUDIO_METHODS.select { |name| owner.method_defined?(name) }.each do |name|
        record_before(owner, name) { |_audio, args| ["audio.#{name}", *args] }
      end
    end

    # Records animations, sprite effects, the skill name and, outside a co-op battle, the items a
    # guest's character uses up.
    def self.battlers
      ANIMATION_SETTERS.each do |name|
        kind = "battler.#{name.to_s.chomp('=')}"
        record_before(Game_Battler, name) do |battler, args|
          [kind, battler, args[0]] if args[0] && args[0] != 0 && !Recorder.showing_animation?
        end
      end
      MGQ_MpHooks.around(Game_Battler, :sprite_effect_type=, "battles_sync_live battlers", :world => true) do |battler, args, original|
        Recorder.sprite_effect(battler, args[0])
        original.call
      end
      [Game_Actor, Game_Enemy].product(EFFECT_METHODS).each do |owner, name|
        MGQ_MpHooks.around(owner, name, "battles_sync_live battlers", :world => true) do |battler, _args, original|
          result = original.call
          Recorder.sprite_effect(battler, battler.sprite_effect_type)
          result
        end
      end
      record_before(Game_Unit, :display_skill_name=) do |unit, args|
        ["skill_name", unit.equal?($game_party) ? "party" : "troop", args[0]]
      end
      # Outside a co-op battle the host's game uses up nothing of a guest's bag, so the guest's own
      # game is told.
      record_before(Game_MpActor, :consume_item) do |battler, args|
        ["bag", battler, args[0], -1] if !MGQ_MpBattlesSync.coop? && args[0].is_a?(RPG::Item) && args[0].consumable
      end
    end

    # Hands every change of the party's gold and items made for another player's character in a
    # co-op battle (see MGQ_MpActors.for_owner) to its owner's bag instead of this game's.
    def self.bag
      MGQ_MpHooks.around(Game_Party, :gain_gold, "battles_sync_live bag", :world => true) do |party, args, original|
        owner = MGQ_MpActors.owner
        owner && party.equal?($game_party) ? Live.to_owner(owner, "gold", args[0]) : original.call
      end
      MGQ_MpHooks.around(Game_Party, :gain_item, "battles_sync_live bag", :world => true) do |party, args, original|
        owner = MGQ_MpActors.owner
        owner && party.equal?($game_party) ? Live.to_owner(owner, args[0], args[1]) : original.call
      end
    end

    # Records the battle's course: turns, actions, animations and waits, with the values after each
    # action.
    def self.course
      MGQ_MpHooks.around(Scene_Battle, :turn_start, "battles_sync_live course", :world => true) do |_scene, _args, original|
        Recorder.turn_started
        Recorder.event("turn", $game_troop.turn_count + 1)
        original.call
      end

      # Recorded before the game checks the skip key, which leaves the animation out on this screen only.
      MGQ_MpHooks.around(Scene_Battle, :show_animation, "battles_sync_live course", :world => true) do |scene, args, original|
        Recorder.event("animation", MGQ_MpGame.get(scene, :subject), args[0], args[1]) if Recorder.active?
        Recorder.showing_animation { original.call }
      end

      # The game also comes back here after a party change or a menu in the same phase, which
      # Recorder.command_phase records only once.
      MGQ_MpHooks.around(Scene_Battle, :start_party_command_selection, "battles_sync_live course", :world => true) do |scene, _args, original|
        unless scene.scene_changing?
          # A co-op party changes between two of the host's sends: here, before the command phase is
          # recorded, when a player left, and once the commands came, when a player swapped.
          Live.open_phase(scene) if MGQ_MpBattlesSync.host?
          Recorder.command_phase
        end
        original.call
      end

      MGQ_MpHooks.around(Scene_Battle, :apply_item_effects, "battles_sync_live course", :world => true) do |_scene, _args, original|
        result = original.call
        Recorder.values
        result
      end

      MGQ_MpHooks.around(Scene_Battle, :use_item, "battles_sync_live course", :world => true) do |_scene, _args, original|
        Recorder.values
        result = original.call
        Recorder.values
        result
      end

      SCENE_WAITS.select { |name| Scene_Battle.method_defined?(name) }.each do |name|
        record_before(Scene_Battle, name) { |_scene, args| ["scene.#{name}", *args] }
      end

      MGQ_MpHooks.around(Scene_Battle, :update_basic, "battles_sync_live course", :world => true, :lend => true) do |_scene, _args, original|
        Recorder.tick
        original.call
      end

      [:process_victory, :process_defeat, :process_abort].each do |name|
        MGQ_MpHooks.around(BattleManager.singleton_class, name, "battles_sync_live course", :world => true) do |_manager, _args, original|
          if Recorder.active?
            Recorder.event("end", name.to_s, $game_temp.lose_event_id, $game_temp.lose_event_enemy_id)
            Recorder.flush
          end
          original.call
        end
      end

      MGQ_MpHooks.around(BattleManager.singleton_class, :battle_end, "battles_sync_live course", :world => true) do |_manager, args, original|
        Recorder.finish(args[0])
        Live.end_phase
        original.call
      end
    end

    # Puts the host's skip settings back as the battle ends, before the victory autosave writes
    # them.
    #
    # An after-hook of its own: after-hooks are rescued one by one, and the course group stops at
    # its first method the game lacks.
    def self.ending
      MGQ_MpHooks.after(BattleManager.singleton_class, :battle_end, "battles_sync_live ending", :world => true) { |*_args| MGQ_MpBattlesSync.restore_settings }
    end

    # Hooks the live battle's flow on both sides: the start both wait for, the host waiting for the
    # guest's commands, the guest playing the host's stream, forfeits and the end.
    def self.live
      MGQ_MpHooks.around(Scene_Battle, :battle_start, "battles_sync_live live", :world => true) do |scene, _args, original|
        # A member's battle becomes the leader's to host, or stays the member's own to host.
        MGQ_MpBattlesSync.mode.before_start(scene)
        if MGQ_MpBattlesSync.guest?
          Live.guest_start(scene)
        elsif MGQ_MpBattlesSync.host? && !Live.host_start(scene)
          nil
        else
          Recorder.values
          original.call
        end
      end

      MGQ_MpHooks.around(Scene_Battle, :turn_start, "battles_sync_live live", :world => true) do |scene, _args, original|
        if MGQ_MpBattlesSync.guest?
          Live.guest_turn(scene)
        elsif MGQ_MpBattlesSync.host?
          # Alone, the host closes the phase too, so the next one settles who fights on.
          if (MGQ_MpBattlesSync.solo? || Live.host_commands(scene)) && !Live.ended_in_wait?(scene)
            Live.close_phase
            original.call
          end
        else
          original.call
        end
      end

      MGQ_MpHooks.around(Scene_Battle, :update, "battles_sync_live live", :world => true, :lend => true) do |scene, _args, original|
        result = original.call
        Live.watch(scene) if MGQ_MpBattlesSync.live?
        result
      end

      MGQ_MpHooks.around(Scene_Battle, :command_escape, "battles_sync_live live", :world => true) do |scene, _args, original|
        if Live.escape_leaves?
          Live.forfeit(scene)
        else
          result = original.call
          Live.escaped(scene)
          result
        end
      end

      MGQ_MpHooks.around(BattleManager.singleton_class, :judge_win_loss, "battles_sync_live live", :world => true) do |_manager, _args, original|
        MGQ_MpBattlesSync.guest? ? false : original.call
      end

      MGQ_MpHooks.on_rescue("battles_sync_live live", :world => true) { |rescued| Live.rescued(rescued) if rescued.screen == :battle }
    end

    # Hooks the calls whose lines each game writes in its own language: the host records them as
    # calls, the guest makes them itself, see Recorder.call.
    def self.calls
      @log_calls = Window_BattleLog.instance_methods(false).map(&:to_s).grep(LOG_CALL)
      @log_calls.each do |name|
        MGQ_MpHooks.around(Window_BattleLog, name.to_sym, "battles_sync_live calls", :world => true) do |_log, args, original|
          Recorder.call("log", name, args) { original.call }
        end
      end

      SCENE_CALLS.select { |name| Scene_Battle.method_defined?(name) }.each do |name|
        MGQ_MpHooks.around(Scene_Battle, name, "battles_sync_live calls", :world => true) do |scene, args, original|
          Recorder.call("scene", name, args, MGQ_MpGame.get(scene, :subject)) { original.call }
        end
      end

      # Who appears is named with each game's own names, so the guest names the host's characters.
      MGQ_MpHooks.around(BattleManager.singleton_class, :battle_start, "battles_sync_live calls", :world => true) do |_manager, _args, original|
        encounter = Live.encounter
        Live.log_encounter(*encounter) if MGQ_MpBattlesSync.host?
        Recorder.instead("emerge", *encounter) { original.call }
      end

      SKIPPABLE_WAITS.select { |name| Scene_Battle.method_defined?(name) }.each do |name|
        MGQ_MpHooks.around(Scene_Battle, name, "battles_sync_live calls", :world => true) do |_scene, _args, original|
          original.call unless Playback.skip_wait?
        end
      end
    end

    # Keeps the target windows on the battlers that are left, each frame before the windows read the
    # buttons, see Targets.
    def self.targets
      MGQ_MpHooks.before(Scene_Battle, :update_basic, "battles_sync_live targets", :world => true) { Targets.keep(self) }
    end

    # Has the owner play the Slots and Poker of their character in a co-op battle, see Minigames.
    def self.minigames
      Minigames::KINDS.each do |name, kind|
        next unless Scene_Battle.method_defined?(name) || Scene_Battle.private_method_defined?(name)

        MGQ_MpHooks.around(Scene_Battle, name, "battles_sync_live minigames", :world => true) do |scene, _args, original|
          Minigames.play(scene, kind) { original.call }
        end
      end
    end

    # Records an event before the original runs.
    #
    # @param owner [Module] The class that has the method.
    # @param name [Symbol] The method.
    # @yieldparam object [Object] The object the method runs on.
    # @yieldparam args [Array] The method's arguments.
    # @yieldreturn [Array, nil] The event's kind and fields, nil to record nothing.
    def self.record_before(owner, name, &event)
      MGQ_MpHooks.around(owner, name, "battles_sync_live record_before", :world => true) do |object, args, original|
        if Recorder.active?
          fields = event.call(object, args)
          Recorder.event(*fields) if fields
        end
        original.call
      end
    end
  end

  # The Slots and Poker of another player's character in a co-op battle: the game running the battle
  # asks the owner through the stream and waits for them as it waits for commands, and the owner's
  # game plays the game's own minigame with the owner's keys, luck and medals and sends the result
  # back. Without the owner, or without a result the minigame gives, the running game takes one
  # itself.
  module Minigames
    # The kind of the stream's ask and of the owner's answer.
    KIND = "minigame"

    # The scene's minigames, each with the name the ask carries.
    KINDS = { :process_slot => "slot", :process_poker => "poker" }

    # What the waiting box and the log call each minigame.
    NAMES = { "slot" => "Slots", "poker" => "Poker" }

    # As the game running a co-op battle, gets the result of another player's character's
    # minigame from its owner; the game's own minigame runs for every other character and battle.
    #
    # @param scene [Scene_Battle] The battle.
    # @param kind [String] "slot" or "poker".
    # @yield The game's own minigame.
    # @return [Integer] The skill the result invokes.
    def self.play(scene, kind, &own)
      subject = MGQ_MpGame.get(scene, :subject)
      return yield unless MGQ_MpBattlesSync.coop? && MGQ_MpBattlesSync.host? && subject.is_a?(Game_MpActor)

      seat = subject.mp_seat
      who = MGQ_MpBattlesSync.who(seat)
      return fallback(kind, subject, "#{who} is not in the battle", &own) unless MGQ_MpBattlesSync.guests_in.include?(seat)

      Recorder.event(KIND, subject, kind)
      Recorder.flush
      MGQ_MpBattlesSync.log("#{MGQ_MpBattlesSync.named(subject)} plays #{NAMES[kind]}: waiting for #{who} to play it")
      action = subject.current_action
      answer = Live.wait_telling(scene, "Waiting for #{subject.owner}'s #{NAMES[kind]}...", Live::STILL_CHOOSING, lambda { [seat] }) do
        body = Channel.take_from(KIND, seat)
        next [body] if body

        MGQ_MpBattlesSync.guests_in.include?(seat) ? nil : [nil]
      end
      # A departure during the wait clears the character's actions, which the game reads right after.
      MGQ_MpGame.set(subject, :actions, [action]) if action && subject.current_action.nil?
      if answer.is_a?(Symbol)
        Live.keep_ending(answer)
        return fallback(kind, subject, "the battle ends (#{answer})", &own)
      end
      return fallback(kind, subject, "#{who} left the battle", &own) unless answer[0]

      values = Wire.read(answer[0])
      id = values.is_a?(Array) ? values[0] : nil
      return fallback(kind, subject, "#{who} sent #{id.inspect[0, 40]}, no result of #{NAMES[kind]}", &own) unless result?(kind, id)

      MGQ_MpBattlesSync.log("took #{who}'s #{NAMES[kind]} result for #{MGQ_MpBattlesSync.named(subject)}: skill #{id}")
      id
    end

    # Reports whether a skill is one a minigame of the game gives.
    #
    # @param kind [String] "slot" or "poker".
    # @param id [Object] The skill the owner sent.
    # @return [Boolean] Whether it is.
    def self.result?(kind, id)
      return false unless id.is_a?(Integer)
      return CAO::Poker::BATTLE_SKILL.include?(id) if kind == "poker"

      id == 1 || NWConst::Slot::BONUS.values.any? { |bonus| bonus[:skill_id] == id }
    rescue => e
      MGQ_MpBattlesSync.log_once([:minigame_results, kind], "could not read the results of #{NAMES[kind]}: #{e.class}: #{e.message}")
      false
    end

    # Takes a result of the minigame without its owner: Poker deals a hand and scores it without a
    # window, Slots runs the game's own machine, as for a character the computer plays.
    #
    # @param kind [String] "slot" or "poker".
    # @param subject [Game_MpActor] The character.
    # @param why [String] Why the owner gave no result, for the log.
    # @yield The game's own minigame.
    # @return [Integer] The skill the result invokes.
    def self.fallback(kind, subject, why)
      id = kind == "poker" ? CAO::Poker::BATTLE_SKILL[CAO::Poker::Hand.new.final] : yield
      MGQ_MpBattlesSync.log("played #{NAMES[kind]} for #{MGQ_MpBattlesSync.named(subject)} here: #{why}; skill #{id}")
      id
    end

    # As the owner, plays the minigame the game running the battle asks for of one of this game's
    # own characters, and sends the result back; the other players' games only log it. A minigame
    # that fails sends 0, which the running game replaces with a result of its own.
    #
    # @param scene [Scene_Battle] The battle.
    # @param subject [Game_Battler, nil] The character who plays.
    # @param kind [String] "slot" or "poker".
    def self.play_own(scene, subject, kind)
      name = KINDS.key(kind)
      unless name && subject && subject.actor? && !subject.is_a?(Game_MpActor)
        return MGQ_MpBattlesSync.log("#{subject ? MGQ_MpBattlesSync.named(subject) : 'a character'} plays #{NAMES[kind] || kind.to_s[0, 40]} on its owner's game")
      end

      id = 0
      earlier = MGQ_MpGame.get(scene, :subject)
      begin
        MGQ_MpGame.set(scene, :subject, subject)
        id = scene.send(name)
        MGQ_MpBattlesSync.log("played #{NAMES[kind]} for #{MGQ_MpBattlesSync.named(subject)}: skill #{id}")
      rescue => e
        MGQ_MpBattlesSync.log("playing #{NAMES[kind]} for #{MGQ_MpBattlesSync.named(subject)} failed: #{e.class}: #{e.message}")
      ensure
        MGQ_MpGame.set(scene, :subject, earlier)
        Channel.post(KIND, Wire.write([id.is_a?(Integer) ? id : 0]))
      end
    end
  end

  # Keeps the battle's target windows on the battlers that are left. In a co-op battle another
  # player's action or the host's stream takes an enemy, or ends the battle, while the player picks a
  # target; the game's window would then answer confirm with a battler that is gone and stop the
  # game.
  module Targets
    # The target windows by the scene's field, each with the battlers it lists.
    WINDOWS = { :enemy_window => lambda { $game_troop.alive_members }, :actor_window => lambda { $game_party.battle_members } }

    # What each open target window was last seen to list, by the scene's field.
    @shown = {}

    # Draws an open target window anew once the battlers it lists changed, its cursor kept on the
    # battler it pointed at or moved onto the nearest one left, and closes one that lists nobody.
    #
    # @param scene [Scene_Battle] The battle.
    def self.keep(scene)
      WINDOWS.each do |field, members|
        window = MGQ_MpGame.get(scene, field)
        next @shown.delete(field) unless window && window.active

        now = members.call
        before = @shown[field]
        @shown[field] = now.dup
        next if before.nil? || (before.size == now.size && before.zip(now).all? { |one, other| one.equal?(other) })

        follow(window, field, before[window.index], now)
      end
    rescue => e
      MGQ_MpBattlesSync.log_once([:targets, e.class.name], "keeping the target windows on the battlers left failed: #{e.class}: #{e.message}")
    end

    # Puts a target window on the battlers that are left.
    #
    # @param window [Window_Selectable] The target window.
    # @param field [Symbol] The scene's field, see WINDOWS.
    # @param pointed [Game_Battler, nil] The battler its cursor pointed at.
    # @param now [Array<Game_Battler>] The battlers it lists now.
    def self.follow(window, field, pointed, now)
      kind = field == :enemy_window ? "enemy" : "ally"
      if now.empty?
        window.deactivate
        window.hide
        @shown.delete(field)
        return MGQ_MpBattlesSync.log("closed the #{kind} target window: no #{kind} is left to pick")
      end

      index = now.index { |battler| battler.equal?(pointed) } || [window.index, now.size - 1].min
      window.refresh
      window.select(index)
      MGQ_MpBattlesSync.log("drew the #{kind} target window anew: #{now.size} left, the cursor on #{index + 1}#{now.include?(pointed) ? '' : ', as the one it pointed at is gone'}")
    end
  end

  # The steps of a live battle that differ between host and guest.
  module Live
    # What starts the waiting box's names line while the host waits for the players' commands.
    STILL_CHOOSING = "Still choosing: "

    # What starts the waiting box's names line while the host waits for the guests' battles to be
    # ready.
    NOT_READY = "Not ready: "

    # The message the host tells its guests whom it still waits for with: their seats, joined by
    # commas, "" for nobody.
    WAITING_KIND = "waiting"

    # The game's message_skip_mode of the Instant skip, which passes a message at once while the
    # skip is held.
    INSTANT_SKIP = 3

    # What the crash guard's dialog names as stopped, by how leaving the live battle ended (see
    # forfeit).
    RESCUED = { :left => "the battle, which you left while the others fight on",
                :lost => "the battle, which you left and which counts as lost for you alone",
                :forfeited => "the duel, which you forfeited" }

    # The live battle this player left and how (see forfeit), [battle, outcome], so leaving it is
    # never posted twice; nil before the first.
    @forfeited = nil

    # Frames a battle message waits before the window's message_pause_input counts, as the game's
    # own message pause waits that long before it reads the buttons.
    SKIP_WAIT_FRAMES = 10

    # As host, waits as Waiting.wait_for does, the box naming the players still waited for, and
    # tells the guests those players as they change, so their own boxes name them too (see
    # host_waits_for). Once the wait is answered the guests hear that nobody is waited for.
    #
    # @param scene [Scene_Battle] The battle.
    # @param text [String] What the game waits for.
    # @param prefix [String] What starts the names line, such as STILL_CHOOSING.
    # @param seats [Proc] Returns the Array<Integer> of the seats still waited for.
    # @param back [Boolean] Whether Cancel goes back to the host's own commands, see Waiting.choice.
    # @yieldreturn [Object, nil] The answer, nil to wait on.
    # @return [Object, Symbol] The answer, an ending of Channel.ending, :left or :back.
    def self.wait_telling(scene, text, prefix, seats, back = false)
      answer = Waiting.wait_for(scene, text, lambda { seats.call.map { |seat| MGQ_MpBattlesSync.seat_name(seat) } }, prefix, back) do
        tell_waiting(seats.call)
        yield
      end
      tell_waiting([]) unless answer.is_a?(Symbol)
      answer
    end

    # As host of a battle over the world's room, tells the guests whom the host still waits for,
    # when that changed since the last telling, so a guest whose turn waits on the others knows why.
    #
    # @param seats [Array<Integer>] The seats still waited for, none once the wait is answered.
    def self.tell_waiting(seats)
      return unless MGQ_MpBattlesSync.world?

      body = phase("tell", "seats" => seats)
      Channel.post(WAITING_KIND, body) if body
    end

    # Asks the DLL's session a step of the host's waits for its guests.
    #
    # @param op [String] The step, such as "tell".
    # @param fields [Hash] What the step needs.
    # @return [Object, nil] What it answers, nil while the DLL does not answer.
    def self.phase(op, fields = {})
      MGQ_Multiplayer::Bridge.call(PHASE_TOPIC, { "op" => op }.merge(fields))
    end

    # As guest, names the players the host still waits for, as the host last told (see
    # tell_waiting), the player themself left out: what their own waiting box names while the
    # host's stream stalls. Nobody without a live battle.
    #
    # @return [Array<String>] Their names, see MGQ_MpBattlesSync.seat_name.
    def self.host_waits_for
      return [] unless MGQ_MpBattlesSync.world?

      Channel.poll
      waiting = phase("host_waiting") || {}
      Array(waiting["taken"]).each do |seats|
        MGQ_MpBattlesSync.log("the host still waits for #{seats.empty? ? 'nobody' : seats.map { |seat| MGQ_MpBattlesSync.who(seat) }.join(', ')}")
      end
      (Array(waiting["seats"]) - [MGQ_MpBattlesSync.own_seat]).map { |seat| MGQ_MpBattlesSync.seat_name(seat) }
    end

    # Hands a change of the party's gold or items made for another player's character in a co-op
    # battle to its owner's bag, which the owner's game changes as the stream tells it (see
    # Playback.bag); this game's party keeps its own. The gold the owner sent this turn follows the
    # change. A change for an owner no longer in the battle is dropped.
    #
    # @param owner [Game_MpActor] The character whose owner's bag it is.
    # @param what [RPG::BaseItem, String, nil] The item, or "gold".
    # @param amount [Integer] The change, below 0 for a loss.
    # @return [nil] Always.
    def self.to_owner(owner, what, amount)
      return nil if what.nil? || amount == 0

      seat = owner.mp_seat
      if MGQ_MpActors.owner_pays?(owner) && Recorder.active?
        Recorder.event("bag", owner, what, amount)
        MGQ_MpActors.change_held_gold(seat, amount) if what == "gold"
      else
        MGQ_MpBattlesSync.log_once([:bag_dropped, MGQ_MpBattlesSync.battle_id, seat],
                                   "dropped the changes of #{owner.owner}'s gold and items for #{MGQ_MpBattlesSync.named(owner)}: #{owner.owner} is not in the battle")
      end
      nil
    end

    # Forgets whom the host told it waits for, as a battle begins, so an earlier battle's word
    # never names anyone.
    def self.forget_waiting
      phase("forget")
    end

    # Moves a battle message on by itself after MESSAGE_FRAMES, at a button, or at once while the
    # message skip is held, so neither player holds the battle up for the other.
    #
    # Returns without the pause and without Input.update while the skip is held, as the game's
    # own message pause does.
    #
    # @param window [Window_Message] The message window.
    def self.pass_message(window)
      return if skip_held?(window)

      window.pause = true
      frames = 0
      begin
        until frames >= MESSAGE_FRAMES || skip_held?(window) || pause_input?(window, frames)
          Fiber.yield
          frames += 1
        end
      rescue FiberError
        MGQ_MpBattlesSync.log_once(:message_fiber, "could not hold a battle message: the message window runs outside a fiber, so it moves on at once")
      end
      Input.update
      window.pause = false
    rescue => e
      MGQ_MpBattlesSync.log_once([:message_pause, e.class.name], "could not hold a battle message, it moves on: #{e.class}: #{e.message}")
      window.pause = false
    end

    # Names the Mod Framework's game hotkey of the game's message skip.
    #
    # @return [Symbol] MGQ_MpCoopEvents::SKIP_HOTKEY, :game_skip_messages without coop_events.rbx.
    def self.skip_hotkey
      defined?(MGQ_MpCoopEvents::SKIP_HOTKEY) ? MGQ_MpCoopEvents::SKIP_HOTKEY : :game_skip_messages
    end

    # Reports whether the held message skip passes a battle message at once: always, but during
    # the victory's results only when the game's Skip Battle Results setting is Instant, as the
    # window's message_skip_mode tells.
    #
    # @param window [Window_Message] The message window.
    # @return [Boolean] Whether it does.
    def self.skip_held?(window)
      return false unless Mod_Framework::Hotkeys.held?(skip_hotkey)

      !window.respond_to?(:message_skip_mode) || window.message_skip_mode >= INSTANT_SKIP
    end

    # Reports whether the player's buttons move a battle message on: cancel or confirm at once, and
    # from SKIP_WAIT_FRAMES on whatever the window's message_pause_input reads, such as the held
    # skip in the Slow and Fast result skips or a press of it under No Skip.
    #
    # @param window [Window_Message] The message window.
    # @param frames [Integer] The frames the message waited so far.
    # @return [Boolean] Whether they do.
    def self.pause_input?(window, frames)
      return true if Input.trigger?(:B) || Input.trigger?(:C)

      frames >= SKIP_WAIT_FRAMES && window.respond_to?(:message_pause_input) && window.message_pause_input ? true : false
    end

    # The host waits for the guest's battle, then streams its own. A host who became another
    # battle's guest meanwhile starts as a guest.
    #
    # @param scene [Scene_Battle] The battle.
    # @return [Boolean] Whether the battle starts as the host's, false when it ended early or
    #   started as a guest's.
    def self.host_start(scene)
      formed = MGQ_MpBattlesSync.mode.host_start(scene)
      if formed == :own
        MGQ_MpBattlesSync.log("nobody joined: the battle is the host's own, not live")
        return true
      end
      if formed == :guest
        MGQ_MpBattlesSync.log("the host became a guest of #{MGQ_MpBattlesSync.player}'s battle, which it plays back")
        guest_start(scene)
        return false
      end
      return end_early(scene, formed) if formed.is_a?(Symbol)

      MGQ_MpBattlesSync.show_everything
      Channel.post("ready", MGQ_MpBattlesSync.names)
      phase("ready_reset")
      forget_waiting
      MGQ_MpBattlesSync.log("host's battle built, waiting for #{guests_text} to be ready")
      ready = wait_telling(scene, Waiting::WAITING_FOR % MGQ_MpBattlesSync.player, NOT_READY, lambda { not_ready }) { all_ready? }
      return end_early(scene, ready) if ready.is_a?(Symbol)

      MGQ_MpBattlesSync.log("every guest is ready, the host's battle starts and streams")
      Recorder.start
      true
    end

    # Takes the guests' word that their battle is ready, as the DLL's session counts them: the one
    # guest's in a PvP battle, every guest's still in a co-op battle or a team duel. host_start
    # empties the guests ready before each wait.
    #
    # @return [Boolean, nil] true once every guest is ready, nil while one is not.
    def self.all_ready?
      Channel.poll
      ready = phase("ready")
      ready && ready["all"] ? true : nil
    end

    # Lists the guests still in the battle whose battle is not ready yet, see all_ready?.
    #
    # @return [Array<Integer>] Their seats.
    def self.not_ready
      Array(phase("not_ready"))
    end

    # The guest waits for the host's battle, then plays its start.
    #
    # @param scene [Scene_Battle] The battle.
    def self.guest_start(scene)
      Playback.reset
      clear_translation_log(scene)
      MGQ_MpBattlers.start_guest
      joined = MGQ_MpBattlesSync.mode.guest_start(scene)
      return end_early(scene, joined) if joined.is_a?(Symbol)

      Channel.post("ready")
      forget_waiting
      MGQ_MpBattlesSync.log("guest's battle built, waiting for #{MGQ_MpBattlesSync.player}'s battle to be ready")
      names = Waiting.wait_for(scene, Waiting::WAITING_FOR % MGQ_MpBattlesSync.player, lambda { host_waits_for }, NOT_READY) { Channel.take("ready") }
      return end_early(scene, names) if names.is_a?(Symbol)

      Names.setup(names)
      MGQ_MpBattlesSync.log("#{MGQ_MpBattlesSync.player}'s battle is ready, playing its start")
      play_until_commands(scene)
    end

    # Starts the battle log of the newer translation's Log command anew.
    #
    # Its own battle_start and turn_start clear it, which the guest leaves out, so it would keep
    # every earlier battle's lines.
    #
    # @param scene [Scene_Battle] The battle.
    def self.clear_translation_log(scene)
      log = MGQ_MpGame.get(scene, :log_window)
      log.ctext_clear if log && log.respond_to?(:ctext_clear)
    end

    # The guest sends its commands and plays the host's turn.
    #
    # @param scene [Scene_Battle] The battle.
    def self.guest_turn(scene)
      MGQ_MpGame.get(scene, :party_command_window).close
      MGQ_MpGame.get(scene, :actor_command_window).close
      MGQ_MpGame.get(scene, :status_window).unselect
      MGQ_MpGame.get(scene, :info_viewport).visible = false
      clear_translation_log(scene)
      commands = Commands.build
      MGQ_MpBattlesSync.log("turn #{MGQ_MpBattlesSync.turn + 1}: sending the commands #{Commands.built}")
      Channel.post("commands", commands)
      play_until_commands(scene)
    end

    # The guest plays the host's stream, then lets its player choose, choose again when a command
    # of theirs lost its target, or ends the battle as the host's ended.
    #
    # @param scene [Scene_Battle] The battle.
    def self.play_until_commands(scene)
      event = Playback.run(scene)
      return end_early(scene, event[0]) if event && event[0].is_a?(Symbol)
      if event && event[0] == "choose_again"
        MGQ_MpBattlesSync.log("the host sends this player back to choose again: a command lost its target to a swap")
        return choose_again(scene)
      end
      if event
        take_defeat_scene(event) if MGQ_MpBattlesSync.same_side?
        return guest_end(event[1], scene)
      end

      # The guest's own battle never reaches the turn's end, and a command phase started in the
      # middle of one keeps the last turn's actions and skips every command.
      BattleManager.turn_end
      Playback.take_encounter
      scene.start_party_command_selection
    end

    # Reads how the host's battle began, which the guest's start shows and its first command phase
    # follows.
    #
    # @return [Array<Boolean>] Whether the party struck first, and whether it was surprised.
    def self.encounter
      [MGQ_MpGame.get(BattleManager, :preemptive) ? true : false, MGQ_MpGame.get(BattleManager, :surprise) ? true : false]
    rescue => e
      MGQ_MpBattlesSync.log_once(:encounter, "could not read how the battle began: #{e.class}: #{e.message}")
      [false, false]
    end

    # Logs how the host's battle began.
    #
    # @param preemptive [Boolean] Whether the party struck first.
    # @param surprise [Boolean] Whether the party was surprised.
    def self.log_encounter(preemptive, surprise)
      began = preemptive ? "with the party striking first" : surprise ? "with the party surprised" : "without a first strike"
      MGQ_MpBattlesSync.log("the host's battle began #{began}")
    end

    # Takes the defeat scene the host's battle chose and its enemy, picking an enemy's scene here
    # when the host's is unknown to this game and a random enemy here when the host names none.
    #
    # The game picks the scene at the battle's start and with each enemy's action, both of which the
    # guest's battle leaves out, and a defeat without a scene raises.
    #
    # @param event [Array] The "end" event: its kind, how the battle ended, the scene's common event
    #   and its enemy.
    def self.take_defeat_scene(event)
      scene_id, enemy_id = event[2], event[3]
      unless defeat_scene?(scene_id)
        MGQ_MpBattlesSync.log("the host's defeat scene #{scene_id.inspect[0, 40]} is unknown here, picking one of an enemy here")
        return pick_defeat_scene(false)
      end
      unless enemy_id.is_a?(Integer)
        enemy = $game_troop.members.sample
        MGQ_MpBattlesSync.log("the host's defeat scene names no enemy (#{enemy_id.inspect[0, 40]}), took #{enemy ? MGQ_MpBattlesSync.named(enemy) : 'none'}")
        enemy_id = enemy && enemy.id
      end
      MGQ_MpBattlesSync.log("defeat scene: common event #{scene_id}, enemy #{enemy_id.inspect}")
      $game_temp.lose_event_id = scene_id
      $game_temp.lose_event_enemy_id = enemy_id
    end

    # Sets the defeat scene of a battle this game did not pick one for: the one it has, when kept
    # and known to this game, else one of a random enemy of the troop whose scene this game knows,
    # else of any enemy, as the game picks one at the battle's start.
    #
    # A guest's own scene is nil or a former battle's, since its battle never ran the game's picks.
    #
    # @param keep_own [Boolean] Whether a scene this game already set stays, as on the host.
    # @return [Boolean] Whether a scene this game knows is set.
    def self.pick_defeat_scene(keep_own)
      return false unless $game_temp.respond_to?(:lose_event_id)
      return true if keep_own && defeat_scene?($game_temp.lose_event_id)

      enemies = $game_troop.members.select { |enemy| enemy.respond_to?(:lose_event_id) }
      enemy = enemies.select { |member| defeat_scene?(member.lose_event_id) }.sample || enemies.sample
      unless enemy
        MGQ_MpBattlesSync.log("no defeat scene: no enemy is left to pick one")
        return false
      end

      $game_temp.lose_event_id = enemy.lose_event_id
      $game_temp.lose_event_enemy_id = enemy.id
      MGQ_MpBattlesSync.log("picked the defeat scene of #{MGQ_MpBattlesSync.named(enemy)}: common event #{enemy.lose_event_id.inspect[0, 40]}")
      defeat_scene?(enemy.lose_event_id)
    rescue => e
      MGQ_MpBattlesSync.log_once(:pick_defeat_scene, "picking a defeat scene failed: #{e.class}: #{e.message}")
      false
    end

    # Reports whether a defeat scene is a common event this game has.
    #
    # @param scene_id [Object] The scene's common event id, as a peer or the game set it.
    # @return [Boolean] Whether it is.
    def self.defeat_scene?(scene_id)
      scene_id.is_a?(Integer) && scene_id > 0 && scene_id < $data_common_events.size && $data_common_events[scene_id] ? true : false
    end

    # Ends the guest's battle the way the host's ended, as the DLL decides: as it ended in a co-op
    # battle and on the host's side of a team duel, else seen from the other side.
    #
    # @param result [String] How the host's battle ended.
    # @param scene [Scene_Battle] The battle.
    def self.guest_end(result, scene)
      verdict = MGQ_Multiplayer::Bridge.call(END_TOPIC, "of" => "guest", "result" => result.to_s, "side" => MGQ_MpBattlesSync.same_side? ? true : false)
      return unless verdict.is_a?(Hash)

      MGQ_MpBattlesSync.log(verdict["first"])
      # When the co-op host got away, the guest fights on alone. In a team duel the host gave up or
      # left, and with them the game that computes the duel.
      return MGQ_MpBattlesSync.end_with(verdict) unless verdict["process"] == "take_over"
      return if MGQ_MpBattlesSync.mode.take_over(scene)

      MGQ_MpBattlesSync.end_with(verdict["otherwise"])
    end

    # The host waits for the guests' commands and gives them to their characters. The wait ends as
    # won once every enemy fell meanwhile, as a Raid World's pools kill them; Cancel goes back to the
    # host's own commands (see go_back).
    #
    # @param scene [Scene_Battle] The battle.
    # @return [Boolean] Whether the turn goes on.
    def self.host_commands(scene)
      return host_guests_commands(scene) if MGQ_MpBattlesSync.several?

      commands = Waiting.wait_for(scene, "Waiting for #{MGQ_MpBattlesSync.player}'s commands...", nil, Waiting::WAITING_PREFIX, true) do
        $game_troop.all_dead? ? :won : Channel.take("commands")
      end
      return go_back(scene) if commands == :back
      return end_early(scene, commands) if commands.is_a?(Symbol)

      Commands.apply(commands)
      MGQ_MpBattlesSync.mode.share_order
      true
    end

    # As host, opens a command phase the first time the game shows the party's commands after a
    # turn: settles who fights on, which re-forms the party, only here. The game shows them again
    # within the same phase after a swap, a menu or choosing again, when the players' commands
    # already count places of the party as it stands.
    #
    # @param scene [Scene_Battle] The battle.
    def self.open_phase(scene)
      return unless phase("open")

      # The gold the players sent counts until here, through the turn's end skills and forced actions.
      MGQ_MpActors.forget_gold
      MGQ_MpBattlesSync.log("command phase of turn #{MGQ_MpBattlesSync.turn + 1} opened, #{guests_text} in")
      MGQ_MpBattlesSync.mode.settle(scene)
      # Everyone chooses now, the host too, which a guest done choosing sees while its turn waits.
      tell_waiting(MGQ_MpBattlesSync.guests_in + [MGQ_MpBattlesSync.own_seat])
    end

    # As host, reports whether the battle ended while the turn waited to start, such as by an
    # ending its wait for commands answered, and logs it; the turn then never starts.
    #
    # @param scene [Scene_Battle] The battle.
    # @return [Boolean] Whether it ended.
    def self.ended_in_wait?(scene)
      return false unless BattleManager.battle_end? || scene.scene_changing?

      MGQ_MpBattlesSync.log("the battle ended before turn #{MGQ_MpBattlesSync.turn + 1} started: the turn is left out")
      true
    end

    # As host, closes the command phase as the turn starts.
    def self.close_phase
      return unless phase("close")

      MGQ_MpBattlesSync.log("command phase closed, turn #{MGQ_MpBattlesSync.turn + 1} starts" +
                            (MGQ_MpBattlesSync.solo? ? ", the computer playing for those who left" : ""))
    end

    # As host, closes a command phase the battle ended in, such as by a forfeit or an escape while
    # the players chose, so the next battle's first phase opens anew. Called as the battle ends and
    # as the live battle finishes, which a reset ends it with.
    def self.end_phase
      @kept_ending = nil
      MGQ_MpBattlesSync.log("command phase of turn #{MGQ_MpBattlesSync.turn + 1} closed: the battle ended in it") if phase("close")
    end

    # Keeps an ending a wait inside an action answered, which watch passes on once the action is
    # done, so no battle ends in the middle of one.
    #
    # @param ending [Symbol] :left, or an ending of Channel.ending.
    def self.keep_ending(ending)
      @kept_ending = ending
    end

    # Names the guests still in the live battle for the log.
    #
    # @return [String] Their seats and names, or who the waits name without a live battle.
    def self.guests_text
      return MGQ_MpBattlesSync.player.to_s unless MGQ_MpBattlesSync.world?

      seats = MGQ_MpBattlesSync.guests_in
      seats.empty? ? "no guests" : seats.map { |seat| MGQ_MpBattlesSync.who(seat) }.join(", ")
    end

    # The host of a co-op battle or a team duel waits for the commands of every guest still in the
    # battle who has not sent theirs this phase, and gives them to their characters as they come. A
    # guest who left is answered without commands, see MGQ_MpBattles::Mode#left. The players whose
    # commands lost their target to another player's swap choose again. The wait ends as won and
    # goes back on Cancel as in host_commands.
    #
    # @param scene [Scene_Battle] The battle.
    # @return [Boolean] Whether the turn goes on.
    def self.host_guests_commands(scene)
      waiting = Array(phase("unanswered"))
      unless waiting.empty?
        MGQ_MpBattlesSync.log("waiting for the commands of #{waiting.map { |seat| MGQ_MpBattlesSync.who(seat) }.join(', ')}")
      end
      answer = wait_telling(scene, "Waiting for the party's commands...", STILL_CHOOSING, lambda { waiting }, true) do
        next :won if $game_troop.all_dead?

        waiting.dup.each do |seat|
          staying = MGQ_MpBattlesSync.guests_in.include?(seat)
          commands = Channel.take_from("commands", seat)
          next unless commands || !staying

          if commands && staying
            Commands.apply(commands, seat)
          else
            MGQ_MpBattlesSync.log("#{MGQ_MpBattlesSync.who(seat)} left, their characters do nothing this turn" +
                                  (commands ? ", the commands they sent before are left out" : ""))
          end
          phase("answer", "seat" => seat)
          waiting.delete(seat)
        end
        waiting.empty? ? true : nil
      end
      if answer == :back
        # The guests see the host choose again, as with any other player still choosing.
        tell_waiting(waiting + [MGQ_MpBattlesSync.own_seat])
        return go_back(scene)
      end
      return end_early(scene, answer) if answer.is_a?(Symbol)

      lost = MGQ_MpBattlesSync.mode.lost_targets
      return choose_again_for(scene, lost) unless lost.empty?

      MGQ_MpBattlesSync.mode.share_order
      true
    end

    # As host, makes the characters of the players whose commands lost their target new actions, and
    # sends those still in the battle back to choose again, shown the party as it is now. Waits for
    # the guests' new commands; the characters of those who left do nothing.
    #
    # @param scene [Scene_Battle] The battle.
    # @param seats [Array<Integer>] Their world seats, the host's own and those who left included.
    # @return [Boolean] Whether the turn goes on: false while the host chooses again.
    def self.choose_again_for(scene, seats)
      MGQ_MpBattlesSync.mode.choose_again(seats)
      asked = seats & (MGQ_MpBattlesSync.guests_in + [MGQ_MpBattlesSync.own_seat])
      MGQ_MpBattlesSync.log("commands of seats #{seats.join(', ')} lost their target to a swap, choosing again: #{asked.empty? ? 'nobody' : asked.join(', ')}")
      return host_guests_commands(scene) if asked.empty?

      phase("unanswer", "seats" => asked)
      # The guests were told the wait was over as it answered; now they choose again, the host too.
      tell_waiting(asked)
      Recorder.event("choose_again", asked)
      Recorder.flush
      return host_guests_commands(scene) unless asked.include?(MGQ_MpBattlesSync.own_seat)

      choose_again(scene)
      false
    end

    # Sends the player back to choose their commands again, once a character one of them was for
    # was swapped out. Only their own characters' commands start anew, the command phase going on,
    # so neither the enemies nor the other players' characters choose again.
    #
    # @param scene [Scene_Battle] The battle.
    def self.choose_again(scene)
      MGQ_MpChat.system("A character you chose a command for left the Frontline. Choose your commands again.")
      restart_commands(scene)
    end

    # As host, goes back from the wait for the guests' commands to the host's own, as Cancel goes
    # back in the game's own command phase. The guests' commands that came stay with their
    # characters.
    #
    # @param scene [Scene_Battle] The battle.
    # @return [Boolean] false, since the turn waits for the host's commands.
    def self.go_back(scene)
      MGQ_MpBattlesSync.log("the host goes back to choose their commands again, the guests' commands that came kept")
      restart_commands(scene)
      false
    end

    # Starts the commands of the player's own characters anew in the command phase going on.
    #
    # @param scene [Scene_Battle] The battle.
    def self.restart_commands(scene)
      $game_party.battle_members.each { |actor| actor.make_actions unless actor.is_a?(Game_MpActor) }
      BattleManager.clear_actor
      scene.start_party_command_selection
    end

    # Ends the battle when it ended early while this game is not waiting for the friend, such as
    # while its player chooses commands, or in a wait inside an action (see keep_ending). Called by
    # the battle's every frame.
    #
    # @param scene [Scene_Battle] The battle.
    def self.watch(scene)
      return if MGQ_MpBattlesSync.solo? || scene.scene_changing? || BattleManager.battle_end?

      ending = @kept_ending || Channel.ending
      @kept_ending = nil
      end_early(scene, ending) if ending
    end

    # Ends the battle before its course did, as the DLL decides.
    #
    # @param scene [Scene_Battle] The battle.
    # @param reason [Symbol] :left when this player left, :won when the enemies fell during the
    #   host's wait for commands, or an ending of Channel.ending.
    # @return [Boolean] true when the battle goes on, with the computer (see
    #   MGQ_MpBattlesSync.friend_gone) or as the game holds its victory back.
    def self.end_early(scene, reason)
      # On the host's side of a team duel, the host's forfeit is the side's.
      verdict = MGQ_Multiplayer::Bridge.call(END_TOPIC, "of" => "early", "reason" => reason.to_s, "side" => MGQ_MpBattlesSync.same_side? ? true : false) || {}
      MGQ_MpBattlesSync.log("the live battle ends early in turn #{MGQ_MpBattlesSync.turn}: #{verdict['reason'] || reason}")
      case verdict["process"]
      when "win" then return win(scene)
      when "forfeit" then forfeit(scene)
      when "gone", nil then return MGQ_MpBattlesSync.friend_gone(scene)
      else
        missed = reason == :broken && MGQ_MpBattlesSync.take_missed
        if missed
          Departures.say(missed)
          BattleManager.process_abort
        else
          MGQ_MpBattlesSync.end_with(verdict)
        end
      end
      false
    end

    # As host, wins the battle whose enemies all fell while it waited for the players' commands,
    # once their collapse played, as the game judges after an action.
    #
    # The game holds its judgement back while one of its own battle actions is still due, and the
    # turn must then start so the battle reaches it instead of standing still.
    #
    # @param scene [Scene_Battle] The battle.
    # @return [Boolean] Whether the battle goes on: true when the game held its judgement back.
    def self.win(scene)
      scene.wait_for_effect if scene.respond_to?(:wait_for_effect)
      BattleManager.judge_win_loss
      return false if BattleManager.battle_end? || scene.scene_changing?

      MGQ_MpBattlesSync.log("the game holds the victory back, the turn starts on the fallen enemies")
      true
    end

    # Leaves a live battle at once: a PvP battle is lost, without the chance of failing; a co-op
    # player leaves the battle, which the others fight on, and loses one the game says cannot be fled
    # (see leaving_loses?) with a defeat scene of its enemies, or leaves it as an escape when none of
    # them has one this game knows.
    #
    # @param scene [Scene_Battle] The battle.
    # @return [Symbol] How it ended: :left (the others fight on), :lost (left and lost for this
    #   player alone) or :forfeited.
    def self.forfeit(scene)
      lost = leaving_loses?
      # A battle whose screen failed as it started has no viewport, and one under a screen it opened
      # has it disposed.
      viewport = MGQ_MpGame.get(scene, :info_viewport)
      viewport.visible = false if viewport && !::Mod_Framework::UI.freed?(viewport)
      # A team duel's guest leaves it, and another player of their side takes their characters over.
      kind = MGQ_MpBattlesSync.coop? || (MGQ_MpBattlesSync.team? && MGQ_MpBattlesSync.guest?) ? "leave" : "forfeit"
      outcome = kind == "leave" ? "the others fight on#{lost ? ', it counts as lost here' : ''}" : "the battle is lost"
      MGQ_MpBattlesSync.log("this player leaves the live battle in turn #{MGQ_MpBattlesSync.turn}: #{outcome}")
      @forfeited = [scene, kind == "leave" ? :left : :forfeited]
      Channel.post(kind)
      if lost && lose_alone
        @forfeited[1] = :lost
        BattleManager.process_defeat
        return :lost
      end

      BattleManager.process_abort
      @forfeited[1]
    end

    # Readies a defeat of this game's alone as a co-op player leaves a battle that cannot be fled:
    # the guests fight on, so the stream ends as an abort for them, and a defeat scene this game
    # knows is picked.
    #
    # @return [Boolean] Whether the defeat can play; false to leave as an escape, as no enemy of the
    #   battle has a defeat scene here.
    def self.lose_alone
      if Recorder.active?
        Recorder.event("end", "process_abort", $game_temp.lose_event_id, $game_temp.lose_event_enemy_id)
        Recorder.finish(1)
      end
      return true if pick_defeat_scene(!MGQ_MpBattlesSync.guest?)

      MGQ_MpBattlesSync.log("no enemy of the battle has a defeat scene here: the player leaves it as an escape")
      false
    end

    # Leaves the live battle the Mod Framework's crash guard rescues this player from as fleeing it
    # does, see forfeit; the guard's dialog names how it ended. A battle this player left already is
    # not left again, and an end the game had begun is the guard's to finish, where a co-op guest's
    # escape that got away tells the others still.
    #
    # @param rescued [Mod_Framework::CrashGuard::Rescue] The rescue, of the battle.
    def self.rescued(rescued)
      battle = rescued.battle
      return unless battle && MGQ_MpBattlesSync.live?

      if @forfeited && @forfeited[0].equal?(battle)
        MGQ_MpBattlesSync.log("the crash guard rescues this player after they left the live battle, which stays left")
        return rescued.outcome = RESCUED[@forfeited[1]]
      end
      if rescued.ending
        MGQ_MpBattlesSync.log("the battle's #{rescued.ending} was under way, which the crash guard finishes")
        got_away if rescued.ending == :abort
        return
      end

      MGQ_MpBattlesSync.log("the crash guard ends the live battle for this player as fleeing it does")
      rescued.outcome = RESCUED[forfeit(battle)]
    end

    # Reports whether leaving the live battle now loses it for the player though the others fight
    # on, see forfeit: a co-op battle that cannot be fled by the Mod Framework's rule of fleeing
    # (CrashGuard.fleeable?: the game's Escape command, which counts a bound party and a challenge,
    # and a party that has not fallen); with a framework that has no crash guard, by the game's
    # Escape command alone.
    #
    # @remarks Ended by an abort, the game counts it as an escape, which a story event that forbids
    #   escaping has no branch for, so the story would play on as if the battle was won.
    # @return [Boolean] Whether it does.
    def self.leaving_loses?
      return false unless MGQ_MpBattlesSync.coop?

      guarded = defined?(::Mod_Framework::CrashGuard) && ::Mod_Framework::CrashGuard.respond_to?(:fleeable?)
      !(guarded ? ::Mod_Framework::CrashGuard.fleeable? : BattleManager.can_escape?)
    end

    # Reports whether Escape leaves the live battle at once: in a PvP battle. In a co-op battle each
    # player tries to escape as in any battle, and one who got away leaves it (see escaped).
    #
    # @return [Boolean] Whether it does.
    def self.escape_leaves?
      MGQ_MpBattlesSync.live? && !MGQ_MpBattlesSync.coop?
    end

    # Tells the host that a co-op guest got away, so the others fight on without them. The host's
    # getting away reaches the guests as its battle's end. Called after an escape.
    #
    # @param scene [Scene_Battle] The battle.
    def self.escaped(scene)
      return unless MGQ_MpBattlesSync.live?

      away = scene.scene_changing?
      MGQ_MpBattlesSync.log("tried to escape as #{MGQ_MpBattlesSync.role} in turn #{MGQ_MpBattlesSync.turn}: #{away ? 'got away' : 'failed'}")
      got_away if away
    end

    # Tells the host that this co-op guest got away, so the others fight on without them.
    def self.got_away
      Channel.post("leave") if MGQ_MpBattlesSync.coop? && MGQ_MpBattlesSync.guest?
    end
  end
end
