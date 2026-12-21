//----------------------------------------------------------------
//  StoryTopics.Replay.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Replayed the player's own side's page of a reward event whose pages differ by side in place of the run's
//                            - Told what the runs the player caught up with gave in one notice once no run is due any more
//                            - Handed a Classic run at a place the game's reward table lists that changed no shared key to its story's stream
//                            - Named the reward sites to the scripts with the scopes
//                            - Logged the step of a run of the player's own that answered a choice on the way to a recruit's join without changing a shared key
//                            - Named what a replay leaves out from the channel tables, the one list of them
//                            - Repaired the collab's temporary party and the split party of a save in a world alone
//                            - Dropped the topic of the party chests a member behind played for a key item, which nothing asks for any more
//      Paulinchen  2026-12-20: Ended in the save repair the split party a save holds off the maps it plays on, waiting while the player stands on one
//                            - Answered the choices of a derived run toward the command a catch-up names, as a missed companion's recruit toward the join
//                            - Released in the save repair the collab's temporary party a save holds past the collab's end
//      Paulinchen  2026-12-15: Told the scripts once a run waits to be taken instead of being asked every frame
//      Paulinchen  2026-11-18: Gave up at once a run that stops or waits with nothing of the player's own that can change, logged the waits of an older save judged again, and answered the count of runs given up with the run due
//      Paulinchen  2026-11-14: Told the catch-up whether a run its look names was derived already, so a look whose runs all wait hands out none
//                            - Noted a key item a run gave as held by the event that gave it and none a run used up, so a silent run of the history still gives a later gift
//                            - Answered the choices of a derived run of a page by the branch that turns on the self switches closing it, so a Makina given by level asks the player nothing
//                            - Noted the key items a run of the player's own or a replay gave or used up as held, and played no silent run of the history that would give one back
//                            - Gave up a silent run of the history's key items at its first failure
//      Paulinchen  2026-11-13: Derived the silent run of each key item of the history apart, so a run given up for one item of an event holds back none of its others
//                            - Carried the found items a run of the player's own gave or used up in its entry, which name its gift on the relay
//                            - Dropped from the bag check a key item a run of the player's own used up, also one handed to no stream
//                            - Kept the id of the entry a run of the player's own makes with its step, so it comes back as done in any stream
//                            - Handed a key item bought in a shop to every player as a battle's drops are
//                            - Played the silent runs of the history's key items on their own page, one every six frames, given up after three failures
//                            - Named the key items a replay handed back keeps alone with the change it keeps of each
//                            - Handed back at quiet moments the run that gave a key item the bag lacks, for a replay that gives back only what is missing, counted as a repair and given up after three tries
//                            - Gave up at once a run whose replay could not start, logging why
//                            - Handed the story's batches the loaded save kept to the track, and answered them for the save
//                            - Answered at each replay's end how many runs were given up since the game started
//                            - Told how the runs handed to the player stand: how many wait, the oldest wait, how many were given up and repaired
//                            - Logged that the catch-up gives the rewards and companion joins of a run of the world's log given up
//                            - Answered the one run due now from the save's log in place of a run the scripts held, past the runs that cannot be decided yet, and kept a replayed run until its replay ended
//                            - Logged once why a run the player's game cannot decide yet waits, with the values it still lacks
//      Paulinchen  2026-11-12: Picked a replay's page without asking for an item the player holds
//                            - Counted every failed replay, by a script error too, not only one that ran out of time
//                            - Counted a replay that ran out of time and left its run waiting for good after the third
//      Paulinchen  2026-11-11: Found the choices of a run by their code and number, without the shapes of the player's lists
//                            - Named the inputs of an earlier release's entry anew as it is taken, and handed the whole record along
//      Paulinchen  2026-11-10: Derived no entry of a page whose entry waits in the log already
//      Paulinchen  2026-11-09: Dropped the steps the save passed before writing its log
//                            - Logged no step of a Raid World run whose page no player hands over
//                            - Named the player's own drops in a Raid World by their track's stream, so a save drops them once passed
//      Paulinchen  2026-11-08: Moved to the MGQOnline.Multiplayer namespace
//      Paulinchen  2026-11-06: Never asked the player the answers of a run that gave or used up a found item, which reaches every player
//      Paulinchen  2026-11-05: Took and handed the keys, values, sites and things a replay reads as plain values, see StoryPlain
//                            - Digested what the player holds from the things the scripts hand over
//                            - Never handed over the Medal King's run, whose gift is its one path
//                            - Handed over every run that gave or used up a found item, a personal talk too, but a Makina in a Raid World, which comes by level
//                            - Played a chest the way its own letter shut it and never asked the player a derived entry's answers
//                            - Handed over the found items of a battle's drops as the found items of a run, and gave them to each receiver
//      Paulinchen  2026-11-01: Found the choices of a replay in the events database by their places among the kept commands of the player's lists
//                            - Never handed over nor replayed a run where the player takes a side along
//      Paulinchen  2026-10-31: Read a Classic party's scopes from the reviewed list alone
//                            - Answered a derived entry's choices by the branch that ends with the source's letters
//                            - Handed every run that changed a shared key and gives to its stream, deciding what gives from the events database
//                            - Left out of a replay the answers of the choices that are the receiver's
//                            - Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Security.Cryptography;
using MGQOnline.Bridge;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Data.Events;
using MGQOnline.Game.Catchup;
using MGQOnline.Game.Story;

namespace MGQOnline.Multiplayer;

/// <summary>
/// The bridge topics of runs handed over by replay ("Issue 73 chest effects.md", "General model"):
/// who keeps each key, the entry a run makes, whether and how a receiver's game plays a run handed
/// to it, the one notice of a replay, and the save's log, which the scripts keep in the save.
/// </summary>
internal sealed partial class StoryTopics
{
    /// <summary>
    /// The topic that hands the scopes the scripts look each key up in, see <see cref="ScopesOf"/>:
    /// {"party" (whether the world is a Classic world, where a chest's keys are a party's)}; nil
    /// before the list came.
    /// </summary>
    public const string ReplayScopesTopic = "story.replay_scopes";

    /// <summary>
    /// The topic that writes an entry for a message to another game: entry; answers the text, see
    /// <see cref="ReplayWire.Write"/>.
    /// </summary>
    public const string ReplayWireTopic = "story.replay_wire";

    /// <summary>
    /// The topic that reads an entry another game wrote: text; answers the entry, without an opener.
    /// </summary>
    public const string ReplayUnwireTopic = "story.replay_unwire";

    /// <summary>
    /// The topic that makes the entry of a page the player's own history or a feature names, see
    /// <see cref="ReplayEntry.Derive"/>: {"site" (or "chest", the key of a chest whose closing page
    /// is meant), "closes" ([key, ...]), "party", "letters" (the letters of the event the source
    /// holds on, which answer its choices, see <see cref="DerivedAnswers"/>; nil for none), "only"
    /// ([[item, change]] for a silent run of the history's key items, see
    /// <see cref="ReplayEntry.History"/>, with "start", the rows of the story markers at its step),
    /// "toward" (the place among the page's kept commands of a command the run must reach, whose
    /// choices take the branch that holds it, see <see cref="DerivedAnswers.Toward"/>; nil for none)},
    /// the keys as <see cref="StoryPlain"/> names them; answers
    /// the entry, {"waits" => id} while its entry waits in the log, nil before the list came or
    /// without an events database for a chest.
    /// </summary>
    public const string ReplayDeriveTopic = "story.replay_derive";

    /// <summary>
    /// The topic of the one-time repair of a save (see <see cref="SaveRepair"/>): {"world" (whether
    /// a world is open), "raid", "party" (the companions of the temporary party), "collab_map"
    /// (whether the player stands on a map of the collab), "split_party" (whether the game's split
    /// party is on), "map" (the map the player stands on), "values" (the rows of the things asked
    /// for, see <see cref="StoryPlain"/>)}; answers {"needs"=>[[kind, key], ...]},
    /// {"switches"=>[id, ...] to turn on, "release_party"=>whether the temporary party goes,
    /// "end_split_party"=>whether the split party ends}, or
    /// {"unknown"=>true} before a world's list came or without an events database.
    /// </summary>
    public const string RepairTopic = "story.repair";

    /// <summary>
    /// The topic that names the keys whose start values a run carries, the world and work keys any
    /// page of its event can read: {"site", "party"}; answers [[kind, key], ...], nil before the list came
    /// or without an events database.
    /// </summary>
    public const string ReplayReadsTopic = "story.replay_reads";

    /// <summary>
    /// The topic that takes a run of the player's own game ending: {"site" (see <see cref="StoryPlain"/>), "party", "stream" (its
    /// story's: the Raid World's track, "world" or the player's own "t&lt;n&gt;", or the Classic
    /// leader's "story:&lt;id&gt;"; nil for none), "party_stream" (its Classic party's, nil for none),
    /// "owner" (whether the player owns their story's stream, as a Classic leader does, so its entry
    /// is in it at once),
    /// "changed" ([kind, key, before, after] each, see <see cref="StoryPlain"/>), "found" ([[item, change], ...] of the found items, key items
    /// and items unlocking a job or a race, it gave or used up; nil for none), "start" (rows), "place" ([markers]), "inputs" ([[at, occurrence, kind, value], ...], at as <see cref="StoryPlain.PlaceText(RubyValue)"/> reads it), "opener" (the
    /// player's name)}. Logs its step and
    /// answers its entry to hand over (see <see cref="ReplayEntry.Write"/>), nil when it hands
    /// nothing over, or {"unknown"=>true} before the list came.
    /// </summary>
    public const string ReplayRanTopic = "story.replay_ran";

    /// <summary>
    /// The topic that takes a run of the player's own game ending that changed no shared key and gave
    /// no found item: {"site", "party", "inputs" (as <see cref="ReplayRanTopic"/> names them)}.
    /// Answers whether it still goes to <see cref="ReplayRanTopic"/>, as a Classic run at a reward
    /// site does (see <see cref="IsRewardRun"/>); else logs the step of one that answered a
    /// recruit's choice, see <see cref="NoteAnswer"/>. The scripts ask it only for a run that
    /// answered a choice or stands at a reward site <see cref="ReplayScopesTopic"/> names.
    /// </summary>
    public const string ReplayAnsweredTopic = "story.replay_answered";

    /// <summary>
    /// The topic that names what a replay leaves out, the opener's presentation and play alone, see
    /// <see cref="ReplayChannels"/>: answers {"codes" ([code, ...]), "functions" ([name, ...] of the
    /// interpreter's script functions)}.
    /// </summary>
    public const string ReplayClosedTopic = "story.replay_closed";

