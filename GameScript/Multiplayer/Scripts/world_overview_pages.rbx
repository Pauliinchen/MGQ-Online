#----------------------------------------------------------------
#  world_overview_pages.rbx
#
#  Changelog:
#      Paulinchen  2026-12-27: Left the quests to the Mod Framework, whose main quest the World page lists and whose Quest Portraits row picks the pictures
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
# reads of the game; the script adds the pictures and the panes that name the game's things, and the
# view shows it and tells the folds. The World page's main quest is the Mod Framework's, which reads
# the quests for its Quests window.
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

  # The topic that keeps whether the player opened or folded a group of a page: "page", "key" and
  # "open" in.
  FOLD_TOPIC = "overview.fold"

  # The whole parts a gauge's share crosses the bridge in, since no float crosses it.
  GAUGE_PARTS = 1_000_000

  # A page's head: a character's picture or an icon in a framed box, its title with a note at the
  # right, and under it values with their captions ([caption, value] each), lines or a grid of
  # columns.
  Head = Struct.new(:actor, :icon, :title, :note, :fields, :lines, :grid)

  # A page's model as the DLL laid it out: its head, the rows of its list ([:none, text], [:fold,
  # Entry] or [:entry, Entry]) and the labels of every entry, those of folded groups too.
  Model = Struct.new(:head, :rows, :labels)

  # A group or an entry of a page's list as the DLL describes it: its kind ("fold", "boss" or
  # "level"), what its row shows (RowView) and what it holds, the DLL's description itself:
  # ["fold", key, title, open], ["boss", section, name, defeated, by, pane lines] or ["level",
  # level, unlocks (places in the list handed), got, due]; or the main quest, "objective", which
  # holds its texts.
  Entry = Struct.new(:kind, :row, :value)

  # A level of the Unlocks page: the level, what it brings (MGQ_MpWorldCatchup::Unlock), whether the
  # player got all of it, and whether any of it is due.
  Level = Struct.new(:level, :unlocks, :got, :due)

  # What a list row shows: a label at the left, its text, a note at the right, whether it is dimmed,
  # and the share of a gauge, if any.
  RowView = Struct.new(:label, :text, :note, :dim, :gauge)

  # What the reading pane shows: its title, the character it is about, and its lines, each
  # [:text, paragraph], [:item, PaneItem], [:gauge, share, text] or [:gap].
  Pane = Struct.new(:title, :actor, :lines)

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
    @models[page] = Model.new(nil, [], [])
  end

  # Has a page's model read again at its next look.
  #
  # @param page [Symbol] One of SPLIT_PAGES.
  def self.forget_model(page)
    @models_at.delete(page) if @models_at
  end

  # Lays the World page out through the DLL: the world's name, type, difficulty, players and story
  # at the top; in a Raid World every raid boss by its section in the list, under the main quest. The
  # script hands what only the game knows: the raid bosses' tables.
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
    if (main = Mod_Framework::Additions::Quests.page["main"])
      data.rows.unshift([:entry, Entry.new("objective", RowView.new(OBJECTIVE, main["first"], nil, false, nil), main["texts"])])
      data.labels.unshift(OBJECTIVE)
    end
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
  # @param answer [Hash, nil] "head" ("title", "note", "fields", "lines"), "rows" (["none", text], or
  #   ["fold"] or ["entry"] with the row's view [label, text, note, dim, gauge in GAUGE_PARTS] and
  #   the entry, see Entry) and "labels" (every entry's label, those of folded groups too).
  # @return [Model] The model; an empty one while the DLL did not answer.
  def self.model_of(answer)
    return Model.new(Head.new(nil, nil, "", nil, [], [], nil), [], []) unless answer

    told = answer["head"]
    head = Head.new(nil, nil, told["title"].to_s, told["note"], Array(told["fields"]), Array(told["lines"]), nil)
    rows = answer["rows"].map do |kind, view, value|
      next [:none, view.to_s] if kind == "none"

      label, text, note, dim, gauge = view
      [kind == "fold" ? :fold : :entry, Entry.new(value[0], RowView.new(label, text.to_s, note, dim ? true : false, gauge && gauge.to_f / GAUGE_PARTS), value)]
    end
    Model.new(head, rows, Array(answer["labels"]))
  end

  # Tells a formation member's catch-up experience for the Unlocks page's head.
  #
  # @param actor [Game_Actor] The member.
  # @param target [Integer] The level characters catch up to.
  # @return [Array<String>] Their name, level and factor.
  def self.exp_cells(actor, target)
    [actor.name.to_s, LEVEL_SHORT % actor.base_level, MGQ_MpWorldCatchupExp.factor_text(actor.base_level, target)]
  end

  # Tells what the reading pane shows of an entry: the main quest with its paragraphs, a raid boss
  # as the DLL wrote its pane, or what a level brings, see level_pane.
  #
  # @param entry [Entry, nil] The entry.
  # @return [Pane, nil] The pane; nil for nothing picked and for a group.
  def self.pane_of(entry)
    return nil unless entry

    value = entry.value
    case entry.kind
    when "objective" then Pane.new(OBJECTIVE, nil, paragraphs(value))
    when "boss"
      lines = value[5].map { |kind, text, share| kind == "gauge" ? [:gauge, share.to_f / GAUGE_PARTS, text] : [:text, text] }
      Pane.new(value[2].to_s, nil, lines)
    when "level" then level_pane(Level.new(value[1], value[2].map { |place| Array(@unlocks)[place] }.compact, value[3], value[4]))
    end
  end

  # Lays texts out as paragraphs with a gap between two.
  #
  # @param texts [Array<String>] The texts.
  # @return [Array<Array>] The pane's lines.
  def self.paragraphs(texts)
    texts.each_with_index.inject([]) { |lines, (text, index)| lines + (index > 0 ? [[:gap]] : []) + [[:text, text]] }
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

  # Tells the pane of a pick.
  #
  # @param data [Model] The page's model.
  # @param pick [Object, nil] The item picked, a model's row [:entry, Entry]; nil for none.
  # @return [Pane, nil] The pane.
  def self.pick_pane(data, pick)
    pick.is_a?(Array) && pick[0] == :entry ? pane_of(pick[1]) : nil
  end

  # Opens or folds a group of an own page, which the DLL keeps while the game runs; the page reads
  # its model anew.
  #
  # @param page [Symbol] One of SPLIT_PAGES.
  # @param key [String] The group.
  # @param open [Boolean] Whether it is open now.
  def self.fold(page, key, open)
    MGQ_Multiplayer::Bridge.call(FOLD_TOPIC, "page" => page.to_s, "key" => key.to_s, "open" => open ? true : false)
    forget_model(page)
    log("#{open ? 'opened' : 'folded'} #{key} on the #{page} page")
  end

  # Makes the list row of a model's row: a line of text, a group with whether it is open, or an
  # entry with its label, its text, its note at the right, dimmed, and a thin gauge.
  #
  # @param item [Array] The model's row: [:none, text], [:fold, Entry] or [:entry, Entry].
  # @return [Hash] The row.
  def self.entry_row(item)
    kind, value = item
    return { :none => value.to_s } if kind == :none

    _kind, key, title, open = value.value
    return { :group => key, :text => title.to_s, :open => open ? true : false } if kind == :fold

    view = value.row
    row = { :text => view.text.to_s, :right_color => :dim, :faint => view.dim ? true : false }
    row[:label] = view.label if view.label
    row[:right] = view.note if view.note
    row[:gauge] = view.gauge if view.gauge
    row
  end

  # The page of the World or the Unlocks window: a page view of a head, the model's rows
  # in their groups, and a reading pane of the entry picked.
  class OverviewPage < UI::Component
    # Side of a portrait or an icon in the head.
    HEAD_PICTURE = 64

    # Side of a portrait beside a thing named in the pane.
    ITEM_PICTURE = 24

    # Room a gap between two groups of the pane's lines takes.
    GAP = 8

    # The page: :world or :unlocks.
    param :kind

    # The item picked: a model's row.
    state :picked, nil

    # The model is read only while its page shows, since each read asks the DLL.
    watch(:every => WATCH_FRAMES) { MGQ_MpWorldOverview.page == kind ? [MGQ_MpWorldOverview.model(kind).object_id, Mod_Framework::Additions.quest_faces?] : nil }

    # Describes the page.
    def render
      overview = MGQ_MpWorldOverview
      data = overview.model(kind)
      head = data.head
      view = { id: :"mgq_online_overview_#{kind}", row: ->(item) { overview.entry_row(item) }, bind: :picked, height: :fill,
               on_fold: ->(group, open) { overview.fold(kind, group, open) } }
      view[:label_width] = data.labels unless data.labels.empty?
      page_view data.rows, view do
        page_head { head_of(head) } if head
        page_pane { pane_of(overview.pick_pane(data, picked)) }
      end
    end

    private

    # Describes the head: a portrait or an icon, the title with its note, and its values, its lines
    # or a grid.
    #
    # @param head [Head] The head.
    def head_of(head)
      stack row: true do
        if head.actor
          avatar Mod_Framework::Additions::Quests.portrait(head.actor).merge(shape: :box, width: HEAD_PICTURE, height: HEAD_PICTURE)
        elsif head.icon
          icon head.icon
        end
        stack grow: 1 do
          stack row: true do
            text head.title.to_s, typo: :subtitle1, most_lines: 1, grow: 1
            text(head.note.to_s, color: :dim) if head.note
          end
          captions = head.fields.map { |caption, _value| caption.to_s }
          head.fields.each do |caption, value|
            field(caption.to_s, caption_width: captions, key: caption.to_s) { text value.to_s, typo: :body2 }
          end
          Array(head.lines).each { |line| text line.to_s, typo: :body2, wrap: true }
          head_grid(head.grid) unless Array(head.grid).empty?
        end
      end
    end

    # Describes the head's grid: each member's name, level and catch-up factor in columns that line
    # up from member to member.
    #
    # @param cells [Array<Array<String>>] Each member's [name, level, factor].
    def head_grid(cells)
      grid spacing: 1 do
        cells.each_with_index do |(name, level, factor), index|
          grid_item(xs: 6, key: :"name_#{index}") { text name.to_s, typo: :body2 }
          grid_item(xs: 3, key: :"level_#{index}") { text level.to_s, typo: :body2 }
          grid_item(xs: 3, key: :"factor_#{index}") { text factor.to_s, typo: :body2, color: :title }
        end
      end
    end

    # Describes the pane: its title beside a portrait, then its lines.
    #
    # @param pane [Pane, nil] The pane, nil for nothing picked.
    def pane_of(pane)
      return unless pane

      stack row: true do
        avatar(Mod_Framework::Additions::Quests.portrait(pane.actor).merge(size: :medium)) if pane.actor
        text pane.title.to_s, typo: :subtitle2, wrap: true, grow: 1
      end
      pane.lines.each do |kind, value, extra|
        case kind
        when :text then text value.to_s, wrap: true
        when :gap then stack(height: GAP) {}
        when :gauge then progress value: value.to_f, max: 1, size: :small, text: extra.to_s
        when :item then item_of(value)
        end
      end
    end

    # Describes a thing the pane names: its icon or portrait, its name, dimmed once had, and its
    # note at the right.
    #
    # @param item [PaneItem] The thing.
    def item_of(item)
      stack row: true do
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
