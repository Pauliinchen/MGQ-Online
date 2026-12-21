//----------------------------------------------------------------
//  RunLog.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Kept a step of a page whose choice the player answered without changing a shared key
//                            - Kept such a step once the world's track passed it, and in the save
//      Paulinchen  2026-12-20: Told whether the save played a page already, by the start place, a standing step of it or a key the save holds that closes it
//      Paulinchen  2026-11-18: Gave up at once a run that waits on nothing of the player's own that can change, and judged such a wait of an older save again
//      Paulinchen  2026-11-14: Kept each key item the save was seen holding with the event that gave it, and noted none a run used up, so a later gift still comes
//                            - Kept the key items the save was seen holding, which the history's silent runs never give back
//                            - Gave up a silent run of the history's key items at its first failure
//      Paulinchen  2026-11-13: Forgot a key item once a look found it in the bag, and one a run of the player's own used up though handed to no stream, so the bag check never gives back a loss of the player's own
//                            - Claimed the step of the player's own run by its own entry when it comes back, though a waiting run of the same site claimed the step in that stream
//                            - Claimed a purchase in a shop by its own entry alone, as a battle's drops
//                            - Counted the failures of a silent run of the history's key items apart from the runs that wait, kept the key items whose run was given up, and picked the run due now past those not yet due
//                            - Kept which run gave each key item the bag should hold, and handed it back for a replay when the bag lacks it, up to three times
//                            - Gave up at once a run whose replay cannot start
//                            - Named the sites of the runs of a Raid World's tracks given up
//                            - Picked the one run due now past those a replay plays or that cannot be decided yet, and kept a run until its replay ended
//      Paulinchen  2026-11-12: Tried a waiting run of an older save that read an item the player held once more
//                            - Tried a waiting run of an older save that read everything the player held once more
//                            - Counted every failed replay of a run, by a script error too, not only one that ran out of time
//                            - Counted the replays of a run that ran out of time, in the save too, and gave the run up after the third
//      Paulinchen  2026-11-10: Told whether a run waits to be taken or for the player's own things
//      Paulinchen  2026-11-09: Kept the track number of each claim and dropped the steps the save passed on the world's track
//      Paulinchen  2026-11-05: Counted a battle's drops done only once their own entry claimed them
//      Paulinchen  2026-10-31: Kept the cursor of each stream of a track
//                            - Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;
using MGQOnline.Bridge.Ruby;

namespace MGQOnline.Game.Story;

/// <summary>
/// One command that writes a range of keys back at once: Control Switches or Control Variables
/// over more than one id, or a reset of self switches by map.
/// </summary>
/// <param name="Kind">What it writes.</param>
/// <param name="From">The first switch or variable, or the first map whose self switches it writes.</param>
/// <param name="To">The last one.</param>
/// <param name="Value">The value it writes, as the tracks keep it.</param>
public sealed record RunReset(StoryKeyKind Kind, int From, int To, string Value)
{
    /// <summary>
    /// Tells whether the reset writes a key.
    /// </summary>
    /// <param name="key">The key.</param>
    /// <returns>Whether it does.</returns>
    public bool Covers(StoryKey key) => key.Kind == Kind && key.Id >= From && key.Id <= To;

    /// <summary>
    /// Tells whether the reset moves a key back to a value.
    /// </summary>
    /// <param name="key">The key.</param>
    /// <param name="before">The value.</param>
    /// <returns>Whether it writes the key with that value.</returns>
    public bool MovesBack(StoryKey key, string before) => Covers(key) && Value == before;
}

/// <summary>
/// One step of a save's log: a run's site and the party and world keys it changed, each with its
/// value before the step, and the entry that claimed it in each stream.
/// </summary>
/// <param name="Site">Where the run started; a replay's is its entry's.</param>
/// <param name="Before">The keys with their values before the step.</param>
/// <param name="Claims">The entry that claimed it by stream.</param>
/// <param name="Numbers">The number its track keeps the claiming entry under, by stream, for an entry a track handed.</param>
public sealed record RunStep(ReplaySite Site, IReadOnlyDictionary<StoryKey, string> Before, Dictionary<string, string> Claims, Dictionary<string, long> Numbers)
{
    /// <summary>
    /// Gets or sets the id of the entry the player's own run made of the step outside any stream yet,
    /// until it came back, which claims the step in whatever stream it comes on; <see langword="null"/>
    /// for a replay's step, a run whose entry claimed the step at once or made none, or once it came back.
    /// </summary>
    /// <remarks>
    /// A run of another player that waited at the same site claims the step in its stream as the
    /// player runs it, so the player's own entry, which comes back in that stream later, must find
    /// the step by its id.
    /// </remarks>
    public string? Own { get; set; }

    /// <summary>
    /// Gets a value indicating whether the step only notes the player's answer to a recruit's
    /// choice, see <see cref="RunLog.Answered"/>.
    /// </summary>
    /// <remarks>
    /// Such a step stays once the world's track passed it, since no key the save holds tells the
    /// answer once it is gone and the catch-up would give the companion after all.
    /// </remarks>
    public bool Answer { get; init; }

    /// <summary>
    /// Begins a step, claimed by an entry if one is given.
    /// </summary>
    /// <param name="site">Where the run started.</param>
    /// <param name="before">The keys with their values before the step.</param>
    /// <param name="claim">The entry that claims it, <see langword="null"/> for none.</param>
    /// <returns>The step.</returns>
    public static RunStep Of(ReplaySite site, IReadOnlyDictionary<StoryKey, string> before, ReplayEntry? claim)
    {
        var step = new RunStep(site, new Dictionary<StoryKey, string>(before), new Dictionary<string, string>(StringComparer.Ordinal), new Dictionary<string, long>(StringComparer.Ordinal));
        if (claim is not null)
        {
            step.Claim(claim);
        }

        return step;
    }