    /// <summary>
    /// The topic that takes the drops of a battle the player won: {"party", "stream", "party_stream"
    /// (as <see cref="ReplayRanTopic"/> names them), "found" ([[item, change], ...] of the found items
    /// the drops gave), "opener"}. Answers the entry that hands them to every player like a found
    /// item's run (user decision 2026-11-05), nil when it hands nothing over.
    /// </summary>
    public const string ReplayDropTopic = "story.replay_drop";

    /// <summary>
    /// The topic that takes a purchase in a shop: as <see cref="ReplayDropTopic"/>, "found" the found
    /// items it bought. Answers the entry that hands them to every player as a battle's drops are
    /// (user decision 2026-11-13), nil when it hands nothing over, as for a plain item.
    /// </summary>
    public const string ReplayShopTopic = "story.replay_shop";

    /// <summary>
    /// The topic that keeps a run handed to the player in the save's log until it is taken: entry.
    /// </summary>
    public const string ReplayQueueTopic = "story.replay_queue";

    /// <summary>
    /// The topic that takes the one run due now of those the save's log holds waiting to be taken
    /// (see <see cref="RunLog.Next"/>): {"values" (the rows of the player's own things asked for: keys
    /// and companions, see <see cref="StoryPlain"/>)}. Answers {"needs"=>[[kind, key], ...]}, nil while no run is due, {"notice"} once
    /// no run is due and the summed notice of the runs the player caught up with waits (see <see cref="ReplayNotice.CaughtUp"/>), or the run's "entry"
    /// with {"do"=>"done"}, {"do"=>"pending", "why"}, {"do"=>"replay", "page" (from 1, nil for a
    /// common event), "sibling", "inputs" (the entry's, less the answers of the choices that are the
    /// receiver's, whom the replay asks them), "recorded" (the entry's every input, those an earlier
    /// release named by their place among the kept commands named anew), "only" ([[item, 1 or -1],
    /// ...] the key items the replay keeps alone, given or taken, and nothing else: those the bag
    /// lacks of a run handed back for them; missing for any other run)} or {"do"=>"gain", "items"
    /// ([[item, count], ...] of another player's battle drops or purchase)}. A run
    /// that cannot be decided yet waits in the log and the next is answered.
    /// </summary>
    public const string ReplayNextTopic = "story.replay_next";

    /// <summary>
    /// The topic that takes whether a replay waits for the player's answer, once it changed.
    /// </summary>
    public const string ReplayAskingTopic = "story.replay_asking";

    /// <summary>
    /// The event of whether a run waits that <see cref="ReplayNextTopic"/> would take, once it changed.
    /// </summary>
    public const string ReplayWaitsEvent = "story.replay_waits";

    /// <summary>
    /// The topic that takes a replay ending: {"entry", "later" (whether it asks the player while
    /// another replay waits for their answer, so it waits for that), "reached" (whether it reached the
    /// step's writes), "failed" (whether it stopped at the scripts' time limit or by a script error),
    /// "before" (the rows of the value the replay found of each key of the step), "reads" (the rows
    /// of the player's own things it read), "had" and "has" (what the player held before and after:
    /// [[key, amount, name, sum], ...]), "found" ([[item, change], ...] of the found items the kept
    /// replay gave or used up, nil for none)}. Answers {"notice"} (nil for none; a run the player caught
    /// up with tells what it gave in the summed notice <see cref="ReplayNextTopic"/> answers once no run is due).
    /// </summary>
    public const string ReplayDoneTopic = "story.replay_done";

    /// <summary>
    /// The topic of a quiet moment's look at the runs that wait: {"values" (rows)}. Takes the waiting
    /// runs one of whose reads changed, and the runs that gave key items the bag lacks (the bag check,
    /// see <see cref="RunLog.RepairKeyItems"/>). Answers [entry, ...] to take again first, or
    /// {"needs"=>[[kind, key], ...]} to a request without values.
    /// </summary>
    public const string ReplayDueTopic = "story.replay_due";

    /// <summary>
    /// The topic that takes the resets of a run of the player's game: [[kind, from, to, value], ...],
    /// the kind and value as <see cref="StoryPlain"/> names them, a self switch reset by its maps.
    /// </summary>
    public const string ReplayResetTopic = "story.replay_reset";

    /// <summary>
    /// The topic that takes the log of the save loaded: {"log" (as <see cref="ReplayLogSaveTopic"/>
    /// answered it, nil for a save without one or for no save), "place" ([markers] of the save, its
    /// start place when it has no log), "outbox" (as <see cref="OutboxSaveTopic"/> answered it, nil
    /// for none)}. Answers the runs that wait to be taken, [entry, ...].
    /// </summary>
    public const string ReplayLogTopic = "story.replay_log";

    /// <summary>
    /// The topic that answers the story's batches the relay has not answered, for the save, see
    /// <see cref="StoryTrack.SaveOutbox"/>.
    /// </summary>
    public const string OutboxSaveTopic = "story.outbox_save";

    /// <summary>
    /// The topic that answers the log for the save, see <see cref="RunLog.Write"/>, without the steps
    /// the save passed, see <see cref="RunLog.DropPassed"/>.
    /// </summary>
    public const string ReplayLogSaveTopic = "story.replay_log_save";

    /// <summary>
    /// The topic that tells how the runs handed to the player stand, for a bug report: nil in; the
    /// text of <see cref="SyncSummary"/> out.
    /// </summary>
    public const string SyncTopic = "story.sync";

    /// <summary>
    /// Bridge frames between two lines of how the runs handed to the player stand, a minute.
    /// </summary>
    private const int SummaryFrames = 3600;

    /// <summary>
    /// Bridge frames between two silent runs of the history's key items, so a joiner's few dozen
    /// spread over seconds of play and no frame carries two.
    /// </summary>
    private const int HistoryFrames = 6;

    /// <summary>
    /// The kind of an input that answers a choice.
    /// </summary>
    private const string ChoiceInput = "choice";

    /// <summary>
    /// The letters an entry's id is made of.
    /// </summary>
    private const string EntryLetters = "abcdefghijklmnopqrstuvwxyz0123456789";

    /// <summary>
    /// The save's log.
    /// </summary>
    private RunLog _log = RunLog.Begin(null);

    /// <summary>
    /// Why each run the player's game could not decide yet waits, as logged last, by its entry's id.
    /// </summary>
    /// <remarks>
    /// The log picks such a run again whenever what it waits for may have come, so a refusal logged
    /// at each try would flood the log.
    /// </remarks>
    private readonly Dictionary<string, string> _refusals = new(StringComparer.Ordinal);

    /// <summary>
    /// The player's own things each run not decided yet asked for, by its entry's id.
    /// </summary>
    private readonly Dictionary<string, HashSet<string>> _asked = new(StringComparer.Ordinal);

    /// <summary>
    /// The bridge frame each run that waits was first seen waiting at, by its entry's id.
    /// </summary>
    private readonly Dictionary<string, long> _waitingSince = new(StringComparer.Ordinal);

    /// <summary>
    /// The line of how the runs stand written last, <see langword="null"/> before the first.
    /// </summary>
    private string? _summarized;

    /// <summary>
    /// The bridge frame the last line of how the runs stand was looked at.
    /// </summary>
    private long _summarizedAt;

    /// <summary>
    /// How many runs the player's replays gave up since the game started, which every replay's end
    /// answers, so the catch-up looks again once one more was given up.
    /// </summary>
    private int _givenUp;

    /// <summary>
    /// How many key items replays handed back by the bag check gave back since the game started.
    /// </summary>
    private int _keyItemRepairs;

    /// <summary>
    /// The bridge frame the last silent run of the history's key items was handed to a replay,
    /// <see langword="null"/> before the first.
    /// </summary>
    private long? _historyAt;

    /// <summary>
    /// Whether a replay waits for the player's answer, as the scripts told last.
    /// </summary>
    private bool _replayAsks;

    /// <summary>
    /// What the runs the player caught up with changed since their summed notice was told last, see
    /// <see cref="ReplayNotice.Changes"/>; while it holds any, the scripts are told a run waits, so
    /// <see cref="ReplayNext"/> tells the notice once no run is due.
    /// </summary>
    private readonly List<ReplayHolding> _caughtUp = [];

    /// <summary>
    /// Gets or sets how many runs given up the catch-up repaired, see
    /// <see cref="CatchupEngine.Repairs"/>.
    /// </summary>
    internal Func<int> Repairs { get; set; } = () => 0;

    /// <summary>
    /// The scopes read last, with the list and world type they were read for.
    /// </summary>
    private (StoryTable List, bool Party, KeyScopes Scopes)? _scopes;

    /// <summary>
    /// Gets or sets how a new entry's id is made; tests hand out their own.
    /// </summary>
    internal Func<string> NewEntryId { get; set; } = () => RandomNumberGenerator.GetString(EntryLetters, 16);

