#----------------------------------------------------------------
#  core_hooks.rbx
#
#  Changelog:
#      Paulinchen  2026-12-26: Let an after block end what its script's block before the method began, however the call ends
#      Paulinchen  2026-12-24: Added the gate of the hooks that do nothing unless another player's game moves the map's events
#      Paulinchen  2026-12-20: Ran a script's block as the Mod Framework's crash guard rescues the game
#      Paulinchen  2026-12-15: Handed every hook to the Mod Framework's hooks, which take one whose gate is off out of the game's method
#                            - Added the gate of the hooks that do nothing while no world is open
#                            - Dropped skip and report, which the Mod Framework's lending wraps and its log replace
#      Paulinchen  2026-11-12: Added skip, a hook that only skips a method and builds no arguments or lambda per call
#      Paulinchen  2026-10-31: Kept the game's own method of each hooked one, which plain names
#      Paulinchen  2026-10-30: Let every hook stand aside while the mod sleeps
#      Paulinchen  2026-10-12: Let around run the original with other arguments
#      Paulinchen  2026-10-08: Counted and named the distinct methods in report
#                            - Kept a wrap of around only once the method was wrapped
#                            - Logged the hooks as one line per script through report
#      Paulinchen  2026-10-07: Gave around the script that registers
#                            - Logged each hook, each wrap and who holds the player
#      Paulinchen  2026-10-06: Kept the map's menu shut through MGQ_MpGame
#      Paulinchen  2026-10-04: Renamed from mp_hooks.rbx
#      Paulinchen  2026-10-03: Added around and hold_player
#                            - Logged through MGQ_MpLog
#                            - Kept each method's blocks ready in their order
#      Paulinchen  2026-10-02: Created
#
#----------------------------------------------------------------