    /// <summary>
    /// Notes an entry's claim of the step in its stream, with the number its track keeps it under;
    /// a stream another entry claimed keeps that claim.
    /// </summary>
    /// <param name="entry">The entry.</param>
    /// <returns>Whether the entry holds the stream's claim.</returns>
    public bool Claim(ReplayEntry entry)
    {
        ArgumentNullException.ThrowIfNull(entry);
        if (!Claims.TryAdd(entry.Stream, entry.Id) && Claims[entry.Stream] != entry.Id)
        {
            return false;
        }

        if (entry.Number is { } number)
        {
            Numbers[entry.Stream] = number;
        }

        return true;
    }
}

/// <summary>
/// A key item a run of a Raid World's tracks gave the player, which no later run used up and no
/// look at the bag found there yet, so the bag should hold it.
/// </summary>
/// <param name="Item">The item.</param>
/// <param name="Entry">The entry of the run that gave it last.</param>
/// <param name="Tries">How many replays of the run were handed back to give it back since it last gave it.</param>
public sealed record KeyItemGift(int Item, ReplayEntry Entry, int Tries);

/// <summary>
/// How a replay handed back to give a key item back ended for that item.
/// </summary>
/// <param name="Item">The item.</param>
/// <param name="GaveBack">Whether the replay gave it back.</param>
/// <param name="GivenUp">Whether the run is given up for it, as its last try failed.</param>
/// <param name="Tries">How many replays were handed back for it.</param>
public sealed record KeyItemRepair(int Item, bool GaveBack, bool GivenUp, int Tries);

/// <summary>
/// What a run that waits to be taken but cannot be decided yet waits for, outside the save.
/// </summary>
public enum RunHold
{
    /// <summary>The story mapping, who keeps each key or the events database, which decide it.</summary>
    Lookup,

    /// <summary>The player's answer to the question another replay asks, as the game asks one at a time.</summary>
    Question,
}

/// <summary>
/// A run handed to the player that waits for one of their own things.
/// </summary>
/// <param name="Entry">The run's entry.</param>
/// <param name="Reads">The receiver's own things the replay read, each with the value it read.</param>
public sealed record PendingRun(ReplayEntry Entry, IReadOnlyDictionary<string, string> Reads);

/// <summary>
/// A save's log of the steps its game took, its own runs and its replays, and of the runs handed
/// to it that wait to be taken or wait for one of its own things ("Issue 73 chest effects.md",
/// "Words used by every rule" and rule 2).
/// </summary>
/// <remarks>
/// A step is matched by site and occurrence, never by the keys' current values, since later runs
/// rewrite those keys; only a reset or the world's track passing it ends it.
/// </remarks>
public sealed class RunLog
{
    /// <summary>
    /// The version of the shape the save keeps, which a log of another reads as none.
    /// </summary>
    public const int Version = 2;

    /// <summary>
    /// How many replays of a run may fail before the log gives the run up.
    /// </summary>
    public const int FailuresAllowed = 3;

    /// <summary>
    /// The read of everything the player held, which logs of 0.7.0 keep with each waiting run.
    /// </summary>
    private const string EarlierHoldingsRead = "holdings";

    /// <summary>
    /// The start of a read of an item the player held, such as "item514", which logs of earlier
    /// releases keep with a run that waited on a page's item condition.
    /// </summary>
    private const string EarlierItemRead = "item";

    /// <summary>
    /// The steps, oldest first.
    /// </summary>
    private readonly List<RunStep> _steps = [];

    /// <summary>
    /// The runs that wait, oldest first.
    /// </summary>
    private readonly List<PendingRun> _pending = [];

    /// <summary>
    /// The runs handed to the player that wait to be taken, oldest first.
    /// </summary>
    private readonly List<ReplayEntry> _queued = [];

    /// <summary>
    /// The number of the last entry of a track the log took, by the track's stream.
    /// </summary>
    private readonly Dictionary<string, long> _cursors = new(StringComparer.Ordinal);

    /// <summary>
    /// How many replays of a run failed, by its entry id.
    /// </summary>
    /// <remarks>
    /// Kept apart from the waiting runs, since a run that is due again leaves them until it is
    /// replayed, and its count must survive that.
    /// </remarks>
    private readonly Dictionary<string, int> _failures = new(StringComparer.Ordinal);

    /// <summary>
    /// The runs handed to a replay that has not ended yet, by entry id; not saved, so a save made
    /// meanwhile takes the run again.
    /// </summary>
    private readonly HashSet<string> _playing = new(StringComparer.Ordinal);

    /// <summary>
    /// The runs that wait to be taken but cannot be decided yet, by entry id, with what they wait for.
    /// </summary>
    private readonly Dictionary<string, RunHold> _held = new(StringComparer.Ordinal);

    /// <summary>
    /// The key items the bag should hold, by item, see <see cref="KeyItemGift"/>.
    /// </summary>
    private readonly SortedDictionary<int, KeyItemGift> _gifts = [];

    /// <summary>
    /// The runs handed back to give key items back, by entry id, with those items; not saved, so a
    /// save made meanwhile takes the run as done and the next bag check hands it back again.
    /// </summary>
    private readonly Dictionary<string, int[]> _repairs = new(StringComparer.Ordinal);

    /// <summary>
    /// The key items whose silent run of the history before the world's log was given up, each with
    /// the change the run was to make: 1 given, -1 taken.
    /// </summary>
    private readonly SortedDictionary<int, int> _historyGivenUp = [];

    /// <summary>
    /// The gifts of key items the save was seen holding, each item with its gift's name (see
    /// <see cref="GiftOf"/>): a run of its own or a replay gave them, or a look found them in the bag.
    /// </summary>
    private readonly HashSet<(int Item, string Gift)> _heldGifts = [];

