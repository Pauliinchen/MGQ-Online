#----------------------------------------------------------------
#  world_overview_pages.rbx
#
#  Changelog:
#      Paulinchen  2026-12-28: Gave each line of the head and the pane a key, as the Mod Framework asks of parts made in a loop
#      Paulinchen  2026-12-27: Framed the catch-up beside the portrait, two members a row
#                            - Laid the pages out with the groups, the head and the pane of the Mod Framework's page view, which counts and keeps the folds
#                            - Left the quests to the Mod Framework, whose main quest the World page lists and whose Quest Portraits row picks the pictures
#      Paulinchen  2026-12-14: Named Settings > Mods in the log texts
#      Paulinchen  2026-11-11: Listed the items unlocking a job or race among the key items, as the catch-up names them
#      Paulinchen  2026-11-09: Lined the labels' column up by every entry's label, folded ones too, measured by the Mod Framework
#                            - Lined the Unlocks page's grid up in a grid of the Mod Framework
#                            - Showed the head's values with their captions as fields of the Mod Framework
#      Paulinchen  2026-11-08: Showed the characters of the heads and the reading pane as avatars of the Mod Framework
#                            - Looked up the quests' texts and speakers at the places the DLL's quest walk names
#                            - Gave its UI ids the mgq_online_ prefix
#      Paulinchen  2026-11-06: Dropped the picture behind the Quests page, which page views no longer take
#                            - Drew the icons of the heads and the pane's things with the icon part
#                            - Renamed add_options to offer_row, which the Mod Framework's scan no longer takes for a call of the old UI
#                            - Showed the pages in page views of the UI layer, their heads and panes as markup
#      Paulinchen  2026-11-05: Read the raid bosses' tiers and the troop of a pool's boss from the DLL's table
#                            - Read the Chaos route's variable from story_ids.rbx
#                            - Counted the pages' reads by the bridge's frame
#      Paulinchen  2026-11-01: Showed the pages in the Mod Framework's page views
#                            - Drew the portraits itself from the faces and figures the Mod Framework finds
#                            - Laid the World, Quests and Unlocks pages out and kept their folds in the DLL
#      Paulinchen  2026-10-31: Kept its row and read the mouse through the Mod Framework
#      Paulinchen  2026-10-24: Laid the pages of other mods out like the World page, with buttons and controls in the pane
#      Paulinchen  2026-10-23: Took the World page's note of the world from the DLL
#                            - Asked the catch-up for each member's factor as text
#                            - Read the world's part from the relay's summary of its story tracks
#                            - Labelled the objective with OBJECTIVE_LABEL
#      Paulinchen  2026-10-13: Left a story's temporary party and companions on a visit out of the Unlocks page's grid
#      Paulinchen  2026-10-12: Created
#
#----------------------------------------------------------------

