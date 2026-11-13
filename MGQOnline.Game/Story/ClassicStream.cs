//----------------------------------------------------------------
//  ClassicStream.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Dropped a message whose revision does not read as a missed change
//      Paulinchen  2026-11-13: Created
//
//----------------------------------------------------------------

namespace MGQOnline.Game.Story;

/// <summary>
/// The revisions of a Classic party leader's story messages: the leader numbers each change it
/// tells (delta, key items and side) in a stream of its game, and names the last number with its
/// whole story; a member takes a change only right after the one before, and asks for the whole
/// story again after a gap, a reconnect of its own, or a leader whose game started again.
/// </summary>
/// <param name="id">The leader's stream, new each time the game starts.</param>
public sealed class ClassicStream(string id)
{
    /// <summary>
    /// The number of the last change the player's game told as leader.
    /// </summary>
    private long sent;

    /// <summary>
    /// The leader's stream the member follows, the last change it took and the world connections
    /// counted when the whole story came; <see langword="null"/> before one came.
    /// </summary>
    private Followed? followed;

    /// <summary>
    /// Whether the member missed a change since the whole story came.
    /// </summary>
    private bool missed;

    /// <summary>
    /// Gets the leader's stream, new each time the game starts.
    /// </summary>
    public string Id { get; } = id;

    /// <summary>
    /// Gets the revision of the leader's story the player's game told last, which its whole story names.
    /// </summary>
    public long Current => sent;

    /// <summary>
    /// Numbers the next change the player's game tells as leader.
    /// </summary>
    /// <returns>Its revision.</returns>
    public long Next() => ++sent;

    /// <summary>
    /// Takes a message of the leader's story as a member: a whole story always, a change only right
    /// after the one taken before.
    /// </summary>
    /// <param name="leader">The leader's player id.</param>
    /// <param name="stream">The leader's stream the message names.</param>
    /// <param name="revision">The revision it names.</param>
    /// <param name="whole">Whether it is the whole story.</param>
    /// <param name="connections">The world connections counted now.</param>
    /// <returns>Whether the member takes it, drops it as one taken already, or asks for the whole story.</returns>
    public ClassicTake Take(string leader, string stream, long revision, bool whole, int connections)
    {
        if (whole)
        {
            followed = new Followed(leader, stream, revision, connections);
            missed = false;
            return ClassicTake.Take;
        }

        if (followed is not { } at || at.Leader != leader || at.Stream != stream || revision > at.Taken + 1)
        {
            return Miss();
        }

        if (revision <= at.Taken)
        {
            return ClassicTake.Stale;
        }

        followed = at with { Taken = revision };
        return ClassicTake.Take;
    }

    /// <summary>
    /// Drops a message of the leader's story as a member after a missed change, or one whose
    /// revision does not read, and asks for the whole story.
    /// </summary>
    /// <returns><see cref="ClassicTake.Ask"/>.</returns>
    public ClassicTake Miss()
    {
        missed = true;
        return ClassicTake.Ask;
    }

    /// <summary>
    /// Reports whether a member needs the leader's whole story again: a change was missed, the world
    /// room connected anew since it came, or none came from this leader.
    /// </summary>
    /// <param name="leader">The leader's player id.</param>
    /// <param name="connections">The world connections counted now.</param>
    /// <returns>Whether it does.</returns>
    public bool NeedsWhole(string leader, int connections) => missed || followed is not { } at || at.Leader != leader || at.Connections != connections;

    /// <summary>
    /// The leader's stream a member follows.
    /// </summary>
    /// <param name="Leader">The leader's player id.</param>
    /// <param name="Stream">The leader's stream.</param>
    /// <param name="Taken">The revision of the last change taken.</param>
    /// <param name="Connections">The world connections counted when the whole story came.</param>
    private sealed record Followed(string Leader, string Stream, long Taken, int Connections);
}

/// <summary>
/// What a member does with a message of the leader's story, see <see cref="ClassicStream.Take"/>.
/// </summary>
public enum ClassicTake
{
    /// <summary>
    /// Takes it.
    /// </summary>
    Take,

    /// <summary>
    /// Drops it, as a change taken already.
    /// </summary>
    Stale,

    /// <summary>
    /// Drops it and asks for the whole story, as a change before it was missed.
    /// </summary>
    Ask,
}