    /// <summary>
    /// Initializes a log.
    /// </summary>
    /// <param name="start">The save's start place, see <see cref="StartPlace"/>.</param>
    private RunLog(RunPlace? start) => StartPlace = start;

    /// <summary>
    /// Gets the save's place at its first load with a log, which stands for everything it played
    /// before; <see langword="null"/> for none known.
    /// </summary>
    public RunPlace? StartPlace { get; private set; }

    /// <summary>
    /// Gets the steps that stand, oldest first.
    /// </summary>
    public IReadOnlyList<RunStep> Steps => _steps;

    /// <summary>
    /// Gets the runs that wait, oldest first.
    /// </summary>
    public IReadOnlyList<PendingRun> Pending => _pending;

    /// <summary>
    /// Gets the runs handed to the player that wait to be taken, oldest first.
    /// </summary>
    public IReadOnlyList<ReplayEntry> Queued => _queued;

    /// <summary>
    /// Gets the number of the last entry of a track the log took, by the track's stream: where the
    /// track hands this save its entries from.
    /// </summary>
    public IReadOnlyDictionary<string, long> Cursors => _cursors;

    /// <summary>
    /// Gets the key items the bag should hold, see <see cref="KeyItemGift"/>.
    /// </summary>
    public IEnumerable<KeyItemGift> KeyItemGifts => _gifts.Values;

    /// <summary>
    /// Gets the key items whose silent run of the history before the world's log was given up, each
    /// with the change the run was to make (1 given, -1 taken), see <see cref="HistoryFailed"/>.
    /// </summary>
    public IReadOnlyDictionary<int, int> HistoryGivenUp => _historyGivenUp;

    /// <summary>
    /// Gets how many runs the save kept waiting on nothing that can change were put back to be
    /// taken as the log was read, see <see cref="Read"/>.
    /// </summary>
    public int JudgedAgain { get; private set; }

    /// <summary>
    /// Begins the empty log of a save at its first load.
    /// </summary>
    /// <param name="start">The save's place then, <see langword="null"/> for none known.</param>
    /// <returns>The log.</returns>
    public static RunLog Begin(RunPlace? start) => new(start);

    /// <summary>
    /// Adds the step of a run of the player's own game. A run that waits for the player at the same
    /// site claims it, so opening a chest that waits makes its run done.
    /// </summary>
    /// <param name="site">Where the run started.</param>
    /// <param name="before">The party and world keys it changed, each with its value before.</param>
    /// <param name="stream">The stream its entry is in already, <see langword="null"/> while none is.</param>
    /// <param name="entryId">Its entry's id, <see langword="null"/> for a run that makes none.</param>
    public void Ran(ReplaySite site, IReadOnlyDictionary<StoryKey, string> before, string? stream, string? entryId)
    {
        RunStep step = RunStep.Of(site, before, null) with { Own = stream is null ? entryId : null };
        if (stream is not null && entryId is not null)
        {
            step.Claims[stream] = entryId;
        }

        Add(step);
    }

    /// <summary>
    /// Adds a step of the player's own game; a run that waits for the player at the same site claims
    /// it, see <see cref="Ran"/>.
    /// </summary>
    /// <param name="step">The step.</param>
    private void Add(RunStep step)
    {
        _steps.Add(step);
        foreach (PendingRun waiting in _pending.Where(run => run.Entry.Site == step.Site).ToList())
        {
            if (step.Claim(waiting.Entry))
            {
                _pending.Remove(waiting);
                _failures.Remove(waiting.Entry.Id);
            }
        }
    }

    /// <summary>
    /// Adds the step of a run of the player's own game that changed no shared key but answered the
    /// page's choice, see <see cref="Ran"/>, unless a step of the page stands already.
    /// </summary>
    /// <remarks>
    /// A "No" to a recruit mostly writes no key the save could show later, so only this step tells
    /// <see cref="Played"/> that the player answered it (#97).
    /// </remarks>
    /// <param name="site">The page.</param>
    /// <returns>Whether it added the step.</returns>
    public bool Answered(ReplaySite site)
    {
        if (_steps.Exists(step => step.Site == site))
        {
            return false;
        }

        Add(RunStep.Of(site, new Dictionary<StoryKey, string>(), null) with { Answer = true });
        return true;
    }

    /// <summary>
    /// Decides whether a run handed to the player is done already, and takes the step that makes it
    /// so: one this entry claimed before, the player's own run's step of this entry, any entry behind the start place, or the first standing
    /// step of its site no entry of its stream claimed yet. A battle's drops or a purchase are done
    /// only once their own entry claimed them, in any stream. The step notes the entry's track number.
    /// </summary>
    /// <remarks>
    /// Every battle's drops share one site, so a step of the player's own drops must not claim
    /// another player's, and a track hands an entry back under the stream it came on.
    /// </remarks>
    /// <param name="entry">The run's entry.</param>
    /// <returns>Whether it is done, so nothing happens.</returns>
    public bool Claims(ReplayEntry entry)
    {
        ArgumentNullException.ThrowIfNull(entry);
        if (!ClaimsStep(entry))
        {
            return false;
        }

        _failures.Remove(entry.Id);
        return true;
    }

    /// <summary>
    /// Takes the step that makes a run handed to the player done already, see <see cref="Claims"/>.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <returns>Whether it is done.</returns>
    private bool ClaimsStep(ReplayEntry entry)
    {
        if (entry.Site.IsGame)
        {
            RunStep? drop = _steps.Find(step => step.Claims.ContainsValue(entry.Id));
            drop?.Claim(entry);
            return drop is not null;
        }

        RunStep? claimed = _steps.Find(step => step.Claims.TryGetValue(entry.Stream, out string? id) && id == entry.Id);
        if (claimed is not null)
        {
            return claimed.Claim(entry);
        }

        if (_steps.Find(step => step.Own == entry.Id) is { } own)
        {
            own.Claim(entry);
            own.Own = null;
            return true;
        }

        if (BehindStart(entry.Place))
        {
            return true;
        }

        RunStep? standing = _steps.Find(step => step.Site == entry.Site && !step.Claims.ContainsKey(entry.Stream));
        standing?.Claim(entry);
        return standing is not null;
    }

