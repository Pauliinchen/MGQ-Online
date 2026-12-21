//----------------------------------------------------------------
//  FrontlinePreview.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Listed every place of the frontline, the own lead too, which the Mod Framework's Bar leaves out while its Leader HUD shows it
//      Paulinchen  2026-11-16: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;

namespace MGQOnline.Game.Squads;

/// <summary>
/// A player of the party whose characters the frontline preview takes.
/// </summary>
/// <param name="Id">The player's id, which orders the players.</param>
/// <param name="Leads">Whether the player leads the party.</param>
/// <param name="Count">How many of their first characters the player's game listed, null while it listed none yet.</param>
public readonly record struct FrontlineMember(string Id, bool Leads, int? Count);

/// <summary>
/// One place of the frontline preview: whose character stands there and which of theirs.
/// </summary>
/// <param name="Player">The player's place in the list given.</param>
/// <param name="Place">The character's place in the player's own order, 0 for their lead character.</param>
public readonly record struct FrontlinePlace(int Player, int Place);

/// <summary>
/// The frontline preview the party frames of the Mod Framework's Bar show: the Frontline of a normal battle (in a Raid
/// World a regular fight) as a co-op battle would form it if every member of the party joined,
/// through <see cref="SquadMath.Arrange"/>, the party's leader first.
/// </summary>
public static class FrontlinePreview
{
    /// <summary>
    /// Forms the frontline: the players in the battle's order, each with their share of its places,
    /// no more than the characters they listed; a player who listed none yet brings their whole share.
    /// </summary>
    /// <param name="rules">The world's squad rules, <see langword="null"/> outside a Raid World.</param>
    /// <param name="players">The party's players, the player among them; the player alone outside a party.</param>
    /// <returns>Each player's place in the list given with their share, in the battle's order.</returns>
    public static IReadOnlyList<(int Player, int Front)> Shares(SquadRules? rules, IReadOnlyList<FrontlineMember> players)
    {
        ArgumentNullException.ThrowIfNull(players);
        SquadPlayer[] squads = [.. players.Select(player =>
        {
            int count = Math.Max(player.Count ?? SquadMath.Frontline, 0);
            return new SquadPlayer(player.Id, player.Leads, count, count);
        })];
        return [.. SquadMath.Arrange(rules, false, true, squads).Select(arranged => (arranged.Index, arranged.Share.Front))];
    }

    /// <summary>
    /// Lists the frontline's places in the battle's order, each player's first characters in their
    /// own order.
    /// </summary>
    /// <param name="shares">The players' shares, see <see cref="Shares"/>.</param>
    /// <returns>The places, the first frame's first.</returns>
    public static IReadOnlyList<FrontlinePlace> Frames(IReadOnlyList<(int Player, int Front)> shares)
    {
        ArgumentNullException.ThrowIfNull(shares);
        return [.. shares.SelectMany(share => Enumerable.Range(0, share.Front).Select(place => new FrontlinePlace(share.Player, place)))];
    }
}
