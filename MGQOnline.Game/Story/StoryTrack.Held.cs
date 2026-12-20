//----------------------------------------------------------------
//  StoryTrack.Held.cs
//
//  Changelog:
//      Paulinchen  2026-12-20: Dropped every write of a run the crash guard ended
//      Paulinchen  2026-11-13: Held the writes of a run's battle apart until it is won or goes on, and dropped them as the game's retry puts the battle back
//                            - Logged a lost run as a raid boss fight that waits to be fought again, the one loss whose writes it drops
//                            - Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;

namespace MGQOnline.Game.Story;

/// <summary>
/// The writes of the player's runs still going: an event's world writes reach the relay as one
/// batch once it ends, and those of an event whose lost raid boss fight waits to be fought again
/// never do, but the whole world's.
/// </summary>
/// <remarks>
/// A write sent before the event's battle stayed world truth though the defeat set it back.
/// </remarks>
public sealed partial class StoryTrack
{
    /// <summary>
    /// The frames a run of a parallel event holds its writes at most before they go, ten seconds:
    /// a parallel event that loops forever never ends, and no defeat cuts one off.
    /// </summary>
    public const long ParallelHoldFrames = 600;

    /// <summary>
    /// The runs still going that wrote, by the number the scripts gave each, oldest first.
    /// </summary>
    private readonly SortedDictionary<long, HeldRun> held = [];

    /// <summary>
    /// Gets the number of writes the runs still going hold.
    /// </summary>
    public int Held => held.Values.Sum(run => run.Writes.Count);

    /// <summary>
    /// Takes the writes a run still going made in a frame: they are the player's own values at once,
    /// which the game reads as before, and go to the relay once the run ends, see <see cref="EndRun"/>.
    /// Those of the battle its event fights stay apart until the battle is won or goes on, see
    /// <see cref="BattleGoesOn"/> and <see cref="RetryBattle"/>.
    /// </summary>
    /// <param name="run">The run's number.</param>
    /// <param name="parallel">Whether a parallel event runs it, whose writes go after <see cref="ParallelHoldFrames"/>.</param>
    /// <param name="frame">The bridge's frame.</param>
    /// <param name="writes">The writes, in order.</param>
    /// <param name="battle">Whether the battle its event fights made them.</param>
    public void Hold(long run, bool parallel, long frame, IReadOnlyList<StoryWrite> writes, bool battle = false)
    {
        ArgumentNullException.ThrowIfNull(writes);
        List<StoryWrite> fitting = Own(writes);
        if (!entered)
        {
            fitting.ForEach(write => Release(write.Key));
            return;
        }

        if (fitting.Count == 0)
        {
            return;
        }

        if (!held.TryGetValue(run, out HeldRun? open))
        {
            held[run] = open = new HeldRun(parallel, frame);
        }

        if (battle)
        {
            open.BattleFrom ??= open.Writes.Count;
        }

        open.Writes.AddRange(fitting);
    }

    /// <summary>
    /// Joins the writes of the battle a run's event fights to the run's own, as the battle was won,
    /// escaped or lost with the event going on.
    /// </summary>
    /// <param name="run">The run's number.</param>
    public void BattleGoesOn(long run)
    {
        if (held.TryGetValue(run, out HeldRun? open))
        {
            open.BattleFrom = null;
        }
    }

    /// <summary>
    /// Drops the writes of the battle a run's event lost, which the game's retry put back as they
    /// stood at the battle's start; the run's writes before the battle stay.
    /// </summary>
    /// <param name="run">The run's number.</param>
    public void RetryBattle(long run)
    {
        if (!held.TryGetValue(run, out HeldRun? open) || open.BattleFrom is not { } from)
        {
            return;
        }

        List<StoryWrite> dropped = open.Writes.GetRange(from, open.Writes.Count - from);
        open.Writes.RemoveRange(from, dropped.Count);
        open.BattleFrom = null;
        dropped.ForEach(write => Release(write.Key));
        if (open.Writes.Count == 0)
        {
            held.Remove(run);
        }

        host.Log($"story track: dropped the {dropped.Count} write(s) of the lost battle the game's retry put back ({Short(string.Join(", ", dropped.Select(write => write.Key).Distinct()))})");
    }

    /// <summary>
    /// Ends a run: its writes go to the relay as one batch, after every batch before it.
    /// </summary>
    /// <param name="run">The run's number.</param>
    public void EndRun(long run)
    {
        if (held.Remove(run, out HeldRun? ended))
        {
            Queue(ended.Writes);
        }
    }

