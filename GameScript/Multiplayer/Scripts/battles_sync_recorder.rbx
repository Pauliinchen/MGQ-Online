#----------------------------------------------------------------
#  battles_sync_recorder.rbx
#
#  Changelog:
#      Paulinchen  2026-11-13: Recorded what a call does in place of the call when it names a character outside the battle, which the guest's own call would read as none
#      Paulinchen  2026-11-05: Handed the events and the battlers' values to the DLL as values, which it writes as lines
#      Paulinchen  2026-10-30: Buffered, counted and sent the host's recording through the DLL, which records a battler's values only when they changed
#      Paulinchen  2026-10-23: Deleted the recording on file of the mirror match
#      Paulinchen  2026-10-09: Let the battle's mode act right before each send of the stream
#      Paulinchen  2026-10-07: Logged the recording's start and end and what each turn streamed
#      Paulinchen  2026-10-06: Recorded state turns and barriers with the battlers' values, without maximum HP and MP
#                            - Kept the battle's end to the recording on file
#                            - Let an event recorded in place of what the game does carry values
#                            - Dropped the speaker of a skill's or a defeat's lines
#                            - Wrote the recording into the game folder's Logs folder
#      Paulinchen  2026-10-04: Renamed from mp_battles_sync_recorder.rbx
#      Paulinchen  2026-10-03: Recorded the characters outside the battle that its mode names
#                            - Reached the game's private fields and methods through MGQ_MpGame
#                            - Created
#
#----------------------------------------------------------------

# The host's side of a live battle's stream: what the host's battle shows, recorded as events
# for the guests. It builds on battles_sync.rbx.