    /// <summary>
    /// Registers the topics of runs handed over by replay.
    /// </summary>
    /// <param name="context">The context.</param>
    /// <param name="topics">The story's topics.</param>
    private static void RegisterReplay(BridgeContext context, StoryTopics topics)
    {
        context.Register(ReplayScopesTopic, (_, request) =>
        {
            bool classic = request.AsHash()["party"] is RubyBool { Flag: true };
            return topics.ScopesOf(classic) is { } scopes ? ScopeTableOf(scopes.Table(), classic ? topics.Catchup?.RewardSites : null) : null;
        });
        context.Register(ReplayReadsTopic, (_, request) => topics.ReplayReads(request.AsHash()));
        context.Register(ReplayRanTopic, (_, request) => topics.ReplayRan(request.AsHash()));
        context.Register(ReplayAnsweredTopic, (_, request) => topics.ReplayAnswered(request.AsHash()));
        context.Register(ReplayClosedTopic, (_, _) => new RubyHash
        {
            { "codes", new RubyArray(ReplayChannels.ClosedCodes().Select(code => (RubyValue)code)) },
            { "functions", new RubyArray(ReplayChannels.ClosedFunctions().Select(name => (RubyValue)name)) },
        });
        context.Register(ReplayDropTopic, (_, request) => topics.ReplayGift(request.AsHash(), ReplaySite.Drop));
        context.Register(ReplayShopTopic, (_, request) => topics.ReplayGift(request.AsHash(), ReplaySite.Shop));
        context.Register(ReplayQueueTopic, (_, request) =>
        {
            topics._log.Queue(ReplayEntry.Read(request));
            return null;
        });
        context.Register(ReplayNextTopic, (_, request) => topics.ReplayNext(request.AsHash()));
        context.Register(ReplayAskingTopic, (_, request) =>
        {
            topics._replayAsks = request is RubyBool { Flag: true };
            return null;
        });
        context.EveryFrame(drained =>
        {
            if (!topics._replayAsks)
            {
                topics._log.Release(RunHold.Question);
            }

            drained.Events.PostChanged(ReplayWaitsEvent, topics.NextRun() is not null || topics._caughtUp.Count > 0);
        });
        context.Register(ReplayDoneTopic, (_, request) => topics.ReplayDone(request.AsHash()));
        context.Register(ReplayDueTopic, (_, request) => topics.ReplayDue(request.AsHash()));
        context.Register(ReplayResetTopic, (_, request) =>
        {
            foreach (RubyValue reset in request.AsArray())
            {
                if (ResetOf(reset.AsArray()) is { } read)
                {
                    topics._log.Reset(read);
                }
            }

            return null;
        });
        context.Register(ReplayLogTopic, (_, request) => topics.LoadLog(request.AsHash()));
        context.Register(ReplayLogSaveTopic, (_, _) => topics.SaveLog());
        context.Register(OutboxSaveTopic, (_, _) => topics._track.SaveOutbox());
        context.Register(ReplayWireTopic, (_, request) => ReplayWire.Write(ReplayEntry.Read(request)));
        context.Register(ReplayUnwireTopic, (_, request) => ReplayWire.Read(request.AsText()).Write());
        context.Register(ReplayDeriveTopic, (_, request) => topics.ReplayDerive(request.AsHash()));
        context.Register(RepairTopic, (_, request) => topics.Repair(request.AsHash()));
        context.Register(SyncTopic, (_, _) => topics.SyncSummary());
    }

    /// <summary>
    /// Answers <see cref="RepairTopic"/> by <see cref="SaveRepair"/>, over the events database's pairs:
    /// in a world the player's own keys alone, by who keeps each key. The collab's temporary party and
    /// the split party are repaired in a world alone.
    /// </summary>
    /// <remarks>
    /// Only a world's flow left those parties stuck, so a save played without one stays as the game
    /// left it (lead decision 2026-12-21).
    /// </remarks>
    /// <param name="request">{"world", "raid", "values"}.</param>
    /// <returns>The answer.</returns>
    private RubyHash Repair(RubyHash request)
    {
        EventStore store = Events().Store;
        Func<StoryKey, bool> own = _ => true;
        bool world = request["world"] is RubyBool { Flag: true };
        if (world)
        {
            if (ScopesOf(request["raid"] is not RubyBool { Flag: true }) is not { } scopes)
            {
                return new RubyHash { { "unknown", true } };
            }

            own = key => scopes.ScopeOf(key) is StoryScope.Player or StoryScope.Party;
        }

        if (!store.IsUsable)
        {
            return new RubyHash { { "unknown", true } };
        }

        IReadOnlyList<RepairPairRow> pairs = store.RepairPairs();
        Dictionary<string, string> values = StoryPlain.ThingTextsOf(request["values"]);
        string[] lacking = [.. SaveRepair.Keys(pairs, own).Append(SaveRepair.CollabStep).Select(key => key.ToString()).Where(name => !values.ContainsKey(name))];
        if (lacking.Length > 0)
        {
            return NeedsOf(lacking);
        }

        IReadOnlyList<int> switches = SaveRepair.Switches(pairs, own, key => values.GetValueOrDefault(key.ToString()) == StoryPlain.OnText);
        int collabStep = StoryPlain.ValueOf(SaveRepair.CollabStep, values[SaveRepair.CollabStep.ToString()]) is RubyInteger step ? (int)step.Value : 0;
        int[] party = [.. request["party"] is RubyArray companions ? companions.Select(id => id.AsInt()) : []];
        bool collabMap = request["collab_map"] is RubyBool { Flag: true };
        bool release = world && SaveRepair.ReleasesCollabParty(collabStep, party, collabMap);
        int map = request["map"] is RubyInteger at ? (int)at.Value : 0;
        bool splitParty = request["split_party"] is RubyBool { Flag: true };
        bool splitPartyMap = store.SplitPartyMaps().Contains(map);
        bool split = world && SaveRepair.EndsSplitParty(splitParty, splitPartyMap);
        bool waits = world && SaveRepair.Waits(collabStep, party, collabMap, splitParty, splitPartyMap);
        Log.Write($"repair: {pairs.Count} pairs read, {(switches.Count == 0 ? "the save holds none shut without its switch" : $"the save gets the switches {string.Join(", ", switches)}")}"
            + (release ? $"; the save holds the collab's temporary party ({string.Join(", ", party)}) past the collab's end {SaveRepair.CollabStep}={collabStep}, which goes" : string.Empty)
            + (split ? $"; the save holds the split party on map {map}, where it never plays, which ends" : string.Empty)
            + (waits ? $"; the save holds a party on map {map}, which may still play it, so the repair waits until the player leaves it" : string.Empty));
        return new RubyHash { { "switches", new RubyArray(switches.Select(id => (RubyValue)id)) }, { "release_party", release }, { "end_split_party", split }, { "later", waits } };
    }

    /// <summary>
    /// Answers <see cref="ReplayDeriveTopic"/>: the entry's choices take the branch of the letters
    /// asked for, else a chest's own letter, else the letters of the page's own event among the keys
    /// that close it, so a derived run plays the way that closes it and never asks the player.
    /// </summary>
    /// <param name="request">{"site" or "chest", "closes" (the keys that close it; for a chest its
    /// key, for a site the self switches its page turns on, when missing), "letters", "party"}, each key as
    /// [kind, key].</param>
    /// <returns>The entry, {"waits" => id} while its entry waits in the log, nil when it cannot be made yet.</returns>
    private RubyValue ReplayDerive(RubyHash request)
    {
        EventStore store = Events().Store;
        if (ScopesOf(request["party"] is RubyBool { Flag: true }) is not { } scopes || !store.IsUsable)
        {
            return RubyNil.Value;
        }

        var match = new PageMatch(store);
        StoryKey? chest = request["chest"].IsNil ? null : StoryPlain.KeyOf(request["chest"]);
        if (DerivedSite(match, chest, request) is not { } found)
        {
            Log.Write($"replay: no page closes the chest {chest}, so it is not played");
            return RubyNil.Value;
        }

        // A page that cannot close yet waits in the log until what it read changes; deriving it again
        // would queue it anew.
        if (DerivedAlready(found, request) is { } id)
        {
            return new RubyHash { { "waits", id } };
        }

        if (!request["only"].IsNil)
        {
            return HistoryEntry(store, match, found, chest, request);
        }

        StoryKey[] closes = !request["closes"].IsNil
            ? [.. request["closes"].AsArray().Select(key => StoryPlain.KeyOf(key))]
            : chest is { } own ? [own] : [.. match.ClosingKeys(found)];
        string[] letters = !request["letters"].IsNil ? [.. request["letters"].AsArray().Select(letter => letter.AsText())] : chest is { } shut ? [shut.Letter] : OwnLetters(found, closes);
        ReplayEntry entry = ChestEntry(store, found, closes, letters, scopes);
        if (request["toward"] is RubyInteger toward)
        {
            IReadOnlyList<ReplayInput> answers = DerivedAnswers.Toward(store, found, (int)toward.Value);
            entry = entry with { Inputs = [.. entry.Inputs.Where(input => !answers.Any(answer => answer.At == input.At)), .. answers] };
        }

        Log.Write($"replay: derived entry {entry.Id}, closed by {string.Join(", ", closes)}");
        return entry.Write();
    }

    /// <summary>
    /// Tells the catch-up's look whether a run it names was derived already (see
    /// <see cref="DerivedAlready"/>), so it hands out no run whose derive would only answer that its
    /// entry waits.
    /// </summary>
    /// <param name="request">The run as the look names it: "site" or "chest", and "only" for a silent run of the history.</param>
    /// <returns>Whether it was; false without an events database or a page that closes the chest.</returns>
    internal bool ReplayDerived(RubyHash request)
    {
        EventStore store = Events().Store;
        StoryKey? chest = request["chest"].IsNil ? null : StoryPlain.KeyOf(request["chest"]);
        return store.IsUsable && DerivedSite(new PageMatch(store), chest, request) is { } site && DerivedAlready(site, request) is not null;
    }

    /// <summary>
    /// Finds the page a derive names: the page that closes its chest, else its site.
    /// </summary>
    /// <param name="match">The events database's pages.</param>
    /// <param name="chest">The chest, <see langword="null"/> for a site.</param>
    /// <param name="request">The derive's request, see <see cref="ReplayDerive"/>.</param>
    /// <returns>The page, <see langword="null"/> when no page closes the chest.</returns>
    private static ReplaySite? DerivedSite(PageMatch match, StoryKey? chest, RubyHash request) =>
        chest is { } named ? match.ChestPage(named) : ReplaySite.Of(request["site"]);

    /// <summary>
    /// Names the entry of a derived run that is there already: it waits in the log, or, as a silent
    /// run of the history, was given up.
    /// </summary>
    /// <param name="site">The run's page.</param>
    /// <param name="request">The derive's request, see <see cref="ReplayDerive"/>.</param>
    /// <returns>The entry's id, <see langword="null"/> for none.</returns>
    private string? DerivedAlready(ReplaySite site, RubyHash request)
    {
        if (request["only"].IsNil)
        {
            string id = ReplayEntry.DerivedId(site);
            return _log.Waits(id) ? id : null;
        }

        string history = ReplayEntry.HistoryId(site, ReplayEntry.DropsOf(request["only"]).Select(pair => pair.Key));
        return _log.Waits(history) || _log.GivenUp(history) ? history : null;
    }

