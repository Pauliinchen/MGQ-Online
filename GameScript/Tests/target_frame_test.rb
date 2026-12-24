#----------------------------------------------------------------
#  target_frame_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-24: Checked that a menu that does not open is logged with why
#      Paulinchen  2026-12-21: Loaded the frame without the Leader HUD, which the Mod Framework keeps now
#      Paulinchen  2026-11-16: Checked the Interaction menu at the pointer for the mouse alone, without a title, and its close's reason in
#                              the log
#                            - Created
#
#----------------------------------------------------------------

# Covers the Target frame and the Interaction menu, ui_target_frame.rbx, through overworld.rbx's
# registration of the players' characters: a left click on a follower selects its player and the
# frame shows their lead character; a right click on the frame during a message opens nothing; a
# right click on the character opens the Interaction menu at the pointer for the mouse alone,
# ending in Whisper, its close logs why, and so does one that does not open; the selected player
# leaves and a new player takes the seat, the frame keeps the old name greyed and its right click
# opens nothing, and a left click on the new player's ghost selects them. The rules of the
# selection are C#'s (TargetSelectionTests); here the DLL answers each check as they do. How the
# frame looks is the in-game suite's.

require_relative "hud_support"

# Stands in for the game's names of HP and MP.
module Vocab; def self.hp_a; "HP"; end; def self.mp_a; "MP"; end; end
# Gives the ghosts and their followers a spot on the screen, as the game's characters have.
class Game_Character
  # Answers the character's feet across the screen.
  def screen_x; @x * 32 + 16; end
  # Answers the character's feet down the screen.
  def screen_y; @y * 32 + 32; end
end

load_script "ui_target_frame"

frame = MGQ_MpTargetFrame
# Stands in for the DLL's TargetSelection: each check's request in $asked, its answer $check.
$asked = []
$check = nil
$world_bridge.answer("target_frame.check") { |request| $asked << request; $check }
# Stands in for UI.menu, keeping the menu open in $menu.
$menu = nil
Mod_Framework::UI.define_singleton_method(:menu) { |choices, params = {}, &block| $menu = [choices, params, block]; true }
# Runs overworld.rbx's registration of the players' characters, as the framework's map clicks do.
players = Mod_Framework::UI::Engine::MapClicks.instance_variable_get(:@registrations)[MGQ_MpOverworld::HOVER_ID]
click = lambda { |character, how| players.block.call(character, how) }
check("the players' characters take the hover, left and right clicks and the clicks beside them", players.takes, [:hover, :click, :right_click, :miss])

# Tester B on the player's map with a follower.
tester_b = peer_told(2, "id" => "b", "name" => "Tester B", "map" => 5, "x" => 10, "y" => 6, "d" => 2, "sprite" => "Actor2", "index" => 1, "place" => "Ilias Village",
                        "front" => [[6, "Alice", "Alice_face", 0, 87, 64, 50], [16, "Granberia", "Granberia_face", 2, 80, 100, 100]])
MGQ_MpOverworld.update_ghosts
tester_b.ghost.trail([["Actor5", 1]])
MGQ_MpOverworld.list_hover_targets
follower = tester_b.ghost.followers.first

# A left click on the follower selects Tester B.
$check = { "seat" => 2, "ended" => nil, "left" => false }
lines = logged_lines { click.call(follower, :click) }
check("a left click on a follower selects its player, asked as a select of seat 2",
      [frame.peer.equal?(tester_b), $asked.last.values_at("seat", "why", "replacing", "listed", "in_world")], [true, [2, "select", false, true, true]])
check("and is logged", lines.grep(/target frame/), ["target frame: selected Tester B (seat 2) by a left click on a follower of theirs"])
shown = frame.shown
check("the frame shows Tester B's name, sprite and lead character", [shown.name, shown.sprite, shown.lead[1], shown.lead[4], shown.lead[5]],
      ["Tester B", ["Actor2", 1], "Alice", 87, 64])
check("its tooltip names them, their lead character, its level and their map",
      frame.tooltip_lines, [["Tester B", :text], ["Alice", :text], ["Level 87", :text], ["Ilias Village", :text]])