    /// <summary>
    /// Ends a run whose raid boss fight the player lost and the defeat's undo put back to be fought
    /// again: its writes of the keys the whole world keeps, such as affection, go to the relay, the
    /// others never do. Every other lost battle's run ends by <see cref="EndRun"/>.
    /// </summary>
    /// <param name="run">The run's number.</param>
    /// <param name="wholeWorld">Whether the whole world keeps a key.</param>
    public void LoseRun(long run, Func<StoryKey, bool> wholeWorld)
    {
        ArgumentNullException.ThrowIfNull(wholeWorld);
        DropRun(run, write => StoryKey.TryParse(write.Key, out StoryKey key) && wholeWorld(key), "a run whose lost raid boss fight waits to be fought again");
    }

    /// <summary>
    /// Ends a run the game's crash guard ended after a script error: none of its writes ever go to
    /// the relay.
    /// </summary>
    /// <param name="run">The run's number.</param>
    public void DropRun(long run) => DropRun(run, _ => false, "a run the crash guard ended");

    /// <summary>
    /// Ends a run whose writes go to the relay only where a rule keeps them.
    /// </summary>
    /// <param name="run">The run's number.</param>
    /// <param name="kept">Whether a write still goes.</param>
    /// <param name="what">The run, for the log.</param>
    private void DropRun(long run, Func<StoryWrite, bool> kept, string what)
    {
        if (!held.Remove(run, out HeldRun? ended))
        {
            return;
        }

        List<StoryWrite> sent = [.. ended.Writes.Where(kept)];
        List<StoryWrite> dropped = [.. ended.Writes.Where(write => !kept(write))];
        dropped.ForEach(write => Release(write.Key));
        host.Log($"story track: dropped the {dropped.Count} write(s) of {what}{(dropped.Count > 0 ? $" ({Short(string.Join(", ", dropped.Select(write => write.Key).Distinct()))})" : string.Empty)}" +
            (sent.Count > 0 ? $", sending the {sent.Count} the whole world keeps" : string.Empty));
        if (sent.Count > 0)
        {
            Queue(sent);
        }
    }

    /// <summary>
    /// Sends the writes of the parallel runs that held them for <see cref="ParallelHoldFrames"/> or
    /// longer; each holds its later writes anew.
    /// </summary>
    /// <param name="frame">The bridge's frame.</param>
    public void SendLongHeld(long frame)
    {
        if (held.Count == 0)
        {
            return;
        }

        foreach ((long run, HeldRun open) in held.Where(pair => pair.Value.Parallel && frame - pair.Value.Since >= ParallelHoldFrames).ToList())
        {
            held.Remove(run);
            host.Log($"story track: a parallel run held {open.Writes.Count} write(s) for {ParallelHoldFrames / 60} s without ending, which go now");
            Queue(open.Writes);
        }
    }

    /// <summary>
    /// Makes the batch a save keeps of the writes of the runs still going, numbered as the next
    /// batch: the relay takes it only where the player's story stands as that save left it.
    /// </summary>
    /// <returns>The batch, <see langword="null"/> while no run holds a write.</returns>
    private Batch? HeldBatch() =>
        held.Count == 0 ? null : new Batch(new BatchId(session, nextSeq), [.. held.Values.SelectMany(run => run.Writes)]);

    /// <summary>
    /// Forgets the runs still going, as the story they belong to ended.
    /// </summary>
    private void ForgetHeld()
    {
        foreach (HeldRun run in held.Values)
        {
            run.Writes.ForEach(write => Release(write.Key));
        }

        held.Clear();
    }

    /// <summary>
    /// A run still going that wrote.
    /// </summary>
    /// <param name="parallel">Whether a parallel event runs it.</param>
    /// <param name="since">The frame of its first write.</param>
    private sealed class HeldRun(bool parallel, long since)
    {
        /// <summary>
        /// Gets a value indicating whether a parallel event runs it.
        /// </summary>
        public bool Parallel { get; } = parallel;

        /// <summary>
        /// Gets the frame of its first write.
        /// </summary>
        public long Since { get; } = since;

        /// <summary>
        /// Gets its writes, in order.
        /// </summary>
        public List<StoryWrite> Writes { get; } = [];

        /// <summary>
        /// Gets or sets where the writes of the battle its event fights start among <see cref="Writes"/>,
        /// <see langword="null"/> while no battle's writes stand apart.
        /// </summary>
        public int? BattleFrom { get; set; }
    }
}