    /// <summary>
    /// Tells whether the save played a page already, as rule 2's Done judges it: its place lies behind
    /// the start place, a step of it stands in the log, whichever stream claimed it, or the save holds
    /// a key that closes it, as a page the player played after the log began and the log does not
    /// hold, since it holds only the shared story's changes.
    /// </summary>
    /// <param name="site">The page.</param>
    /// <param name="place">Where it stands in the story, <see langword="null"/> where nothing tells it.</param>
    /// <param name="closes">The keys that close the page.</param>
    /// <param name="holds">Tells whether the save holds a key.</param>
    /// <returns>Whether it did.</returns>
    public bool Played(ReplaySite site, RunPlace? place, IEnumerable<StoryKey> closes, Func<StoryKey, bool> holds)
    {
        ArgumentNullException.ThrowIfNull(closes);
        ArgumentNullException.ThrowIfNull(holds);
        return BehindStart(place) || _steps.Exists(step => step.Site == site) || closes.Any(holds);
    }

    /// <summary>
    /// Tells whether a place lies behind the start place, so the save played it before its log.
    /// </summary>
    /// <param name="place">The place, <see langword="null"/> for none.</param>
    /// <returns>Whether it does.</returns>
    private bool BehindStart(RunPlace? place) => StartPlace is not null && place is not null && place.Behind(StartPlace);

    /// <summary>
    /// Adds the step of a replay, claimed by its entry.
    /// </summary>
    /// <param name="entry">The entry replayed.</param>
    /// <param name="before">The step's keys with the values the replay found.</param>
    public void Replayed(ReplayEntry entry, IReadOnlyDictionary<StoryKey, string> before)
    {
        ArgumentNullException.ThrowIfNull(entry);
        _pending.RemoveAll(run => run.Entry.Id == entry.Id);
        _failures.Remove(entry.Id);
        _steps.Add(RunStep.Of(entry.Site, before, entry));
    }

    /// <summary>
    /// Keeps a run handed to the player until it is taken, once, and an entry of a track as the last
    /// its stream handed.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    public void Queue(ReplayEntry entry)
    {
        ArgumentNullException.ThrowIfNull(entry);
        if (!_queued.Exists(queued => queued.Id == entry.Id))
        {
            _queued.Add(entry);
        }

        if (entry.Number is { } number && number > _cursors.GetValueOrDefault(entry.Stream))
        {
            _cursors[entry.Stream] = number;
        }
    }

    /// <summary>
    /// Drops a run from the queue once it was taken: done, waiting, or once its replay ended.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    public void Taken(ReplayEntry entry)
    {
        ArgumentNullException.ThrowIfNull(entry);
        _queued.RemoveAll(queued => queued.Id == entry.Id);
        _playing.Remove(entry.Id);
        _held.Remove(entry.Id);
    }

    /// <summary>
    /// Picks the run due now: the oldest that waits to be taken, past those a replay plays and those
    /// that cannot be decided yet, so no run holds back a later one.
    /// </summary>
    /// <returns>Its entry, <see langword="null"/> for none.</returns>
    public ReplayEntry? Next() => Next(_ => true);

    /// <summary>
    /// Picks the run due now among those a test lets be due, see <see cref="Next()"/>.
    /// </summary>
    /// <param name="due">Tells whether a run may be due now.</param>
    /// <returns>Its entry, <see langword="null"/> for none.</returns>
    public ReplayEntry? Next(Func<ReplayEntry, bool> due)
    {
        ArgumentNullException.ThrowIfNull(due);
        return _queued.Find(entry => !_playing.Contains(entry.Id) && !_held.ContainsKey(entry.Id) && due(entry));
    }

    /// <summary>
    /// Notes a run handed to a replay, which stays in the queue until the replay ended, see
    /// <see cref="Taken"/>.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    public void Playing(ReplayEntry entry)
    {
        ArgumentNullException.ThrowIfNull(entry);
        _playing.Add(entry.Id);
        _held.Remove(entry.Id);
    }

    /// <summary>
    /// Holds a run that cannot be decided yet in the queue, past which <see cref="Next"/> picks the
    /// later runs until <see cref="Release"/>.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <param name="hold">What it waits for.</param>
    public void Hold(ReplayEntry entry, RunHold hold)
    {
        ArgumentNullException.ThrowIfNull(entry);
        _playing.Remove(entry.Id);
        _held[entry.Id] = hold;
    }

    /// <summary>
    /// Lets every run held for a thing be picked again, as that thing may have come.
    /// </summary>
    /// <param name="hold">The thing.</param>
    public void Release(RunHold hold)
    {
        foreach (string id in _held.Where(pair => pair.Value == hold).Select(pair => pair.Key).ToList())
        {
            _held.Remove(id);
        }
    }

    /// <summary>
    /// Keeps a run that waits for one of the player's own things, or gives it up at once when
    /// nothing it read can change (<see cref="CanWake"/>).
    /// </summary>
    /// <remarks>
    /// A run that waits on nothing would never be due again, never given up, and the catch-up would
    /// never pay its step from the tables (#89, Galda's landing).
    /// </remarks>
    /// <param name="entry">The run's entry.</param>
    /// <param name="reads">The player's own things the replay read, each with the value it read.</param>
    /// <returns>Whether it waits; <see langword="false"/> when it was given up.</returns>
    public bool Pend(ReplayEntry entry, IReadOnlyDictionary<string, string> reads)
    {
        ArgumentNullException.ThrowIfNull(entry);
        _pending.RemoveAll(run => run.Entry.Id == entry.Id);
        _pending.Add(new PendingRun(entry, new Dictionary<string, string>(reads, StringComparer.Ordinal)));
        if (CanWake(reads))
        {
            return true;
        }

        _failures[entry.Id] = FailuresAllowed;
        return false;
    }

