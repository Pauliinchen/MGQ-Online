#----------------------------------------------------------------
#  party_view_test.rb
#
#  Changelog:
#      Paulinchen  2026-12-24: Checked that the stats draw in the player's look and the list in the look of the game's windows
#                            - Checked the party view as one component of its scene, the list drawn inside its box
#      Paulinchen  2026-12-21: Loaded the party view without the Leader HUD, which the Mod Framework keeps now
#                            - Opened the Players window through the Mod Framework's Bar
#      Paulinchen  2026-11-18: Checked the box of the list, the pane of bars and art and the band of stats, trait and key help
#                            - Checked the band naming only the Character menu's keys while it is open
#                            - Checked the band naming no keys while another window holds them
#                            - Checked the bars showing the next character's values at once
#      Paulinchen  2026-11-16: Expected the frame's detail pane a key help line taller
#                            - Checked the frame of the formation alone in the middle and the player's own formation as the game's
#                            - Checked the Character menu without a title and the Effects window titled by the character alone
#                            - Checked the Effects window's tabs with their counts and its step to the next character
#                            - Created
#
#----------------------------------------------------------------

# Covers the party view, ui_party_view.rbx, on both sides: an ask from another player's game sends
# the answer to its seat with the formation's groups and what each character has now; "See party"
# from the Players window asks, the answer taken opens the game's Party Formation on the rebuilt
# characters, drawn through Details alone while the player's own formation keeps its look, Details
# holds the game's list and shows the character under its cursor beside it and across the bottom, a
# click on a row there opens the Character menu beside it, and the way back opens the Players window
# again on that player's row; its Effects window shows three tabs with their counts and steps the
# character. The rules of the ask and the answer are C#'s
# (PartyViewTests); here the DLL answers as they do. Rebuilding a character is actors_test.rb's;
# the screens themselves are the in-game suite's.

require_relative "hud_support"

# Stands in for the world, named Test World.
module MGQ_MpWorld
  # Answers the world, named Test World.
  def self.world; Struct.new(:name).new("Test World"); end
  # Answers that the world is a Classic world.
  def self.raid?; false; end
end
# Stands in for the world's story, which the overview reads the part of the Great Decision from.
module MGQ_MpWorldStory
  # The part the Great Decision lies in.
  DECISION_PART = "3"
end
# Stands in for the game's Party Formation, the scene the party view opens.
class Scene_MenuBase < Scene_Base; end
# Stands in for the game's Party Formation.
class Scene_PartyEdit < Scene_MenuBase; end
# Stands in for the game's Status screen.
class Scene_Status < Scene_MenuBase; end
# Stands in for the battle setup's most characters of a player.
module MGQ_MpBattlesCoop; MOST_CHARACTERS = 14; end
# Stands in for the builds: the fingerprint, the text written of characters and the members read
# of facts, one per actor id.
module MGQ_MpActors
  # Stands in for the builds.
  module Builds
    # A member read of facts.
    Member = Struct.new(:actor_id)
    # Answers the fingerprint of this game's data.
    def self.game; "3:3,201,101"; end
    # Writes a line per character.
    def self.write(actors); actors.map { |actor| "member=#{actor.id}" }.join("\n"); end
    # Reads a member of facts.
    def self.member_of(facts); Member.new(facts["actor"]); end
  end
