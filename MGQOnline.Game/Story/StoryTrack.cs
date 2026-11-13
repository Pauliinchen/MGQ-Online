//----------------------------------------------------------------
//  StoryTrack.cs
//
//  Changelog:
//      Paulinchen  2026-11-18: Asked the relay for the whole track again on request, so its lay writes the world's values back
//                            - Took the keys an earlier release's frozen fights held from a whole track
//                            - Logged a run the relay refused after its writes went as reaching no other player
//      Paulinchen  2026-11-13: Counted the tellings of others that ended and left the keys a take lays to the relay in the view of a watched scene
//                            - Logged the batches and held writes of the story before that a new start drops
//                            - Kept the writes of the runs still going in the save, after the batches the relay has not answered
//                            - Based each batch the save keeps on the one before it and kept the relay's last batch in every save
//                            - Asked the relay again for each value the player kept over its lower one only once
//                            - Kept the writes and runs the relay has not answered in the save, numbered by the session, and sent a loaded save's again
//      Paulinchen  2026-11-11: Told the whole track waiting to be taken
//                            - Forgot the level on entering, so a sync after a save loads names none until the catch-up's look
//      Paulinchen  2026-10-31: Read the routes the Great Decision offers from the world's summary
//                            - Sent the player's runs after their writes and walked the entries of the player's track from the cursor of the save's log
//                            - Read where the world's log starts from its summary, and the world's story there from a whole track
//      Paulinchen  2026-10-28: Stood as the telling lock of the telling machine
//                            - Named the teller whose ended telling the game has yet to take the track of
//      Paulinchen  2026-10-23: Created
//
//----------------------------------------------------------------

using System;
using System.Buffers;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.RegularExpressions;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Telling;

namespace MGQOnline.Game.Story;

/// <summary>
/// The player's side of a Raid World's story on the relay's tracks (Relay/README.md "Story
/// tracks"): it places the player with a <c>sync</c>, sends the writes the scripts recorded as
/// numbered batches, keeps what the relay handed back (a whole track, pushes, the values of
/// refused requests) until the scripts take it, tells the player's tellings and what they watch,
/// and the level the relay's gates read.
/// </summary>
/// <remarks>
/// A value the relay hands for a key the player's own request wrote is dropped while that request is
/// unanswered: the relay applied the batch that carried it before the player's, so the player's value
/// stands unless the answer brings the relay's own. A batch stays in the save until the relay
/// answered it, so a crash loses none, and the relay takes one a loaded save kept only where the
/// player's story stands as that save left it.
/// </remarks>
public sealed partial class StoryTrack : ITellingLock
{
    /// <summary>
    /// The world's own track.
    /// </summary>
    public const string WorldTrack = "world";

    /// <summary>
    /// The writes one batch carries at most, the relay's <c>maxWrites</c>.
    /// </summary>
    public const int MaxWrites = 4000;

    /// <summary>
    /// The longest variable value the relay keeps.
    /// </summary>
    public const int MaxValueLength = 4096;

    /// <summary>
    /// The longest frozen fight the relay keeps.
    /// </summary>
    public const int MaxFreezeLength = 65_536;

    /// <summary>
    /// The version of the batches as a save keeps them, see <see cref="SaveOutbox"/>.
    /// </summary>
    public const int OutboxVersion = 1;

    /// <summary>
    /// The answers' codes of a whole batch the relay did not take.
    /// </summary>
    private static readonly HashSet<string> BatchCodes = new(StringComparer.Ordinal) { "sync", "seen", "stale", "track", "bad" };

    /// <summary>
    /// What the track reaches outside itself.
    /// </summary>
    private readonly IStoryTrackHost host;

    /// <summary>
    /// Makes up the id of a new telling.
    /// </summary>
    private readonly Func<string> newTelling;

    /// <summary>
    /// Makes up the id of a new session.
    /// </summary>
    private readonly Func<string> newSession;

    /// <summary>
    /// The batches the relay has not answered yet, sent or not, oldest first.
    /// </summary>
    private readonly List<Batch> outbox = [];

    /// <summary>
    /// How many of the player's requests not answered yet wrote each key.
    /// </summary>
    private readonly Dictionary<string, int> ownPending = new(StringComparer.Ordinal);

    /// <summary>
    /// The keys pushed or answered since the last take, each with its last value, in order.
    /// </summary>
    private readonly List<KeyValuePair<string, string>> pendingKeys = [];

    /// <summary>
    /// The tellings on the player's track by their teller's seat.
    /// </summary>
    private readonly Dictionary<int, StoryTelling> tellings = [];

    /// <summary>
    /// The revision of the player's track each teller's last telling ended at, by seat.
    /// </summary>
    private readonly Dictionary<int, long> told = [];

    /// <summary>
    /// The requests the relay did not keep as written, since the scripts last read them.
    /// </summary>
    private readonly List<StoryRefusal> refusals = [];

    /// <summary>
    /// The value of each key the player kept over the relay's lower one and asked of the relay again.
    /// </summary>
    private readonly Dictionary<string, string> askedAgain = new(StringComparer.Ordinal);

    /// <summary>
    /// Whether the player plays a Raid World's story now.
    /// </summary>
    private bool entered;

    /// <summary>
    /// Whether the world room is open, so frames reach the relay.
    /// </summary>
    private bool connected;

    /// <summary>
    /// Whether the next sync places the player anew by their story, as after a new game.
    /// </summary>
    private bool fresh;

    /// <summary>
    /// The seed the scripts handed for the next sync, <see langword="null"/> for none.
    /// </summary>
    private IReadOnlyDictionary<string, string>? seed;

    /// <summary>
    /// The track handed whole since the last take.
    /// </summary>
    private TrackState? pendingState;

    /// <summary>
    /// The session the batches recorded now are numbered in, made each time the story starts.
    /// </summary>
    private string session = string.Empty;

    /// <summary>
    /// The number of the next batch in the session.
    /// </summary>
    private long nextSeq = 1;

    /// <summary>
    /// The last batch the relay took as the game last heard, or before that as the save loaded knew
    /// it; <see langword="null"/> for neither.
    /// </summary>
    private BatchId? relayAt;

    /// <summary>
    /// The batches of the save loaded last, which the story's next start sends again; <see langword="null"/> for none.
    /// </summary>
    private SavedOutbox? restoring;

    /// <summary>
    /// The player's own telling: its id, map and site; <see langword="null"/> while they tell none.
    /// </summary>
    private (string Id, int Map, string Site)? ownTelling;

    /// <summary>
    /// The seat of the teller the player watches, <see langword="null"/> for none.
    /// </summary>
    private int? watching;

    /// <summary>
    /// The telling the relay was last told the player watches.
    /// </summary>
    private string? watchedTelling;

