//----------------------------------------------------------------
//  TargetSelection.cs
//
//  Changelog:
//      Paulinchen  2026-11-18: Kept the selection when map clicks were turned off, which the player can no longer do
//      Paulinchen  2026-11-16: Created
//
//----------------------------------------------------------------

namespace MGQOnline.Game.Players;

/// <summary>
/// Why the Target frame is checked.
/// </summary>
public enum TargetCheck
{
    /// <summary>
    /// A left click on another player's character picked that player.
    /// </summary>
    Select,

    /// <summary>
    /// A left click on the free map hit no player.
    /// </summary>
    Miss,

    /// <summary>
    /// The frame's look every 15 frames.
    /// </summary>
    Check,
}

/// <summary>
/// What the Target frame keeps after a check.
/// </summary>
/// <param name="Seat">The seat of the player selected, null for none.</param>
/// <param name="Ended">Why the selection ended, for the log; null while it did not.</param>
/// <param name="Left">Whether the player selected left the world.</param>
public sealed record TargetState(long? Seat, string? Ended, bool Left);

/// <summary>
/// The rules of the Target frame's selection: only a left click ends it among the player's own
/// actions, a player who left the world stays selected greyed, and the selection ends once the
/// player leaves the world.
/// </summary>
public static class TargetSelection
{
    /// <summary>
    /// Why a selection ends when another player is picked.
    /// </summary>
    public const string Replaced = "another player selected";

    /// <summary>
    /// Why a selection ends on a left click on empty ground.
    /// </summary>
    public const string Missed = "a click on empty ground";


    /// <summary>
    /// Why a selection ends once the player is in no world.
    /// </summary>
    public const string OutOfWorld = "you left the world";

    /// <summary>
    /// Checks the selection.
    /// </summary>
    /// <remarks>
    /// A selection that left the world never comes back, so a new player on its seat is never it.
    /// </remarks>
    /// <param name="seat">The seat selected, or the seat picked for <see cref="TargetCheck.Select"/>; null for none.</param>
    /// <param name="why">Why it is checked.</param>
    /// <param name="replacing">For a select, whether another player was selected before.</param>
    /// <param name="listed">Whether the player selected is still in the world.</param>
    /// <param name="left">Whether the selection left the world, as the last check said.</param>
    /// <param name="inWorld">Whether the player is in a world.</param>
    /// <returns>What the frame keeps.</returns>
    public static TargetState Check(long? seat, TargetCheck why, bool replacing, bool listed, bool left, bool inWorld)
    {
        if (seat is null)
        {
            return new TargetState(null, null, false);
        }

        if (why == TargetCheck.Select)
        {
            return new TargetState(seat, replacing ? Replaced : null, false);
        }

        string? ended = why switch
        {
            TargetCheck.Miss => Missed,
            _ => inWorld ? null : OutOfWorld,
        };
        return ended is not null ? new TargetState(null, ended, left) : new TargetState(seat, null, left || !listed);
    }
}