# Registers the scripts' hooks with the Mod Framework's hooks, behind one of three gates: one off while
# the mod sleeps, one also off while no world is open, and one also off unless another player's game
# moves the map's events.
#
# A hook whose gate is off is out of the game's method, so it costs nothing.
module MGQ_MpHooks
  # The gate of every hook, off while the mod sleeps, see sleep_while.
  AWAKE_GATE = "MGQ Online"

  # The gate of the hooks registered with :world, on only while the mod is awake and a world is open.
  WORLD_GATE = "MGQ Online world"

  # The gate of the hooks registered with :follower, on only while another player's game also moves
  # the map's events, see as_follower.
  FOLLOWER_GATE = "MGQ Online follower"

  # The code each hooked method runs past the scripts' hooks by method, see plain.
  @plain ||= {}

  # What holds the player, by the script that registered it.
  @holds ||= {}

  # Whether a world is open, see in_world.
  @in_world ||= false

  # Whether another player's game moves the map's events, see as_follower.
  @follower ||= false

  extend MGQ_MpLog

  # What starts this script's lines in the log.
  LOG_TAG = "hooks"

  # Takes every hook out of the game while a block says so, as of now and whenever set_gates asks.
  #
  # The Mod Framework loads the mod's title part as the game starts, whose hooks would otherwise
  # reach a game the player entered without the mod.
  #
  # @yieldreturn [Boolean] Whether the mod sleeps now.
  def self.sleep_while(&asleep)
    @asleep = asleep
    set_gates
  end

  # Turns the hooks that only matter in a world on or off.
  #
  # @param open [Boolean] Whether a world is open now.
  def self.in_world(open)
    return if open == @in_world

    @in_world = open
    set_gates
  end

  # Turns the hooks that only matter while another player's game moves the map's events on or off.
  #
  # @remarks Turning a gate empties Ruby's method cache, so only a change of the player's part on the
  #   map may call it with another answer, never something that turns from frame to frame.
  #
  # @param follower [Boolean] Whether the player follows another player's map now.
  def self.as_follower(follower)
    return if follower == @follower

    @follower = follower
    set_gates
  end

  # Sets the gates, for whoever changes what sleep_while's block answers.
  def self.set_gates
    awake = !(@asleep && @asleep.call)
    Mod_Framework::Hooks.gate(AWAKE_GATE, awake)
    Mod_Framework::Hooks.gate(WORLD_GATE, awake && @in_world)
    Mod_Framework::Hooks.gate(FOLLOWER_GATE, awake && @in_world && @follower)
  end

  # Runs a block before a game method, on the object the method runs on and with its arguments, see
  # Mod_Framework::Hooks.before.
  #
  # @param owner [Module] The class that has the method, the singleton class for a module's method.
  # @param name [Symbol] The method.
  # @param script [String] Who registers, which a second registration of replaces.
  # @param options [Hash] :world (true for a block that does nothing while no world is open).
  # @yield [*args] Runs with the object as self and the method's arguments.
  def self.before(owner, name, script, options = {}, &block)
    Mod_Framework::Hooks.before(owner, name, script, self, gated(options), &block)
    keep_plain(owner, name, script)
  end

  # Runs a block after a game method, on the object the method runs on and with its arguments, see
  # Mod_Framework::Hooks.after.
  #
  # @param owner [Module] The class that has the method, the singleton class for a module's method.
  # @param name [Symbol] The method.
  # @param script [String] Who registers, which a second registration of replaces.
  # @param options [Hash] :world (true for a block that does nothing while no world is open); :paired
  #   (true for one that ends what the script's block before the method began, also where the method
  #   raised).
  # @yield [*args] Runs with the object as self and the method's arguments.
  def self.after(owner, name, script, options = {}, &block)
    Mod_Framework::Hooks.after(owner, name, script, self, gated(options).merge(:paired => options[:paired] == true), &block)
    keep_plain(owner, name, script)
  end

  # Wraps a game method in a block that decides when the original runs and what the method returns,
  # see Mod_Framework::Hooks.around.
  #
  # @param owner [Module] The class that has the method, the singleton class for a module's method.
  # @param name [Symbol] The method.
  # @param script [String] Who registers, which a second registration of replaces.
  # @param options [Hash] :world (true for a block that only runs the original while no world is
  #   open); :follower (true for one that only does while no other player's game moves the map's
  #   events); :lend (true for a method the game calls many times a frame, whose block keeps neither
  #   the arguments nor the original past the call).
  # @yieldparam object [Object] The object the method runs on.
  # @yieldparam args [Array] The method's arguments.
  # @yieldparam original [Mod_Framework::Hooks::Original] Its call runs the original with the
  #   arguments, or with those it is given, and returns its result.
  # @yieldreturn [Object] What the method returns.
  def self.around(owner, name, script, options = {}, &body)
    Mod_Framework::Hooks.around(owner, name, script, self, gated(options).merge(:lend => options[:lend] == true), &body)
    keep_plain(owner, name, script)
  end

  # Runs a block as the Mod Framework's crash guard rescues the game, before it ends a battle or an
  # event, see Mod_Framework::CrashGuard.on_rescue; nothing with a Mod Framework that has no guard.
  #
  # @param script [String] Who registers.
  # @param options [Hash] :world (true for a block that does nothing while no world is open).
  # @yieldparam rescued [Mod_Framework::CrashGuard::Rescue] The rescue.
  def self.on_rescue(script, options = {}, &block)
    return log("#{script}: the Mod Framework has no crash guard") unless defined?(::Mod_Framework::CrashGuard)

    gate = gated(options)[:gate]
    ::Mod_Framework::CrashGuard.on_rescue(script, :log => self) { |rescued| block.call(rescued) if ::Mod_Framework::Hooks.gate_on?(gate) }
  end

  # Names the gate a hook runs behind as the Mod Framework's hooks take it.
  #
  # @param options [Hash] The options the hook was registered with.
  # @return [Hash] :gate.
  def self.gated(options)
    return { :gate => FOLLOWER_GATE } if options[:follower]

    { :gate => options[:world] ? WORLD_GATE : AWAKE_GATE }
  end

  # Keeps the code of a method past the first hook of the scripts, which lies past all of them.
  #
  # @param owner [Module] The class that has the method.
  # @param name [Symbol] The method.
  # @param script [String] Who registered.
  def self.keep_plain(owner, name, script)
    code = Mod_Framework::Hooks.inside(owner, name, script)
    @plain[[owner, name]] ||= code unless code == name
  end

  # Names the code of a hooked method that runs it without any script's hooks.
  #
  # @param owner [Module] The class the hooks were registered on.
  # @param name [Symbol] The method.
  # @return [Symbol] The name that code is kept under, the name itself for a method no hook wraps.
  def self.plain(owner, name)
    @plain[[owner, name]] || name
  end

  # Lists the methods of a class that the scripts hook.
  #
  # @param owner [Module] The class the hooks were registered on.
  # @return [Array<Symbol>] The methods.
  def self.hooked(owner)
    @plain.keys.select { |hooked_owner, _name| hooked_owner.equal?(owner) }.map { |_owner, name| name }
  end

  # Holds the player while a script's block says so: they stand still and the game's menu stays
  # shut, such as while an encounter waits for the party. No script holds them outside a world.
  #
  # @param script [String] Who registers, which a second registration of replaces.
  # @yieldreturn [Boolean] Whether the script holds the player now.
  def self.hold_player(script, &held)
    @holds[script] = held
    log("#{script} may hold the player")
    return if @holding

    @holding = true
    around(Game_Player, :movable?, "hooks", :world => true, :lend => true) { |_player, _args, original| original.call && !MGQ_MpHooks.player_held? }
    around(Scene_Map, :update_call_menu, "hooks", :world => true, :lend => true) do |scene, _args, original|
      MGQ_MpHooks.player_held? ? MGQ_MpGame.set(scene, :menu_calling, false) : original.call
    end
  rescue => e
    log("#{script} could not hold the player: #{e.class}: #{e.message}")
  end

  # Reports whether a script holds the player, logging a failing block once, and who holds them
  # whenever that changes.
  #
  # @return [Boolean] Whether one does.
  def self.player_held?
    holder = @holds.find do |script, held|
      begin
        held.call
      rescue => e
        log_once(held, "#{script} failed holding the player: #{e.class}: #{e.message}")
        false
      end
    end
    holder = holder && holder[0]
    if holder != @holder
      log(holder ? "player held by #{holder}: standing still, menu shut" : "player free again, released by #{@holder}")
      @holder = holder
    end
    holder ? true : false
  end
end

# Closed until the first world opens.
MGQ_MpHooks.set_gates