    /// <summary>
    /// The level last sent.
    /// </summary>
    private StoryLevel? levelSent;

    /// <summary>
    /// The id of the player's own last telling, whose end the relay tells of as it tells of the
    /// others'; <see langword="null"/> for none.
    /// </summary>
    private string? lastOwnTelling;

    /// <summary>
    /// Initializes a track.
    /// </summary>
    /// <param name="host">What it reaches outside itself.</param>
    /// <param name="newTelling">Makes up the id of a new telling, 1 to 32 of A-Z, a-z, 0-9, _ and -.</param>
    /// <param name="newSession">Makes up the id of a new session, 1 to 64 of A-Z, a-z, 0-9, _ and -; 16 random hexadecimal digits when left out.</param>
    public StoryTrack(IStoryTrackHost host, Func<string> newTelling, Func<string>? newSession = null)
    {
        this.host = host;
        this.newTelling = newTelling;
        this.newSession = newSession ?? (() => Convert.ToHexStringLower(RandomNumberGenerator.GetBytes(8)));
    }

    /// <summary>
    /// Gets whether the relay placed the player on a track since the last sync.
    /// </summary>
    public bool Synced { get; private set; }

    /// <summary>
    /// Gets whether the relay asks for the player's story to place them by, which the scripts hand with <see cref="Seed"/>.
    /// </summary>
    public bool NeedsSeed { get; private set; }

    /// <summary>
    /// Gets the track the player plays, <see langword="null"/> before the relay placed them.
    /// </summary>
    public string? Track { get; private set; }

    /// <summary>
    /// Gets the revision of the player's track as the relay last told it.
    /// </summary>
    public long TrackRev { get; private set; }

    /// <summary>
    /// Gets the revision of the player's track the last take brought the game to.
    /// </summary>
    public long TakenRev { get; private set; }

    /// <summary>
    /// Gets the part of the player's track.
    /// </summary>
    public string Part { get; private set; } = string.Empty;

    /// <summary>
    /// Gets the level gate of the player's track's part, <see langword="null"/> on the world's track.
    /// </summary>
    public int? Gate { get; private set; }

    /// <summary>
    /// Gets the world's summary as the relay last told it, <see langword="null"/> before.
    /// </summary>
    public WorldSummary? World { get; private set; }

    /// <summary>
    /// Gets the revision of the story mapping the relay reads requests by, as it last told it.
    /// </summary>
    public long MappingRev { get; private set; }

    /// <summary>
    /// Gets the level the player stands at, <see langword="null"/> after entering until the
    /// catch-up's look told it.
    /// </summary>
    public StoryLevel? Level { get; private set; }

    /// <summary>
    /// Gets whether something waits to be taken, see <see cref="Take"/>.
    /// </summary>
    public bool Pending => pendingState is not null || pendingKeys.Count > 0;

    /// <summary>
    /// Gets the whole track waiting to be taken, <see langword="null"/> for none.
    /// </summary>
    public TrackState? PendingState => pendingState;

    /// <summary>
    /// Gets the tellings on the player's track by their teller's seat.
    /// </summary>
    public IReadOnlyDictionary<int, StoryTelling> Tellings => tellings;

    /// <summary>
    /// Gets the revision of the player's track each teller's last telling ended at, by seat.
    /// </summary>
    public IReadOnlyDictionary<int, long> Told => told;

    /// <summary>
    /// Gets how the relay answered the player's own telling: <see langword="true"/> granted,
    /// <see langword="false"/> refused, <see langword="null"/> while unanswered or none.
    /// </summary>
    public bool? TellingGranted { get; private set; }

    /// <summary>
    /// Gets the seat of the game that tells on the map where the player's telling was refused.
    /// </summary>
    public int? TellingHolder { get; private set; }

    /// <summary>
    /// Gets the number of writes waiting to go or to be answered.
    /// </summary>
    public int Unanswered => outbox.Sum(batch => batch.Writes.Count);

    /// <summary>
    /// Gets the seat of a teller whose telling on the player's track ended at a revision the game
    /// has not taken yet while something waits to be taken, the lowest of them; <see langword="null"/>
    /// for none. The player's story events wait for it, since the scene would play again before.
    /// </summary>
    public int? AwaitingSeat => Pending ? told.Where(pair => pair.Value > TakenRev).Select(pair => (int?)pair.Key).Order().FirstOrDefault() : null;

    /// <inheritdoc />
    bool ITellingLock.Locks => entered;

    /// <inheritdoc />
    bool ITellingLock.Answerable => connected;

    /// <inheritdoc />
    bool? ITellingLock.Granted => TellingGranted;

    /// <inheritdoc />
    int? ITellingLock.Holder => TellingHolder;

    /// <summary>
    /// Gets or sets whether a sync is under way, so another waits for its answer.
    /// </summary>
    private bool Syncing { get; set; }

    /// <summary>
    /// Starts the player's story in a Raid World on tracks, as the world opens, a save loads or a
    /// new game starts: what waited of the story before is dropped, the batches the save loaded
    /// last kept for this world wait in their place under a new session, and the relay places the
    /// player again with no level until the catch-up's look tells it.
    /// </summary>
    /// <remarks>
    /// The level of the save before must not reach the relay, whose gates would move a save loaded
    /// behind on by it.
    /// </remarks>
    /// <param name="startsAfresh">Whether the relay places the player anew by their story, as after a new game.</param>
    /// <param name="worldId">The world's id, which names the streams of its tracks.</param>
    public void Enter(bool startsAfresh, string worldId = "")
    {
        entered = true;
        fresh = startsAfresh;
        seed = null;
        NeedsSeed = false;
        Level = null;
        pendingState = null;
        pendingKeys.Clear();
        // The batches and runs of the story before belong to it: its save, if any, kept them for itself.
        foreach (Batch batch in outbox)
        {
            batch.Writes.ForEach(write => Release(write.Key));
        }

        if (outbox.Count > 0 || Held > 0)
        {
            host.Log($"story track: the story starts anew: dropped the {outbox.Count} batch(es) the relay had not answered and the {Held} write(s) of the runs still going of the story before");
        }

        outbox.Clear();
        ForgetHeld();
        ForgetView();
        session = newSession();
        nextSeq = 1;
        TakeRestored(startsAfresh, worldId);
        askedAgain.Clear();
        ForgetRuns();
        world = worldId;
        Synced = false;
        Syncing = false;
        SendSync();
    }

