//----------------------------------------------------------------
//  OverviewPages.cs
//
//  Changelog:
//      Paulinchen  2026-12-27: Dropped the Quests page and the main quest, which the Mod Framework reads
//      Paulinchen  2026-11-09: Handed the World page's players online and story over as values with their captions
//                            - Listed the labels of every entry of a page, those of folded groups too
//      Paulinchen  2026-11-08: Took over the quests' text rules from the scripts
//      Paulinchen  2026-10-31: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using MGQOnline.Game.Raid;

namespace MGQOnline.Game.Overview;

/// <summary>
/// The World overview's pages with a head, a list and a reading pane: the World page and the
/// Unlocks page, from what the scripts read of the game and the world's pools.
/// </summary>
public static class OverviewPages
{
    /// <summary>
    /// The World page.
    /// </summary>
    public const string WorldPage = "world";

    /// <summary>
    /// The Unlocks page.
    /// </summary>
    public const string UnlocksPage = "unlocks";

    /// <summary>
    /// The World page's caption of the players online.
    /// </summary>
    public const string PlayersCaption = "Players online";

    /// <summary>
    /// How the World page writes the players online and the world's seats.
    /// </summary>
    public const string PlayersOf = "{0} / {1}";

    /// <summary>
    /// The World page's caption of a Raid World's story.
    /// </summary>
    public const string StoryCaption = "Story";

    /// <summary>
    /// What the World page says of a Classic world's story.
    /// </summary>
    public const string ClassicStory = "Each party plays its leader's story.";

    /// <summary>
    /// The World page's heading over a section's raid bosses, with how many it holds.
    /// </summary>
    public const string BossSection = "{0} ({1})";

    /// <summary>
    /// What the World page says of a Raid World without raid bosses to list.
    /// </summary>
    public const string NoBosses = "No raid bosses yet.";

    /// <summary>
    /// What the World page says of raid bosses in a Classic world.
    /// </summary>
    public const string ClassicBosses = "Raid bosses fight in Raid Worlds.";

    /// <summary>
    /// A level's heading on the Unlocks page.
    /// </summary>
    public const string LevelHeading = "Level {0}";

    /// <summary>
    /// The Unlocks page's title with the level characters catch up to.
    /// </summary>
    public const string ExpHeading = "Catch-up EXP until level {0}";

    /// <summary>
    /// The Unlocks page's title before the catch-up starts.
    /// </summary>
    public const string ExpHeadingNone = "Catch-up EXP";

    /// <summary>
    /// What the Unlocks page says before the catch-up starts.
    /// </summary>
    public const string NoCatchUp = "Starts once the world's story raises the level cap.";

    /// <summary>
    /// What the Unlocks page says without levels.
    /// </summary>
    public const string NothingUnlocked = "Nothing to catch up with yet.";

    /// <summary>
    /// The note of the Unlocks page's head with the player's level.
    /// </summary>
    public const string YourLevelNote = "Your level {0}";

    /// <summary>
    /// The Unlocks page's group of the levels whose every unlock the player got.
    /// </summary>
    public const string Passed = "Passed ({0})";

    /// <summary>
    /// The Unlocks page's group of the levels still to come.
    /// </summary>
    public const string ComingUp = "Coming up ({0})";

    /// <summary>
    /// The key of the Unlocks page's passed levels' group.
    /// </summary>
    public const string PassedKey = "passed";

    /// <summary>
    /// The key of the Unlocks page's coming levels' group.
    /// </summary>
    public const string ComingKey = "coming";

    /// <summary>
    /// What the list says of a level with an unlock due.
    /// </summary>
    public const string DueText = "Due";

    /// <summary>
    /// Lays the World page out: the players online and the story at the top; in a Raid World
    /// every raid boss by its section in the list.
    /// </summary>
    /// <param name="facts">What the page shows besides the pools.</param>
    /// <param name="folds">The groups the player opened or folded.</param>
    /// <param name="pools">The world's pools as they stand now, by key.</param>
    /// <param name="told">The pools' keys in the order they were last told.</param>
    /// <returns>The page; the scripts write its title and note, and add the main quest.</returns>
    public static OverviewModel World(OverviewWorldFacts facts, OverviewFolds folds, IReadOnlyList<PoolView> pools, IReadOnlyList<string> told)
    {
        ArgumentNullException.ThrowIfNull(facts);
        string online = facts.Seats > 0 ? Format(PlayersOf, facts.Online, facts.Seats) : facts.Online.ToString(CultureInfo.InvariantCulture);
        var list = new List<OverviewItem>();
        var entries = new List<OverviewEntry>();
        var sections = facts.Raid ? OverviewBosses.Sections(facts, pools, told) : [];
        foreach ((string section, IReadOnlyList<OverviewBoss> bosses) in sections)
        {
            List<OverviewEntry> group = [.. bosses.Select(boss => new OverviewBossEntry(boss, section, OverviewBosses.Pane(boss, section, facts.Tiers)))];
            AddGroup(list, folds, WorldPage, section, Format(BossSection, section, bosses.Count), true, group);
            entries.AddRange(group);
        }

        if (sections.Count == 0)
        {
            list.Add(new OverviewItem(facts.Raid ? NoBosses : ClassicBosses, null));
        }

        var players = new OverviewField(PlayersCaption, online);
        OverviewHead head = facts.Raid
            ? new(null, null, [players, new OverviewField(StoryCaption, OverviewText.WorldStoryText(facts.Story?.Part))], [])
            : new(null, null, [players], [ClassicStory]);
        return new OverviewModel(head, list, LabelsOf(entries));
    }