end
# A character rebuilt to look at, named with its owner, with the numbers the box shows: Alice's of
# the mockup for every character, but Granberia's lower HP.
Viewed = Struct.new(:id, :base_name, :owner, :now) do
  # Answers the character's own name, as the party view names it.
  def name; base_name; end
  # Answers the database's character, which is never Luka here.
  def actor; Struct.new(:luca?).new(false); end
  # Answers the HP, MP and their maxima.
  def hp; id == 16 ? 40 : 137; end
  def mhp; 151; end
  def mp; 41; end
  def mmp; 41; end
  # Answers the levels: the base level, and the job's and race's by their kind.
  def base_level; 8; end
  def level; { :class => 6, :tribe => 5 }; end
  # Answers the job and the race, each named.
  def class; Named.new("Noble"); end
  def tribe; Named.new("Yoma"); end
  # Answers that no level is at its highest.
  def max_level?(_kind); false; end
  # Answers the experiences: each level half done.
  def base_exp; 150; end
  def class_exp; 250; end
  def tribe_exp; 350; end
  def current_level_exp(kind); { :base => 100, :class => 200, :tribe => 300 }[kind]; end
  def next_level_exp(kind); { :base => 200, :class => 300, :tribe => 400 }[kind]; end
  # Answers a parameter, Attack 294 to Dexterity 309 as Alice has them.
  def param(id); { 2 => 294, 3 => 26, 4 => 33, 5 => 25, 6 => 209, 7 => 309 }[id]; end
  # Answers the Max SP and the Affection.
  def max_tp; 8; end
  def love; 2174; end
end
# Stands in for the battler factory: rebuilds a character as its name and owner.
module MGQ_MpBattlers
  # Names of the actors the stand-in rebuilds.
  NAMES = { 1 => "Luka", 2 => "Alice", 16 => "Granberia" }
  # Rebuilds a member as a Viewed.
  def self.viewed(member, name, now); Viewed.new(member.actor_id, NAMES[member.actor_id], name, now); end
end
# The game's actors the log names.
Named = Struct.new(:name)
$data_actors = { 1 => Named.new("Luka"), 2 => Named.new("Alice"), 16 => Named.new("Granberia") }
# Stands in for the game's names of the parameters.
module Vocab
  # Names a parameter.
  def self.param(id); { 2 => "Attack", 3 => "Defense", 4 => "Magic", 5 => "Willpower", 6 => "Agility", 7 => "Dexterity" }[id]; end
  # Names the HP and the MP.
  def self.hp_a; "HP"; end
  def self.mp_a; "MP"; end
end
# Stands in for the game's Library: Alice's art and trait, none of Luka's and Granberia's.
module NWConst
  # The Library.
  module Library
    ACTOR_IMAGE = { 2 => ["Graphics/Pictures/", "80_alice_st71", 0, 0, 0, 1.0] }
    ACTOR_FIX_ABILITY = { 2 => ["Petite Monster Lord", "Can always use Black Magic, Dark, and Demon Arts skills. Skills that", "sacrifice health have 50% HP cost."] }
  end
end
load_script "world_overview"
load_script "ui_party_view"

view = MGQ_MpPartyView
# Stands in for the DLL's PartyView: each topic's requests in $asked, the answers below.
$asked = Hash.new { |hash, topic| hash[topic] = [] }
$answers = {}
%w[party_view.ask party_view.reply party_view.take party_view.state].each do |topic|
  $world_bridge.answer(topic) { |request| $asked[topic] << request; $answers[topic] }
end
clock_from { $frame }
$frame = 0

# The player's own party: Luka, Alice and Granberia, the last hurt.
Mine = Struct.new(:id, :hp, :mp, :base_exp, :class_exp, :tribe_exp) do
  # Answers that the character takes part.
  def exist?; true; end
end
$game_party.all_members = [Mine.new(1, 900, 80, 5000, 300, 200), Mine.new(2, 1200, 400, 9000, 800, 700), Mine.new(16, 10, 0, 4000, 100, 50)]
$game_party.define_singleton_method(:in_battle) { false }

# Another player asks for the player's party: the answer goes to their seat.
asker = peer_told(4, "id" => "a", "name" => "Tester A", "map" => 5, "x" => 1, "y" => 1, "d" => 2)
$answers["party_view.reply"] = "party"
$sent.clear
lines = logged_lines { message_from(4, "party_view" => "ask", "ask" => 4) }
seat, sent = $sent.last
check("an ask asks the DLL with the asking seat, out of a battle and a story", $asked["party_view.reply"].last, { "seat" => 4, "battle" => false, "story" => false })
check("the answer goes to the asking seat with the ask's number, the fingerprint, the groups and what each has now",
      [seat, sent.values_at("party_view", "ask", "game", "groups", "now")],
      [4, ["party", 4, "3:3,201,101", %w[front front front], [[900, 80, 5000, 300, 200], [1200, 400, 9000, 800, 700], [10, 0, 4000, 100, 50]]]])
