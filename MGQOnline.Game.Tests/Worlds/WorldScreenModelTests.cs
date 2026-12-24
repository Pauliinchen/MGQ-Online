//----------------------------------------------------------------
//  WorldScreenModelTests.cs
//
//  Changelog:
//      Paulinchen  2026-11-14: Checked that the longest texts of the details fit their rooms, a Raid World's squad in three small lines
//      Paulinchen  2026-11-06: Dropped the checks that replayed recorded cases
//      Paulinchen  2026-10-30: Read no game data comparison into the facts, which the details no longer make
//                            - Dropped the comparison of the screen texts with their copy in screen.json
//      Paulinchen  2026-10-23: Created
//
//----------------------------------------------------------------

using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using MGQOnline.Game.Mods;
using MGQOnline.Game.Worlds;

namespace MGQOnline.Game.Tests.Worlds;

/// <summary>
/// Covers what the world screen shows of the list and of a world's details.
/// </summary>
public sealed class WorldScreenModelTests
{
    /// <summary>
    /// The player's id.
    /// </summary>
    private const string Me = "me";

    /// <summary>
    /// The rules the details name, as the DLL's own: Original for a Formation of 0, else its size.
    /// </summary>
    private static readonly ScreenRules Rules = new(
        _ => null,
        size => size == 0 ? "Original" : size.ToString(CultureInfo.InvariantCulture),
        new ScreenSquad(false, 4, 1, 1));

    /// <summary>
    /// Asserts that the list's state is told only while it is fetched or failed.
    /// </summary>
    [Fact]
    public void ListText_TellsLoadingAndFailingOnly()
    {
        Assert.Equal("The list is being fetched . . .", WorldScreenModel.ListText("loading", null));
        Assert.Equal("The list could not be fetched: down", WorldScreenModel.ListText("failed", "down"));
        Assert.Null(WorldScreenModel.ListText("ready", null));
    }

    /// <summary>
    /// Asserts that the details of a Raid World and a Classic world with their longest texts show
    /// every value whole in its room: a Raid World's squad as three small lines beside its sharing,
    /// the mod settings and other mods on lines without a caption, while the World list box writes
    /// the squad on one line.
    /// </summary>
    [Fact]
    public void Details_ShowTheLongestTextsWholeInTheirRooms()
    {
        ScreenListed raid = World(WorldScreenModel.RaidType) with { Share = "all", Squad = new ScreenSquad(true, 0, 4, 3) };
        ScreenListed formation = raid with { Squad = new ScreenSquad(false, 8, 1, 1) };
        ScreenListed classic = World("classic") with { Choose = true, RaidBosses = true, Mods = "", OtherModsOff = true };
        ScreenFacts facts = Facts(SettingNotices.DetailsLine("@shared=o:1;" + string.Join(';', Enumerable.Range(1, 12).Select(index => $"mod_option_{index}=i:1")), "Sixteen Chars Ab"));

        IReadOnlyList<ScreenPanel> raidPanels = WorldScreenModel.Panels(Entry(raid), facts, Rules);
        IReadOnlyList<ScreenPanel> formationPanels = WorldScreenModel.Panels(Entry(formation), facts, Rules);
        IReadOnlyList<ScreenPanel> classicPanels = WorldScreenModel.Panels(Entry(classic), facts, Rules);

        Assert.Equal(
            [["Creator", "Players"], ["Password", "Listed"], ["Difficulty", "Start"], ["Squad", "Sharing"]],
            raidPanels[0].Rows.Select(row => row.Select(cell => cell!.Label).ToArray()));
        Assert.Equal(["Original", "front 4, raid 3", "Luka optional"], raidPanels[0].Rows[3][0]!.Lines);
        Assert.Equal(["Formation 8", "front 1", "Luka fixed"], formationPanels[0].Rows[3][0]!.Lines);
        Assert.Equal(("Creator's save", "Story, recruits"), (raidPanels[0].Rows[2][1]!.Text, raidPanels[0].Rows[3][1]!.Text));
        Assert.Equal("Choose: beginning, own or creator's save", classicPanels[0].Rows[2][0]!.Text);
        Assert.Equal(["Mods: none", "Mod settings: shared by Sixteen Chars Ab, 12 options", "Other mods: turned off (12 of yours)"],
            classicPanels[1].Rows.Select(row => row[0]!.Text));
        Assert.Equal([], Overflowing(raidPanels.Take(2).Concat(formationPanels.Take(1)).Concat(classicPanels.Take(2))));
        Assert.Contains("Squad: Original, front 4, raid 3, Luka optional", WorldScreenModel.WorldLines(Entry(raid), raid, Me, Rules).Select(line => line.Text));
    }

    /// <summary>
    /// Lists every value of the panels longer than its room holds: a half row's, a whole row's after
    /// its caption, a line's without one, or a small line's.
    /// </summary>
    /// <param name="panels">The World and Game data panels.</param>
    /// <returns>Each value too long, with its room.</returns>
    private static List<string> Overflowing(IEnumerable<ScreenPanel> panels)
    {
        List<string> overflowing = [];
        foreach (IReadOnlyList<ScreenCell?> row in panels.SelectMany(panel => panel.Rows))
        {
            for (int column = 0; column < row.Count; column++)
            {
                ScreenCell cell = row[column]!;
                if (cell.Chips != null)
                {
                    continue;
                }

                int room = row.Count == 2 ? (column == 0 ? WorldScreenModel.LeftHalfRoom : WorldScreenModel.RightHalfRoom)
                    : cell.Label == null ? WorldScreenModel.LineRoom : WorldScreenModel.WholeRowRoom;
                IEnumerable<(string Text, int Room)> values = cell.Lines?.Select(line => (line, WorldScreenModel.SmallLineRoom)) ?? [(cell.Text, room)];
                overflowing.AddRange(values.Where(value => value.Text.Length > value.Room).Select(value => $"{cell.Label}: \"{value.Text}\" over {value.Room}"));
            }
        }

        return overflowing;
    }

    /// <summary>
    /// Makes a full world of another player, featured, hidden and with a password, its creator's name
    /// the longest that fits, its creator's save ready and its mods named.
    /// </summary>
    /// <param name="type">Its type.</param>
    /// <returns>The world.</returns>
    private static ScreenListed World(string type) => new(
        "w1", "Grim's Paradox", 32, 32, "creator", "Thirteen Char", "ready", true, false, false, true, false, "Level Cap;Party Sheet", type, "off", null, false, null, false, false,
        [new ScreenMember("creator", "Thirteen Char", true), new ScreenMember(Me, "Me", true)]);

    /// <summary>
    /// Makes a world of the list that the player never entered.
    /// </summary>
    /// <param name="listed">The world in the directory.</param>
    /// <returns>The entry.</returns>
    private static ScreenEntry Entry(ScreenListed listed) => new(listed.Id, listed.Name, listed, null, false, false);

    /// <summary>
    /// Makes what the details read beyond the world, its shared settings told and twelve of the
    /// player's mods turned off.
    /// </summary>
    /// <param name="settingsLine">The details' line of the shared settings.</param>
    /// <returns>The facts.</returns>
    private static ScreenFacts Facts(string settingsLine) =>
        new(Me, false, _ => true, [], settingsLine, settingsLine, true, [.. Enumerable.Range(1, 12).Select(index => ($"Mod {index}", 1))], []);
}