    /// <summary>
    /// Makes the entry of a silent run of the history before the world's log that keeps one key item
    /// alone, see <see cref="ReplayEntry.History"/>. Its choices take the branch that turns on the
    /// letters the page closes with.
    /// </summary>
    /// <param name="store">The events database.</param>
    /// <param name="match">The events database's pages.</param>
    /// <param name="site">The page, a chest's closing page for a chest.</param>
    /// <param name="chest">The chest, <see langword="null"/> for an event.</param>
    /// <param name="request">"only" ([[item, change]]) and "start" (the rows of the story markers at its step).</param>
    /// <returns>The entry.</returns>
    private RubyValue HistoryEntry(EventStore store, PageMatch match, ReplaySite site, StoryKey? chest, RubyHash request)
    {
        IReadOnlyList<KeyValuePair<int, int>> only = ReplayEntry.DropsOf(request["only"]);
        StoryKey[] closes = [.. (chest is { } own ? [own] : Array.Empty<StoryKey>()).Concat(match.ClosingKeys(site)).Distinct()];
        string[] letters = OwnLetters(site, closes);
        ReplayEntry entry = ReplayEntry.History(site, closes, ReplayEntry.KeysOf(request["start"]), only);
        entry = letters.Length == 0 ? entry : entry with { Inputs = DerivedAnswers.Of(store, site, letters) };
        Log.Write($"replay: derived entry {entry.Id} to {string.Join(", ", entry.Only.Select(pair => $"{(pair.Value > 0 ? "give" : "take")} the key item {pair.Key}"))} of the history before the world's log alone");
        return entry.Write();
    }

    /// <summary>
    /// Names the letters of a page's own event among the self switches that close it, whose branch
    /// answers the page's choices, see <see cref="DerivedAnswers"/>.
    /// </summary>
    /// <param name="site">The page.</param>
    /// <param name="closes">The keys that close it.</param>
    /// <returns>The letters, none for a common event.</returns>
    private static string[] OwnLetters(ReplaySite site, IEnumerable<StoryKey> closes) =>
        [.. closes.Where(key => key.Kind == StoryKeyKind.SelfSwitch && key.Id == site.MapId && key.Event == site.EventId).Select(key => key.Letter).Distinct(StringComparer.Ordinal)];

    /// <summary>
    /// Names the site of a gift step of a key item's history: its event, or the page that closes its
    /// chest, as the chest's silent run plays it.
    /// </summary>
    /// <param name="gift">The gift step.</param>
    /// <returns>The site, <see langword="null"/> for a chest no page of the events database closes.</returns>
    private ReplaySite? GiftSite(ItemStep gift) => gift.Chest switch
    {
        null => gift.Site is { } site ? ReplaySite.Parse(site) : null,
        { Kind: StoryKeyKind.SelfSwitch } chest => ReplaySite.Page(chest.Id, chest.Event, 0),
        { } chest => Events().Store is { IsUsable: true } store ? new PageMatch(store).ChestPage(chest) : null,
    };

    /// <summary>
    /// Makes the entry of a page the player's history or a feature names, its choices answered by the
    /// branch that ends with the letters the source holds on, a chest's own letter for a chest, so
    /// the page plays the way that shut it.
    /// </summary>
    /// <param name="store">The events database.</param>
    /// <param name="site">The page.</param>
    /// <param name="closes">The keys that close it.</param>
    /// <param name="letters">The letters of the page's event the source holds on; none answers no choice.</param>
    /// <param name="scopes">The scopes of the keys.</param>
    /// <returns>The entry.</returns>
    private static ReplayEntry ChestEntry(EventStore store, ReplaySite site, IReadOnlyCollection<StoryKey> closes, IReadOnlyCollection<string> letters, KeyScopes scopes)
    {
        ReplayEntry entry = ReplayEntry.Derive(site, closes, key => KeyScopes.InView(scopes.ScopeOf(key, site.ToString())));
        return letters.Count == 0 ? entry : entry with { Inputs = DerivedAnswers.Of(store, site, letters) };
    }

    /// <summary>
    /// Writes scopes as the scripts look keys up in them.
    /// </summary>
    /// <param name="table">The scopes.</param>
    /// <param name="rewards">The reward sites, see <see cref="CatchupTables.RewardSites"/>; <see langword="null"/> for none, as in a Raid World.</param>
    /// <returns>{"switches" and "variables" (a scope byte per id, binary), "keys" ([map, event, letter, scope] of each self switch named), "self" and "common" (the self switch rules' rows with their scope, see <see cref="StoryPlain.SelfRules"/>), "index" (each event as map * 1,000,000 + event), "self_default", "rewards" (each reward site as the scripts name a site, whose quiet runs the scripts ask <see cref="ReplayAnsweredTopic"/> about)}.</returns>
    private static RubyHash ScopeTableOf(ScopeTable table, IReadOnlySet<string>? rewards)
    {
        var keys = new RubyArray();
        foreach ((StoryKey key, StoryScope scope) in table.Keys.OrderBy(pair => pair.Key.ToString(), StringComparer.Ordinal))
        {
            keys.Add(new RubyArray { key.Id, key.Event, key.Letter, (long)scope });
        }

        RubyHash rules = StoryPlain.SelfRules(table.SelfRules, scope => (long)scope);
        return new RubyHash
        {
            { "switches", RubyString.Binary(table.Switches) },
            { "variables", RubyString.Binary(table.Variables) },
            { "keys", keys },
            { "self", rules["self"] },
            { "common", rules["common"] },
            { "index", new RubyArray(table.Index.Order().Select(code => (RubyValue)code)) },
            { "self_default", (long)table.SelfDefault },
            { "rewards", new RubyArray((rewards ?? new HashSet<string>()).Order(StringComparer.Ordinal).Select(site => (RubyValue)ReplaySite.Parse(site).Plain())) },
        };
    }

    /// <summary>
    /// Reads a reset.
    /// </summary>
    /// <param name="reset">[kind, from, to, value], see <see cref="StoryPlain"/>.</param>
    /// <returns>The reset, <see langword="null"/> for one to a value no story carries.</returns>
    /// <exception cref="BridgeRequestException">The reset is no such four.</exception>
    private static RunReset? ResetOf(RubyArray reset)
    {
        StoryKeyKind? kind = reset.Count == 4 && reset[0] is RubyInteger ? reset[0].AsInt() switch
        {
            StoryPlain.SwitchKind => StoryKeyKind.Switch,
            StoryPlain.VariableKind => StoryKeyKind.Variable,
            StoryPlain.SelfSwitchKind => StoryKeyKind.SelfSwitch,
            _ => null,
        } : null;
        if (kind is not { } found)
        {
            throw new BridgeRequestException("A reset is [kind, from, to, value], its kind 0, 1 or 2.");
        }

        string? value = StoryPlain.TextOf(new StoryKey(found, 0), reset[3]);
        return value is null ? null : new RunReset(found, reset[1].AsInt(), reset[2].AsInt(), value);
    }

    /// <summary>
    /// Reads the scopes of the list held for a world type.
    /// </summary>
    /// <param name="party">Whether the player is in a Classic party.</param>
    /// <returns>The scopes, <see langword="null"/> before the list came.</returns>
    private KeyScopes? ScopesOf(bool party)
    {
        if (_table is not { } list)
        {
            return null;
        }

        if (_scopes is { } held && ReferenceEquals(held.List, list) && held.Party == party)
        {
            return held.Scopes;
        }

        KeyScopes scopes = party ? KeyScopes.Classic(list) : KeyScopes.Raid(list);
        _scopes = (list, party, scopes);
        _log.Release(RunHold.Lookup);
        return scopes;
    }

    /// <summary>
    /// Answers <see cref="ReplayReadsTopic"/>.
    /// </summary>
    /// <param name="request">{"site", "party"}.</param>
    /// <returns>The keys in the order of their names, nil before the list came or without an events database.</returns>
    private RubyValue ReplayReads(RubyHash request)
    {
        ReplaySite site = ReplaySite.Of(request["site"]);
        EventStore store = Events().Store;
        if (ScopesOf(request["party"] is RubyBool { Flag: true }) is not { } scopes || !store.IsUsable)
        {
            return RubyNil.Value;
        }

        string at = site.ToString();
        IEnumerable<StoryKey> keys = new PageMatch(store).ReadKeys(site, key => KeyScopes.InView(scopes.ScopeOf(key, at)));
        return new RubyArray(keys.OrderBy(key => key.ToString(), StringComparer.Ordinal).Select(key => (RubyValue)StoryPlain.Plain(key)));
    }

    /// <summary>
    /// Answers <see cref="ReplayRanTopic"/>: logs the step of the party and world keys the run
    /// changed, and makes its entry when it gives (rule 1), with every one of those keys as its step:
    /// into its story's stream when it changed a world key, else into its party's. A run that changed
    /// a party key wrote a key a player keeps, so it gives; any other gives when its page does. A run
    /// that gave or used up a found item is handed over too, one that changed no shared key into a
    /// Raid World's story or a Classic party's stream (user decision 2026-11-04). A Classic run at a
    /// reward site that changed no shared key and gave no found item goes to its story's stream, so a
    /// member's reaches the leader (see <see cref="IsRewardRun"/>). The entry is in a
    /// party's stream at once, and in a story's when the player owns it. A Raid World's run of a page
    /// no player hands over leaves no step, since no entry ever asks for it. A key item any run used
    /// up leaves the bag check, see <see cref="RunLog.UsedUp"/>, also one not handed over, and every
    /// key item it gave counts as held by its gift, see <see cref="RunLog.NoteKeyItemsHeld"/>.
    /// </summary>
    /// <param name="request">The run.</param>
    /// <returns>The entry, nil, or {"unknown"=>true}.</returns>
    private RubyValue ReplayRan(RubyHash request)
    {
        ReplaySite site = ReplaySite.Of(request["site"]);
        bool classic = request["party"] is RubyBool { Flag: true };
        KeyValuePair<int, int>[] own = [.. FoundChanges(request["found"], classic)];
        _log.UsedUp(own.Where(change => change.Value < 0).Select(change => change.Key));
        _log.NoteKeyItemsHeld(site, own.Where(change => change.Value > 0).Select(change => change.Key));
        if (ScopesOf(classic) is not { } scopes)
        {
            Log.Write($"replay: the run of {site} is not logged, the story key list has not come yet");
            return new RubyHash { { "unknown", true } };
        }

        string at = site.ToString();
        var keys = new Dictionary<StoryKey, string>();
        var party = new Dictionary<StoryKey, string>();
        foreach ((StoryKey key, string before, string after) in ChangesOf(request["changed"]))
        {
            StoryScope scope = scopes.ScopeOf(key, at);
            if (before != after && KeyScopes.HandsOver(scope))
            {
                keys[key] = before;
                if (scope == StoryScope.Party)
                {
                    party[key] = before;
                }
            }
        }

        int[] found = [.. FoundOf(request["found"], classic)];
        bool reward = keys.Count == 0 && found.Length == 0 && IsRewardRun(site, classic);
        if (keys.Count == 0 && found.Length == 0 && !reward)
        {
            NoteAnswer(site, request["inputs"]);
            return RubyNil.Value;
        }

        bool world = keys.Count > party.Count || (keys.Count == 0 && (!classic || reward));
        RubyValue streamOf = world ? request["stream"] : request["party_stream"];
        string? stream = streamOf.IsNil ? null : streamOf.AsText();
        bool pick = IsPickSite(site);
        bool medalKing = IsMedalKing(site);
        bool gives = !pick && !medalKing && (reward || party.Count > 0 || found.Length > 0 || PageGives(site, scopes));
        bool sent = stream is not null && gives;
        bool kept = sent && (!world || request["owner"] is RubyBool { Flag: true });
        string why = pick ? ": every player takes their own side along" : medalKing ? ": the Medal King's gift reaches every player by its own rule" : string.Empty;

        // In a Classic world another member's run of the same page may change a party key, so its
        // entry needs this step to find the page done.
        if (!gives && !classic)
        {
            Log.Write($"replay: the run of {site} changed {keys.Count} shared keys and hands nothing over, as no player's run of it does, so the save keeps no step of it{why}");
            NoteAnswer(site, request["inputs"]);
            return RubyNil.Value;
        }

        string id = NewEntryId();
        _log.Ran(site, keys, kept ? stream : null, sent ? id : null);
        if (!sent)
        {
            Log.Write($"replay: logged the run of {site}, which changed {keys.Count} shared keys and hands nothing over{why}");
            return RubyNil.Value;
        }

        var entry = new ReplayEntry(id, site, stream!, world ? StoryScope.World : StoryScope.Party, request["opener"].IsNil ? null : request["opener"].AsText(),
            keys, ReplayEntry.PlaceOf(request["place"]), ReplayEntry.KeysOf(request["start"]), ReplayEntry.InputsOf(request["inputs"]), false)
        {
            Found = found.Length > 0,
            Gives = [.. FoundChanges(request["found"], classic)],
        };
        Log.Write($"replay: the run of {site} goes to {stream} as entry {id}, its step {(keys.Count == 0 ? "none" : string.Join(", ", keys.Keys))}{(found.Length > 0 ? $", the found items {string.Join(", ", found)}" : string.Empty)}");
        if (!classic)
        {
            _log.KeyItems(entry, FoundChanges(request["found"], classic));
        }

        return entry.Write();
    }

