//----------------------------------------------------------------
//  FreezeBlocker.cs
//
//  Changelog:
//      Paulinchen  2026-11-18: Blocked a fight's own events alone, as a frozen fight holds no story value whose writers it would block
//      Paulinchen  2026-11-08: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;

namespace MGQOnline.Game.Raid;

/// <summary>
/// Which frozen fight of the map keeps a live event from starting (ui_raid_freeze.rbx), so the
/// frozen scene does not run again.
/// </summary>
public static class FreezeBlocker
{
    /// <summary>
    /// The triggers of events the player starts: the action button, the player's touch and the
    /// event's touch.
    /// </summary>
    private static readonly int[] PlayerTriggers = [0, 1, 2];

    /// <summary>
    /// Finds the frozen fight that keeps an event from starting: one that blocks the event itself.
    /// The player starting a fight's own event, by the action button or a touch, resumes that fight
    /// instead while its stand-ins show.
    /// </summary>
    /// <param name="ask">The event and the fights of the map.</param>
    /// <returns>The fight, why and whether the start resumes it; null when the event may start.</returns>
    public static BlockedStart? Find(BlockerAsk ask)
    {
        ArgumentNullException.ThrowIfNull(ask);
        return ask.Tableaux.FirstOrDefault(tableau => tableau.Blocked.Contains(ask.Event)) is { } own
            ? new BlockedStart(own.Troop, "it is the fight's own event", own.Shown && PlayerTriggers.Contains(ask.Trigger))
            : null;
    }
}

/// <summary>
/// A frozen fight of the map, see <see cref="BlockerAsk.Tableaux"/>.
/// </summary>
/// <param name="Troop">The boss's troop.</param>
/// <param name="Blocked">The live events its tableau blocks.</param>
/// <param name="Shown">Whether its stand-ins show, rather than step aside while its scene plays live.</param>
public sealed record BlockingTableau(int Troop, IReadOnlyList<int> Blocked, bool Shown);

/// <summary>
/// An event about to start and the frozen fights of its map, see <see cref="FreezeBlocker.Find"/>.
/// </summary>
/// <param name="Map">The map.</param>
/// <param name="Event">The event.</param>
/// <param name="Trigger">Its page's trigger.</param>
/// <param name="Tableaux">The fights that block starts on the map, in their order.</param>
public sealed record BlockerAsk(int Map, int Event, int Trigger, IReadOnlyList<BlockingTableau> Tableaux);

/// <summary>
/// The frozen fight that keeps an event from starting, see <see cref="FreezeBlocker.Find"/>.
/// </summary>
/// <param name="Troop">The boss's troop.</param>
/// <param name="Reason">Why, for the log.</param>
/// <param name="LeadsIn">Whether the start resumes the fight instead.</param>
public sealed record BlockedStart(int Troop, string Reason, bool LeadsIn);