check("its body is the builds of the party, logged with its size", [sent[:payload], lines.grep(/party view/)],
      ["member=1\nmember=2\nmember=16", ["party view: Tester A (seat 4) asked for the party (ask 4): sent 3 characters, 27 bytes"]])

# "See party" from the Players window asks Tester B's game and opens the wait box.
tester_b = peer_told(3, "id" => "b", "name" => "Tester B", "map" => 5, "x" => 10, "y" => 6, "d" => 2)
MGQ_MpWorldOverview.instance_variable_set(:@page, :players)
WaitHandle = Struct.new(:block, :closed) do
  # Tells whether the box is open.
  def open?; !closed; end
  # Closes the box, telling why.
  def close(_value = nil); self.closed = true; block.call(nil, :script); end
end
$opened = []
Mod_Framework::UI.define_singleton_method(:open) { |klass, _params = {}, &block| ($opened << [klass, WaitHandle.new(block, false)]).last[1] }
option = MGQ_MpActions.peer_options(tester_b).last
check("See party is the last offer in another player's menu, never greyed", [option.text, option.run.nil?], ["See party", false])
$answers["party_view.ask"] = { "ask" => 1, "fields" => { "party_view" => "ask", "ask" => 1 } }
lines = logged_lines { option.run.call }
check("the ask goes to Tester B's seat", [$sent.last[0], $sent.last[1].values_at("party_view", "ask")], [3, ["ask", 1]])
check("the wait box opens titled by their name, reading", [$opened.last[0], view.wait_title, view.wait_text], [view::WaitBox, "Party of Tester B", "Reading the party . . ."])
check("the ask is logged with where it came from", lines.grep(/party view/),
      ["party view: asked for the party of Tester B (seat 3) through the Players window", "party view: asked Tester B (seat 3) for their party (ask 1)"])

# Tester B's game answers; the next read opens the Party Formation on the rebuilt characters.
party = { "state" => "party", "members" => [{ "actor" => 1 }, { "actor" => 2 }, { "actor" => 16 }], "groups" => %w[front back out],
          "now" => [[900, 80, 0, 0, 0], nil, [10, 0, 0, 0, 0]], "bytes" => 27 }
$answers["party_view.take"] = party
lines = logged_lines { message_from(3, { "party_view" => "party", "ask" => 1, "game" => "3:3,201,101", "groups" => %w[front back out], "now" => [] }, "member=1") }
check("the answer is handed to the DLL with the player's own fingerprint", $asked["party_view.take"].last.values_at("seat", "body", "game"), [3, "member=1", "3:3,201,101"])
$opened_scene = nil
Mod_Framework::UI::Game.define_singleton_method(:open_scene) { |klass, options = {}, &block| $opened_scene = [klass, options, block]; true }
$answers["party_view.state"] = party
$frame += 15
lines += logged_lines { view.tick }
klass, options, back = $opened_scene
check("the Party Formation opens on the rebuilt characters, read as the party, only to look at",
      [klass, options[:actors].map(&:base_name), options[:actors].map(&:owner).uniq, options[:party], options[:look_only]],
      [Scene_PartyEdit, %w[Luka Alice Granberia], ["Tester B"], true, true])
check("each keeps what it has now, the unreadable one as rebuilt", options[:actors].map(&:now), [[900, 80, 0, 0, 0], nil, [10, 0, 0, 0, 0]])
check("the wait box closed and the groups are the answer's", [$opened.last[1].closed, view.shown_groups], [true, %w[front back out]])
check("logged: what was read, the rebuild, the box and the view",
      lines.grep(/party view/).map { |line| line.sub(/in \d+ ms/, "in ? ms") },
      ["party view: read Tester B's party (ask 1, 27 bytes): front Luka (actor 1); back Alice (actor 2); out Granberia (actor 16)",
       "party view: now of Alice (actor 2) unreadable, kept as rebuilt", "party view: rebuilt Tester B's party: 3 characters in ? ms",
       "party view: wait box of Tester B closed: the party view opened", "party view: opened the party view of Tester B: 3 characters"])

