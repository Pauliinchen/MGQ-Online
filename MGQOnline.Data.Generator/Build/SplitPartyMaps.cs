//----------------------------------------------------------------
//  SplitPartyMaps.cs
//
//  Changelog:
//      Paulinchen  2026-12-20: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;
using MGQOnline.Data.Events;
using MGQOnline.Game.Events.Data;

namespace MGQOnline.Data.Generator.Build;

/// <summary>
/// Finds the maps the game's split party plays on by the editor's map tree: the maps below the map
/// whose event starts it, that map itself only where a party starts on it, as the Chaos Domain's
/// entrance starts its parties on the maps below it and the Towers' hall on itself. A start from a
/// map that does not hold the maps its parties start on, such as a second copy of an entrance
/// elsewhere, counts the maps below those maps alone.
/// </summary>
internal static class SplitPartyMaps
{
    /// <summary>
    /// Finds the maps of the game.
    /// </summary>
    /// <param name="game">The game read.</param>
    /// <param name="maps">The game's maps, with the map above each.</param>
    /// <returns>The maps, in order.</returns>
    public static IReadOnlyList<SplitPartyMapRow> Of(BuiltGame game, IReadOnlyList<MapRow> maps)
    {
        ArgumentNullException.ThrowIfNull(game);
        ArgumentNullException.ThrowIfNull(maps);
        ILookup<int, int> below = maps.Where(map => map.ParentId > 0).ToLookup(map => map.ParentId, map => map.Id);
        Dictionary<int, int> above = maps.ToDictionary(map => map.Id, map => map.ParentId);
        var found = new SortedSet<int>();
        foreach (BuiltList list in game.Lists.Where(list => list.SplitPartyStarts.Count > 0))
        {
            foreach (int map in StartingMaps(game, list))
            {
                IReadOnlyList<int> starts = list.SplitPartyStarts;
                if (starts.All(start => Holds(above, map, start)))
                {
                    found.UnionWith(Below(below, map).Where(id => id != map || starts.Contains(map)));
                }
                else
                {
                    found.UnionWith(starts.SelectMany(start => Below(below, start)));
                }
            }
        }

        return [.. found.Select(id => new SplitPartyMapRow(id))];
    }

    /// <summary>
    /// Lists the maps whose events start a list: a map page's map, and for a common event the maps of
    /// the pages that call it, themselves or through other common events.
    /// </summary>
    /// <param name="game">The game read.</param>
    /// <param name="list">The list.</param>
    /// <returns>The maps, each once.</returns>
    private static IEnumerable<int> StartingMaps(BuiltGame game, BuiltList list)
    {
        if (list.Site.Kind == ListKind.Page)
        {
            return [list.Site.MapId!.Value];
        }

        if (list.Site.Kind != ListKind.Common)
        {
            return [];
        }

        var commons = new HashSet<long> { list.Site.CommonId!.Value };
        var next = new Queue<long>(commons);
        while (next.TryDequeue(out long id))
        {
            foreach (long caller in game.CallersOf(id).Where(commons.Add))
            {
                next.Enqueue(caller);
            }
        }

        return game.Lists.Where(page => page.Site.Kind == ListKind.Page && BuiltGame.CallsOf(page).Any(commons.Contains)).Select(page => page.Site.MapId!.Value).Distinct();
    }

    /// <summary>
    /// Tells whether a map is another map or holds it below it in the editor's tree.
    /// </summary>
    /// <param name="above">The map above each map.</param>
    /// <param name="map">The map that may hold it.</param>
    /// <param name="other">The other map.</param>
    /// <returns>Whether it does.</returns>
    private static bool Holds(IReadOnlyDictionary<int, int> above, int map, int other)
    {
        var seen = new HashSet<int>();
        for (int at = other; at > 0 && seen.Add(at); at = above.GetValueOrDefault(at))
        {
            if (at == map)
            {
                return true;
            }
        }

        return false;
    }

    /// <summary>
    /// Lists a map and every map below it in the editor's tree.
    /// </summary>
    /// <param name="below">The maps right below each map.</param>
    /// <param name="map">The map.</param>
    /// <returns>The maps.</returns>
    private static HashSet<int> Below(ILookup<int, int> below, int map)
    {
        var found = new HashSet<int> { map };
        var next = new Queue<int>(found);
        while (next.TryDequeue(out int at))
        {
            foreach (int child in below[at].Where(found.Add))
            {
                next.Enqueue(child);
            }
        }

        return found;
    }
}