module MGQ_MpBattlesSync
  # Everything the host's battle shows, in the order it shows it: battle log lines, popups,
  # messages, pictures, screen effects, sounds, animations, sprite effects and waits, with the
  # battlers' values after every action, streamed to the guests.
  module Recorder
    # The DLL's topic of the recording's buffer (MGQOnline.Game's RecorderBuffer, behind LiveTopics),
    # which keeps the events until they are sent, every 10 frames or once 200 wait, counts them and
    # records a battler's values only when they changed.
    RECORD_TOPIC = "live.record"

    # How the stream names a battler the battle does not know, which the guest reads as none.
    UNKNOWN_REF = "?"

    # Seeds a call's random choices are drawn from.
    SEED_RANGE = 1 << 30

    # Reports whether the battle on screen is recorded.
    #
    # @return [Boolean] Whether the battle is recorded.
    def self.active?
      @active ? true : false
    end

    # Starts recording a battle.
    def self.start
      @active = true
      @command_phase = false
      record("start")
      MGQ_MpBattlesSync.log("recording the battle for the guests' stream")
    rescue => e
      stop_after(e)
    end

    # Ends the recording and sends what is left.
    #
    # @param result [Integer] The game's battle result.
    def self.finish(result)
      return unless active?

      flush
      @active = false
      totals = record("totals")
      MGQ_MpBattlesSync.log("recording finished, battle result #{result.inspect}: #{totals['events'].to_i} events in #{totals['sends_counted'].to_i} sends")
    rescue => e
      stop_after(e)
    end

    # Counts a frame, and streams what the battle showed every 10 frames, as the DLL's
    # tick tells.
    def self.tick
      return unless active?

      send_all(MGQ_Multiplayer::Bridge.call(TICK_TOPIC, "check" => "frame"))
    end

    # Records an event, unless a call that the guest makes itself is running.
    #
    # @param kind [String] What happened.
    # @param fields [Array] Its values, see Wire.encodable?.
    def self.event(kind, *fields)
      return unless active? && !muted?

      send_all(record("event", "values" => Wire.plain([kind] + fields)))
    rescue => e
      stop_after(e)
    end

    # Records the values of every battler that changed since the last time.
    #
    # The next send streams them, every 10 frames, so the guest can tell by the sends
    # waiting how far behind it is.
    #
    # @param full [Boolean] true to record every battler's, which corrects anything the guest
    #   missed; the host does at every command phase.
    def self.values(full = false)
      return unless active? && !muted?

      entries = battlers.map { |battler| [battler.object_id, ref(battler), Wire.plain(value_fields(battler))] }
      send_all(record("values", "battlers" => entries, "full" => full ? true : false))
      time_stop
    rescue => e
      stop_after(e)
    end

    # Records the start of a command phase once, with every battler's values, and sends it at once.
    #
    # With none of its characters able to act, the host's game skips its own commands and waits for
    # the guest's within the same call, so the guest must hear of the phase before.
    def self.command_phase
      return unless active? && !@command_phase

      @command_phase = true
      values(true)
      event("commands")
      flush
      turn = MGQ_MpBattlesSync.turn
      counts = record("counts")
      MGQ_MpBattlesSync.log("streamed #{turn == 0 ? "the battle's start" : "turn #{turn}"}: " \
                            "#{counts['events'].to_i} events in #{counts['sends_counted'].to_i} sends, every battler's values anew")
    rescue => e
      stop_after(e)
    end

    # Ends the command phase, so the next one is recorded. Called as a turn starts.
    def self.turn_started
      @command_phase = false
    end

    # Records how long time stands still and for whom, when it changed.
    #
    # It decides who may act, so the guest needs it to offer only the commands the host will take.
    def self.time_stop
      current = [$game_party.od_turn.to_i, $game_party.od_user]
      return if @time_stop == [current[0], current[1].object_id]

      @time_stop = [current[0], current[1].object_id]
      event("time_stop", *current)
    end

    # Records a call the guest makes itself with its own game's texts, such as the line a character
    # says: the method and its arguments, the action results it reads and the seed its random
    # choices come from. What the call does is left out, and a call with an argument that cannot
    # travel is recorded as what it does instead.
    #
    # @param receiver [String] "log" for the battle log, "scene" for the battle.
    # @param name [String] The method.
    # @param args [Array] Its arguments.
    # @param subject [Game_Battler, nil] Who acts, which a call of the battle reads.
    # @yield The call itself, which the guest makes too.
    # @return [Object] What the block returns.
    def self.call(receiver, name, args, subject = nil)
      return yield unless active? && !muted? && Wire.encodable?(args)
      return outside(name) { yield } unless known?(args + [subject])

      values
      seed = rand(SEED_RANGE)
      event("call", receiver, name.to_s, seed, subject, results_of(args), *args)
      seeded(seed) { muted { yield } }
    end

    # Tells whether the guests' battles know every character among values, see ref.
    #
    # @param values [Array] The values, nested arrays too.
    # @return [Boolean] Whether they do.
    def self.known?(values)
      values.flatten.all? { |value| !value.is_a?(Game_Battler) || ref(value) != UNKNOWN_REF }
    end

    # Records what a call does in place of the call, which names a character outside the battle,
    # such as one of the Backline: the guest's own call would read that character as none. Logs it
    # once per call.
    #
    # @param name [String] The method.
    # @yield The call itself.
    # @return [Object] What the block returns.
    def self.outside(name)
      MGQ_MpBattlesSync.log_once([:outside_call, name.to_s], "recorded what #{name} does in place of the call, which names a character outside the battle")
      yield
    end

    # Records an event and leaves out what the block does, which the guest does its own way.
    #
    # @param kind [String] What happened.
    # @param fields [Array] Its values, see Wire.encodable?.
    # @yield What the game does, which the guest does its own way.
    # @return [Object] What the block returns.
    def self.instead(kind, *fields)
      event(kind, *fields)
      muted { yield }
    end

    # Leaves out every event the block records.
    #
    # @yield What runs unrecorded.
    # @return [Object] What the block returns.
    def self.muted
      @muted = (@muted || 0) + 1
      yield
    ensure
      @muted -= 1
    end

    # Tells whether events are left out.
    #
    # @return [Boolean] Whether a call the guest makes itself is running.
    def self.muted?
      (@muted || 0) > 0
    end

    # Runs the battle's own showing of an animation, which is recorded as one event, so the
    # animation it starts on each target is not recorded a second time.
    #
    # @yield The game's method.
    # @return [Object] What the block returns.
    def self.showing_animation
      @showing_animation = true
      yield
    ensure
      @showing_animation = false
    end

    # Tells whether the battle's own showing of an animation is running.
    #
    # @return [Boolean] Whether it is.
    def self.showing_animation?
      @showing_animation ? true : false
    end

    # Runs a block with the random numbers following a seed, so the guest's call makes the same
    # random choices, then goes on with random numbers the seed does not predict.
    #
    # @param seed [Integer] The seed.
    # @yield What draws the random numbers.
    # @return [Object] What the block returns.
    def self.seeded(seed)
      resume = rand(SEED_RANGE)
      srand(seed)
      yield
    ensure
      srand(resume)
    end

    # Lists the action results of the battlers among a call's arguments, which the battle log reads.
    #
    # @param args [Array] The arguments.
    # @return [Array<Array>] Each battler with its result.
    def self.results_of(args)
      battlers = args.flatten.select { |arg| arg.is_a?(Game_Battler) }.uniq
      battlers.map { |battler| [battler, battler.result] }.select { |_, result| result.is_a?(Game_ActionResult) }
    end

    # Records a sprite effect a battler starts, after the battlers' values, since the guest needs a
    # hit's HP and a defeat's death before it shows the effect.
    #
    # @param battler [Game_Battler] The battler.
    # @param effect [Symbol, nil] The effect, nil for none.
    def self.sprite_effect(battler, effect)
      return unless active? && !muted? && effect

      values
      event("battler.sprite_effect_type", battler, effect)
    end

    # Names a battler by its side and place, "a0" for the party's first, "e0" for the troop's, or as
    # the battle's mode names a character outside the battle.
    #
    # @param battler [Game_Battler] A battler, or the stand-in the game uses for automatic skills.
    # @return [String] The reference, UNKNOWN_REF for a battler the battle does not know.
    def self.ref(battler)
      battler = battler.observer if defined?(Game_Master) && battler.is_a?(Game_Master)
      party = $game_party.battle_members.index(battler)
      return "a#{party}" if party

      troop = $game_troop.members.index(battler)
      troop ? "e#{troop}" : (MGQ_MpBattlesSync.mode.reserve_ref(battler) || UNKNOWN_REF)
    end

    # Sends the kept events, first letting the battle's mode tell the guests what its events may
    # name, see MGQ_MpBattles::Mode#before_send.
    def self.flush
      send_all(record("flush"))
    end

    # Asks the DLL's buffer of the recording a step.
    #
    # @param op [String] The step, such as "event".
    # @param fields [Hash] What it needs.
    # @return [Hash] What it answers, empty while the DLL does not answer.
    def self.record(op, fields = {})
      reply = MGQ_Multiplayer::Bridge.call(RECORD_TOPIC, { "op" => op }.merge(fields))
      reply.is_a?(Hash) ? reply : {}
    end

    # Sends what the DLL's buffer let go, each send after the battle's mode told the guests what
    # its events may name.
    #
    # @param reply [Hash, nil] The buffer's reply, its "sends" in order.
    def self.send_all(reply)
      Array(reply.is_a?(Hash) ? reply["sends"] : nil).each do |send|
        MGQ_MpBattlesSync.mode.before_send
        Channel.post("events", send)
      end
    end

    # Lists the battlers of the battle.
    #
    # @return [Array<Game_Battler>] Every battler of the battle, and the characters outside it the
    #   stream names.
    def self.battlers
      MGQ_MpBattlesSync.party_side + MGQ_MpBattlesSync.troop_side
    end

    # Reads the values the stream carries of a battler.
    #
    # @param battler [Game_Battler] The battler.
    # @return [Array] Its HP, MP and SP, its state ids, the turns each of them has left, its buffs
    #   and its barriers.
    def self.value_fields(battler)
      ids = battler.states.map(&:id).sort
      turns = MGQ_MpGame.get(battler, :state_turns) || {}
      walls = battler.respond_to?(:defence_wall) ? battler.defence_wall.to_i : 0
      [battler.hp, battler.mp, battler.tp.to_i, ids, ids.map { |id| turns[id].to_i },
       Array(MGQ_MpGame.get(battler, :buffs)).map(&:to_i), walls]
    end

    # Stops recording without sending what is left, such as after a reset.
    def self.stop
      left = record("stop")["events"].to_i
      MGQ_MpBattlesSync.log("recording stopped, #{left} events left unsent") if active?
      @active = false
    end

    # Stops recording after an error, which stays in the log, and breaks the live
    # battle off, since the guest sees nothing but the stream.
    #
    # @param error [Exception] The error.
    def self.stop_after(error)
      @active = false
      MGQ_MpBattlesSync.log("recording stopped: #{error.class}: #{error.message}")
      MGQ_MpBattlesSync.break_off("the host's recording stopped")
    end
  end
end