# Runs the party view's patches of a game window of the Party Formation as the framework runs them
# on a window just made, and tells what they ask there: each operation and its params.
#
# @param window [String] The window's class.
# @return [Array<Array>] Each [operation, params].
def laid_out(window)
  patches = Mod_Framework::UI::Engine::Patches.all.select { |patch| patch.text == window }
  patches.map do |patch|
    handle = Mod_Framework::UI::Engine::Patches::Handle.new(patch, nil)
    patch.block.call(handle)
    handle.ops.reject { |op| op.kind == :on }.map { |op| [op.kind, op.values.first] }
  end.flatten(1)
end
frame_windows = %w[Foo::PTEdit::Window_PartyMember Foo::PTEdit::Window_ActorStatus Foo::PTEdit::Window_WaitMember Foo::PTEdit::Window_SortEval]

# The player's own Party Formation keeps its look; the party view's is drawn through Details alone.
SceneManager.scene = Scene_PartyEdit.new
views = Mod_Framework::UI::Engine::SceneViews
own = [frame_windows.map { |window| laid_out(window) }, views.redrawn?(SceneManager.scene)]
check("the player's own Party Formation keeps its windows and is not drawn through the party view", own, [[[], [], [], []], false])
Mod_Framework::UI::Game.define_singleton_method(:look_only?) { true }
SceneManager.scene = Scene_PartyEdit.new
check("the party view draws the screen itself, the game's key help line left out, the detail pane, the companion list and the sort line hidden",
      [frame_windows.map { |window| laid_out(window) }, views.redrawn?(SceneManager.scene)],
      [[[[:set, { :key_help => false }]], [[:hide, nil]], [[:hide, nil]], [[:hide, nil]]], true])

# Tells whether a window shows, as the engine's window does for every window of the game but one.
class Window_Base; attr_accessor :visible; end
# Stands in for the game's windows with rows, of which the party list below is none.
class Window_Selectable < Window_Base; end
# Stands in for the game's party list, a window without a picture of its own.
class PartyList < Window_Base
  # The row its cursor is on.
  attr_accessor :index
  # Its size, which the framework fits to the part that draws it.
  attr_accessor :width, :height
  # Makes it with the cursor on a row, as large as the game makes it.
  def initialize(index); @index = index; @visible = true; @width = 180; @height = 360; end
  # Answers that it is there, open, active and in no viewport.
  def disposed?; false; end
  def openness; 255; end
  def active; true; end
  def viewport; nil; end
  # Answers its places and sizes.
  def x; 0; end
  def y; 0; end
  def z; 100; end
  def ox; 0; end
  def oy; 0; end
  def padding; 12; end
  def opacity; 255; end
  def contents_opacity; 255; end
  def arrows_visible; false; end
  # Answers its rows, all in sight.
  def top_row; 0; end
  def item_max; 3; end
  def cursor_all; false; end
  # Answers that it draws nothing.
  def contents; nil; end
end

# Details holds the list and shows the character under its cursor, Alice on the second row, beside
# it and across the bottom of the box.
engine = Mod_Framework::UI::Engine
list = PartyList.new(1)
SceneManager.scene.instance_variable_set(:@party_member_window, list)
SceneManager.define_singleton_method(:background_bitmap) { nil }
lines = logged_lines do
  views.started(SceneManager.scene)
  10.times { engine::Layer.frame }
  tree_frame
end
box = engine::Tree.instance_variable_get(:@roots).find { |root| !parts_of_kind(root, engine::Stats).empty? }
settings = lambda { |part| part.instance_variable_get(:@options) }
check("the box in the middle at its size, frameless around its framed parts, the game's list drawn in the first, its rows as wide as that frame's inside",
      [settings.call(box).values_at(:anchor, :width, :height, :frame), engine::GamePanes.pane_of(list).root.equal?(box), list.width - 2 * list.padding],
      [[:center, 512, 384, false], true, 112])