    /// <summary>
    /// Lays the Unlocks page out: the catch-up's target and the player's level at the top; the
    /// levels whose every unlock the player got folded under Passed, the others under Coming up.
    /// </summary>
    /// <param name="target">The level characters catch up to, <see langword="null"/> before the catch-up starts.</param>
    /// <param name="level">The player's level as the catch-up counts it, <see langword="null"/> for none.</param>
    /// <param name="unlocks">What the catch-up hands out, by level.</param>
    /// <param name="folds">The groups the player opened or folded.</param>
    /// <returns>The page; the scripts add Luka's looks and the formation's grid.</returns>
    public static OverviewModel Unlocks(int? target, int? level, IReadOnlyList<OverviewUnlock> unlocks, OverviewFolds folds)
    {
        ArgumentNullException.ThrowIfNull(unlocks);
        var head = new OverviewHead(target is { } to ? Format(ExpHeading, to) : ExpHeadingNone, level is { } at ? Format(YourLevelNote, at) : null, [],
            target is null ? [NoCatchUp] : []);
        List<OverviewLevel> levels = [.. unlocks.Select((unlock, index) => (unlock, index)).GroupBy(pair => pair.unlock.Level).OrderBy(group => group.Key)
            .Select(group => new OverviewLevel(group.Key, [.. group.Select(pair => pair.index)], [.. group.Select(pair => pair.unlock.Name)],
                group.All(pair => pair.unlock.Got), group.Any(pair => pair.unlock.Due)))];
        List<OverviewLevel> passed = [.. levels.Where(entry => entry.Got)];
        List<OverviewLevel> coming = [.. levels.Where(entry => !entry.Got)];
        var list = new List<OverviewItem>();
        if (passed.Count > 0)
        {
            AddGroup(list, folds, UnlocksPage, PassedKey, Format(Passed, passed.Count), false, passed);
        }

        if (levels.Count > 0)
        {
            AddGroup(list, folds, UnlocksPage, ComingKey, Format(ComingUp, coming.Count), true, coming);
        }
        else
        {
            list.Add(new OverviewItem(NothingUnlocked, null));
        }

        return new OverviewModel(head, list, LabelsOf(levels));
    }

    /// <summary>
    /// Adds a group to a list: its row, which folds it, and while open its entries.
    /// </summary>
    /// <param name="list">The list's rows.</param>
    /// <param name="folds">The groups the player opened or folded.</param>
    /// <param name="page">The page.</param>
    /// <param name="key">The group's key.</param>
    /// <param name="title">Its title.</param>
    /// <param name="open">Whether it starts open.</param>
    /// <param name="entries">Its entries.</param>
    private static void AddGroup(List<OverviewItem> list, OverviewFolds folds, string page, string key, string title, bool open, IReadOnlyList<OverviewEntry> entries)
    {
        var fold = new OverviewFold(key, title, folds.IsOpen(page, key, open));
        list.Add(new OverviewItem(null, fold));
        if (fold.Open)
        {
            list.AddRange(entries.Select(entry => new OverviewItem(null, entry)));
        }
    }

    /// <summary>
    /// Lists the labels of entries as their rows show them, each once.
    /// </summary>
    /// <param name="entries">The entries.</param>
    /// <returns>The labels.</returns>
    private static List<string> LabelsOf(IEnumerable<OverviewEntry> entries) =>
        [.. entries.Select(entry => entry.Row().Label).OfType<string>().Where(label => label.Length > 0).Distinct(StringComparer.Ordinal)];

    /// <summary>
    /// Fills a text's places.
    /// </summary>
    /// <param name="format">The text.</param>
    /// <param name="values">The values.</param>
    /// <returns>The text filled in.</returns>
    private static string Format(string format, params object[] values) => string.Format(CultureInfo.InvariantCulture, format, values);
}
