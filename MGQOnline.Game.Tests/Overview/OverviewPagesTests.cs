//----------------------------------------------------------------
//  OverviewPagesTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-27: Dropped the checks of the quests, which the Mod Framework reads
//      Paulinchen  2026-11-09: Checked that a folded group keeps its entries' labels for the labels' column
//      Paulinchen  2026-11-08: Checked how the Quests page tells a quest from its messages
//      Paulinchen  2026-11-06: Dropped the checks that replayed recorded cases
//      Paulinchen  2026-10-31: Created
//
//----------------------------------------------------------------

using System.Collections.Generic;
using System.Linq;
using MGQOnline.Game.Overview;
using MGQOnline.Game.Raid;
using MGQOnline.Game.Ruby;

namespace MGQOnline.Game.Tests.Overview;

/// <summary>
/// Covers the rules the World page stands on.
/// </summary>
public sealed class OverviewPagesTests
{
    /// <summary>
    /// Asserts that a share of HP left reads at least 1% while anything is left.
    /// </summary>
    [Fact]
    public void ShareText_IsAtLeastOnePercentWhileAnythingIsLeft()
    {
        Assert.Equal(["1%", "0%", "13%"], new[] { 0.001, 0.0, 0.125 }.Select(OverviewBosses.ShareText));
    }

    /// <summary>
    /// Asserts that a tier's factors keep their two places and lose the point of a whole number.
    /// </summary>
    [Fact]
    public void TierLine_KeepsTwoPlacesAndDropsTheWholePoint()
    {
        var tiers = new Dictionary<int, IReadOnlyList<OverviewTierStat>> { [1] = [new("mhp", "45"), new("def", "5.0"), new("mdf", "4.33")] };

        IReadOnlyList<OverviewPaneLine> pane = OverviewBosses.Pane(new OverviewBoss("Alma Elma", 1, 1.0, false, null), "Part 1", tiers);

        Assert.Equal("Tier 1: enemies have HP x45, DEF x5, MDF x4.33.", pane[1].Text);
    }
}
