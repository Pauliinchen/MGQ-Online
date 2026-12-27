//----------------------------------------------------------------
//  OverviewPages.cs
//
//  Changelog:
//      Paulinchen  2026-12-27: Handed the lists over as whole groups, whose folds, counts and labels are the Mod Framework's
//                            - Dropped the Quests page and the main quest, which the Mod Framework reads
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
    public const string Passed = "Passed";

    /// <summary>
    /// The Unlocks page's group of the levels still to come.
    /// </summary>
    public const string ComingUp = "Coming up";

    /// <summary>
    /// What the list says of a level with an unlock due.
    /// </summary>
    public const string DueText = "Due";

    /// <summary>
    /// Lays the World page out: the players online and the story at the top; in a Raid World
    /// every raid boss by its section in the list.
    /// </summary>
    /// <param name="facts">What the page shows besides the pools.</param>
    /// <param name="pools">The world's pools as they stand now, by key.</param>
    /// <param name="told">The pools' keys in the order they were last told.</param>
    /// <returns>The page; the scripts write its title and note, and add the main quest.</returns>
    public static OverviewModel World(OverviewWorldFacts facts, IReadOnlyList<PoolView> pools, IReadOnlyList<string> told)
    {
        ArgumentNullException.ThrowIfNull(facts);
        string online = facts.Seats > 0 ? Format(PlayersOf, facts.Online, facts.Seats) : facts.Online.ToString(CultureInfo.InvariantCulture);
        List<OverviewGroup> groups = facts.Raid
            ? [.. OverviewBosses.Sections(facts, pools, told).Select(section => new OverviewGroup(section.Section, false,
                [.. section.Bosses.Select(boss => new OverviewBossEntry(boss, section.Section, OverviewBosses.Pane(boss, section.Section, facts.Tiers)))]))]
            : [];
        var players = new OverviewField(PlayersCaption, online);
        OverviewHead head = facts.Raid
            ? new(null, null, [players, new OverviewField(StoryCaption, OverviewText.WorldStoryText(facts.Story?.Part))], [])
            : new(null, null, [players], [ClassicStory]);
        return new OverviewModel(head, groups.Count > 0 ? null : facts.Raid ? NoBosses : ClassicBosses, groups);
    }

    /// <summary>
    /// Lays the Unlocks page out: the catch-up's target and the player's level at the top; the
    /// levels whose every unlock the player got folded under Passed, the others under Coming up.
    /// </summary>
    /// <param name="target">The level characters catch up to, <see langword="null"/> before the catch-up starts.</param>
    /// <param name="level">The player's level as the catch-up counts it, <see langword="null"/> for none.</param>
    /// <param name="unlocks">What the catch-up hands out, by level.</param>
    /// <returns>The page; the scripts add Luka's looks and the formation's grid.</returns>
    public static OverviewModel Unlocks(int? target, int? level, IReadOnlyList<OverviewUnlock> unlocks)
    {
        ArgumentNullException.ThrowIfNull(unlocks);
        var head = new OverviewHead(target is { } to ? Format(ExpHeading, to) : ExpHeadingNone, level is { } at ? Format(YourLevelNote, at) : null, [],
            target is null ? [NoCatchUp] : []);
        List<OverviewLevel> levels = [.. unlocks.Select((unlock, index) => (unlock, index)).GroupBy(pair => pair.unlock.Level).OrderBy(group => group.Key)
            .Select(group => new OverviewLevel(group.Key, [.. group.Select(pair => pair.index)], [.. group.Select(pair => pair.unlock.Name)],
                group.All(pair => pair.unlock.Got), group.Any(pair => pair.unlock.Due)))];
        List<OverviewLevel> passed = [.. levels.Where(entry => entry.Got)];
        List<OverviewLevel> coming = [.. levels.Where(entry => !entry.Got)];
        var groups = new List<OverviewGroup>();
        if (passed.Count > 0)
        {
            groups.Add(new OverviewGroup(Passed, true, passed));
        }

        if (levels.Count > 0)
        {
            groups.Add(new OverviewGroup(ComingUp, false, coming));
        }

        return new OverviewModel(head, levels.Count > 0 ? null : NothingUnlocked, groups);
    }

    /// <summary>
    /// Fills a text's places.
    /// </summary>
    /// <param name="format">The text.</param>
    /// <param name="values">The values.</param>
    /// <returns>The text filled in.</returns>
    private static string Format(string format, params object[] values) => string.Format(CultureInfo.InvariantCulture, format, values);
}