    /// <summary>
    /// Tells whether a waiting run can be due again: it read one of the player's own things whose
    /// value was read, which may change.
    /// </summary>
    /// <param name="reads">The player's own things the replay read, each with the value it read, empty for one that could not be read.</param>
    /// <returns>Whether it can.</returns>
    public static bool CanWake(IReadOnlyDictionary<string, string> reads)
    {
        ArgumentNullException.ThrowIfNull(reads);
        return reads.Values.Any(value => value.Length > 0);
    }

    /// <summary>
    /// Counts a failed replay of a run, and keeps the run waiting for one of the player's own
    /// things; once <see cref="FailuresAllowed"/> replays failed, or when nothing it read can
    /// change, the run is given up.
    /// </summary>
    /// <remarks>
    /// A run given up stays waiting, so the catch-up never derives it again and the player's own
    /// run of its site still claims it, but it is never due again.
    /// </remarks>
    /// <param name="entry">The run's entry.</param>
    /// <param name="reads">The player's own things the replay read, each with the value it read.</param>
    /// <returns>How many of its replays failed, <see cref="FailuresAllowed"/> once it is given up.</returns>
    public int Failed(ReplayEntry entry, IReadOnlyDictionary<string, string> reads)
    {
        ArgumentNullException.ThrowIfNull(entry);
        int count = _failures.GetValueOrDefault(entry.Id) + 1;
        _failures[entry.Id] = count;
        return Pend(entry, reads) ? count : FailuresAllowed;
    }

    /// <summary>
    /// Gives a run up at once, as a replay of it cannot start, see <see cref="Failed"/>.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    public void GiveUp(ReplayEntry entry) => Pend(entry, new Dictionary<string, string>(StringComparer.Ordinal));

    /// <summary>
    /// Gives up a silent run of the history's key items that did not change its item at its first
    /// failure: its items go into <see cref="HistoryGivenUp"/>.
    /// </summary>
    /// <remarks>
    /// A silent run takes the same answers from the same values each time, so a run that missed its
    /// item once misses it again, and each try may cost a frame its whole time limit.
    /// </remarks>
    /// <param name="entry">The run's entry, see <see cref="ReplayEntry.Only"/>.</param>
    public void HistoryFailed(ReplayEntry entry)
    {
        ArgumentNullException.ThrowIfNull(entry);
        _failures[entry.Id] = FailuresAllowed;
        foreach ((int item, int change) in entry.Only)
        {
            _historyGivenUp[item] = change;
        }
    }

    /// <summary>
    /// Ends a silent run of the history's key items that changed its item: its failures are forgotten.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    public void HistoryDone(ReplayEntry entry)
    {
        ArgumentNullException.ThrowIfNull(entry);
        _failures.Remove(entry.Id);
    }

    /// <summary>
    /// Reports whether a run is given up, see <see cref="Failed"/>.
    /// </summary>
    /// <param name="id">The run's entry id.</param>
    /// <returns>Whether it is.</returns>
    public bool GivenUp(string id) => _failures.GetValueOrDefault(id) >= FailuresAllowed;

    /// <summary>
    /// Reports whether a run waits: to be taken, or for one of the player's own things.
    /// </summary>
    /// <param name="id">The run's entry id.</param>
    /// <returns>Whether it waits.</returns>
    public bool Waits(string id) => _queued.Exists(queued => queued.Id == id) || _pending.Exists(run => run.Entry.Id == id);

    /// <summary>
    /// Lists the sites of the runs of a Raid World's tracks given up, whose rewards and companion
    /// joins the catch-up gives from its tables instead (user decision 2026-11-13).
    /// </summary>
    /// <returns>The sites, each once, as the catch-up's rows name them.</returns>
    public IReadOnlyCollection<string> GivenUpSites() =>
        [.. _pending.Where(run => GivenUp(run.Entry.Id) && StoryTrack.IsTrackStream(run.Entry.Stream)).Select(run => run.Entry.Site.ToString()).Distinct(StringComparer.Ordinal)];

    /// <summary>
    /// Lists the runs that wait: to be taken, or for one of the player's own things, but those given up.
    /// </summary>
    /// <returns>Their entry ids.</returns>
    public IEnumerable<string> WaitingIds() => _queued.Select(entry => entry.Id).Concat(_pending.Where(run => !GivenUp(run.Entry.Id)).Select(run => run.Entry.Id)).Distinct(StringComparer.Ordinal);

    /// <summary>
    /// Lists the player's own things the waiting runs read, but those given up.
    /// </summary>
    /// <returns>Their names, each once, in order.</returns>
    public IReadOnlyList<string> PendingReads() => [.. _pending.Where(run => !GivenUp(run.Entry.Id)).SelectMany(run => run.Reads.Keys).Distinct(StringComparer.Ordinal).Order(StringComparer.Ordinal)];

    /// <summary>
    /// Puts the waiting runs one of whose reads changed first in the queue, to be tried again, but
    /// those given up.
    /// </summary>
    /// <param name="current">Reads a thing's value now, <see langword="null"/> for none known.</param>
    /// <returns>Their entries, oldest first.</returns>
    public IReadOnlyList<ReplayEntry> Due(Func<string, string?> current)
    {
        ArgumentNullException.ThrowIfNull(current);
        List<PendingRun> due = _pending.FindAll(run => !GivenUp(run.Entry.Id) && run.Reads.Any(read => current(read.Key) is { } now && now != read.Value));
        _pending.RemoveAll(due.Contains);
        ReplayEntry[] entries = [.. due.Select(run => run.Entry)];
        _queued.RemoveAll(queued => Array.Exists(entries, entry => entry.Id == queued.Id));
        _queued.InsertRange(0, entries);
        return entries;
    }