    /// <summary>
    /// Answers <see cref="ReplayAnsweredTopic"/>: whether a run that changed no shared key and gave no
    /// found item still goes to <see cref="ReplayRanTopic"/>, else logs its answer to a recruit.
    /// </summary>
    /// <param name="request">The run.</param>
    /// <returns>Whether it goes there.</returns>
    private RubyValue ReplayAnswered(RubyHash request)
    {
        ReplaySite site = ReplaySite.Of(request["site"]);
        if (IsRewardRun(site, request["party"] is RubyBool { Flag: true }))
        {
            return true;
        }

        NoteAnswer(site, request["inputs"]);
        return false;
    }

    /// <summary>
    /// Logs the step of a run of the player's own game that answered a choice the way to a
    /// companion's join stands in, see <see cref="DerivedAnswers.Toward"/>, and left no step, such as
    /// a "No" that writes no shared key, so the catch-up finds the recruit played and never gives the
    /// companion against that answer (#97).
    /// </summary>
    /// <param name="site">Where the run started.</param>
    /// <param name="inputs">The run's inputs, see <see cref="ReplayRanTopic"/>.</param>
    private void NoteAnswer(ReplaySite site, RubyValue inputs)
    {
        string at = site.ToString();
        HashSet<string> answered = [.. ReplayEntry.InputsOf(inputs).Where(input => input.Kind == ChoiceInput).Select(input => input.At)];
        if (answered.Count == 0 || Events().Store is not { IsUsable: true } store
            || Catchup?.Joins.Any(row => row.Place.Site == at && DerivedAnswers.Toward(store, site, row.Index).Any(answer => answered.Contains(answer.At))) != true
            || !_log.Answered(site))
        {
            return;
        }

        Log.Write($"replay: logged the answer to the recruit at {site}, which changed no shared key, so the catch-up leaves that recruit as the player answered it");
    }

    /// <summary>
    /// Answers <see cref="ReplayDropTopic"/> and <see cref="ReplayShopTopic"/>: makes the entry of a
    /// battle's drops or a purchase that gave found items, into a Raid World's story or a Classic
    /// party's stream as a found item's run that changed no shared key goes, and logs the step its
    /// own entry claims, so the player who got them never takes them twice.
    /// </summary>
    /// <param name="request">The drops or the purchase.</param>
    /// <param name="site"><see cref="ReplaySite.Drop"/> or <see cref="ReplaySite.Shop"/>.</param>
    /// <returns>The entry, nil when it hands nothing over.</returns>
    private RubyValue ReplayGift(RubyHash request, ReplaySite site)
    {
        string what = site.IsShop ? "a purchase in a shop" : "a battle's drops";
        bool classic = request["party"] is RubyBool { Flag: true };
        KeyValuePair<int, int>[] drops = [.. FoundChanges(request["found"], classic).Where(drop => drop.Value > 0)];
        RubyValue streamOf = classic ? request["party_stream"] : request["stream"];
        if (drops.Length == 0 || streamOf.IsNil)
        {
            Log.Write($"replay: {what} hands nothing over, {(drops.Length == 0 ? "it gave no found item another player gets" : "the player plays no story with others")}");
            return RubyNil.Value;
        }

        string stream = streamOf.AsText();
        string id = NewEntryId();
        _log.Ran(site, new Dictionary<StoryKey, string>(), classic ? stream : _track.StreamOf(stream), id);
        var entry = new ReplayEntry(id, site, stream, classic ? StoryScope.Party : StoryScope.World, request["opener"].IsNil ? null : request["opener"].AsText(),
            new Dictionary<StoryKey, string>(), null, new Dictionary<StoryKey, string>(), [], false)
        {
            Found = true,
            Drops = drops,
        };
        Log.Write($"replay: {what} goes to {stream} as entry {id}, the found items {string.Join(", ", drops.Select(drop => $"{drop.Key} x{drop.Value}"))}");
        return entry.Write();
    }

    /// <summary>
    /// Reads the found items a run gave or used up, but a Raid World's Makina, which every player
    /// gets by level instead (Makina by level, answer 9).
    /// </summary>
    /// <param name="value">[[item, change], ...], nil for none.</param>
    /// <param name="classic">Whether the world is a Classic world.</param>
    /// <returns>The items, each once.</returns>
    private IEnumerable<int> FoundOf(RubyValue value, bool classic) => FoundChanges(value, classic).Select(change => change.Key).Distinct();

    /// <summary>
    /// Reads the changes of found items a run or a battle's drops made, but a Raid World's Makina's.
    /// </summary>
    /// <param name="value">[[item, change], ...], nil for none.</param>
    /// <param name="classic">Whether the world is a Classic world.</param>
    /// <returns>Each item with its change, those that changed nothing left out, in their order.</returns>
    private IEnumerable<KeyValuePair<int, int>> FoundChanges(RubyValue value, bool classic)
    {
        if (value.IsNil)
        {
            return [];
        }

        HashSet<int> makina = classic ? [] : [.. Catchup?.Makina.Select(row => row.Item) ?? []];
        return value.AsArray().Select(pair => pair.AsArray()).Where(pair => pair.Count == 2 && pair[1].AsLong() != 0)
            .Select(pair => new KeyValuePair<int, int>(pair[0].AsInt(), pair[1].AsInt())).Where(change => !makina.Contains(change.Key));
    }

    /// <summary>
    /// Tells whether a key of a scope is a receiver's own: a player's or a party's, which a run gives
    /// when it writes one and a choice is asked by.
    /// </summary>
    /// <param name="scope">The scope.</param>
    /// <returns>Whether it is.</returns>
    private static bool IsOwn(StoryScope scope) => scope is StoryScope.Player or StoryScope.Party;

    /// <summary>
    /// Tells whether a page is where the player takes the Alice or Ilias side along, whose side
    /// comes only from the player's own pick or the question of the side they lost.
    /// </summary>
    /// <param name="site">The page.</param>
    /// <returns>Whether it is; false before the story mapping came.</returns>
    private bool IsPickSite(ReplaySite site) => Catchup?.Scope.IsPickSite(site.ToString()) == true;

    /// <summary>
    /// Tells whether a page is a place the game's reward table lists, such as the first camp's tent
    /// at map 406 event 7, which teaches a skill.
    /// </summary>
    /// <param name="site">The page.</param>
    /// <returns>Whether it is; false before the story mapping came.</returns>
    private bool IsRewardSite(ReplaySite site)
    {
        return Catchup?.RewardSites.Contains(site.ToString()) == true;
    }

    /// <summary>
    /// Tells whether a run is handed over as a story run whatever it writes: a Classic party's run at
    /// a reward site, so a member's reaches the leader as the leader's reaches the members (#106).
    /// </summary>
    /// <remarks>
    /// The first camp's tent teaches its skill and writes only the player's own keys, so by its keys
    /// no player but the one who ran it would ever get the skill.
    /// </remarks>
    /// <param name="site">Where the run started.</param>
    /// <param name="classic">Whether the world is a Classic world.</param>
    /// <returns>Whether it is.</returns>
    private bool IsRewardRun(ReplaySite site, bool classic) => classic && IsRewardSite(site);

    /// <summary>
    /// Tells whether a run is the Medal King's, see <see cref="MedalKingGift"/>.
    /// </summary>
    /// <param name="site">Where the run started.</param>
    /// <returns>Whether it is; false without an events database.</returns>
    private bool IsMedalKing(ReplaySite site) => Events().Store is { IsUsable: true } store && MedalKingGift.IsRun(site, new PageMatch(store));

    /// <summary>
    /// Tells whether a run's page gives, by the events database and who keeps each key.
    /// </summary>
    /// <param name="site">Where the run started.</param>
    /// <param name="scopes">Who keeps each key.</param>
    /// <returns>Whether it gives; false without an events database.</returns>
    private bool PageGives(ReplaySite site, KeyScopes scopes)
    {
        EventStore store = Events().Store;
        if (!store.IsUsable)
        {
            Log.Write($"replay: the run of {site} is taken for one that gives nothing, there is no events database: {store.Problem}");
            return false;
        }

        string at = site.ToString();
        return new PageMatch(store).Gives(site, key => IsOwn(scopes.ScopeOf(key, at)));
    }