bars = parts_of_kind(box, engine::Gauge).map { |bar| settings.call(bar).values_at(:label, :value) + [settings.call(bar)[:colors].all? { |color| color.to_s.start_with?("mgq_online_view_") }] }
check("Alice's HP and MP with their numbers and her Level, job and race with their levels, in the Leader HUD's colors darkened",
      bars, [["HP", "137 / 151", true], ["MP", "41 / 41", true], ["Level", "Lv 8", true], ["Noble", "Lv 6", true], ["Yoma", "Lv 5", true]])
check("her stats in four columns, Attack to Dexterity, Max SP and Affection",
      [parts_of_kind(box, engine::Stats).map { |grid| [settings.call(grid)[:columns], settings.call(grid)[:rows].map { |row| [row[:name], row[:value]] }] }],
      [[[4, [["Attack", "294"], ["Defense", "26"], ["Magic", "33"], ["Willpower", "25"], ["Agility", "209"], ["Dexterity", "309"], ["Max SP", 8], ["Affection", 2174]]]]])
check("the stats and the key help in the player's look, the list in the look of the game's windows",
      [parts_of_kind(box, engine::Stats).first, parts_of_kind(box, engine::KeyHelp).first, engine::GamePanes.pane_of(list)].map { |part| part.game_look? }, [false, false, true])
trait = part_with_text(box, "Trait: Petite Monster Lord")
text = part_with_text(box, "Can always use Black Magic, Dark, and Demon Arts skills. Skills that sacrifice health have 50% HP cost.")
check("her name, her trait's title and its lines joined to wrap anew in a box that scrolls",
      [texts_of(box).first, trait.nil?, settings.call(text)[:wrap], settings.call(text.parent)[:scroll]], ["Alice", false, true, true])
check("her Library art trimmed to its figure, standing on its bottom",
      parts_of_kind(box, engine::Picture).map { |picture| settings.call(picture).values_at(:portrait, :trim, :fit, :anchor) }, [[view.selected, true, :contain, :bottom]])
check("the key help names Status, the Character menu and the close key", parts_of(box).map { |part| settings.call(part)[:entries] }.compact.flatten.map { |entry| entry[:text] },
      ["Status", "Character menu", "Close"])
# The cursor moves to Granberia.
list.index = 2
lines += logged_lines do
  engine::GamePanes.follow
  10.times { engine::Layer.frame }
  tree_frame
end
check("the cursor on the next row, the box shows Granberia: her name, no trait", [texts_of(box).first, texts_of(box).grep(/Trait/)], ["Granberia", []])
check("her bars show her values at once, none draining down from Alice's",
      [parts_of_kind(box, engine::Gauge).map { |bar| settings.call(bar)[:value] }.first, parts_of_kind(box, engine::Gauge).any? { |bar| bar.frame_tick }],
      ["40 / 151", false])
check("Granberia, without Library art and without a trait, is logged once each", lines.grep(/has no/),
      ["party view: Granberia (actor 16) has no Library art: the party view shows the face", "party view: Granberia (actor 16) has no trait: the party view leaves it out"])
SceneManager.scene.remove_instance_variable(:@party_member_window)

# In the party view, a click on Alice's row opens the Character menu beside it.
$menu = nil
$menu_open = true
# The handle UI.menu gives, open while $menu_open says so.
MenuHandle = Struct.new(:id) do
  # Tells whether the menu is open.
  def open?; $menu_open; end
end
Mod_Framework::UI.define_singleton_method(:menu) { |choices, params = {}, &block| $menu = [choices, params, block]; MenuHandle.new(:mf_menu) }
Edit = Struct.new(:index) do
  # Reads what the list keeps.
  def read(_name); index; end
end
game_pick = 0
view.pick(Edit.new(1), lambda { game_pick += 1 })
check("a pick on Alice's row opens the Character menu beside it, untitled, not the game's move",
      [$menu[0], $menu[1].values_at(:beside, :row, :title), game_pick], [%w[Status Equipment Abilities Effects], ["Foo::PTEdit::Window_PartyMember", 1, nil], 0])
