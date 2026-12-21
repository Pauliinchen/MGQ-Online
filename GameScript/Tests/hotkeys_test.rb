#----------------------------------------------------------------
#  hotkeys_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-21: Expected no Quickslot keybinds, which the Mod Framework's Bar defines
#      Paulinchen  2026-12-14: Kept the unreadable key in Player.ini from the start, since the Mod Framework reads a key again only once one is bound
#                            - Named the key bound in the row instead of one written into Player.ini behind the framework
#      Paulinchen  2026-11-16: Expected no Leader HUD Size keybind
#      Paulinchen  2026-11-15: Expected Quickslot 1 to 10 on 1 to 0 after Bug Report
#                            - Expected every help to call the binding a keybind
#                            - Expected the bug report hotkey named Bug Report
#                            - Expected the Players, World, Quests and Unlocks hotkeys without World Overview, whose F11 is free
#      Paulinchen  2026-11-14: Expected the Players, World, Quests and Unlocks Page hotkeys after World Overview
#                            - Checked that the Emote Wheel moves to G in WASD while the other hotkeys keep their keys
#      Paulinchen  2026-11-07: Typed through a text box of the Mod Framework instead of the old typing flag
#      Paulinchen  2026-11-06: Held the keys in $down down too, as the Mod Framework reads a hotkey's key
#                            - Reached the Mod Framework's engine under its own name
#                            - Expected M as the party box size hotkey
#                            - Stood in for the game's scenes, which the Mod Framework's hotkeys read
#      Paulinchen  2026-10-31: Checked the hotkeys defined through the Mod Framework, quiet while any mod types
#                            - Stood in for the Mod Framework's keys and question box
#      Paulinchen  2026-10-30: Dropped the table of default hotkeys
#      Paulinchen  2026-10-12: Checked that a refused hotkey is logged, and not while the player types
#                            - Checked the Leader HUD size hotkey and the hotkeys' own Mod Config group
#      Paulinchen  2026-10-11: Checked the hotkey that opens the bug report
#                            - Checked that a hotkey pressed while a confirm box is open goes to the box
#      Paulinchen  2026-10-10: Checked that every help says hotkey and keeps its lines short
#      Paulinchen  2026-10-09: Checked the hotkey that joins a battle nearby
#      Paulinchen  2026-10-04: Checked the party box size hotkey and the name of Tab
#                            - Checked the emote wheel's hotkey
#                            - Followed the scripts to their new names, without mp_
#      Paulinchen  2026-10-03: Checked the hotkeys that accept and decline the first notification
#                            - Renamed from keys_test.rb
#      Paulinchen  2026-10-02: Created
#
#----------------------------------------------------------------

# Covers core_hotkeys.rbx, the hotkeys the player binds: defined through the Mod Framework with
# their rows and keys, kept in Player.ini, read and named by their short names, and quiet while any
# mod types.

require_relative "bridge_support"

# Player.ini as the game starts, with a key that is no key, kept by hand.
$player_ini = { "key_chat" => "junk" }
$down = []
$log = []
# Stands in for the loader's log, keys held in $down and Player.ini in $player_ini.
module MGQ_Multiplayer
  module Log; def self.write(message); $log << message; end; end
  module Player
    def self.setting(key); $player_ini[key]; end
    def self.store(key, value); $player_ini[key] = value.to_s; true; end
  end
end
# Stands in for the game's scenes, on none of which a hotkey is kept quiet.
module SceneManager; def self.scene; nil; end; end
# Stands in for the keyboard: the keys in $down went down.
module Mod_Framework::UI::Engine::Key; def self.pressed?(code); $down.include?(code); end; def self.down?(code); $down.include?(code); end; end

load_script "core_hotkeys"
# The Mod Framework's DLL, with the text box another mod types into.
framework_fake = FakeBridge.new
FakeEdit.new(framework_fake, FakeUi.new(framework_fake)) { ["", 0] }
open_framework(framework_fake)

