#----------------------------------------------------------------
#  battles_pvp_backline.rbx
#
#  Changelog:
#      Paulinchen  2026-12-15: Took the hooks that do nothing without an open world out of the game's methods meanwhile
#      Paulinchen  2026-12-14: Named Settings > Mods in the log texts
#      Paulinchen  2026-11-05: Handed the DLL the other side's Frontline as values and had C# write and read the Frontline's message
#                            - Started the other side's Backline with the troop through MGQ_MpBattlers
#      Paulinchen  2026-11-01: Added the option's row through the Mod Framework's options
#      Paulinchen  2026-10-31: Took the group of its row from MGQ_Multiplayer::OPTION_PREFIX
#      Paulinchen  2026-10-30: Left the Frontline's message among the stream's kinds to the battle modes' defaults
#                            - Checked and told the Frontlines through the DLL
#      Paulinchen  2026-10-12: Listed the option among the settings of the Mod Config
#      Paulinchen  2026-10-07: Registered the option through coop.rbx and named characters through battles_sync.rbx
#                            - Logged the Backline's start, both sides' swaps and the commands they take away
#      Paulinchen  2026-10-04: Renamed from mp_battles_pvp_backline.rbx
#      Paulinchen  2026-10-03: Created
#
#----------------------------------------------------------------

