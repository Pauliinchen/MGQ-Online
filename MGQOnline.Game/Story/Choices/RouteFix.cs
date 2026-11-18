//----------------------------------------------------------------
//  RouteFix.cs
//
//  Changelog:
//      Paulinchen  2026-11-18: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;

namespace MGQOnline.Game.Story.Choices;

/// <summary>
/// The repair of a save whose half of the Great Decision differs from the world's route: the
/// outcome to play and whether the companions its play takes away come back.
/// </summary>
/// <param name="Outcome">The Great Decision's outcome of the world's route, see <see cref="StoryIds.Routes"/>.</param>
/// <param name="KeepLeaving">Whether the companions the outcome's play takes away stay, as the player got them on a route they played.</param>
/// <param name="Why">What differs, for the log.</param>
public sealed record RouteRepair(int Outcome, bool KeepLeaving, string Why);

/// <summary>
/// Finds a save whose side of the Great Decision differs from the route the Raid World took (#91:
/// the save kept Alice's side under the world's Ilias route, so the route's events never showed),
/// whose own half of the world's route then plays before any other story event (user decision
/// 2026-11-18, "Route fix first").
/// </summary>
public static class RouteFix
{
    /// <summary>
    /// Finds the repair a save needs once the world's story was laid over it: none before the Great
    /// Decision, on the third way, which changes nothing of the player's own, or while the side
    /// switches are the world's route's.
    /// </summary>
    /// <remarks>
    /// The companions of the side the save held stay where the player played that side's route
    /// (user decision 2026-11-01: anyone gained on a route the player played stays).
    /// </remarks>
    /// <param name="worldRoute">The world's route as the relay names it, such as "mr"; "none" or <see langword="null"/> before the Great Decision.</param>
    /// <param name="progress">The main story's progress of the save.</param>
    /// <param name="sides">Whether each switch of <see cref="StoryIds.SideSwitches"/> is on in the save.</param>
    /// <param name="played">The routes the player played, as the relay names them.</param>
    /// <returns>The repair, <see langword="null"/> for none.</returns>
    public static RouteRepair? Check(string? worldRoute, long progress, IReadOnlyList<bool> sides, IReadOnlyCollection<string> played)
    {
        ArgumentNullException.ThrowIfNull(sides);
        ArgumentNullException.ThrowIfNull(played);
        int route = worldRoute is null ? -1 : StoryIds.Routes.ToList().IndexOf(worldRoute);
        if (route < 0 || route >= StoryIds.SideSwitches.Count || progress < StoryIds.GreatDecision || sides.Count != StoryIds.SideSwitches.Count)
        {
            return null;
        }

        if (sides.Select((on, at) => on == (at == route)).All(same => same))
        {
            return null;
        }

        int held = sides.ToList().IndexOf(true);
        string had = held < 0 || sides.Count(on => on) > 1 ? "no single side" : $"the side of the {StoryIds.Routes[held]} route";
        bool keep = held >= 0 && held != route && played.Contains(StoryIds.Routes[held]);
        return new RouteRepair(route, keep, $"the save holds {had} under the world's {worldRoute} route{(keep ? ", whose companions stay as the player played that route" : string.Empty)}");
    }
}