    /// <summary>
    /// Ends the player's story on tracks, as the world closed: everything is forgotten.
    /// </summary>
    public void Leave()
    {
        if (!entered)
        {
            return;
        }

        entered = false;
        Synced = false;
        Syncing = false;
        NeedsSeed = false;
        fresh = false;
        seed = null;
        Track = null;
        TrackRev = 0;
        TakenRev = 0;
        Part = string.Empty;
        Gate = null;
        World = null;
        pendingState = null;
        pendingKeys.Clear();
        outbox.Clear();
        ForgetHeld();
        relayAt = null;
        ownPending.Clear();
        tellings.Clear();
        told.Clear();
        toldCount.Clear();
        ForgetView();
        refusals.Clear();
        askedAgain.Clear();
        ownTelling = null;
        TellingGranted = null;
        TellingHolder = null;
        watching = null;
        watchedTelling = null;
        levelSent = null;
        lastOwnTelling = null;
        ForgetRuns();
        host.Log("story track: left the Raid World's story");
    }

    /// <summary>
    /// Takes whether the world room is open: on a new connection the relay hears nothing of the
    /// player before they sync again and ended their tellings with the old one, and the batches it
    /// may not have taken go again once they are synced.
    /// </summary>
    /// <param name="open">Whether the world room is open now.</param>
    public void Connection(bool open)
    {
        if (open == connected)
        {
            return;
        }

        connected = open;
        Synced = false;
        Syncing = false;
        foreach (Batch batch in outbox)
        {
            batch.Sent = false;
        }

        if (open)
        {
            tellings.Clear();
            TellingGranted = null;
            watchedTelling = null;
            SendSync();
        }
    }

    /// <summary>
    /// Asks the relay to place the player again, whose whole track the next lay writes over the
    /// player's story, such as the world's values a frozen fight of an earlier release held back.
    /// </summary>
    /// <param name="why">Why, for the log.</param>
    public void SyncAgain(string why)
    {
        host.Log($"story track: asked the relay for the whole track again: {why}");
        SendSync();
    }

    /// <summary>
    /// Hands the player's story the relay asked for, see <see cref="NeedsSeed"/>.
    /// </summary>
    /// <param name="keys">Each key the mapping keeps and each chest flag with its value.</param>
    public void Seed(IReadOnlyDictionary<string, string> keys)
    {
        seed = keys;
        NeedsSeed = false;
        SendSync();
    }

    /// <summary>
    /// Takes the player's level, which the relay hears whenever it changed once the player is placed,
    /// and every sync after.
    /// </summary>
    /// <param name="level">The level.</param>
    public void TakeLevel(StoryLevel level)
    {
        Level = level;
        if (Synced && connected && level != levelSent && Send(writer =>
            {
                writer.WriteString("t", "level");
                writer.WriteNumber("best", level.Best);
                WriteCap(writer, "cap", level.Cap);
            }))
        {
            levelSent = level;
        }
    }

    /// <summary>
    /// Takes the writes the scripts recorded in a frame: each is the player's own newest value of its
    /// key, so a value waiting for that key is dropped, and they go to the relay as one numbered batch,
    /// or more for more writes than one carries, or wait until the player is synced.
    /// </summary>
    /// <param name="writes">The writes, in order.</param>
    public void Write(IReadOnlyList<StoryWrite> writes)
    {
        List<StoryWrite> fitting = Own(writes);
        if (fitting.Count == 0 || !entered)
        {
            foreach (StoryWrite write in fitting)
            {
                Release(write.Key);
            }

            return;
        }

        Queue(fitting);
    }

    /// <summary>
    /// Takes the writes the relay can take as the player's own newest values: a value waiting for
    /// each key is dropped, and the key's value stays the player's until the relay answered it.
    /// </summary>
    /// <param name="writes">The writes, in order.</param>
    /// <returns>Those the relay can take.</returns>
    private List<StoryWrite> Own(IReadOnlyList<StoryWrite> writes)
    {
        var fitting = new List<StoryWrite>(writes.Count);
        foreach (StoryWrite write in writes)
        {
            if (!Fits(write))
            {
                host.Log($"story track: left out a write the relay cannot take: {Short(write.Key)} = {Short(write.Value)} from {Short(write.Site)}");
                continue;
            }

            fitting.Add(write);
            ownPending[write.Key] = ownPending.GetValueOrDefault(write.Key) + 1;
            Unpend(write.Key);
        }

        return fitting;
    }

    /// <summary>
    /// Puts writes the player owns already into the outbox as numbered batches, as many as
    /// <see cref="MaxWrites"/> needs, and sends them once the player is synced.
    /// </summary>
    /// <param name="writes">The writes, in order.</param>
    private void Queue(List<StoryWrite> writes)
    {
        for (int at = 0; at < writes.Count; at += MaxWrites)
        {
            outbox.Add(new Batch(new BatchId(session, nextSeq++), writes.GetRange(at, Math.Min(MaxWrites, writes.Count - at))));
        }

        SendQueued();
    }

    /// <summary>
    /// Writes the batches the relay has not answered as the save keeps them, each with the batch the
    /// relay must have taken last for it to go in: the one before it, and for the first the relay's
    /// last as the game knew it then, unless a loaded save kept it with its own. The writes of the
    /// runs still going come last as one batch, which goes once the save loads.
    /// </summary>
    /// <remarks>
    /// The relay's last batch is kept even with no batch waiting, so batches written after loading
    /// the save before the relay answered still name one.
    /// </remarks>
    /// <returns>{"version", "world", "at" (the relay's last batch, [session, seq] or nil), "batches" (each {"session", "seq", "base" ([session, seq] or nil), "writes" ([[key, value, site], ...]), "run" (a run's entry, see <see cref="ReplayEntry.Write"/>, or nil), "opener"})}; nil outside a world's story or with neither a batch waiting nor the relay's last batch known.</returns>
    public RubyValue SaveOutbox()
    {
        List<Batch> saving = [.. outbox];
        if (HeldBatch() is { } open)
        {
            saving.Add(open);
        }

        if (!entered || (saving.Count == 0 && relayAt is null))
        {
            return RubyNil.Value;
        }

        var batches = new RubyArray();
        for (int index = 0; index < saving.Count; index++)
        {
            Batch batch = saving[index];
            BatchId? at = index > 0 ? saving[index - 1].Id : batch.Saved ? batch.Base : relayAt;
            batches.Add(new RubyHash
            {
                { "session", batch.Id.Session },
                { "seq", batch.Id.Seq },
                { "base", RubyOf(at) },
                { "writes", new RubyArray(batch.Writes.Select(write => (RubyValue)new RubyArray { write.Key, write.Value, write.Site })) },
                { "run", batch.RunEntry?.Write() ?? (RubyValue)RubyNil.Value },
                { "opener", batch.Opener },
            });
        }

        if (saving.Count > 0)
        {
            host.Log($"story track: the save keeps {outbox.Count} batch(es) the relay has not answered{(saving.Count > outbox.Count ? " and the writes of the runs still going" : string.Empty)}");
        }

        return new RubyHash { { "version", OutboxVersion }, { "world", world }, { "at", RubyOf(relayAt) }, { "batches", batches } };
    }

