//----------------------------------------------------------------
//  ReplayGate.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Moved the channel tables to the game library, which hands the story replay what it leaves out
//      Paulinchen  2026-11-13: Classed the calls that board a vehicle as the receiver's state too, as they park it, and the airship's music as its state
//      Paulinchen  2026-10-31: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using MGQOnline.Data.Events;
using MGQOnline.Game.Story;

namespace MGQOnline.Data.Generator.Build;

/// <summary>
/// The gate of the story replay: every event command code and every script root of the map pages
/// and common events is classed by the channels it touches in the game's scripts (see
/// <see cref="ReplayChannels"/>), and a command the replay closes writes only the game's work keys.
/// </summary>
/// <remarks>
/// Troop pages belong to their battle and are never replayed, so the gate leaves them out.
/// </remarks>
internal static class ReplayGate
{
    /// <summary>
    /// Lists every command code and script root of the map pages and common events the tables do
    /// not class, each once with the first list it stands in and how many lists hold it.
    /// </summary>
    /// <param name="game">The game.</param>
    /// <returns>The problems, such as "command 901 in map:1:2:0 (and 3 more lists)".</returns>
    public static IReadOnlyList<string> Unclassed(BuiltGame game)
    {
        var found = new Dictionary<string, (string Site, int Lists)>(StringComparer.Ordinal);
        foreach (BuiltList list in Replayable(game))
        {
            IEnumerable<string> codes = list.Commands.Select(command => command.Code).Distinct().Where(code => !ReplayChannels.Commands.ContainsKey(code))
                .Select(code => string.Create(CultureInfo.InvariantCulture, $"command {code}"));
            IEnumerable<string> roots = list.ScriptRoots.Where(root => !ReplayChannels.Roots.ContainsKey(root)).Select(root => $"script root {root}");
            foreach (string what in codes.Concat(roots))
            {
                found[what] = found.TryGetValue(what, out (string Site, int Lists) seen) ? (seen.Site, seen.Lists + 1) : (SiteOf(list), 1);
            }
        }

        return [.. found.OrderBy(entry => entry.Key, StringComparer.Ordinal).Select(entry => Described(entry.Key, entry.Value.Site, entry.Value.Lists))];
    }

    /// <summary>
    /// Lists the keys the closed commands of the map pages and common events write, each once.
    /// </summary>
    /// <param name="game">The game.</param>
    /// <returns>The keys as the tracks name them, such as "v57".</returns>
    public static IReadOnlyList<string> ClosedWrites(BuiltGame game)
    {
        HashSet<int> codes = [.. Replayable(game).SelectMany(list => list.Commands.Select(command => command.Code))];
        return [.. ReplayChannels.ClosedCommandWrites.Where(entry => codes.Contains(entry.Key)).SelectMany(entry => entry.Value).Distinct().Order(StringComparer.Ordinal)];
    }

    /// <summary>
    /// Finds everything that fails the gate: an unclassed command code or script root, and a key a
    /// closed command writes that the reviewed story key list does not mark as work.
    /// </summary>
    /// <param name="game">The game.</param>
    /// <param name="isWork">Tells whether the reviewed list marks a key, as the tracks name it, as work.</param>
    /// <returns>The problems; none when the gate passes.</returns>
    public static IReadOnlyList<string> Problems(BuiltGame game, Func<string, bool> isWork) =>
        [.. Unclassed(game), .. ClosedWrites(game).Where(key => !isWork(key)).Select(key => $"a closed command writes {key}, which is no work key")];

    /// <summary>
    /// Lists the lists a replay may run: the map pages and the common events.
    /// </summary>
    /// <param name="game">The game.</param>
    /// <returns>The lists.</returns>
    private static IEnumerable<BuiltList> Replayable(BuiltGame game) => game.Lists.Where(list => list.Site.Kind != ListKind.TroopPage);

    /// <summary>
    /// Names a list as the game's sites do, pages from 0.
    /// </summary>
    /// <param name="list">The list.</param>
    /// <returns>Such as "map:215:23:0" or "ce:129".</returns>
    private static string SiteOf(BuiltList list) => list.Site.Kind == ListKind.Common
        ? string.Create(CultureInfo.InvariantCulture, $"ce:{list.Site.CommonId}")
        : string.Create(CultureInfo.InvariantCulture, $"map:{list.Site.MapId}:{list.Site.EventId}:{list.Site.PageNo}");

    /// <summary>
    /// Describes an unclassed command or root with where it stands.
    /// </summary>
    /// <param name="what">The command or root.</param>
    /// <param name="site">The first list it stands in.</param>
    /// <param name="lists">How many lists hold it.</param>
    /// <returns>The description.</returns>
    private static string Described(string what, string site, int lists) =>
        lists == 1 ? $"{what} in {site}" : string.Create(CultureInfo.InvariantCulture, $"{what} in {site} (and {lists - 1} more lists)");
}