    /// <summary>
    /// Finds the run to take next, a run for key items only once the last such run has passed long enough ago.
    /// </summary>
    /// <returns>Its entry, <see langword="null"/> for none.</returns>
    private ReplayEntry? NextRun() => _log.Next(entry => entry.Only.Count == 0 || _historyAt is not { } last || _context.Frame - last >= HistoryFrames);

    /// <summary>
    /// Answers <see cref="ReplayNextTopic"/>: decides the runs due in their order until one is
    /// decided or asks for values; a run done or waiting leaves the queue, one replayed or gained
    /// stays there until its end (<see cref="ReplayDoneTopic"/>), and one that cannot be decided yet
    /// waits in it while the later runs are decided.
    /// </summary>
    /// <param name="request">{"values"}.</param>
    /// <returns>The answer with "given_up" (how many runs were given up since the game started), nil while no run is due.</returns>
    private RubyValue ReplayNext(RubyHash request)
    {
        Dictionary<string, string> values = StoryPlain.ThingTextsOf(request["values"]);
        while (NextRun() is { } entry)
        {
            RubyHash answer = Decide(entry, values);
            if (answer.ContainsKey("needs"))
            {
                return answer;
            }

            if (answer["do"] is not RubyString { Text: var outcome })
            {
                _log.Hold(entry, RunHold.Lookup);
                continue;
            }

            if (outcome is "replay" or "gain")
            {
                _log.Playing(entry);
                _historyAt = entry.Only.Count > 0 ? _context.Frame : _historyAt;
            }
            else
            {
                _log.Taken(entry);
                EndRepair(entry, [], $"it is not replayed: {(answer["why"] is RubyString { Text: var why } ? why : outcome)}");
            }

            _refusals.Remove(entry.Id);
            _asked.Remove(entry.Id);
            answer["entry"] = entry.Write();
            answer["given_up"] = _givenUp;
            return answer;
        }

        return CaughtUpNotice() is { } notice ? new RubyHash { { "notice", notice } } : RubyNil.Value;
    }

    /// <summary>
    /// Decides a run handed to the player by rule 2: done when the log claims it, still waiting while
    /// it waits, else the page the player's game shows decides whether it is replayed or waits. A run
    /// still lacking values of the player's it asked for before waits until one of them reads.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <param name="values">The player's own values the request holds, by name as the save's log keeps them.</param>
    /// <returns>The answer.</returns>
    private RubyHash Decide(ReplayEntry entry, IReadOnlyDictionary<string, string> values)
    {
        if (entry.Only.Count > 0)
        {
            return DecideHistory(entry);
        }

        IReadOnlyList<int>? repair = _log.RepairOf(entry.Id);
        if (repair is null && _log.Claims(entry))
        {
            Log.Write($"replay: entry {entry.Id} of {entry.Site} in {entry.Stream} is done already");
            return new RubyHash { { "do", "done" } };
        }

        if (IsPickSite(entry.Site))
        {
            Log.Write($"replay: entry {entry.Id} of {entry.Site} is never replayed, every player takes their own side along");
            return new RubyHash { { "do", "done" } };
        }

        if (repair is null && _log.Pending.Any(run => run.Entry.Id == entry.Id))
        {
            string waits = _log.GivenUp(entry.Id) ? $"its replay failed {RunLog.FailuresAllowed} times" : "it waits until one of the player's own things it read changes";
            return new RubyHash { { "do", "pending" }, { "why", waits } };
        }

        if (entry.Site.IsGame)
        {
            Log.Write($"replay: entry {entry.Id} gives the player the {(entry.Site.IsShop ? "purchase" : "battle drops")} {string.Join(", ", entry.Drops.Select(drop => $"{drop.Key} x{drop.Value}"))}");
            return new RubyHash { { "do", "gain" }, { "items", new RubyArray(entry.Drops.Select(drop => (RubyValue)new RubyArray { drop.Key, drop.Value })) } };
        }

        EventStore store = Events().Store;
        if (!store.IsUsable)
        {
            Refuse(entry, $"there is no events database: {store.Problem}");
            return new RubyHash { { "unknown", true } };
        }

        var own = new OwnValues(values);
        var match = new PageMatch(store);
        PagePick pick = OwnSidesPage(entry.Site, match.Pick(entry.Site, new ReplayView(entry.Start, own), entry.Keys.Keys));
        if (own.Missing.Count > 0)
        {
            HashSet<string> asked = _asked.TryGetValue(entry.Id, out HashSet<string>? before) ? before : _asked[entry.Id] = new(StringComparer.Ordinal);
            // The first ask carries no values; a later one that lacks only values asked before cannot read them.
            if (values.Count > 0 && own.Missing.All(asked.Contains))
            {
                var reads = new Dictionary<string, string>(own.Reads, StringComparer.Ordinal);
                foreach (string missing in own.Missing)
                {
                    reads[missing] = string.Empty;
                }

                string lacking = $"it lacks the player's own {string.Join(", ", own.Missing)}, which could not be read";
                return Wait(entry, reads, lacking);
            }

            asked.UnionWith(own.Missing);
            return NeedsOf(own.Missing);
        }

        if (pick.Replays)
        {
            IReadOnlyList<ReplayInput> recorded = Renamed(entry, match);
            if (OpenersInputs(entry, recorded, match) is not { } inputs)
            {
                Refuse(entry, "who keeps each key has not been read yet");
                return new RubyHash { { "unknown", true } };
            }

            Log.Write($"replay: entry {entry.Id} of {entry.Site} replays {(entry.Site.IsCommon ? "its common event" : $"page {pick.PageNo + 1}")}{(repair is null ? string.Empty : $" to give back the key items {string.Join(", ", repair)}")}");
            var replay = new RubyHash
            {
                { "do", "replay" }, { "page", entry.Site.IsCommon ? RubyNil.Value : pick.PageNo + 1 }, { "sibling", pick.Result == PickResult.Sibling },
                { "inputs", ReplayEntry.InputsArray(inputs) }, { "recorded", ReplayEntry.InputsArray(recorded) },
            };
            if (repair is not null)
            {
                replay["only"] = new RubyArray(repair.Select(item => (RubyValue)new RubyArray { item, 1 }));
            }

            return replay;
        }

        string why = pick.Result == PickResult.NoPage ? "no page of its event shows" : $"page {pick.PageNo + 1} shows, which writes none of its step";
        if (repair is not null)
        {
            return new RubyHash { { "do", "done" }, { "why", why } };
        }

        return Wait(entry, own.Reads, why);
    }

    /// <summary>
    /// Makes the page the player's game shows the run's sibling when both are reward pages of one
    /// event that differ by side, so a player of the other side plays their own side's page and
    /// gets its reward, such as the first camp's tent ("Own side's tent", user 2026-12-21).
    /// </summary>
    /// <remarks>
    /// The other side's page writes none of the run's step, so without this the run would wait for
    /// a page the player's game never shows.
    /// </remarks>
    /// <param name="site">Where the run started.</param>
    /// <param name="pick">The page the player's game shows.</param>
    /// <returns>The pick, a sibling for the other side's reward page.</returns>
    private PagePick OwnSidesPage(ReplaySite site, PagePick pick) =>
        pick.Result == PickResult.OtherPage && Catchup?.SidePages is { } sides && sides.TryGetValue(site.ToString(), out string? run)
            && sides.TryGetValue(ReplaySite.Page(site.MapId, site.EventId, pick.PageNo).ToString(), out string? shown) && shown != run
            ? pick with { Result = PickResult.Sibling }
            : pick;

    /// <summary>
    /// Keeps a run the player's values do not replay waiting for one of their own things it read,
    /// or gives it up at once when none of them can change, so the catch-up pays its step from the
    /// tables.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <param name="reads">The player's own things it read, each with the value read.</param>
    /// <param name="why">Why it is not replayed.</param>
    /// <returns>The answer: pending.</returns>
    private RubyHash Wait(ReplayEntry entry, IReadOnlyDictionary<string, string> reads, string why)
    {
        if (_log.Pend(entry, reads))
        {
            Log.Write($"replay: entry {entry.Id} of {entry.Site} waits, {why}");
        }
        else
        {
            _givenUp++;
            Log.Write($"replay: entry {entry.Id} of {entry.Site} is not replayed, {why}, and nothing of the player's own it read can change, so it is given up; {GivenUpPay(entry)}");
        }

        return new RubyHash { { "do", "pending" }, { "why", why } };
    }

    /// <summary>
    /// Decides a silent run of the history's key items: its own page is replayed, whatever page the
    /// player's values show, since today's values show the event's later pages; no step of the log
    /// claims it, as the bag check alone decides that its item is missing. A run that would give
    /// back a key item the save held since by the same gift is done without a replay, as the player
    /// gave it away or used it.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <returns>The answer.</returns>
    private RubyHash DecideHistory(ReplayEntry entry)
    {
        int[] held = [.. entry.Only.Where(pair => pair.Value > 0 && _log.Held(pair.Key, entry.Site)).Select(pair => pair.Key)];
        if (held.Length > 0)
        {
            _log.HistoryDone(entry);
            return new RubyHash { { "do", "done" }, { "why", $"the save held the key items {string.Join(", ", held)} since, so a loss of them is the player's own" } };
        }

        EventStore store = Events().Store;
        if (!store.IsUsable)
        {
            Refuse(entry, $"there is no events database: {store.Problem}");
            return new RubyHash { { "unknown", true } };
        }

        Log.Write($"replay: entry {entry.Id} of {entry.Site} plays silently, keeping the key items {string.Join(", ", entry.Only.Select(pair => pair.Key))} alone");
        return new RubyHash
        {
            { "do", "replay" }, { "page", entry.Site.IsCommon ? RubyNil.Value : entry.Site.PageNo + 1 }, { "sibling", false },
            { "inputs", ReplayEntry.InputsArray(entry.Inputs) }, { "recorded", ReplayEntry.InputsArray(entry.Inputs) },
            { "only", new RubyArray(entry.Only.Select(pair => (RubyValue)new RubyArray { pair.Key, pair.Value })) },
        };
    }

    /// <summary>
    /// Logs why a run the player's game cannot decide yet waits, once for each reason.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <param name="why">Why it waits.</param>
    private void Refuse(ReplayEntry entry, string why)
    {
        if (_refusals.GetValueOrDefault(entry.Id) == why)
        {
            return;
        }

        _refusals[entry.Id] = why;
        Log.Write($"replay: entry {entry.Id} of {entry.Site} cannot be decided yet and waits while the later runs go on, {why}");
    }