    /// <summary>
    /// Takes the batches a loaded save kept, see <see cref="SaveOutbox"/>, which the story's next
    /// start sends again; a save without any, or one whose batches do not read, brings none.
    /// </summary>
    /// <param name="saved">The batches as the save keeps them, nil for none.</param>
    public void RestoreOutbox(RubyValue saved)
    {
        ArgumentNullException.ThrowIfNull(saved);
        restoring = null;
        if (saved.IsNil)
        {
            return;
        }

        try
        {
            RubyHash outboxSaved = saved.AsHash();
            if (outboxSaved["version"] is not RubyInteger version || version.AsLong() != OutboxVersion)
            {
                host.Log("story track: the save's batches are of another version, so none goes again");
                return;
            }

            var batches = new List<Batch>();
            foreach (RubyValue value in outboxSaved["batches"].AsArray())
            {
                RubyHash fields = value.AsHash();
                List<StoryWrite> writes = [.. fields["writes"].AsArray().Select(write => write.AsArray()).Select(write => new StoryWrite(write[0].AsText(), write[1].AsText(), write[2].AsText()))];
                ReplayEntry? run = fields["run"].IsNil ? null : ReplayEntry.Read(fields["run"]);
                batches.Add(new Batch(new BatchId(fields["session"].AsText(), fields["seq"].AsLong()), writes, run, fields["opener"].IsNil ? null : fields["opener"].AsText()) { Saved = true, Base = IdOf(fields["base"]) });
            }

            restoring = new SavedOutbox(outboxSaved["world"].AsText(), batches, IdOf(outboxSaved["at"]));
        }
        catch (RubyValueException ex)
        {
            host.Log($"story track: the save's batches do not read, so none goes again: {ex.Message}");
        }
    }

    /// <summary>
    /// Asks the relay again for the values the player kept over its lower ones as a take was laid
    /// (<see cref="LaidTake.Requests"/>), each value of a key once: the relay's answer to it is final.
    /// </summary>
    /// <param name="kept">The values kept.</param>
    /// <returns>Those asked now, without the ones asked before.</returns>
    public IReadOnlyList<StoryWrite> AskAgain(IReadOnlyList<StoryWrite> kept)
    {
        ArgumentNullException.ThrowIfNull(kept);
        StoryWrite[] asking = [.. kept.Where(write => askedAgain.GetValueOrDefault(write.Key) != write.Value)];
        foreach (StoryWrite write in asking)
        {
            askedAgain[write.Key] = write.Value;
        }

        if (asking.Length > 0)
        {
            Write(asking);
        }

        return asking;
    }

    /// <summary>
    /// Takes the player's telling: a new one, the same going on on another map, or its end.
    /// </summary>
    /// <param name="site">The site that started it, <see langword="null"/> once it ended.</param>
    /// <param name="map">The map it is told on.</param>
    public void Tell(string? site, int map)
    {
        if (site is null)
        {
            if (ownTelling is { } ending)
            {
                ownTelling = null;
                lastOwnTelling = ending.Id;
                TellingGranted = null;
                TellingHolder = null;
                if (Synced && connected)
                {
                    Send(writer =>
                    {
                        writer.WriteString("t", "told");
                        writer.WriteString("telling", ending.Id);
                    });
                }
            }

            return;
        }

        if (ownTelling is { } going && going.Map == map)
        {
            return;
        }

        ownTelling = (ownTelling?.Id ?? newTelling(), map, site);
        TellingGranted = null;
        TellingHolder = null;
        SendTell();
    }

    /// <inheritdoc />
    void ITellingLock.Request(string site, int map) => Tell(site, map);

    /// <inheritdoc />
    void ITellingLock.Release() => Tell(null, 0);

    /// <summary>
    /// Takes whose telling the player watches, which the relay keeps the player beside the teller by
    /// when the telling moves the world out of a part.
    /// </summary>
    /// <param name="seat">The teller's seat, <see langword="null"/> for none.</param>
    public void Watch(int? seat)
    {
        watching = seat;
        if (seat is null)
        {
            watchedTelling = null;
            return;
        }

        SendWatch();
    }

    /// <summary>
    /// Takes what waits to be written into the game's story, see <see cref="StoryTake"/>.
    /// </summary>
    /// <returns>The take, <see langword="null"/> while nothing waits.</returns>
    public StoryTake? Take()
    {
        if (!Pending)
        {
            return null;
        }

        TrackState? state = pendingState;
        if (state is not null)
        {
            var held = new HashSet<string>(state.Held, StringComparer.Ordinal);
            held.UnionWith(ownPending.Keys);
            state = state with { Held = held };
        }

        var take = new StoryTake(state, [.. pendingKeys.Where(pair => !ownPending.ContainsKey(pair.Key))], TrackRev);
        ViewLaid(state is not null, take.Keys);
        pendingState = null;
        pendingKeys.Clear();
        TakenRev = TrackRev;
        return take;
    }

    /// <summary>
    /// Takes the requests the relay did not keep as written since the last time.
    /// </summary>
    /// <returns>The refusals, oldest first.</returns>
    public IReadOnlyList<StoryRefusal> TakeRefusals()
    {
        StoryRefusal[] taken = [.. refusals];
        refusals.Clear();
        return taken;
    }

    /// <summary>
    /// Takes a frame of the relay.
    /// </summary>
    /// <param name="json">The frame's JSON object, without <c>track </c>.</param>
    public void Receive(string json)
    {
        if (!entered)
        {
            return;
        }

        JsonDocument document;
        try
        {
            document = JsonDocument.Parse(json);
        }
        catch (JsonException)
        {
            host.Log($"story track: dropped a frame that is no JSON: {Short(json)}");
            return;
        }

        using (document)
        {
            JsonElement frame = document.RootElement;
            if (frame.ValueKind != JsonValueKind.Object)
            {
                return;
            }

            switch (Text(frame, "t"))
            {
                case "state": TakeState(frame); break;
                case "push": TakePush(frame); break;
                case "answer": TakeAnswer(frame); break;
                case "need": TakeNeed(frame); break;
                case "telling": TakeTelling(frame); break;
                case "told": TakeTold(frame); break;
                case "tell": TakeTellAnswer(frame); break;
                case "runs": TakeRuns(frame); break;
                case "run": TakeRun(frame); break;
                case "mapping": MappingRev = Math.Max(MappingRev, Number(frame, "rev")); host.Log($"story track: the story mapping is at revision {MappingRev} now"); break;
                case "watch": host.Log($"story track: watching seat {Number(frame, "teller")}'s telling: {Flag(frame, "watching")}"); break;
                case "error":
                    // A refused sync is answered by this alone, so the next one may go.
                    Syncing = false;
                    host.Log($"story track: the relay refused a frame ({Text(frame, "code")}): {Text(frame, "error")}");
                    break;
                default: host.Log($"story track: dropped a frame of a kind this version does not know: {Short(Text(frame, "t"))}"); break;
            }
        }
    }