key_texts = lambda do
  10.times { engine::Layer.frame }
  tree_frame
  parts_of(box).map { |part| settings.call(part)[:entries] }.compact.flatten.map { |entry| entry[:text] }
end
list.index = 1
SceneManager.scene.instance_variable_set(:@party_member_window, list)
while_open = key_texts.call
$menu_open = false
engine::Capture.start(:effects_window)
while_held = key_texts.call
engine::Capture.stop(:effects_window)
engine::Capture.next_frame
check("the band names only the Character menu's keys while it is open, none while another window holds the keys, then the box's again",
      [while_open, while_held, key_texts.call], [["Pick", "Back"], [], ["Status", "Character menu", "Close"]])
SceneManager.scene.remove_instance_variable(:@party_member_window)

# Effects in the Character menu opens the Effects window of Alice; W steps to Granberia.
APPLIED = {
  "Alice" => { :skill_types => [["Magic", false], ["Physical", true]],
               :effects => [["SP", "Max SP +10%", nil, 1], ["SP", "Dagger SP Cost 514.8%", "Every skill 90% × Dagger 572% = 514.8%", 1], ["Battle Start", "Auto-State: Regen", nil, 3]],
               :boosts => [["Element", "Fire Booster 20%", nil]] },
  "Granberia" => { :skill_types => [["Sword", false]], :effects => [], :boosts => [] },
}
Mod_Framework::UI::Game.define_singleton_method(:applied_effects) { |character| APPLIED[character.base_name] }
lines = logged_lines { $menu[2].call("Effects", 3) }
check("Effects opens the Effects window titled by Alice alone, its tabs with their counts",
      [$opened.last[0], view.effects_title, view.effects_tab_titles], [view::EffectsWindow, "Effects of Alice", ["Skill Types 2", "Effects 3", "Boosts 1"]])
check("the skill types as chips, the sealed one marked", view.skill_type_chips, [["Magic", false], ["Physical (sealed)", true]])
check("the effects by category, a combined one with its formula as its tooltip, one applied three times counted",
      view.grouped(:effects), [["SP", [{ :text => "Max SP +10%" }, { :text => "Dagger SP Cost 514.8%", :tooltip => "Every skill 90% × Dagger 572% = 514.8%" }]],
                               ["Battle Start", [{ :text => "Auto-State: Regen ×3" }]]])
$sounds.clear
lines += logged_lines { view.step_effects(1) }
check("W steps to the next character of the list with the cursor sound", [view.effects_title, view.effects_tab_titles, $sounds],
      ["Effects of Granberia", ["Skill Types 1", "Effects 0", "Boosts 0"], ["cursor"]])
check("the window and the step are logged", lines.grep(/party view/),
      ["party view: chose Effects", "party view: Effects of Tester B's Alice (actor 2): 2 skill types, 3 effects, 1 boosts",
       "party view: stepped to Granberia (actor 16)", "party view: Effects of Tester B's Granberia (actor 16): 1 skill types, 0 effects, 0 boosts"])
$opened.last[1].close

# Cancel ends the party view: the Players window opens again on Tester B's row once the map is free.
SceneManager.scene = Scene_Map.new
Mod_Framework::UI::Game.define_singleton_method(:look_only?) { false }
lines = logged_lines { back.call(options[:actors][1]) }
check("the way back is logged", lines.grep(/party view/), ["party view: back from the party view of Tester B: to the Players window"])
MGQ_MpWorldOverview.define_singleton_method(:player_rows) { [{ :heading => "Ilias Village" }, { :key => 2 }, { :key => 3 }] }
$pressed_bar = []
Mod_Framework::Additions::Bar.define_singleton_method(:press) { |window, via| $pressed_bar << [window, via] }
Mod_Framework::Additions::Bar.define_singleton_method(:open_window) { MGQ_MpWorldOverview::PlayersWindow }
view.tick
check("the Players window opens again by the party view, its cursor on Tester B's row",
      [$pressed_bar, MGQ_MpWorldOverview.start_row], [[[MGQ_MpWorldOverview::PlayersWindow, "the party view"]], 2])