    /// <summary>
    /// Finds the inputs a replay takes from the opener's record: all but the answers of the choices
    /// that are the receiver's (rule 4, answer 11), whose answers do different things to the
    /// receiver's own things by the scopes read last; all answers of a derived entry and of a run
    /// that gave or used up a found item.
    /// </summary>
    /// <remarks>
    /// A found item reaches every player, so the receiver gets what the opener got the way the opener
    /// answered, as a player caught up past a trade gets its item without being asked (user decision
    /// 2026-11-05).
    /// </remarks>
    /// <param name="entry">The run's entry.</param>
    /// <param name="recorded">The entry's inputs, see <see cref="Renamed"/>.</param>
    /// <param name="match">The events database's pages.</param>
    /// <returns>The inputs, <see langword="null"/> while the run holds a choice and no scopes were read.</returns>
    private IReadOnlyList<ReplayInput>? OpenersInputs(ReplayEntry entry, IReadOnlyList<ReplayInput> recorded, PageMatch match)
    {
        string[] choices = [.. recorded.Where(input => input.Kind == ChoiceInput).Select(input => input.At).Distinct(StringComparer.Ordinal)];
        if (choices.Length == 0 || entry.Derived || entry.Found)
        {
            return recorded;
        }

        if (_scopes is not { } held)
        {
            return null;
        }

        string site = entry.Site.ToString();
        string[] unknown = [.. choices.Where(at => match.ChoiceOf(at) is null)];
        if (unknown.Length > 0)
        {
            Log.Write($"replay: entry {entry.Id} of {entry.Site} takes the opener's answers at {string.Join(", ", unknown)}, which the events database holds no choice of");
        }

        HashSet<string> asked = new(choices.Where(at => match.IsReceivers(entry.Site, at, key => IsOwn(held.Scopes.ScopeOf(key, site)))), StringComparer.Ordinal);
        if (asked.Count > 0)
        {
            Log.Write($"replay: entry {entry.Id} of {entry.Site} asks the player the choices at {string.Join(", ", asked)}, whose answers differ in their own things");
        }

        return [.. recorded.Where(input => input.Kind != ChoiceInput || !asked.Contains(input.At))];
    }

    /// <summary>
    /// Names the inputs of an entry as the inputs name them now: one an earlier release named by its
    /// command's place among the kept commands by the database's command there (see
    /// <see cref="PageMatch.RenamedEarlierInput"/>); one the database holds no command of is dropped.
    /// </summary>
    /// <remarks>
    /// Saves and the relay keep the entries of earlier releases waiting, whose replays would otherwise
    /// ask every choice, draw anew and win every battle.
    /// </remarks>
    /// <param name="entry">The run's entry.</param>
    /// <param name="match">The events database's pages.</param>
    /// <returns>The inputs, in their order.</returns>
    private IReadOnlyList<ReplayInput> Renamed(ReplayEntry entry, PageMatch match)
    {
        var inputs = new List<ReplayInput>();
        var dropped = new List<string>();
        foreach (ReplayInput input in entry.Inputs)
        {
            if (StoryPlain.TryParsePlace(input.At, out _, out _, out _) || !StoryPlain.TryParseEarlierPlace(input.At, out _, out _))
            {
                inputs.Add(input);
            }
            else if (match.RenamedEarlierInput(input.At, input.Kind) is { } at)
            {
                inputs.Add(input with { At = at });
            }
            else
            {
                dropped.Add(input.At);
            }
        }

        if (dropped.Count > 0)
        {
            Log.Write($"replay: entry {entry.Id} of {entry.Site} drops the opener's inputs at {string.Join(", ", dropped)}, an earlier release's places the events database holds no command at");
        }

        return inputs;
    }

    /// <summary>
    /// Answers <see cref="ReplayDoneTopic"/>: takes the run off the queue, logs a replay that reached
    /// the step's writes and tells its notice, or keeps one that did not waiting, counting one that
    /// failed, and gives up at once one that could not start; one that asks while another waits for
    /// the player's answer waits for that answer.
    /// </summary>
    /// <remarks>
    /// A replay can fail after it kept its changes, so "reached" wins over "failed"; replaying it
    /// again would give the player its gains twice.
    /// </remarks>
    /// <param name="request">The replay's end.</param>
    /// <returns>{"notice", "given_up" (how many runs were given up since the game started)}.</returns>
    private RubyHash ReplayDone(RubyHash request)
    {
        ReplayEntry entry = ReplayEntry.Read(request["entry"]);
        if (request["later"] is RubyBool { Flag: true })
        {
            _log.Hold(entry, RunHold.Question);
            Log.Write($"replay: entry {entry.Id} of {entry.Site} asks the player and waits until they answered the question another replay asks");
            return DoneAnswer(null);
        }

        ReplayEntry queued = _log.Queued.FirstOrDefault(waiting => waiting.Id == entry.Id) ?? entry;
        _log.Taken(entry);
        if (request["reached"] is RubyBool { Flag: true })
        {
            _log.NoteKeyItemsHeld(entry.Site, FoundChanges(request["found"], false).Where(change => change.Value > 0).Select(change => change.Key));
        }

        if (entry.Only.Count > 0)
        {
            EndHistory(entry, request);
            return DoneAnswer(null);
        }

        if (_log.RepairOf(entry.Id) is not null)
        {
            bool kept = request["reached"] is RubyBool { Flag: true };
            EndRepair(queued, kept ? [.. FoundChanges(request["found"], false)] : [], kept ? "its replay kept nothing of it" : "its replay did not reach its step");
            return DoneAnswer(null);
        }

        if (request["unplayable"] is RubyString { Text: var why })
        {
            _log.GiveUp(entry);
            _givenUp++;
            Log.Write($"replay: entry {entry.Id} of {entry.Site} cannot be replayed, {why}, and is given up; {GivenUpPay(entry)}");
            return DoneAnswer(null);
        }

        if (request["reached"] is not RubyBool { Flag: true })
        {
            Dictionary<string, string> reads = StoryPlain.ThingTextsOf(request["reads"]);
            bool failed = request["failed"] is RubyBool { Flag: true };
            if (!RunLog.CanWake(reads))
            {
                _log.GiveUp(entry);
                _givenUp++;
                Log.Write($"replay: entry {entry.Id} of {entry.Site} {(failed ? "failed" : "did not reach its step")} and nothing of the player's own it read can change, so it is given up; {GivenUpPay(entry)}");
                return DoneAnswer(null);
            }

            if (!failed)
            {
                _log.Pend(entry, reads);
                Log.Write($"replay: entry {entry.Id} of {entry.Site} did not reach its step and waits");
                return DoneAnswer(null);
            }

            int count = _log.Failed(entry, reads);
            if (count < RunLog.FailuresAllowed)
            {
                Log.Write($"replay: entry {entry.Id} of {entry.Site} failed ({count} of {RunLog.FailuresAllowed} times) and waits");
            }
            else
            {
                _givenUp++;
                Log.Write($"replay: entry {entry.Id} of {entry.Site} failed {count} times and is given up; {GivenUpPay(entry)}");
            }

            return DoneAnswer(null);
        }

        Dictionary<StoryKey, string> found = ReplayEntry.KeysOf(request["before"]);
        _log.Replayed(entry, entry.Keys.ToDictionary(pair => pair.Key, pair => found.GetValueOrDefault(pair.Key, pair.Value)));
        if (StoryTrack.IsTrackStream(entry.Stream) && !entry.Site.IsGame)
        {
            _log.KeyItems(queued, FoundChanges(request["found"], false));
        }

        IReadOnlyList<ReplayHolding> had = ReplayNotice.Read(request["had"]);
        IReadOnlyList<ReplayHolding> has = ReplayNotice.Read(request["has"]);
        string? notice = ReplayNotice.Text(entry, had, has);
        Log.Write($"replay: entry {entry.Id} of {entry.Site} replayed{(notice is null ? string.Empty : $": {notice}")}");
        if (!ReplayNotice.IsCaughtUp(entry))
        {
            return DoneAnswer(notice);
        }

        _caughtUp.AddRange(ReplayNotice.Changes(had, has));
        return DoneAnswer(null);
    }

    /// <summary>
    /// Takes the summed notice of the runs the player caught up with since it was told last.
    /// </summary>
    /// <returns>The notice, <see langword="null"/> for none.</returns>
    private string? CaughtUpNotice()
    {
        string? notice = ReplayNotice.CaughtUp(_caughtUp);
        _caughtUp.Clear();
        if (notice is not null)
        {
            Log.Write($"replay: told the runs the player caught up with in one notice: {notice}");
        }

        return notice;
    }

    /// <summary>
    /// Ends a silent run of the history's key items, without a notice (user decision 2026-11-13): one
    /// that changed its item is done, and logs what it gave or took; any other is given up at once,
    /// and the catch-up gives or takes the item from its tables.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <param name="request">The replay's end.</param>
    private void EndHistory(ReplayEntry entry, RubyHash request)
    {
        if (request["reached"] is RubyBool { Flag: true })
        {
            _log.HistoryDone(entry);
            KeyValuePair<int, int>[] changes = [.. FoundChanges(request["found"], false)];
            string made = changes.Length == 0 ? "changed nothing, as the bag had come to hold what it keeps meanwhile"
                : string.Join(", ", changes.Select(change => change.Value > 0 ? $"gave the key item {change.Key} back to the bag" : $"took the key item {change.Key}, which the story used up, from the bag"));
            Log.Write($"replay: entry {entry.Id} of {entry.Site} {made}");
            return;
        }

        string why = request["unplayable"] is RubyString { Text: var unplayable } ? $"cannot be replayed, {unplayable}" : request["failed"] is RubyBool { Flag: true } ? "failed" : "did not change its key item";
        _log.HistoryFailed(entry);
        _givenUp++;
        Log.Write($"replay: entry {entry.Id} of {entry.Site} {why} and is given up; the catch-up {(entry.Only.Any(pair => pair.Value > 0) ? "gives" : "takes")} the key items {string.Join(", ", entry.Only.Select(pair => pair.Key))} from its tables");
    }