    /// <summary>
    /// Reports whether a write fits what the relay takes, so one write never makes it refuse a batch.
    /// </summary>
    /// <param name="write">The write.</param>
    /// <returns>Whether it does.</returns>
    internal static bool Fits(StoryWrite write)
    {
        if (!StoryKey.TryParse(write.Key, out StoryKey key) || !SitePattern().IsMatch(write.Site))
        {
            return false;
        }

        return key.Kind switch
        {
            StoryKeyKind.Variable => write.Value.Length <= MaxValueLength && ValuePattern().IsMatch(write.Value),
            StoryKeyKind.Freeze => write.Value.Length <= MaxFreezeLength && FreezePattern().IsMatch(write.Value),
            _ => write.Value is "1" or "0",
        };
    }

    /// <summary>
    /// The value of a variable as the relay keeps it (story.js <c>VALUE</c>).
    /// </summary>
    /// <returns>The pattern.</returns>
    [GeneratedRegex(@"^(n-?\d+|f-?\d+(\.\d+)?(e[-+]?\d+)?|s[A-Za-z0-9+/=]*|T|F)$", RegexOptions.CultureInvariant)]
    private static partial Regex ValuePattern();

    /// <summary>
    /// A frozen fight as the relay keeps it (story.js <c>FREEZE</c>).
    /// </summary>
    /// <returns>The pattern.</returns>
    [GeneratedRegex(@"^(0|[A-Za-z0-9_$!%:,.|~-]+)$", RegexOptions.CultureInvariant)]
    private static partial Regex FreezePattern();

    /// <summary>
    /// Where a write comes from (story_tracks.js <c>SITE</c>).
    /// </summary>
    /// <returns>The pattern.</returns>
    [GeneratedRegex(@"^(?:map:[1-9]\d{0,3}:[1-9]\d{0,4}:[1-9]\d{0,2}|ce:[1-9]\d{0,3}|game(?::[a-z_]{1,24})?)$", RegexOptions.CultureInvariant)]
    private static partial Regex SitePattern();

    /// <summary>
    /// Asks the relay to place the player, with the seed the scripts handed and the level.
    /// </summary>
    private void SendSync()
    {
        if (!entered || !connected || Syncing)
        {
            return;
        }

        IReadOnlyDictionary<string, string>? keys = seed;
        bool placed = Send(writer =>
        {
            writer.WriteString("t", "sync");
            if (Level is { } level)
            {
                writer.WriteStartObject("level");
                writer.WriteNumber("best", level.Best);
                WriteCap(writer, "cap", level.Cap);
                writer.WriteEndObject();
            }

            if (fresh)
            {
                writer.WriteBoolean("fresh", true);
            }

            WriteCursors(writer);
            if (keys is not null)
            {
                writer.WriteStartObject("seed");
                foreach (KeyValuePair<string, string> pair in keys)
                {
                    writer.WriteString(pair.Key, pair.Value);
                }

                writer.WriteEndObject();
            }
        });
        if (placed)
        {
            Syncing = true;
            levelSent = Level;
            host.Log($"story track: asked the relay to place the player{(fresh ? " anew" : string.Empty)}{(keys is null ? string.Empty : $" by their story of {keys.Count} key(s)")}");
        }
    }

    /// <summary>
    /// Takes the batches the save loaded last kept for this world in place of the story's own, as
    /// the player's own requests, and the relay's last batch it knew while the game has heard none,
    /// unless the story starts afresh.
    /// </summary>
    /// <param name="startsAfresh">Whether the story starts afresh, as a new game.</param>
    /// <param name="worldId">The world's id.</param>
    private void TakeRestored(bool startsAfresh, string worldId)
    {
        SavedOutbox? saved = restoring;
        restoring = null;
        if (saved is null)
        {
            return;
        }

        if (startsAfresh || saved.World != worldId)
        {
            if (saved.Batches.Count > 0)
            {
                host.Log($"story track: dropped the {saved.Batches.Count} batch(es) the save kept, as {(startsAfresh ? "the story starts afresh" : $"they belong to world {Short(saved.World)}")}");
            }

            return;
        }

        relayAt ??= saved.At;
        foreach (Batch batch in saved.Batches)
        {
            batch.Writes.ForEach(write => ownPending[write.Key] = ownPending.GetValueOrDefault(write.Key) + 1);
            outbox.Add(batch);
        }

        if (saved.Batches.Count > 0)
        {
            host.Log($"story track: the save kept {saved.Batches.Count} batch(es) the relay had not answered, which go again first");
        }
    }

    /// <summary>
    /// Sends the batches not sent over this connection in their order, once the player is synced.
    /// </summary>
    private void SendQueued()
    {
        if (!Synced || !connected || Track is null)
        {
            return;
        }

        foreach (Batch batch in outbox.Where(batch => !batch.Sent).ToList())
        {
            if (!SendBatch(batch))
            {
                return;
            }
        }
    }

    /// <summary>
    /// Sends one batch on the player's track: its writes, or a run's entry; a run the relay could not
    /// keep is dropped.
    /// </summary>
    /// <param name="batch">The batch.</param>
    /// <returns>Whether it went out, or was dropped.</returns>
    private bool SendBatch(Batch batch)
    {
        string? run = batch.RunEntry is { } entry ? RunJson(entry, batch.Opener, Track!) : null;
        if (batch.Writes.Count == 0 && run is null)
        {
            outbox.Remove(batch);
            return true;
        }

        return batch.Sent = Send(writer =>
        {
            writer.WriteString("t", "write");
            writer.WriteString("session", batch.Id.Session);
            writer.WriteNumber("seq", batch.Id.Seq);
            writer.WriteString("track", Track);
            if (batch.Saved)
            {
                writer.WriteBoolean("saved", true);
                if (batch.Base is { } at)
                {
                    writer.WriteStartObject("base");
                    writer.WriteString("session", at.Session);
                    writer.WriteNumber("seq", at.Seq);
                    writer.WriteEndObject();
                }
                else
                {
                    writer.WriteNull("base");
                }
            }

            writer.WriteStartArray("writes");
            foreach (StoryWrite write in batch.Writes)
            {
                writer.WriteStartArray();
                writer.WriteStringValue(write.Key);
                writer.WriteStringValue(write.Value);
                writer.WriteStringValue(write.Site);
                writer.WriteEndArray();
            }

            writer.WriteEndArray();
            if (run is not null)
            {
                writer.WritePropertyName("run");
                writer.WriteRawValue(run);
            }
        });
    }