    /// <summary>
    /// Notes the key items a run of a Raid World's tracks gave or used up, the player's own or a
    /// replay: one it gave the bag should hold from now on, one it used up no more.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <param name="changes">Each key item with how many the run gave, below 0 for used up.</param>
    public void KeyItems(ReplayEntry entry, IEnumerable<KeyValuePair<int, int>> changes)
    {
        ArgumentNullException.ThrowIfNull(entry);
        ArgumentNullException.ThrowIfNull(changes);
        foreach ((int item, int change) in changes)
        {
            if (change > 0)
            {
                _gifts[item] = new KeyItemGift(item, entry, 0);
            }
            else if (change < 0)
            {
                _gifts.Remove(item);
            }
        }
    }

    /// <summary>
    /// Notes key items a run of the player's own used up, also one handed to no stream: the bag
    /// should hold them no more.
    /// </summary>
    /// <param name="items">The items.</param>
    public void UsedUp(IEnumerable<int> items)
    {
        ArgumentNullException.ThrowIfNull(items);
        foreach (int item in items)
        {
            _gifts.Remove(item);
        }
    }

    /// <summary>
    /// Notes the gift of key items the save holds or held: the history's silent runs never give one
    /// of them back by the same gift.
    /// </summary>
    /// <remarks>
    /// Once the bag held an item, a later loss is the player's own, such as a sale, a use, a present
    /// or the storehouse, which stays gone as the bag check's does. Only the gift is held back, as the
    /// story gives some items again by another event after a use, such as 508 at 2:31.
    /// </remarks>
    /// <param name="gift">The event that gave them.</param>
    /// <param name="items">The items.</param>
    public void NoteKeyItemsHeld(ReplaySite gift, IEnumerable<int> items)
    {
        ArgumentNullException.ThrowIfNull(items);
        foreach (int item in items)
        {
            _heldGifts.Add((item, GiftOf(gift)));
        }
    }

    /// <summary>
    /// Tells whether the save was seen holding a key item by a gift, see <see cref="NoteKeyItemsHeld"/>.
    /// </summary>
    /// <param name="item">The item.</param>
    /// <param name="gift">The event that gives it.</param>
    /// <returns>Whether it was.</returns>
    public bool Held(int item, ReplaySite gift) => _heldGifts.Contains((item, GiftOf(gift)));

    /// <summary>
    /// Names a gift by its event, whatever page of it gave the item.
    /// </summary>
    /// <remarks>
    /// The sides give some items on two pages of one event, such as 501 at map:2:5.
    /// </remarks>
    /// <param name="site">The run's site.</param>
    /// <returns>The name, such as "map:340:23" or "ce:9001".</returns>
    private static string GiftOf(ReplaySite site) => site.IsCommon || site.IsGame ? site.ToString() : $"map:{site.MapId}:{site.EventId}";

    /// <summary>
    /// Forgets each key item the bag holds, and hands back for a replay, first in the queue, each run
    /// that gave key items the bag lacks, once for all of them, and counts the try; a run tried
    /// <see cref="FailuresAllowed"/> times for an item, one that waits and one handed back already
    /// are left out.
    /// </summary>
    /// <remarks>
    /// Once a look found the item in the bag, the gift arrived, so any later loss is the player's own,
    /// such as a sale, a use, a present or the storehouse, which no run notes and a replay must not undo.
    /// </remarks>
    /// <param name="held">Reads how many of a key item the bag holds, <see langword="null"/> while unknown.</param>
    /// <returns>Each run's entry with the key items it is handed back for, their tries counted.</returns>
    public IReadOnlyList<(ReplayEntry Entry, IReadOnlyList<KeyItemGift> Items)> RepairKeyItems(Func<int, long?> held)
    {
        ArgumentNullException.ThrowIfNull(held);
        foreach (KeyItemGift arrived in _gifts.Values.Where(gift => !_repairs.ContainsKey(gift.Entry.Id) && held(gift.Item) > 0).ToList())
        {
            _gifts.Remove(arrived.Item);
            _heldGifts.Add((arrived.Item, GiftOf(arrived.Entry.Site)));
        }

        var repairs = new List<(ReplayEntry, IReadOnlyList<KeyItemGift>)>();
        List<IGrouping<string, KeyItemGift>> lacking = [.. _gifts.Values
            .Where(gift => gift.Tries < FailuresAllowed && !Waits(gift.Entry.Id) && !_repairs.ContainsKey(gift.Entry.Id) && held(gift.Item) == 0)
            .GroupBy(gift => gift.Entry.Id)];
        foreach (IGrouping<string, KeyItemGift> run in lacking)
        {
            KeyItemGift[] tried = [.. run.Select(gift => gift with { Tries = gift.Tries + 1 })];
            Array.ForEach(tried, gift => _gifts[gift.Item] = gift);
            ReplayEntry entry = tried[0].Entry;
            _repairs[entry.Id] = [.. tried.Select(gift => gift.Item)];
            _queued.RemoveAll(queued => queued.Id == entry.Id);
            _queued.Insert(0, entry);
            repairs.Add((entry, tried));
        }

        return repairs;
    }

    /// <summary>
    /// Names the key items a run is handed back to give back, see <see cref="RepairKeyItems"/>.
    /// </summary>
    /// <param name="id">The run's entry id.</param>
    /// <returns>The items, <see langword="null"/> for a run not handed back so.</returns>
    public IReadOnlyList<int>? RepairOf(string id) => _repairs.GetValueOrDefault(id);