# The Bar's windows laid out with a head, a list and a reading pane: the World window and
# a Raid World's Unlocks window, each a page view of the Mod Framework's UI layer
# (OverviewPage). The DLL lays each page out (OverviewPages in MGQOnline.Game) from what the script
# reads of the game; the script adds the pictures and the panes that name the game's things. The
# World page's main quest is the Mod Framework's, which reads the quests for its Quests window.
module MGQ_MpWorldOverview
  # Luka's actor, whose portrait heads the Unlocks page.
  LUKA = 1

  # The pages laid out with a head, a list and a reading pane.
  SPLIT_PAGES = [:world, :unlocks]

  # The topic that lays the World page out: "seats", "story" (nil, or "part" and "done"),
  # "sections" ([name, [boss names]] each), "bosses" ({boss name => [section,
  # tier]}) and "tiers" ({tier => [[stat, factor]]}) in; the page out, see model_of.
  WORLD_TOPIC = "overview.world"

  # What the World page's list and its pane call the main quest.
  OBJECTIVE = "Objective"

  # The topic that lays the Unlocks page out: "target", "level" and "unlocks" ([level, name, got,
  # due] each) in; the page out, see model_of.
  UNLOCKS_TOPIC = "overview.unlocks"

  # The whole parts a gauge's share crosses the bridge in, since no float crosses it.
  GAUGE_PARTS = 1_000_000

  # A page's head: a character's picture or an icon in a framed box, its title with a note at the
  # right, and under it values with their captions ([caption, value] each), lines or a grid of
  # columns.
  Head = Struct.new(:actor, :icon, :title, :note, :fields, :lines, :grid)

  # A page's model as the DLL laid it out: its head, what its list says without groups (nil with
  # any) and the groups of its list as the page view takes them, their items each an Entry.
  Model = Struct.new(:head, :none, :groups)

  # An entry of a page's list: what its row shows (RowView) and what it holds, the DLL's
  # description itself: ["boss", section, name, defeated, by, pane lines] or ["level", level, unlocks
  # (places in the list handed), got, due].
  Entry = Struct.new(:row, :value)

  # A level of the Unlocks page: the level, what it brings (MGQ_MpWorldCatchup::Unlock), whether the
  # player got all of it, and whether any of it is due.
  Level = Struct.new(:level, :unlocks, :got, :due)

  # What a list row shows: a label at the left, its text, a note at the right, whether it is dimmed,
  # and the share of a gauge, if any.
  RowView = Struct.new(:label, :text, :note, :dim, :gauge)

  # What the reading pane shows: its title, its paragraphs, and its lines, each [:text, line],
  # [:item, PaneItem], [:gauge, share, text] or [:gap].
  Pane = Struct.new(:title, :texts, :lines)

  # A pane line naming something by its icon or its character's picture, with a note at the right.
  PaneItem = Struct.new(:icon, :actor, :name, :note, :dim)

  # A member's level in the Unlocks page's grid.
  LEVEL_SHORT = "Lv %d"

  # How the pane titles a level once it passed.
  LEVEL_PASSED = "%s, passed"

  # What the pane calls moving on from a part.
  MOVING_ON = "Moving on from %s"

  # How a pane item names an amount above one.
  AMOUNT = "%s x%d"

  # Reads a page's model, every READ_FRAMES or once forget_model asked for it again.
  #
  # @param page [Symbol] One of SPLIT_PAGES.
  # @return [Model] The model; the same object while nothing changed, which the view goes by.
  def self.model(page)
    @models ||= {}
    @models_at ||= {}
    at = @models_at[page]
    return @models[page] if @models[page] && at && MGQ_Multiplayer::Bridge.frame_number - at < READ_FRAMES

    @models_at[page] = MGQ_Multiplayer::Bridge.frame_number
    built = page == :world ? world_model : unlock_model
    old = @models[page]
    @models[page] = old && old.to_a == built.to_a ? old : built
  rescue => e
    log_once([:model, page], "laying out the #{page} page failed: #{e.class}: #{e.message}")
    @models[page] = Model.new(nil, nil, [])
  end

  # Has a page's model read again at its next look.
  #
  # @param page [Symbol] One of SPLIT_PAGES.
  def self.forget_model(page)
    @models_at.delete(page) if @models_at
  end

  # Lays the World page out through the DLL: the world's name, type, difficulty, players and story
  # at the top; in a Raid World every raid boss by its section in the list. The script hands what
  # only the game knows: the raid bosses' tables.
  #
  # @return [Model] The model.
  def self.world_model
    world = MGQ_MpWorld.world
    counters = MGQ_MpWorldStory.world
    story = counters ? { "part" => counters["part"].to_s, "done" => Array(counters["done"]).map { |part| part.to_s } } : nil
    sections = MGQ_MpRaidBosses.sections.map { |section, names| [section.to_s, names.map { |name| name.to_s }] }
    pooled = MGQ_MpRaidPool.pools.keys.map { |key| MGQ_MpRaidPool.boss_key(key) }
    bosses = {}
    (sections.map { |_, names| names }.flatten + pooled).uniq.each { |name| bosses[name] = [section_of(name), tier_of(name)] }
    tiers = {}
    MGQ_MpRaidBosses.tiers.each { |tier, stats| tiers[tier] = stats.map { |stat, factor| [stat.to_s, factor.to_s] } }
    request = { "seats" => world ? world.seats.to_i : 0, "story" => story, "sections" => sections, "bosses" => bosses, "tiers" => tiers }
    data = model_of(MGQ_Multiplayer::Bridge.call(WORLD_TOPIC, request))
    data.head.title = world_name
    data.head.note = world_note
    data.head.icon = WORLD_ICON
    data
  end

  # Lays the Unlocks page out through the DLL: Luka with the formation's catch-up experience at the
  # top; the levels whose every unlock the player got folded under Passed, the others under Coming
  # up. The script adds the formation's grid and Luka.
  #
  # @return [Model] The model.
  def self.unlock_model
    target = MGQ_MpWorldCatchupExp.target
    @unlocks = MGQ_MpWorldCatchup.unlocks
    request = { "target" => target, "level" => MGQ_MpWorldCatchup.counted_level,
                "unlocks" => @unlocks.map { |unlock| [unlock.level, unlock.name.to_s, unlock.got ? true : false, unlock.due ? true : false] } }
    data = model_of(MGQ_Multiplayer::Bridge.call(UNLOCKS_TOPIC, request))
    hero = $game_actors ? $game_actors[LUKA] : nil
    data.head.actor = hero
    data.head.grid = $game_party.battle_members.select { |actor| MGQ_MpWorldCatchup.counts?(actor) }.map { |actor| exp_cells(actor, target) } if target
    data
  end

  # Reads a page the DLL laid out.
  #
  # @param answer [Hash, nil] "head" ("title", "note", "fields", "lines"), "none" (what the list says
  #   without groups) and "groups" ([title, whether it starts folded, entries] each, an entry the
  #   row's view [label, text, note, dim, gauge in GAUGE_PARTS] and its value, see Entry).
  # @return [Model] The model; an empty one while the DLL did not answer.
  def self.model_of(answer)
    return Model.new(Head.new(nil, nil, "", nil, [], [], nil), nil, []) unless answer

    told = answer["head"]
    head = Head.new(nil, nil, told["title"].to_s, told["note"], Array(told["fields"]), Array(told["lines"]), nil)
    groups = answer["groups"].map { |title, folded, entries| { :title => title, :folded => folded, :items => entries.map { |view, value| entry_of(view, value) } } }
    Model.new(head, answer["none"], groups)
  end

  # Reads an entry the DLL laid out, see model_of.
  #
  # @param view [Array] The row's view.
  # @param value [Array] The entry's value.
  # @return [Entry] The entry.
  def self.entry_of(view, value)
    label, text, note, dim, gauge = view
    Entry.new(RowView.new(label, text.to_s, note, dim ? true : false, gauge && gauge.to_f / GAUGE_PARTS), value)
  end

  # Tells a formation member's catch-up experience for the Unlocks page's head.
  #
  # @param actor [Game_Actor] The member.
  # @param target [Integer] The level characters catch up to.
  # @return [Array<String>] Their name, level and factor.
  def self.exp_cells(actor, target)
    [actor.name.to_s, LEVEL_SHORT % actor.base_level, MGQ_MpWorldCatchupExp.factor_text(actor.base_level, target)]
  end

  # Lists what stands above the groups of a page's list: on the World page the main quest, then what
  # the list says without groups.
  #
  # @param page [Symbol] One of SPLIT_PAGES.
  # @param data [Model] The page's model.
  # @return [Array<Hash, String>] The main quest as the Mod Framework tells it, and the text.
  def self.loose_items(page, data)
    [page == :world ? Mod_Framework::Additions::Quests.page["main"] : nil, data.none].compact
  end

  # Tells what the reading pane shows of the item picked: the main quest with its paragraphs, a raid
  # boss as the DLL wrote its pane, or what a level brings, see level_pane.
  #
  # @param item [Hash, Entry, nil] The main quest or an entry; nil for none.
  # @return [Pane, nil] The pane; nil for nothing picked.
  def self.pane_of(item)
    return nil unless item
    return Pane.new(OBJECTIVE, item["texts"], []) if item.is_a?(Hash)

    kind, *value = item.value
    return level_pane(Level.new(value[0], value[1].map { |place| Array(@unlocks)[place] }.compact, value[2], value[3])) if kind == "level"

    lines = value[4].map { |line, text, share| line == "gauge" ? [:gauge, share.to_f / GAUGE_PARTS, text] : [:text, text] }
    Pane.new(value[1].to_s, nil, lines)
  end

  # Lays a level out for the pane: what it brings in groups half a line apart, the key items first,
  # then moving on, the companions, the skills, the Makina and the other items; a note every one of
  # them shares stands once in the title.
  #
  # @param entry [Level] The level.
  # @return [Pane] The pane.
  def self.level_pane(entry)
    groups = Hash.new { |hash, key| hash[key] = [] }
    entry.unlocks.each do |unlock|
      note = unlock.got ? DONE : (unlock.due ? DUE : nil)
      case unlock.kind
      when :story
        groups[:story] << PaneItem.new(nil, nil, MOVING_ON % unlock.name, note, unlock.got)
        (unlock.gains || []).each do |gain|
          name = gain.amount.to_i > 1 ? AMOUNT % [gain.name, gain.amount] : gain.name
          groups[gain.kind] << PaneItem.new(gain.icon, nil, name, note, unlock.got)
        end
      when :companion
        actor = unlock.id && $data_actors ? $data_actors[unlock.id] : nil
        groups[:companion] << PaneItem.new(nil, actor, unlock.name, note, unlock.got)
      else
        groups[:makina] << PaneItem.new(unlock.icon, nil, unlock.name, note, unlock.got)
      end
    end
    kinds = [:key, :story, :companion, :skill, :makina, :item].map { |kind| groups[kind] }.reject(&:empty?)
    title = LEVEL_HEADING % entry.level
    title = LEVEL_PASSED % title if entry.got
    notes = kinds.flatten.map { |item| item.note }.uniq
    if notes.size == 1
      title = [title, notes.first].join(TITLE_JOIN) if notes.first && !entry.got
      kinds.flatten.each { |item| item.note = nil }
    end
    lines = kinds.map { |items| items.map { |item| [:item, item] } }.inject { |all, group| all + [[:gap]] + group }
    Pane.new(title, nil, lines || [])
  end

  # Finds the section of a pool's boss: its milestone's or OPTIONAL's, else that of the troop a
  # fight with its own name belongs to.
  #
  # @param name [String] The pool's boss, see MGQ_MpRaidPool.boss_key.
  # @return [String, nil] The section, nil for a boss the tables lack.
  def self.section_of(name)
    MGQ_MpRaidBosses.section(name) || MGQ_MpRaidBosses.section(MGQ_MpRaidBosses.troop_of_key(name))
  end

  # Finds the tier of a raid boss by its name, as section_of finds its section.
  #
  # @param name [String] The boss's name.
  # @return [Integer, nil] Its tier, nil for a name the tables lack.
  def self.tier_of(name)
    MGQ_MpRaidBosses.key_tier(name) || MGQ_MpRaidBosses.tier(MGQ_MpRaidBosses.troop_of_key(name))
  end

  # Makes the list row of an item: a dim line of text, the main quest by its first sentence, or an
  # entry with its label, its text, its note at the right, dimmed, and a thin gauge.
  #
  # @param item [String, Hash, Entry] The text, the main quest or an entry.
  # @return [Hash] The row.
  def self.entry_row(item)
    return { :none => item } if item.is_a?(String)
    return { :label => OBJECTIVE, :text => item["first"] } if item.is_a?(Hash)

    view = item.row
    row = { :text => view.text, :right_color => :dim, :faint => view.dim }
    row[:label] = view.label if view.label
    row[:right] = view.note if view.note
    row[:gauge] = view.gauge if view.gauge
    row
  end

  # The page of the World or the Unlocks window: a page view of a head, the main quest, the model's
  # groups, and a reading pane of the item picked.
  class OverviewPage < UI::Component
    # Side of a portrait beside a thing named in the pane.
    ITEM_PICTURE = 24

    # Height of a line of members in the head, two of which end with its portrait.
    MEMBER_LINE = 17

    # Room a gap between two groups of the pane's lines takes.
    GAP = 8

    # The page: :world or :unlocks.
    param :kind

    # The item picked: the main quest or an entry.
    state :picked, nil

    # The model is read only while its page shows, since each read asks the DLL.
    watch(:every => WATCH_FRAMES) do
      next nil unless MGQ_MpWorldOverview.page == kind

      additions = Mod_Framework::Additions
      [MGQ_MpWorldOverview.model(kind).object_id, additions.quest_faces?, kind == :world ? additions::Quests.serial : nil]
    end

    # Describes the page.
    def render
      overview = MGQ_MpWorldOverview
      data = overview.model(kind)
      page_view overview.loose_items(kind, data), groups: data.groups, row: ->(item) { overview.entry_row(item) }, bind: :picked, height: :fill,
                id: :"mgq_online_overview_#{kind}", on_fold: ->(group, open) { overview.log("#{open ? 'opened' : 'folded'} #{group} on the #{kind} page") } do
        head_of(data.head) if data.head
        pane = overview.pane_of(picked)
        page_pane(pane ? { title: pane.title, texts: pane.texts } : {}) { lines_of(pane.lines) if pane }
      end
    end

    private

    # Describes the head: a portrait or an icon, the title with its note, and its values, its lines
    # or a grid.
    #
    # @param head [Head] The head.
    def head_of(head)
      members = Array(head.grid)
      page_head title: head.title, note: head.note, icon: head.icon, avatar: head.actor && Mod_Framework::Additions::Quests.portrait(head.actor), framed: !members.empty? do
        captions = head.fields.map { |caption, _value| caption }
        head.fields.each do |caption, value|
          field(caption, caption_width: captions, key: caption) { text value, typo: :body2 }
        end
        head.lines.each_with_index { |line, index| text line, typo: :body2, wrap: true, key: :"line_#{index}" }
        head_grid(members) unless members.empty?
      end
    end

    # Describes the head's grid: each member's name, level and catch-up factor, two members a row, in
    # columns that line up from row to row.
    #
    # @param cells [Array<Array<String>>] Each member's [name, level, factor].
    def head_grid(cells)
      grid spacing: 0 do
        cells.each_with_index do |(name, level, factor), index|
          grid_item(xs: 3, key: :"name_#{index}") { text name.to_s, typo: :body2, line_height: MEMBER_LINE }
          grid_item(xs: 2, key: :"level_#{index}") { text level.to_s, typo: :body2, line_height: MEMBER_LINE }
          grid_item(xs: 1, key: :"factor_#{index}") { text factor.to_s, typo: :body2, line_height: MEMBER_LINE, color: :title }
        end
      end
    end

    # Describes the pane's lines.
    #
    # @param lines [Array<Array>] The lines, see Pane.
    def lines_of(lines)
      lines.each_with_index do |(kind, value, extra), index|
        key = :"line_#{index}"
        case kind
        when :text then text value.to_s, wrap: true, key: key
        when :gap then stack(height: GAP, key: key) {}
        when :gauge then progress value: value.to_f, max: 1, size: :small, text: extra.to_s, key: key
        when :item then item_of(value, key)
        end
      end
    end

    # Describes a thing the pane names: its icon or portrait, its name, dimmed once had, and its
    # note at the right.
    #
    # @param item [PaneItem] The thing.
    # @param key [Symbol] Its key among the pane's lines.
    def item_of(item, key)
      stack row: true, key: key do
        if item.icon
          icon item.icon
        elsif item.actor
          avatar Mod_Framework::Additions::Quests.portrait(item.actor).merge(width: ITEM_PICTURE, height: ITEM_PICTURE)
        end
        name = { grow: 1 }
        name[:color] = :dim if item.dim
        text item.name.to_s, name
        text(item.note.to_s, typo: :caption, color: :dim) if item.note
      end
    end
  end
end