    /// <summary>
    /// Tells the relay the player's telling.
    /// </summary>
    private void SendTell()
    {
        if (ownTelling is not { } telling || !Synced || !connected)
        {
            return;
        }

        Send(writer =>
        {
            writer.WriteString("t", "tell");
            writer.WriteString("telling", telling.Id);
            writer.WriteNumber("map", telling.Map);
            writer.WriteString("event", telling.Site);
        });
    }

    /// <summary>
    /// Tells the relay whose telling the player watches, once the relay told of it.
    /// </summary>
    private void SendWatch()
    {
        if (watching is not { } seat || !Synced || !connected || !tellings.TryGetValue(seat, out StoryTelling? telling) || telling.Telling == watchedTelling)
        {
            return;
        }

        if (Send(writer =>
        {
            writer.WriteString("t", "watch");
            writer.WriteNumber("teller", seat);
            writer.WriteString("telling", telling.Telling);
        }))
        {
            watchedTelling = telling.Telling;
        }
    }

    /// <summary>
    /// Reads the world's story where its log starts: the track's keys with those the state names as
    /// differing there.
    /// </summary>
    /// <param name="keys">The track's keys.</param>
    /// <param name="frame">The state.</param>
    /// <returns>Every key with its value where the log starts.</returns>
    private static Dictionary<string, string> LogOf(IReadOnlyDictionary<string, string> keys, JsonElement frame)
    {
        var log = new Dictionary<string, string>(keys, StringComparer.Ordinal);
        foreach ((string key, string value) in Pairs(frame, "log"))
        {
            log[key] = value;
        }

        return log;
    }

    /// <summary>
    /// Takes a whole track: the player stands on it now, every value waiting before is older, the
    /// relay names the last batch it took, and the batches not answered go again in their order.
    /// </summary>
    /// <param name="frame">The state.</param>
    private void TakeState(JsonElement frame)
    {
        string track = Text(frame, "track");
        var keys = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach ((string key, string value) in Pairs(frame, "keys"))
        {
            keys[key] = value;
        }

        var chests = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach ((string key, string value) in Pairs(frame, "chests"))
        {
            chests[key] = value;
        }

        StoryMove? move = frame.TryGetProperty("move", out JsonElement moved) && moved.ValueKind == JsonValueKind.Object
            ? new StoryMove(Text(moved, "from"), Text(moved, "to"), OptionalInt(moved, "gate"), Text(moved, "by"))
            : null;
        string why = Text(frame, "why");
        int? gate = OptionalInt(frame, "gate");
        pendingState = new TrackState(why, track, Text(frame, "part"), gate, move, keys, chests, new HashSet<string>(ownPending.Keys, StringComparer.Ordinal))
        {
            Log = frame.TryGetProperty("log", out JsonElement log) && log.ValueKind == JsonValueKind.Object ? LogOf(keys, frame) : null,
            DroppedHolds = frame.TryGetProperty("dropped_holds", out JsonElement held) && held.ValueKind == JsonValueKind.Array
                ? [.. held.EnumerateArray().Where(name => name.ValueKind == JsonValueKind.String).Select(name => name.GetString()!)]
                : [],
        };
        pendingKeys.Clear();
        Synced = true;
        Syncing = false;
        NeedsSeed = false;
        fresh = false;
        seed = null;
        Track = track;
        TrackRev = Number(frame, "rev");
        Part = Text(frame, "part");
        Gate = gate;
        MappingRev = Math.Max(MappingRev, Number(frame, "mapping"));
        relayAt = new BatchId(Text(frame, "session"), Number(frame, "seq"));
        if (frame.TryGetProperty("world", out JsonElement world))
        {
            World = SummaryOf(world);
        }

        tellings.Clear();
        if (frame.TryGetProperty("tellings", out JsonElement list) && list.ValueKind == JsonValueKind.Array)
        {
            foreach (JsonElement telling in list.EnumerateArray())
            {
                TakeTelling(telling);
            }
        }

        host.Log($"story track: the relay placed the player on track {track} ({why}) at revision {TrackRev}, part {Part}{(gate is { } level ? $", gate {level}" : string.Empty)}, {keys.Count} key(s){(move is null ? string.Empty : $", moved from {move.From} to {move.To} by {move.By}")}");
        TakeRunsState(track, Number(frame, "cursor"), Number(frame, "last"));
        Resend();
    }

    /// <summary>
    /// Sends the batches the relay may not have taken again in their order, then the player's
    /// telling and what they watch, as after a new sync.
    /// </summary>
    private void Resend()
    {
        SendQueued();
        SendTell();
        watchedTelling = null;
        SendWatch();
    }

    /// <summary>
    /// Takes a revision of a track: on the player's own track the next one after the one known, a gap
    /// asking for the whole track again; of the world's track while the player is behind, the keys the
    /// whole world keeps.
    /// </summary>
    /// <param name="frame">The push.</param>
    private void TakePush(JsonElement frame)
    {
        if (!Synced)
        {
            return;
        }

        string track = Text(frame, "track");
        long rev = Number(frame, "rev");
        if (frame.TryGetProperty("world", out JsonElement world))
        {
            World = SummaryOf(world);
        }

        if (track == Track)
        {
            long prev = Number(frame, "prev");
            if (prev != TrackRev)
            {
                host.Log($"story track: missed revisions of track {track} (knows {TrackRev}, the push follows {prev}): asking for the whole track");
                SendSync();
                return;
            }

            TrackRev = rev;
        }
        else if (track != WorldTrack)
        {
            return;
        }

        if (World is { } summary && track == WorldTrack && rev > summary.Rev)
        {
            World = summary with { Rev = rev };
        }

        foreach ((string key, string value) in Pairs(frame, "keys"))
        {
            Pend(key, value);
        }
    }