# A right click on the frame while a message shows opens nothing.
$game_message.busy = true
$sounds.clear
lines = logged_lines { frame.frame_right_click }
check("a right click on the frame during a message opens no menu and buzzes", [$menu, $sounds], [nil, ["buzzer"]])
check("and logs why", lines.grep(/target frame/), ["target frame: menu of Tester B did not open: an event or a message runs"])
$game_message.busy = false

# A right click on Tester B's ghost opens the Interaction menu at the pointer, for the mouse alone.
lines = logged_lines { click.call(tester_b.ghost, :right_click) }
choices, params = $menu
check("a right click on the ghost opens the Interaction menu down from the pointer for the mouse alone, closing 1.5 s after the pointer left, untitled, ending in Whisper",
      [params.values_at(:at, :opens, :mouse_only, :close_on_leave, :title), params[:if].call, choices.last[:text]],
      [[:pointer, :down, true, 90, nil], true, "Whisper"])
check("the selection stays", frame.peer.equal?(tester_b), true)
check("the opened menu is logged", lines.grep(/target frame: menu of/).size, 1)
lines = logged_lines { $menu[2].call(nil, nil, "the pointer left it") }
check("its close without a choice logs why", lines.grep(/target frame/), ["target frame: menu of Tester B closed: the pointer left it"])

# A second right click while a menu shows: UI.menu opens none and tells on_refuse why.
opens = Mod_Framework::UI.method(:menu)
Mod_Framework::UI.define_singleton_method(:menu) { |_choices, params = {}| params[:on_refuse].call(nil, "another menu is open"); false }
lines = logged_lines { click.call(tester_b.ghost, :right_click) }
check("a menu that does not open is logged once with the framework's reason", lines.grep(/target frame/), ["target frame: menu of Tester B did not open: another menu is open"])
Mod_Framework::UI.define_singleton_method(:menu, opens)
$menu = nil

# Tester B leaves and Tester C takes seat 2: the frame keeps Tester B greyed.
MGQ_MpOverworldSync::Peers.remove(2)
tester_c = peer_told(2, "id" => "c", "name" => "Tester C", "map" => 5, "x" => 12, "y" => 6, "d" => 2, "sprite" => "Actor3", "index" => 0)
MGQ_MpOverworld.update_ghosts
$check = { "seat" => 2, "ended" => nil, "left" => true }
lines = logged_lines { frame.check("check") }
check("the selection is asked about as no longer listed, since a new player holds the seat", $asked.last.values_at("seat", "why", "listed"), [2, "check", false])
check("the frame keeps Tester B, greyed, with Left the world", [frame.peer.equal?(tester_b), frame.left?, frame.shown.left, frame.tooltip_lines],
      [true, true, true, [["Tester B", :text], ["Left the world", :dim]]])
check("logged once", lines.grep(/target frame/), ["target frame: target Tester B (seat 2) left the world: frame greyed until a click on empty ground or another player"])
$sounds.clear
lines = logged_lines { frame.frame_right_click }
check("its right click opens nothing and buzzes", [$menu, $sounds, lines.grep(/target frame/)],
      [nil, ["buzzer"], ["target frame: menu of Tester B did not open: they left the world"]])

# A left click on Tester C's ghost selects them.
$check = { "seat" => 2, "ended" => "another player selected", "left" => false }
lines = logged_lines { click.call(tester_c.ghost, :click) }
check("a left click on the new player's ghost selects them as another player", [frame.peer.equal?(tester_c), frame.left?, $asked.last["replacing"]], [true, false, true])
check("both logged", lines.grep(/target frame/),
      ["target frame: target Tester B (seat 2) ended: another player selected", "target frame: selected Tester C (seat 2) by a left click on their character"])

# A left click on empty ground ends it.
$check = { "seat" => nil, "ended" => "a click on empty ground", "left" => false }
lines = logged_lines { click.call(nil, :miss) }
check("a left click beside every player ends the selection", [frame.peer, lines.grep(/target frame/)],
      [nil, ["target frame: target Tester C (seat 2) ended: a click on empty ground"]])