# The Backline in a PvP battle: both players swap their Backline in with the battle's Party
# command. A swap is chosen with the round's commands and stands from the round's start, and the
# character swapped in gives no commands that round. It builds on battles_pvp.rbx.
module MGQ_MpBattlesPvp
  # The other side's characters outside its Frontline, the player's own swaps and what they cost,
  # and the option of the player who hosts.
  module Backline
    # The option of the Backline in PvP battles, its key in $game_system.conf.
    OPTION = :mp_pvp_backline

    # The option's value that lets both players swap their Backline in.
    WITH_BACKLINE = 0

    # The option's value that leaves the Backline out.
    FRONTLINE_ONLY = 1

    # The option's values by their name and help in Settings > Mods.
    OPTION_VALUES = {
      WITH_BACKLINE => ["With Backline", "Both players swap their Backline in with the battle's Party command."],
      FRONTLINE_ONLY => ["Frontline Only", "Only the Frontline fights."],
    }

    # The DLL's topic of the Frontlines (MGQOnline.Game's BacklineFront, behind LiveTopics).
    FRONTS_TOPIC = "live.backline"

    # The kind of the message that tells the guest the host's Frontline, inside the host's stream.
    FRONT_MESSAGE = "pvp_front"

    # A reference to a character outside both Frontlines, see MGQ_MpBattlesSync::Recorder.ref.
    RESERVE_REF = /\A([br])(\d{1,4})\z/

    # Reports whether the battles the player hosts and the duels they challenge to have the Backline.
    #
    # @return [Boolean] Whether they do.
    def self.wanted?
      value = $game_system.conf[OPTION] rescue nil
      value.to_i != FRONTLINE_ONLY
    end

    # Adds the option's row to Settings > Mods, with the Backline by default.
    def self.register
      added = Mod_Framework::Options.add(OPTION, "#{MGQ_Multiplayer::OPTION_PREFIX}PvP Backline",
                                         "Whether the PvP battles you host and the duels you challenge to have the Backline.\r\n←/→ Toggle",
                                         OPTION_VALUES, WITH_BACKLINE)
      MGQ_MpBattlesPvp.log(added ? "added the PvP Backline to Settings > Mods" : "no PvP Backline in Settings > Mods, see the Mod Framework's log")
    end

    # Reports whether the running PvP battle has the Backline.
    #
    # @return [Boolean] Whether it does.
    def self.on?
      @all ? true : false
    end

    # Starts the Backline for a PvP battle.
    #
    # @param opponents [Array<Opponent>] Every character of the other side, its Frontline first.
    def self.begin(opponents)
      @all = {}
      opponents.each { |opponent| @all[opponent.id] = opponent }
      @round = nil
      @round_front = nil
      @swapped_in = []
      fronts("begin", "team" => @all.keys, "front" => front_ids)
      MGQ_MpBattlesPvp.log("the Backline is on: the other side brings #{MGQ_MpBattlesSync.named_list(opponents)}; this side's Frontline #{MGQ_MpBattlesSync.named_list($game_party.battle_members)}; " \
                           "this side's Backline #{MGQ_MpBattlesSync.named_list($game_party.bench_members)}")
    end

    # Ends the Backline with its battle.
    def self.finish
      @all = nil
      @round = nil
      @round_front = nil
      @swapped_in = []
      fronts("finish")
    end

    # Asks the DLL's Frontlines (MGQOnline.Game's BacklineFront) a step.
    #
    # @param op [String] The step, such as "take".
    # @param fields [Hash] What it needs.
    # @return [Hash] What it answers, empty while the DLL does not answer.
    def self.fronts(op, fields = {})
      reply = MGQ_Multiplayer::Bridge.call(FRONTS_TOPIC, { "op" => op }.merge(fields))
      reply.is_a?(Hash) ? reply : {}
    end

    # Finds a character of the other side.
    #
    # @param actor_id [Integer] Its actor id.
    # @return [Opponent, nil] The character, nil outside a battle with the Backline.
    def self.opponent(actor_id)
      @all && @all[actor_id]
    end

    # Lists the other side's characters outside its Frontline.
    #
    # @return [Array<Opponent>] The characters, none outside a battle with the Backline.
    def self.reserve
      on? ? @all.values - $game_troop.members : []
    end

    # Lists the player's own characters outside their Frontline.
    #
    # @return [Array<Game_Actor>] The characters, none outside a battle with the Backline.
    def self.own_reserve
      on? ? $game_party.bench_members : []
    end

    # Lists who stands on the player's Frontline.
    #
    # @return [Array<Integer>] Their actor ids, by place.
    def self.front_ids
      $game_party.battle_members.map(&:id)
    end

    # Reads who stood on the player's Frontline when the round's command phase began.
    #
    # The turn count only changes as a turn starts, so the first look of a command phase reads the
    # Frontline before any swap of that round.
    #
    # @return [Array<Integer>] Their actor ids, by place.
    def self.round_front
      turn = $game_troop.turn_count
      if @round != turn
        @round = turn
        @round_front = front_ids
      end
      @round_front
    end

    # Reports whether a character of the player's was swapped in this round, which costs its commands.
    #
    # @param actor [Game_Actor] The character.
    # @return [Boolean] Whether it was.
    def self.swapped_in?(actor)
      return false unless @all

      place = $game_party.battle_members.index(actor)
      !place.nil? && round_front[place] != actor.id
    rescue => e
      MGQ_MpBattlesPvp.log_once(:swapped_in, "swap check failed: #{e.class}: #{e.message}")
      false
    end

    # Logs a swap of the player's own, which changed their Frontline.
    #
    # @param before [Array<Integer>] The actor ids on the Frontline before the swap.
    def self.swapped(before)
      return if front_ids == before

      MGQ_MpBattlesPvp.log("the player swapped in turn #{$game_troop.turn_count + 1}: Frontline now #{MGQ_MpBattlesSync.named_list($game_party.battle_members)}; " \
                           "swapped in, giving no commands this round: #{MGQ_MpBattlesSync.named_list($game_party.battle_members.reject { |actor| round_front.include?(actor.id) })}")
    rescue => e
      MGQ_MpBattlesPvp.log_once(:swapped, "could not log a swap: #{e.class}: #{e.message}")
    end

    # Puts the other side's Frontline in the troop as the other game tells it, once the DLL found it
    # fits the other side's team: as many characters as the troop, each of the team once. A
    # character swapped in loses the actions it had left from an earlier round, and keeps its TP,
    # counters and states, since the Backline got the game's start with the troop (see
    # MGQ_MpBattlers.start_reserve).
    #
    # @param ids [Array<Integer>, nil] The actor ids on the other side's Frontline, by place.
    def self.take_front(ids)
      return unless on? && ids.is_a?(Array)

      current = $game_troop.members
      taken = fronts("take", "ids" => MGQ_MpBattlesSync::Wire.plain(ids), "troop" => current.map(&:id))
      return MGQ_MpBattlesPvp.log(taken["unfit"]) if taken["unfit"]
      return unless taken["front"]

      front = taken["front"].map { |id| @all[id] }
      @swapped_in = front - current
      @swapped_in.each(&:clear_actions)
      MGQ_MpGame.set($game_troop, :enemies, front)
      Opponents.stand(front)
      redraw
      MGQ_MpBattlesPvp.log("the other side's Frontline is now #{MGQ_MpBattlesSync.named_list(front)}; swapped in, without their leftover actions: #{MGQ_MpBattlesSync.named_list(@swapped_in)}")
    rescue => e
      MGQ_MpBattlesPvp.log("taking the other side's Frontline failed: #{e.class}: #{e.message}")
    end

    # Draws the troop's pictures anew, each in its new place.
    def self.redraw
      scene = SceneManager.scene
      return unless scene.is_a?(Scene_Battle)

      spriteset = MGQ_MpGame.get(scene, :spriteset)
      return unless spriteset

      spriteset.dispose_enemies
      spriteset.create_enemies
    end

    # As host, takes away the commands a guest sent for characters swapped in, then tells the guest
    # the host's own Frontline once it changed, before the turn's events. Called once the guest's
    # commands came.
    def self.settle_round
      return unless on?

      unless Array(@swapped_in).empty?
        MGQ_MpBattlesPvp.log("took away the commands the other side sent for #{MGQ_MpBattlesSync.named_list(@swapped_in)}, swapped in this round")
      end
      Array(@swapped_in).each(&:clear_actions)
      @swapped_in = []
      ids = fronts("settle", "front" => front_ids)["front"]
      return unless ids

      MGQ_MpBattlesPvp.log("telling the other side this side's new Frontline: #{MGQ_MpBattlesSync.named_list($game_party.battle_members)}")
      MGQ_MpBattlesSync::Recorder.flush if MGQ_MpBattlesSync::Recorder.active?
      MGQ_MpBattlesSync::Channel.post(FRONT_MESSAGE, MGQ_MpBattlesSync::Wire.write([ids]))
    rescue => e
      MGQ_MpBattlesPvp.log("telling the Frontline failed: #{e.class}: #{e.message}")
    end

    # Lists whom a skill or item of the other side reaches on its own side, with its characters
    # outside the Frontline where the game reaches the player's.
    #
    # @param item [RPG::UsableItem, nil] The skill or item.
    # @param members [Array<Game_Battler>] The troop's members.
    # @return [Array<Game_Battler>] Whom it reaches.
    def self.troop_targets(item, members)
      return members unless on? && item
      return members + reserve if item.respond_to?(:include_bench?) && item.include_bench?
      return reserve if item.respond_to?(:bench_only?) && item.bench_only?

      members
    end

    # Installs the hooks on methods the game's plugins may define anew. Called once the first scene starts.
    def self.install
      return if @installed

      @installed = true
      MGQ_MpHooks.around(Game_Actor, :inputable?, "battles_pvp_backline", :world => true, :lend => true) do |actor, _args, original|
        original.call && !MGQ_MpBattlesPvp::Backline.swapped_in?(actor)
      end
      MGQ_MpHooks.around(Game_Actor, :make_actions, "battles_pvp_backline", :world => true) do |actor, _args, original|
        result = original.call
        actor.clear_actions if MGQ_MpBattlesPvp::Backline.swapped_in?(actor)
        result
      end
      # The round's Frontline must be read before the first swap changes it.
      MGQ_MpHooks.around(Scene_Battle, :bench_member_ok, "battles_pvp_backline", :world => true) do |_scene, _args, original|
        next original.call unless MGQ_MpBattlesPvp::Backline.on?

        MGQ_MpBattlesPvp::Backline.round_front
        before = MGQ_MpBattlesPvp::Backline.front_ids
        result = original.call
        MGQ_MpBattlesPvp::Backline.swapped(before)
        result
      end
      MGQ_MpHooks.around(Game_Troop, :item_target_members, "battles_pvp_backline", :world => true, :lend => true) do |_troop, args, original|
        MGQ_MpBattlesPvp::Backline.troop_targets(args[0], original.call)
      end
      MGQ_MpHooks.after(Game_Troop, :on_battle_start, "battles_pvp_backline", :world => true) do
        MGQ_MpBattlers.start_reserve(MGQ_MpBattlesPvp::Backline.reserve) if MGQ_MpBattlesPvp::Backline.on?
      end
    rescue => e
      MGQ_MpBattlesPvp.log("Backline hooks FAILED: #{e.class}: #{e.message}")
    end

    # What a PvP battle between two players does differently in a live battle while it has the
    # Backline: each game tells the other its Frontline, and the stream names the characters outside
    # both. The Frontline's message among the stream's kinds is MGQ_MpBattles::Mode's, which the DLL
    # answers while the Backline is on.
    module Mode
      extend MGQ_MpBattles::Mode

      # (see MGQ_MpBattles::Mode#own_order)
      def self.own_order
        Backline.on? ? Backline.front_ids : nil
      end

      # (see MGQ_MpBattles::Mode#take_order)
      def self.take_order(_seat, order)
        Backline.take_front(order)
      end

      # (see MGQ_MpBattles::Mode#share_order)
      def self.share_order
        Backline.settle_round
      end

      # (see MGQ_MpBattles::Mode#take)
      def self.take(_kind, _scene, body)
        values = MGQ_MpBattlesSync::Wire.read(body)
        Backline.take_front(values && values[0])
      end

      # (see MGQ_MpBattles::Mode#own_reserve)
      def self.own_reserve
        Backline.own_reserve
      end

      # (see MGQ_MpBattles::Mode#other_reserve)
      def self.other_reserve
        Backline.reserve
      end

      # (see MGQ_MpBattles::Mode#reserve_ref)
      def self.reserve_ref(battler)
        return nil unless Backline.on?
        return "b#{battler.id}" if Backline.own_reserve.include?(battler)

        Backline.reserve.include?(battler) ? "r#{battler.id}" : nil
      end

      # (see MGQ_MpBattles::Mode#reserve)
      def self.reserve(ref)
        return nil unless Backline.on? && ref =~ RESERVE_REF

        id = $2.to_i
        # The host's own characters are this game's other side, and the host's other side this game's own.
        $1 == "b" ? Backline.opponent(id) : $game_party.all_members.find { |actor| actor.id == id }
      end
    end
  end
end

begin
  MGQ_MpBattles.mode(:duel, MGQ_MpBattlesPvp::Backline::Mode)
rescue => e
  MGQ_MpBattlesPvp.log("Backline mode FAILED: #{e.class}: #{e.message}")
end

begin
  MGQ_MpBattlesPvp::Backline.register
rescue => e
  MGQ_MpBattlesPvp.log("Backline option FAILED: #{e.class}: #{e.message}")
end

# Game hooks, through core_hooks.rbx.

begin
  MGQ_MpHooks.before(SceneManager.singleton_class, :run, "battles_pvp_backline") { MGQ_MpBattlesPvp::Backline.install }
rescue => e
  MGQ_MpBattlesPvp.log("SceneManager hook FAILED: #{e.class}: #{e.message}")
end