    /// <summary>
    /// Takes the answer to a batch: its keys are the player's to change again, and each request the
    /// relay did not keep as written brings the relay's value; a batch it did not take at all goes
    /// again after a sync, or is dropped, one a loaded save kept that the player's story went past
    /// too.
    /// </summary>
    /// <param name="frame">The answer.</param>
    private void TakeAnswer(JsonElement frame)
    {
        var id = new BatchId(Text(frame, "session"), Number(frame, "seq"));
        int at = outbox.FindIndex(batch => batch.Id == id);
        if (at < 0)
        {
            return;
        }

        Batch batch = outbox[at];
        List<StoryWrite> writes = batch.Writes;
        string code = Text(frame, "code");
        MappingRev = Math.Max(MappingRev, Number(frame, "mapping"));
        if (BatchCodes.Contains(code))
        {
            if (code == "sync")
            {
                // The batch goes again once the relay placed the player.
                batch.Sent = false;
                Synced = false;
                SendSync();
                return;
            }

            outbox.RemoveAt(at);
            foreach (StoryWrite write in writes)
            {
                Release(write.Key);
            }

            host.Log($"story track: the relay did not take batch {id.Seq} of session {id.Session}{(batch.Saved ? " the save kept" : string.Empty)}, {writes.Count} write(s){(batch.RunEntry is { } refused ? $" and the run {refused.Id}" : string.Empty)} ({code}){(code == "bad" ? $": {Text(frame, "error")}" : string.Empty)}");
            if (batch.RunEntry is { } lost)
            {
                host.Log($"story track: the run {lost.Id} of {lost.Site} reaches no other player: the relay refused it ({code}), and the writes it took before stay on the track that took them");
            }

            if (code != "bad")
            {
                // A batch taken before or on a track the player left: the whole track tells how it stands.
                SendSync();
            }

            return;
        }

        outbox.RemoveAt(at);
        relayAt = id;
        foreach (StoryWrite write in writes)
        {
            Release(write.Key);
        }

        if (batch.Saved)
        {
            host.Log($"story track: the relay took batch {id.Seq} of session {id.Session} the save kept");
        }

        if (frame.TryGetProperty("run", out JsonElement run) && run.ValueKind == JsonValueKind.Object)
        {
            host.Log(run.TryGetProperty("n", out JsonElement kept) && kept.ValueKind == JsonValueKind.Number
                ? $"story track: track {Track} keeps the run {Text(run, "id")} as entry {kept.GetInt64()}"
                : $"story track: the run {Text(run, "id")} changed nothing of track {Track}, so nobody else gets it");
        }

        if (!frame.TryGetProperty("keys", out JsonElement keys) || keys.ValueKind != JsonValueKind.Object)
        {
            return;
        }

        foreach (JsonProperty refused in keys.EnumerateObject())
        {
            string? value = refused.Value.TryGetProperty("value", out JsonElement kept) && kept.ValueKind == JsonValueKind.String ? kept.GetString() : null;
            string why = Text(refused.Value, "code");
            refusals.Add(new StoryRefusal(refused.Name, why, value));
            if (value is not null)
            {
                Pend(refused.Name, value);
            }
        }
    }

    /// <summary>
    /// Takes the relay's word that it needs the player's story to place them.
    /// </summary>
    /// <param name="frame">The frame.</param>
    private void TakeNeed(JsonElement frame)
    {
        if (Text(frame, "what") != "seed")
        {
            return;
        }

        NeedsSeed = true;
        Syncing = false;
        host.Log("story track: the relay needs the player's story to place them");
    }

    /// <summary>
    /// Takes a telling another game started on the player's track, or one the state lists.
    /// </summary>
    /// <param name="frame">The telling.</param>
    private void TakeTelling(JsonElement frame)
    {
        int seat = (int)Number(frame, "teller");
        tellings[seat] = new StoryTelling(Text(frame, "telling"), seat, (int)Number(frame, "map"), Text(frame, "event"));
        if (watching == seat)
        {
            SendWatch();
        }
    }

    /// <summary>
    /// Takes a telling that ended, with the revision of the track it ended at; the player's own
    /// telling's end asks nothing of the game, whose story holds its writes already.
    /// </summary>
    /// <param name="frame">The frame.</param>
    private void TakeTold(JsonElement frame)
    {
        if (Text(frame, "telling") == lastOwnTelling)
        {
            return;
        }

        int seat = (int)Number(frame, "teller");
        if (tellings.TryGetValue(seat, out StoryTelling? telling) && telling.Telling == Text(frame, "telling"))
        {
            tellings.Remove(seat);
        }

        told[seat] = Number(frame, "rev");
        toldCount[seat] = toldCount.GetValueOrDefault(seat) + 1;
        if (watching == seat)
        {
            watchedTelling = null;
        }
    }

    /// <summary>
    /// Takes the relay's answer to the player's telling.
    /// </summary>
    /// <param name="frame">The answer.</param>
    private void TakeTellAnswer(JsonElement frame)
    {
        if (ownTelling is not { } telling || Text(frame, "telling") != telling.Id)
        {
            return;
        }

        TellingGranted = Flag(frame, "granted");
        TellingHolder = TellingGranted == true ? null : OptionalInt(frame, "teller");
        host.Log(TellingGranted == true
            ? $"story track: the player tells the story on map {telling.Map}"
            : $"story track: the relay refused the player's telling on map {telling.Map} ({Text(frame, "code")}){(TellingHolder is { } seat ? $": seat {seat} tells there" : string.Empty)}");
    }

    /// <summary>
    /// Keeps a value the relay handed for a key, unless the player's own request for it waits.
    /// </summary>
    /// <param name="key">The key.</param>
    /// <param name="value">The value.</param>
    private void Pend(string key, string value)
    {
        if (ownPending.ContainsKey(key))
        {
            return;
        }

        Unpend(key);
        pendingKeys.Add(new KeyValuePair<string, string>(key, value));
    }

    /// <summary>
    /// Drops a value waiting for a key.
    /// </summary>
    /// <param name="key">The key.</param>
    private void Unpend(string key)
    {
        int at = pendingKeys.FindIndex(pair => pair.Key == key);
        if (at >= 0)
        {
            pendingKeys.RemoveAt(at);
        }
    }

    /// <summary>
    /// Counts one request for a key as answered.
    /// </summary>
    /// <param name="key">The key.</param>
    private void Release(string key)
    {
        if (ownPending.TryGetValue(key, out int count))
        {
            if (count <= 1)
            {
                ownPending.Remove(key);
            }
            else
            {
                ownPending[key] = count - 1;
            }
        }
    }

    /// <summary>
    /// Writes a frame and sends it.
    /// </summary>
    /// <param name="write">Writes the frame's fields.</param>
    /// <returns>Whether it went out.</returns>
    private bool Send(Action<Utf8JsonWriter> write)
    {
        var buffer = new ArrayBufferWriter<byte>();
        using (var writer = new Utf8JsonWriter(buffer))
        {
            writer.WriteStartObject();
            write(writer);
            writer.WriteEndObject();
        }

        return host.Send(Encoding.UTF8.GetString(buffer.WrittenSpan));
    }

    /// <summary>
    /// Writes a cap, null without one.
    /// </summary>
    /// <param name="writer">The writer.</param>
    /// <param name="name">The field.</param>
    /// <param name="cap">The cap.</param>
    private static void WriteCap(Utf8JsonWriter writer, string name, int? cap)
    {
        if (cap is { } value)
        {
            writer.WriteNumber(name, value);
        }
        else
        {
            writer.WriteNull(name);
        }
    }