keys = MGQ_MpHotkeys
defined = Mod_Framework::Hotkeys.instance_variable_get(:@hotkeys)

# The hotkeys and their rows.
check("the 10 keybinds are defined with their rows' names, keys and settings in Player.ini",
      defined.values.select { |hotkey| hotkey.store.equal?(MGQ_Multiplayer::Player) }.map { |hotkey| [hotkey.action, hotkey.name, hotkey.default, hotkey.setting] },
      [[:mgq_online_wheel, "[MGQ Online Hotkeys] Action Wheel", 0x42, "key_wheel"], [:mgq_online_chat, "[MGQ Online Hotkeys] Chat", 0x54, "key_chat"],
       [:mgq_online_overview_players, "[MGQ Online Hotkeys] Players", 0x4F, "key_overview_players"],
       [:mgq_online_overview_world, "[MGQ Online Hotkeys] World", 0x55, "key_overview_world"],
       [:mgq_online_overview_quests, "[MGQ Online Hotkeys] Quests", 0x4C, "key_overview_quests"],
       [:mgq_online_overview_unlocks, "[MGQ Online Hotkeys] Unlocks", 0x56, "key_overview_unlocks"], [:mgq_online_emotes, "[MGQ Online Hotkeys] Emote Wheel", 0x45, "key_emotes"],
       [:mgq_online_party_box, "[MGQ Online Hotkeys] Party Box Size", 0x4D, "key_party_box"],
       [:mgq_online_join_battle, "[MGQ Online Hotkeys] Join Battle", 0x4A, "key_join_battle"], [:mgq_online_bug_report, "[MGQ Online Hotkeys] Bug Report", 0x72, "key_bug_report"]])
own = keys::HOTKEYS.values.map { |hotkey| hotkey.action }
check("in WASD the Emote Wheel moves to G, since E confirms there, and the other hotkeys keep their keys",
      own.map { |action| Mod_Framework::Hotkeys.code(action, :wasd) }, own.map { |action| action == :mgq_online_emotes ? 0x47 : Mod_Framework::Hotkeys.code(action, :classic) })
check("Accept and Decline are the framework's own, kept in its settings", [:accept, :decline].map { |action| defined[action].store }, [Mod_Framework::Settings] * 2)
check("which MGQ Online asks by name without defining them", [keys::HOTKEYS.key?(:accept), keys.code(:accept), keys.label(:decline)], [false, 0x59, "N"])

# Reading a hotkey.
$down = [0x54]
check("a hotkey answers the framework's press of its key", [keys.pressed?(:chat), keys.pressed?(:wheel)], [true, false])
# Another mod types into a text field of the Mod Framework.
while_typing do
  $log.clear
  lines = $framework_log.size
  check("a hotkey pressed while another mod types is dropped, its letter left out of every log",
        [keys.pressed?(:chat), $log, $framework_log[lines..-1]], [false, [], []])
  check("as is the refusal a script logs", [keys.log_refusal(:emotes, "the chat box is open"), $log], [nil, []])
end
$down = []

# Binding.
keys.bind(:bug_report, 0x7A)
check("a key bound in the row goes to Player.ini and is read back and named, F11 among them now that no hotkey holds it",
      [$player_ini["key_bug_report"], keys.code(:bug_report), keys.label(:bug_report)], ["122", 0x7A, "F11"])
check("an unreadable setting falls back to the default", keys.code(:chat), 0x54)

# The help texts.
helps = keys::HOTKEYS.values.map { |hotkey| hotkey.help }
check("every help calls its binding a keybind", helps.map { |help| help[/\A\S+ \S+/] }.uniq, ["The keybind"])
check("no help line is longer than 120 characters", helps.map { |help| help.split("\n") }.flatten.select { |line| line.size > 120 }, [])

# A hotkey refused.
keys.log_refusal(:emotes, "the chat box is open")
check("a refused hotkey is logged with its key, its name and why", $log.last, "keys: hotkey E (Emote Wheel) ignored: the chat box is open")