    /// <summary>
    /// Ends the replay of a run the bag check handed back, see <see cref="RunLog.EndRepair"/>: counts
    /// and logs each key item it gave back, and logs each it did not, the run given up for it once it
    /// failed <see cref="RunLog.FailuresAllowed"/> times.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <param name="changes">The key items the replay gave or used up.</param>
    /// <param name="why">Why an item did not come back.</param>
    private void EndRepair(ReplayEntry entry, IReadOnlyCollection<KeyValuePair<int, int>> changes, string why)
    {
        foreach (KeyItemRepair end in _log.EndRepair(entry, changes))
        {
            if (end.GaveBack)
            {
                _keyItemRepairs++;
                Log.Write($"replay: entry {entry.Id} of {entry.Site} gave the key item {end.Item} back to the bag");
            }
            else if (end.GivenUp)
            {
                Log.Write($"replay: entry {entry.Id} of {entry.Site} did not give the key item {end.Item} back in {end.Tries} replays, the last as {why}, so the bag check gives it up");
            }
            else
            {
                Log.Write($"replay: entry {entry.Id} of {entry.Site} did not give the key item {end.Item} back ({end.Tries} of {RunLog.FailuresAllowed} tries), {why}");
            }
        }
    }

    /// <summary>
    /// Tells what takes the step of a run given up instead of its replay.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <returns>The text.</returns>
    private static string GivenUpPay(ReplayEntry entry) => StoryTrack.IsTrackStream(entry.Stream)
        ? "the catch-up gives its rewards and companion joins from its tables"
        : "only the player's own run of its event takes its step";

    /// <summary>
    /// Answers a replay's end, see <see cref="ReplayDone"/>.
    /// </summary>
    /// <param name="notice">The notice, <see langword="null"/> for none.</param>
    /// <returns>{"notice", "given_up"}.</returns>
    private RubyHash DoneAnswer(string? notice) => new() { { "notice", notice is null ? RubyNil.Value : notice }, { "given_up", _givenUp } };

    /// <summary>
    /// Answers <see cref="ReplayDueTopic"/>.
    /// </summary>
    /// <param name="request">{"values"}.</param>
    /// <returns>The entries to take again, or the values lacking.</returns>
    private RubyValue ReplayDue(RubyHash request)
    {
        Dictionary<string, string> values = StoryPlain.ThingTextsOf(request["values"]);
        IEnumerable<string> bag = _log.KeyItemGifts.Where(gift => gift.Tries < RunLog.FailuresAllowed).Select(gift => StoryPlain.BagOf(gift.Item));
        string[] lacking = [.. _log.PendingReads().Concat(bag).Where(name => !values.ContainsKey(name))];
        if (lacking.Length > 0 && values.Count == 0)
        {
            return NeedsOf(lacking);
        }

        IReadOnlyList<ReplayEntry> due = _log.Due(name => values.GetValueOrDefault(name));
        foreach (ReplayEntry entry in due)
        {
            Log.Write($"replay: entry {entry.Id} of {entry.Site} waited, and what it read changed");
        }

        var repairs = _log.RepairKeyItems(item => values.TryGetValue(StoryPlain.BagOf(item), out string? held) && long.TryParse(held, NumberStyles.Integer, CultureInfo.InvariantCulture, out long count) ? count : null);
        foreach ((ReplayEntry entry, IReadOnlyList<KeyItemGift> items) in repairs)
        {
            Log.Write($"replay: the bag lacks the key items {string.Join(", ", items.Select(gift => $"{gift.Item} (try {gift.Tries} of {RunLog.FailuresAllowed})"))}, which entry {entry.Id} of {entry.Site} gave, so its run is replayed again");
        }

        return new RubyArray(repairs.Select(repair => repair.Entry).Concat(due).Select(entry => (RubyValue)entry.Write()));
    }

    /// <summary>
    /// Tells how the runs handed to the player stand: how many wait, to be taken or for their own
    /// things, how long the oldest of them waits, and how many were given up and repaired.
    /// </summary>
    /// <returns>The text, such as "2 replays waiting, the oldest for 3 min, 1 given up, 1 repaired".</returns>
    private string SyncSummary()
    {
        long now = _context.Frame;
        HashSet<string> waiting = [.. _log.WaitingIds()];
        foreach (string id in _waitingSince.Keys.Where(id => !waiting.Contains(id)).ToList())
        {
            _waitingSince.Remove(id);
        }

        foreach (string id in waiting)
        {
            _waitingSince.TryAdd(id, now);
        }

        int givenUp = _log.Pending.Count(run => _log.GivenUp(run.Entry.Id));
        string oldest = waiting.Count == 0 ? string.Empty : $", the oldest for {(now - _waitingSince.Values.Min()) / SummaryFrames} min";
        return $"{waiting.Count} replays waiting{oldest}, {givenUp} given up, {Repairs() + _keyItemRepairs} repaired";
    }

    /// <summary>
    /// Writes the line of how the runs handed to the player stand once a minute, while any waits,
    /// was given up or repaired, and once more as that ends.
    /// </summary>
    private void Summarize()
    {
        if (_context.Frame - _summarizedAt < SummaryFrames)
        {
            return;
        }

        _summarizedAt = _context.Frame;
        string summary = SyncSummary();
        if (summary == _summarized && summary.StartsWith("0 replays waiting, 0 given up, 0 repaired", StringComparison.Ordinal))
        {
            return;
        }

        _summarized = summary;
        Log.Write($"sync: {summary}");
    }

    /// <summary>
    /// Answers <see cref="ReplayLogTopic"/>: takes the save's log, or begins one at its place, and
    /// hands the story's batches the save kept to the track.
    /// </summary>
    /// <param name="request">{"log", "place", "outbox"}.</param>
    /// <returns>The runs that wait to be taken.</returns>
    private RubyArray LoadLog(RubyHash request)
    {
        _track.RestoreOutbox(request["outbox"]);
        RunPlace? place = ReplayEntry.PlaceOf(request["place"]);
        _refusals.Clear();
        _asked.Clear();
        _caughtUp.Clear();
        if (request["log"].IsNil)
        {
            _log = RunLog.Begin(place);
            Log.Write($"replay: began the log of a save at its place {(place is null ? "unknown" : string.Join("/", place.Markers))}");
        }
        else
        {
            try
            {
                _log = RunLog.Read(request["log"]);
                Log.Write($"replay: read the log of the save, {_log.Steps.Count} steps, {_log.Pending.Count} runs waiting for the player's own things and {_log.Queued.Count} to take");
                if (_log.JudgedAgain > 0)
                {
                    Log.Write($"replay: {_log.JudgedAgain} runs the save kept waiting on nothing of the player's own that can change are taken again under the current rules");
                }
            }
            catch (RubyValueException ex)
            {
                _log = RunLog.Begin(place);
                Log.Write($"replay: the log of the save does not read, so it begins anew at its place: {ex.Message}");
            }
        }

        return new RubyArray(_log.Queued.Select(entry => (RubyValue)entry.Write()));
    }

    /// <summary>
    /// Answers <see cref="ReplayLogSaveTopic"/>: drops the steps the save passed, then writes the log.
    /// </summary>
    /// <returns>The log, see <see cref="RunLog.Write"/>.</returns>
    private RubyHash SaveLog()
    {
        int dropped = _log.DropPassed();
        if (dropped > 0)
        {
            Log.Write($"replay: dropped {dropped} steps the save passed on the world's track, {_log.Steps.Count} stay in its log");
        }

        return _log.Write();
    }

    /// <summary>
    /// Reads the keys a run changed.
    /// </summary>
    /// <param name="value">[kind, key, before, after] each, see <see cref="StoryPlain"/>.</param>
    /// <returns>Each key with its values as the tracks write them, empty for a value no story carries.</returns>
    /// <exception cref="BridgeRequestException">A change is no key with two values.</exception>
    private static IEnumerable<(StoryKey Key, string Before, string After)> ChangesOf(RubyValue value)
    {
        foreach (RubyValue change in value.AsArray())
        {
            RubyArray fields = change is RubyArray { Count: 4 } found ? found : throw new BridgeRequestException("A changed key is [kind, key, before, after].");
            StoryKey key = StoryPlain.KeyOf(fields[0], fields[1]);
            yield return (key, StoryPlain.TextOf(key, fields[2]) ?? string.Empty, StoryPlain.TextOf(key, fields[3]) ?? string.Empty);
        }
    }

    /// <summary>
    /// Answers the things a request lacked.
    /// </summary>
    /// <param name="names">Their names, as the save's log keeps them.</param>
    /// <returns><c>{"needs"=>[[kind, key], ...]}</c>.</returns>
    private static RubyHash NeedsOf(IEnumerable<string> names) => new() { { "needs", new RubyArray(names.Select(name => (RubyValue)StoryPlain.ThingOf(name))) } };

    /// <summary>
    /// The player's own values a request holds, noting those read and those it lacks.
    /// </summary>
    /// <param name="values">The values by name, as the save's log keeps them.</param>
    private sealed class OwnValues(IReadOnlyDictionary<string, string> values) : IReplayState
    {
        /// <summary>
        /// Gets the values read that the request lacks, by name.
        /// </summary>
        public SortedSet<string> Missing { get; } = new(StringComparer.Ordinal);

        /// <summary>
        /// Gets the values read that the request held.
        /// </summary>
        public Dictionary<string, string> Reads { get; } = new(StringComparer.Ordinal);

        /// <inheritdoc />
        public bool Switch(long id) => Read(string.Create(CultureInfo.InvariantCulture, $"s{id}")) == StoryPlain.OnText;

        /// <inheritdoc />
        public long? Variable(long id) => Read(string.Create(CultureInfo.InvariantCulture, $"v{id}")) is { } value ? ReplayView.WholeOf(value) : 0;

        /// <inheritdoc />
        public bool PersonalSwitch(long id) => false;

        /// <inheritdoc />
        public bool PersonalVariable(long id) => false;

        /// <inheritdoc />
        public bool SelfSwitch(int map, int eventId, string letter) => Read(StoryKey.SelfSwitch(map, eventId, letter).ToString()) == StoryPlain.OnText;

        /// <inheritdoc />
        public bool InParty(int actor) => Read(string.Create(CultureInfo.InvariantCulture, $"{StoryPlain.ActorKind}{actor}")) == StoryPlain.OnText;

        /// <summary>
        /// Reads a value, noting it.
        /// </summary>
        /// <param name="name">Its name.</param>
        /// <returns>The value, <see langword="null"/> when the request lacks it.</returns>
        private string? Read(string name)
        {
            if (values.TryGetValue(name, out string? value))
            {
                return Reads[name] = value;
            }

            Missing.Add(name);
            return null;
        }
    }
}
