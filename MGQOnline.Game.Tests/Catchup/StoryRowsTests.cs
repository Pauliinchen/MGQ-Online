//----------------------------------------------------------------
//  StoryRowsTests.cs
//
//  Changelog:
//      Paulinchen  2026-11-13: Dropped the check of a take of another route, whose rule went with the restock of key items
//      Paulinchen  2026-11-06: Dropped the recorded row cases and read the relay's seed
//      Paulinchen  2026-10-28: Checked that a key item row of another route never takes back what a route gave
//                            - Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.Json;
using MGQOnline.Game.Catchup;
using MGQOnline.Game.Story;

namespace MGQOnline.Game.Tests.Catchup;

/// <summary>
/// Covers the row rules over the relay's seed of the tables (see <see cref="TableFiles"/>) and
/// over rows a test writes.
/// </summary>
public sealed class StoryRowsTests
{
    /// <summary>
    /// The tables of the relay's seed.

    /// </summary>
    private static readonly CatchupTables Tables = ReadTables();

    /// <summary>
    /// Asserts that a lasting companion's join is never temporary, and that a mark of a variable never
    /// set does not hold.
    /// </summary>
    [Fact]
    public void Rules_KeepALastingCompanionAndAnUnsetVariable()
    {
        CatchupJoin alice = Tables.Joins.First(join => join.Actor == 5);
        CatchupRemoval taken = new(5, 5, alice.Place, false, alice.Index + 1);
        CatchupTables without = CatchupTables.Read(default);
        var story = new StoryValues([2010], [], []);

        Assert.True(StoryRows.TakesBack(taken, alice));
        Assert.Empty(StoryRows.TakingBack(Tables, alice));
        Assert.Empty(without.Rules.LastingCompanions);
        Assert.False(story.Holds(new StoryMark(StoryKey.Variable(1001), 0)));
        Assert.True(new StoryValues([], [new KeyValuePair<int, long>(1001, 0)], []).Holds(new StoryMark(StoryKey.Variable(1001), 0)));
    }

    /// <summary>
    /// Reads the tables from their files.
    /// </summary>
    /// <returns>The tables.</returns>
    private static CatchupTables ReadTables()
    {
        using JsonDocument tables = JsonDocument.Parse(TableFiles.TablesText());
        return CatchupTables.Read(tables.RootElement);
    }
}
