//----------------------------------------------------------------
//  PartyRewardsTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Dropped the check of the party chests that gave a key item, which nothing asks for any more
//      Paulinchen  2026-11-06: Dropped the checks that replayed recorded cases
//      Paulinchen  2026-10-31: Checked the party chests that gave a key item
//      Paulinchen  2026-10-28: Created
//
//----------------------------------------------------------------

using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Catchup;

namespace MGQOnline.Game.Tests.Catchup;

/// <summary>
/// Covers the rewards a party member of a Classic world catches up with, as the DLL hands them to
/// the scripts.
/// </summary>
public sealed class PartyRewardsTests
{
    /// <summary>
    /// Asserts that tables without rows give the scripts empty lists.
    /// </summary>
    [Fact]
    public void Write_KeepsEveryListWithoutRows()
    {
        RubyHash written = PartyRewards.Write(CatchupTables.Empty);

        Assert.Equal((0, 0, 0), (written["skills"].AsArray().Count, written["groups"].AsArray().Count, written["chests"].AsArray().Count));
        Assert.Equal(new RubyHash { { "skills", new RubyArray() }, { "actors", new RubyArray() }, { "items", new RubyArray() } }, written["final"]);
    }
}