    /// <summary>
    /// Reads the world's summary.
    /// </summary>
    /// <param name="world">The summary.</param>
    /// <returns>It, read.</returns>
    private static WorldSummary SummaryOf(JsonElement world) =>
        new(Number(world, "rev"), Text(world, "part"), Text(world, "route") is { Length: > 0 } route ? route : "none", Texts(world, "done"), Texts(world, "open"), Texts(world, "checkpoints"), Numbers(world, "start"));

    /// <summary>
    /// Reads an object of texts.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <param name="name">The field.</param>
    /// <returns>Each key and text value, in order.</returns>
    private static IEnumerable<(string Key, string Value)> Pairs(JsonElement frame, string name)
    {
        if (!frame.TryGetProperty(name, out JsonElement found) || found.ValueKind != JsonValueKind.Object)
        {
            yield break;
        }

        foreach (JsonProperty pair in found.EnumerateObject())
        {
            if (pair.Value.ValueKind == JsonValueKind.String)
            {
                yield return (pair.Name, pair.Value.GetString() ?? string.Empty);
            }
        }
    }

    /// <summary>
    /// Reads a list of texts.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <param name="name">The field.</param>
    /// <returns>The texts.</returns>
    private static string[] Texts(JsonElement frame, string name) =>
        frame.TryGetProperty(name, out JsonElement found) && found.ValueKind == JsonValueKind.Array
            ? [.. found.EnumerateArray().Where(item => item.ValueKind == JsonValueKind.String).Select(item => item.GetString() ?? string.Empty)]
            : [];

    /// <summary>
    /// Reads a list of whole numbers.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <param name="name">The field.</param>
    /// <returns>The numbers, <see langword="null"/> for none.</returns>
    private static long[]? Numbers(JsonElement frame, string name) =>
        frame.TryGetProperty(name, out JsonElement found) && found.ValueKind == JsonValueKind.Array
            ? [.. found.EnumerateArray().Select(item => item.ValueKind == JsonValueKind.Number && item.TryGetInt64(out long number) ? number : 0)]
            : null;

    /// <summary>
    /// Reads a field as text.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <param name="name">The field.</param>
    /// <returns>The text, empty for none.</returns>
    private static string Text(JsonElement frame, string name) =>
        frame.TryGetProperty(name, out JsonElement value) && value.ValueKind == JsonValueKind.String ? value.GetString() ?? string.Empty : string.Empty;

    /// <summary>
    /// Reads a field as a whole number.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <param name="name">The field.</param>
    /// <returns>The number, 0 for none.</returns>
    private static long Number(JsonElement frame, string name) =>
        frame.TryGetProperty(name, out JsonElement value) && value.ValueKind == JsonValueKind.Number && value.TryGetInt64(out long number) ? number : 0;

    /// <summary>
    /// Reads a field as a whole number that may be null.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <param name="name">The field.</param>
    /// <returns>The number, <see langword="null"/> for none.</returns>
    private static int? OptionalInt(JsonElement frame, string name) =>
        frame.TryGetProperty(name, out JsonElement value) && value.ValueKind == JsonValueKind.Number && value.TryGetInt32(out int number) ? number : null;

    /// <summary>
    /// Reads a field as a flag.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <param name="name">The field.</param>
    /// <returns>Whether it is true.</returns>
    private static bool Flag(JsonElement frame, string name) => frame.TryGetProperty(name, out JsonElement value) && value.ValueKind == JsonValueKind.True;

    /// <summary>
    /// A batch the relay has not answered yet: writes, or a run's entry.
    /// </summary>
    /// <param name="id">Its session and number.</param>
    /// <param name="writes">Its writes, none for a run's.</param>
    /// <param name="runEntry">The run's entry, <see langword="null"/> for writes.</param>
    /// <param name="opener">The player's name, which the run's receivers' notice names.</param>
    private sealed class Batch(BatchId id, List<StoryWrite> writes, ReplayEntry? runEntry = null, string? opener = null)
    {
        /// <summary>
        /// Gets its session and number.
        /// </summary>
        public BatchId Id { get; } = id;

        /// <summary>
        /// Gets its writes.
        /// </summary>
        public List<StoryWrite> Writes { get; } = writes;

        /// <summary>
        /// Gets the run's entry, <see langword="null"/> for writes.
        /// </summary>
        public ReplayEntry? RunEntry { get; } = runEntry;

        /// <summary>
        /// Gets the player's name, which the run's receivers' notice names.
        /// </summary>
        public string? Opener { get; } = opener;

        /// <summary>
        /// Gets a value indicating whether a loaded save kept it.
        /// </summary>
        public bool Saved { get; init; }

        /// <summary>
        /// Gets the batch the relay must have taken last for it to go in, as the save that kept it
        /// named it; <see langword="null"/> for none known, which the relay refuses.
        /// </summary>
        public BatchId? Base { get; init; }

        /// <summary>
        /// Gets or sets whether it went out over the connection open now.
        /// </summary>
        public bool Sent { get; set; }
    }

    /// <summary>
    /// A batch's session and number.
    /// </summary>
    /// <param name="Session">The session.</param>
    /// <param name="Seq">The number in it.</param>
    private sealed record BatchId(string Session, long Seq);

    /// <summary>
    /// The batches a loaded save kept.
    /// </summary>
    /// <param name="World">The world they belong to.</param>
    /// <param name="Batches">The batches, oldest first.</param>
    /// <param name="At">The relay's last batch as the save knew it, <see langword="null"/> for none.</param>
    private sealed record SavedOutbox(string World, List<Batch> Batches, BatchId? At);

    /// <summary>
    /// Reads a batch's id as the save keeps it.
    /// </summary>
    /// <param name="saved">[session, seq] or nil.</param>
    /// <returns>The id, <see langword="null"/> for nil.</returns>
    private static BatchId? IdOf(RubyValue saved) => saved is RubyArray { Count: 2 } id ? new BatchId(id[0].AsText(), id[1].AsLong()) : null;

    /// <summary>
    /// Writes a batch's id as the save keeps it.
    /// </summary>
    /// <param name="id">The id, <see langword="null"/> for none.</param>
    /// <returns>[session, seq] or nil.</returns>
    private static RubyValue RubyOf(BatchId? id) => id is { } known ? new RubyArray { known.Session, known.Seq } : RubyNil.Value;

    /// <summary>
    /// Cuts a text for the log.
    /// </summary>
    /// <param name="text">The text.</param>
    /// <returns>At most 60 characters of it.</returns>
    private static string Short(string text) => text.Length <= 60 ? text : string.Concat(text.AsSpan(0, 60), "...");
}