    /// <summary>
    /// Ends the replay of a run handed back to give key items back: notes the key items it gave or
    /// used up, see <see cref="KeyItems"/>, and tells for each item it was handed back for whether it
    /// came back, else whether the run is given up for it.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <param name="changes">Each key item with how many the replay gave; none for a replay that kept nothing.</param>
    /// <returns>How it ended for each item; none for a run not handed back so.</returns>
    public IReadOnlyList<KeyItemRepair> EndRepair(ReplayEntry entry, IReadOnlyCollection<KeyValuePair<int, int>> changes)
    {
        ArgumentNullException.ThrowIfNull(entry);
        ArgumentNullException.ThrowIfNull(changes);
        if (!_repairs.Remove(entry.Id, out int[]? items))
        {
            return [];
        }

        HashSet<int> gaveBack = [.. changes.Where(change => change.Value > 0).Select(change => change.Key)];
        KeyItemRepair[] ends = [.. items.Select(item =>
        {
            int tries = _gifts.TryGetValue(item, out KeyItemGift? gift) ? gift.Tries : FailuresAllowed;
            return new KeyItemRepair(item, gaveBack.Contains(item), !gaveBack.Contains(item) && tries >= FailuresAllowed, tries);
        })];
        KeyItems(entry, changes);
        return ends;
    }

    /// <summary>
    /// Takes a reset in a run of the save: it ends each step and drops each waiting run whose keys it
    /// moves back, and a story marker it moves back lowers the start place.
    /// </summary>
    /// <param name="reset">The reset.</param>
    public void Reset(RunReset reset)
    {
        ArgumentNullException.ThrowIfNull(reset);
        _steps.RemoveAll(step => step.Before.Any(key => reset.MovesBack(key.Key, key.Value)));
        foreach (KeyItemGift undone in _gifts.Values.Where(gift => gift.Entry.Keys.Any(key => reset.MovesBack(key.Key, key.Value))).ToList())
        {
            _gifts.Remove(undone.Item);
        }

        foreach (PendingRun dropped in _pending.FindAll(run => run.Entry.Keys.Any(key => reset.MovesBack(key.Key, key.Value))))
        {
            _pending.Remove(dropped);
            _failures.Remove(dropped.Entry.Id);
        }

        if (StartPlace is null)
        {
            return;
        }

        for (int index = 0; index < RunPlace.MarkerVariables.Count; index++)
        {
            if (reset.Covers(StoryKey.Variable(RunPlace.MarkerVariables[index])))
            {
                StartPlace = StartPlace.Lowered(index, ReplayView.WholeOf(reset.Value) ?? 0);
            }
        }
    }

    /// <summary>
    /// Drops the steps the save passed on the world's track: claimed there by an entry at or below
    /// its cursor, whose track never hands it again, by no entry a stream without track numbers
    /// may hand again, and with the player's own entry of it back; a step that notes an answer stays.
    /// </summary>
    /// <remarks>
    /// A step the world's track claimed answers no later entry there, while one only the player's
    /// own track claimed must still answer the world's entry of its site once the player walks it.
    /// </remarks>
    /// <returns>How many it dropped.</returns>
    public int DropPassed() => _steps.RemoveAll(Passed);

    /// <summary>
    /// Writes the log as the save keeps it.
    /// </summary>
    /// <returns>{"version", "start" ([markers] or nil), "steps" ([[site, {key => before}, {stream => entry}, {stream => number}, own entry or nil, whether it notes an answer], ...]), "pending" ([[entry, {thing => value}], ...]), "queued" ([entry, ...]), "cursors" ({stream => number}), "failures" ({entry id => count}), "key_items" ([[item, entry, tries], ...]), "history_given_up" ([[item, change], ...]), "held_gifts" ([[item, gift], ...])}.</returns>
    public RubyHash Write() => new()
    {
        { "version", Version },
        { "start", ReplayEntry.PlaceText(StartPlace) },
        { "steps", new RubyArray(_steps.Select(step => (RubyValue)new RubyArray { step.Site.ToString(), ReplayEntry.HashOf(step.Before), TextsOf(step.Claims), NumbersHash(step.Numbers), step.Own, step.Answer })) },
        { "pending", new RubyArray(_pending.Select(run => (RubyValue)new RubyArray { run.Entry.Write(), TextsOf(run.Reads) })) },
        { "queued", new RubyArray(_queued.Select(entry => (RubyValue)entry.Write())) },
        { "cursors", CursorsHash() },
        { "failures", NumbersHash(_failures.ToDictionary(pair => pair.Key, pair => (long)pair.Value, StringComparer.Ordinal)) },
        { "key_items", new RubyArray(_gifts.Values.Select(gift => (RubyValue)new RubyArray { gift.Item, gift.Entry.Write(), gift.Tries })) },
        { "history_given_up", new RubyArray(_historyGivenUp.Select(pair => (RubyValue)new RubyArray { pair.Key, pair.Value })) },
        { "held_gifts", new RubyArray(_heldGifts.OrderBy(held => held.Item).ThenBy(held => held.Gift, StringComparer.Ordinal).Select(held => (RubyValue)new RubyArray { held.Item, held.Gift })) },
    };

    /// <summary>
    /// Reads a log as the save keeps it, see <see cref="Write"/>; a step a save kept without track
    /// numbers, its own entry or its answer reads with none, a log kept without counts of failed replays, key items, history given up or held gifts with none, and a run that
    /// waited on everything the player held or on an item they held waits to be taken once more, as
    /// does one an earlier release kept waiting on nothing that can change, which the current rules
    /// judge again (<see cref="JudgedAgain"/>).
    /// </summary>
    /// <param name="value">The log.</param>
    /// <returns>The log.</returns>
    /// <exception cref="RubyValueException">The log is of another version or does not read.</exception>
    public static RunLog Read(RubyValue value)
    {
        ArgumentNullException.ThrowIfNull(value);
        RubyHash saved = value.AsHash();
        if (saved["version"] is not RubyInteger version || version.AsLong() != Version)
        {
            throw new RubyValueException("The log is of another version.");
        }

        var log = new RunLog(ReplayEntry.PlaceOf(saved["start"]));
        foreach (RubyValue step in saved["steps"].AsArray())
        {
            RubyArray fields = step.AsArray();
            Dictionary<string, long> numbers = fields.Count > 3 ? NumbersOf(fields[3]) : new(StringComparer.Ordinal);
            string? own = fields.Count > 4 && !fields[4].IsNil ? fields[4].AsText() : null;
            bool answer = fields.Count > 5 && fields[5].AsBool();
            log._steps.Add(new RunStep(ReplaySite.Parse(fields[0].AsText()), ReplayEntry.KeysOf(fields[1]), DictionaryOf(fields[2]), numbers) { Own = own, Answer = answer });
        }

        Dictionary<string, long> failures = saved["failures"].IsNil ? new(StringComparer.Ordinal) : NumbersOf(saved["failures"]);
        foreach (RubyValue run in saved["pending"].AsArray())
        {
            RubyArray fields = run.AsArray();
            ReplayEntry entry = ReplayEntry.Read(fields[0]);
            Dictionary<string, string> reads = DictionaryOf(fields[1]);
            if (reads.Keys.Any(read => read == EarlierHoldingsRead || read.StartsWith(EarlierItemRead, StringComparison.Ordinal)))
            {
                log._queued.Add(entry);
            }
            else if (!CanWake(reads) && !(failures.TryGetValue(entry.Id, out long failed) && failed >= FailuresAllowed))
            {
                log._queued.Add(entry);
                log.JudgedAgain++;
            }
            else
            {
                log._pending.Add(new PendingRun(entry, reads));
            }
        }

        foreach (RubyValue entry in saved["queued"].AsArray())
        {
            log._queued.Add(ReplayEntry.Read(entry));
        }

        foreach ((string stream, long number) in NumbersOf(saved["cursors"]))
        {
            log._cursors[stream] = number;
        }

        foreach ((string id, long count) in failures)
        {
            log._failures[id] = (int)count;
        }

        if (!saved["key_items"].IsNil)
        {
            foreach (RubyValue gift in saved["key_items"].AsArray())
            {
                RubyArray fields = gift.AsArray();
                log._gifts[fields[0].AsInt()] = new KeyItemGift(fields[0].AsInt(), ReplayEntry.Read(fields[1]), fields[2].AsInt());
            }
        }

        if (!saved["history_given_up"].IsNil)
        {
            foreach (RubyValue given in saved["history_given_up"].AsArray())
            {
                RubyArray fields = given.AsArray();
                log._historyGivenUp[fields[0].AsInt()] = fields[1].AsInt();
            }
        }

        if (!saved["held_gifts"].IsNil)
        {
            log._heldGifts.UnionWith(saved["held_gifts"].AsArray().Select(held => (held.AsArray()[0].AsInt(), held.AsArray()[1].AsText())));
        }

        return log;
    }

    /// <summary>
    /// Tells whether the save passed a step on the world's track, see <see cref="DropPassed"/>.
    /// </summary>
    /// <param name="step">The step.</param>
    /// <returns>Whether it did.</returns>
    private bool Passed(RunStep step) =>
        !step.Answer
        && step.Own is null
        && step.Claims.Keys.All(StoryTrack.IsTrackStream)
        && step.Numbers.Keys.Any(StoryTrack.IsWorldStream)
        && step.Numbers.All(pair => pair.Value <= _cursors.GetValueOrDefault(pair.Key));

    /// <summary>
    /// Writes the cursors in the order of their streams.
    /// </summary>
    /// <returns>{stream => number}.</returns>
    private RubyHash CursorsHash() => NumbersHash(_cursors);

    /// <summary>
    /// Writes numbers by stream in the order of their streams.
    /// </summary>
    /// <param name="numbers">The numbers.</param>
    /// <returns>{stream => number}.</returns>
    private static RubyHash NumbersHash(IReadOnlyDictionary<string, long> numbers)
    {
        var hash = new RubyHash();
        foreach ((string stream, long number) in numbers.OrderBy(pair => pair.Key, StringComparer.Ordinal))
        {
            hash.Add(stream, number);
        }

        return hash;
    }

    /// <summary>
    /// Reads numbers by stream.
    /// </summary>
    /// <param name="value">{stream => number}.</param>
    /// <returns>The numbers.</returns>
    private static Dictionary<string, long> NumbersOf(RubyValue value) =>
        value.AsHash().ToDictionary(pair => pair.Key.AsText(), pair => pair.Value.AsLong(), StringComparer.Ordinal);

    /// <summary>
    /// Writes texts by name in the order of their names.
    /// </summary>
    /// <param name="texts">The texts.</param>
    /// <returns>{name => text}.</returns>
    private static RubyHash TextsOf(IReadOnlyDictionary<string, string> texts)
    {
        var hash = new RubyHash();
        foreach ((string name, string text) in texts.OrderBy(pair => pair.Key, StringComparer.Ordinal))
        {
            hash.Add(name, text);
        }

        return hash;
    }

    /// <summary>
    /// Reads texts by name.
    /// </summary>
    /// <param name="value">{name => text}.</param>
    /// <returns>The texts.</returns>
    private static Dictionary<string, string> DictionaryOf(RubyValue value) =>
        value.AsHash().ToDictionary(pair => pair.Key.AsText(), pair => pair.Value.AsText(), StringComparer.Ordinal);
}
