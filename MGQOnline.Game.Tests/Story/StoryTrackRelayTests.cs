//----------------------------------------------------------------
//  StoryTrackRelayTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-20: Checked that none of the writes of an event the crash guard ended reach another game
//      Paulinchen  2026-11-18: Expected a frozen fight to reach the other game without the story values its earlier release's record held
//      Paulinchen  2026-11-13: Checked that a watcher keeps the story values a won telling's scene showed and puts back those of a lost boss fight but its affection
//                            - Checked that the game's retry of a lost battle drops the lost attempt's battle writes and sends the won attempt's
//                            - Named the lost battle whose writes go but its affection a raid boss fight that waits to be fought again
//                            - Checked that an event's writes reach the other game as one batch at its end, a lost battle's only with its affection, a save's mid-event after a crash and a parallel loop's after ten seconds
//                            - Checked F68's case: a lost Cup final sends no step and takes the world's Cup win later
//                            - Checked that a save of two sessions and a save made before the first state reach the relay complete
//                            - Walked the track as it hands each entry on at once
//                            - Checked that a run reaches the other game though the relay restarted between its writes and its entry
//                            - Checked that a write a save kept reaches the relay after a crash, but never from an older save or another player's
//      Paulinchen  2026-11-11: Told the level after entering, as the catch-up's look does
//      Paulinchen  2026-11-06: Ran the harness next to it
//      Paulinchen  2026-11-05: Checked the keys and values one game's scripts hand over reaching the other game's scripts as the same values, in the track and in a run
//      Paulinchen  2026-10-31: Checked a run one game hands over reaching the other through the relay's walk, once
//      Paulinchen  2026-10-23: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text.Json;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Story;

namespace MGQOnline.Game.Tests.Story;

/// <summary>
/// Plays two games' tracks against the relay's own story tracks, run by Node through
/// track_harness.mjs next to this file, so the frames both sides write are the ones the other reads.
/// Skipped where Node is not installed.
/// </summary>
public sealed class StoryTrackRelayTests : IDisposable
{
    /// <summary>
    /// The relay's tracks in Node.
    /// </summary>
    private readonly Process? relay;

    /// <summary>
    /// The games by their player's id.
    /// </summary>
    private readonly Dictionary<string, (StoryTrack Track, Game Host)> games = [];

    /// <summary>
    /// Starts the relay's tracks, when Node is there.
    /// </summary>
    public StoryTrackRelayTests()
    {
        string? root = RepositoryRoot();
        if (root is null)
        {
            return;
        }

        try
        {
            relay = Process.Start(new ProcessStartInfo("node", $"\"{Path.Combine(root, "MGQOnline.Game.Tests", "Story", "track_harness.mjs")}\"")
            {
                RedirectStandardInput = true,
                RedirectStandardOutput = true,
                UseShellExecute = false,
                WorkingDirectory = root,
            });
        }
        catch (System.ComponentModel.Win32Exception)
        {
            relay = null;
        }
    }

    /// <inheritdoc />
    public void Dispose()
    {
        if (relay is null)
        {
            return;
        }

        relay.StandardInput.Close();
        relay.WaitForExit(5000);
        relay.Dispose();
    }

    /// <summary>
    /// Asserts that the first game starts the world's story from its seed, that the second plays on
    /// the world's track with the seed's values dropped, that a write reaches the other game as a
    /// push, that a one-way key the writer lowers comes back as the relay's value, that a key without
    /// a row stays the writer's own, and that a telling the other watches reaches it.
    /// </summary>
    [Fact]
    public void TwoGames_PlayOneStoryOnTheRelaysTracks()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5", ["s7096"] = "0", ["s8000"] = "1" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n3" });
        TrackState started = alice.Take()!.State!;
        TrackState placed = bob.Take()!.State!;

        alice.Write([new StoryWrite("v1001", "n6", "map:7:39:1"), new StoryWrite("s8000", "0", "map:7:39:1")]);
        Pump();
        StoryTake pushed = bob.Take()!;
        alice.Write([new StoryWrite("v1001", "n4", "map:7:39:1")]);
        Pump();
        StoryTake answered = alice.Take()!;
        StoryRefusal[] refusals = [.. alice.TakeRefusals()];

        alice.Tell("map:7:39:1", 7);
        Pump();
        bob.Watch(0);
        Pump();
        alice.Tell(null, 7);
        Pump();

        Assert.Equal(("started", "n5", false), (started.Why, started.Keys["v1001"], started.Keys.ContainsKey("s8000")));
        Assert.Equal(("sync", StoryTrack.WorldTrack, "n5"), (placed.Why, placed.Track, placed.Keys["v1001"]));
        Assert.Equal([new("v1001", "n6")], pushed.Keys);
        Assert.Equal([new("v1001", "n6")], answered.Keys);
        Assert.Equal(["s8000 personal", "v1001 one_way"], refusals.Select(refusal => $"{refusal.Key} {refusal.Code}"));
        Assert.Equal((true, 0, alice.TrackRev), (alice.TellingGranted is null, bob.Tellings.Count, bob.Told[0]));
        Assert.Contains(games["b2"].Host.Received, frame => frame.Contains("\"t\":\"watch\"", StringComparison.Ordinal) && frame.Contains("\"watching\":true", StringComparison.Ordinal));
    }

    /// <summary>
    /// Asserts that a run one game hands over after its writes reaches the other game's walk with its
    /// opener, and its own too, and that the same run of a second opener, whose writes changed
    /// nothing, reaches nobody.
    /// </summary>
    [Fact]
    public void TwoGames_HandARunOverThroughTheRelaysTrack()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });

        alice.Write([new StoryWrite("v1001", "n6", "map:7:39:1")]);
        alice.Hand(Run("gift"), "Ana");
        bob.Write([new StoryWrite("v1001", "n6", "map:7:39:1")]);
        bob.Hand(Run("again"), "Bo");
        Pump();
        ReplayEntry? received = bob.NextRun();
        ReplayEntry? own = alice.NextRun();
        ReplayEntry? after = bob.NextRun();
        Pump();

        Assert.Equal(("gift", "Ana", "raid:w1:world"), (received?.Id, received?.Opener, received?.Stream));
        Assert.Equal("gift", own?.Id);
        Assert.Null(after);
        Assert.Contains(games["b2"].Host.Received, frame => frame.Contains("\"id\":\"again\",\"n\":null", StringComparison.Ordinal));
    }

    /// <summary>
    /// Asserts that a run whose writes the relay kept before it restarted still reaches the other
    /// game once both games joined the relay again and the run's entry came.
    /// </summary>
    [Fact]
    public void TwoGames_HandARunOverThoughTheRelayRestartedBetweenItsWritesAndItsEntry()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });

        alice.Write([new StoryWrite("v1001", "n6", "map:7:39:1")]);
        Pump();
        Restart();
        alice.Hand(Run("gift"), "Ana");
        Pump();
        ReplayEntry? received = bob.NextRun();

        Assert.Equal(("gift", "Ana"), (received?.Id, received?.Opener));
    }

    /// <summary>
    /// Asserts that a write the relay never took before the game crashed, but the save kept, reaches
    /// the relay and the other game once the save loads again.
    /// </summary>
    [Fact]
    public void AGame_SendsTheWriteItsSaveKeptAfterACrash()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();

        alice.Connection(false);
        alice.Write([new StoryWrite("v1062", "n7", "map:7:39:1")]);
        RubyValue saved = alice.SaveOutbox();
        StoryTrack loaded = Reload("a1", saved);

        Assert.Equal([new("v1062", "n7")], bob.Take()!.Keys);
        Assert.Equal(0, loaded.Unanswered);
    }

    /// <summary>
    /// Asserts that a save holding the batch of the session before and two of its own, all written
    /// while the relay was out of reach, reaches the relay and the other game complete.
    /// </summary>
    [Fact]
    public void ASaveOfTwoSessions_ReachesTheRelayCompleteAfterAnOutage()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();

        alice.Connection(false);
        alice.Write([new StoryWrite("v1062", "n7", "map:7:39:1")]);
        StoryTrack loaded = Reload("a1", alice.SaveOutbox(), connect: false);
        loaded.Write([new StoryWrite("s31", "1", "map:7:39:1")]);
        loaded.Write([new StoryWrite("s7096", "1", "map:7:39:1")]);
        Reload("a1", loaded.SaveOutbox());

        Assert.Equal(["s31 1", "s7096 1", "v1062 n7"], bob.Take()!.Keys.Select(key => $"{key.Key} {key.Value}").Order());
        Assert.DoesNotContain(games["a1"].Host.Received, frame => frame.Contains("\"code\":\"stale\"", StringComparison.Ordinal));
    }

    /// <summary>
    /// Asserts that a write made after loading a save, before the relay told the game anything, and
    /// kept by the next save reaches the relay once that save loads.
    /// </summary>
    [Fact]
    public void ASaveMadeBeforeTheFirstState_SendsItsWrite()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();

        StoryTrack loaded = Reload("a1", alice.SaveOutbox(), connect: false);
        loaded.Write([new StoryWrite("v1062", "n7", "map:7:39:1")]);
        Reload("a1", loaded.SaveOutbox());

        Assert.Equal([new("v1062", "n7")], bob.Take()!.Keys);
    }

    /// <summary>
    /// Asserts that a write a save kept goes in neither once the player played past it from another
    /// save, nor from that save copied to another player, so the world keeps the newer value.
    /// </summary>
    [Fact]
    public void AnOlderSave_NeverSendsTheWriteThePlayerPlayedPast()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });

        alice.Connection(false);
        alice.Write([new StoryWrite("v1062", "n7", "map:7:39:1")]);
        RubyValue older = alice.SaveOutbox();
        Reload("a1", RubyNil.Value).Write([new StoryWrite("v1062", "n9", "map:7:39:1")]);
        Pump();
        StoryTrack reloaded = Reload("a1", older);
        StoryTrack copied = Reload("b2", older);
        Join("c3", 2, false, new Dictionary<string, string> { ["v1001"] = "n5" });

        Assert.Equal("n9", games["c3"].Track.Take()!.State!.Keys["v1062"]);
        Assert.Equal((0, 0), (reloaded.Unanswered, copied.Unanswered));
        Assert.Equal(2, games.Values.Sum(game => game.Host.Received.Count(frame => frame.Contains("\"code\":\"stale\"", StringComparison.Ordinal))));
    }

    /// <summary>
    /// Asserts that a story event's writes, made over several frames, reach no other game while it
    /// runs and reach it together as one batch once it ends.
    /// </summary>
    [Fact]
    public void AWonEvent_ReachesTheOtherGameAsOneBatchAtItsEnd()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();
        int Answers() => games["a1"].Host.Received.Count(frame => frame.Contains("\"t\":\"answer\"", StringComparison.Ordinal));

        alice.Hold(1, false, 10, [new StoryWrite("v1062", "n5", "map:7:39:1")]);
        alice.Hold(1, false, 11, [new StoryWrite("s7096", "1", "map:7:39:1")]);
        alice.Hold(1, false, 90, [new StoryWrite("v1062", "n7", "map:7:39:1"), new StoryWrite("v1001", "n6", "map:7:39:1")]);
        Pump();
        StoryTake? during = bob.Take();
        int answered = Answers();
        alice.EndRun(1);
        Pump();

        Assert.Null(during);
        Assert.Equal(1, Answers() - answered);
        Assert.Equal(["s7096 1", "v1001 n6", "v1062 n7"], bob.Take()!.Keys.Select(key => $"{key.Key} {key.Value}").Order());
    }

    /// <summary>
    /// Asserts that the writes a story event made before the raid boss fight the player lost, which
    /// waits to be fought again, never reach another game, while the affection it raised does (user
    /// decisions 2026-11-13).
    /// </summary>
    [Fact]
    public void ALostBossFight_SendsOnlyTheAffectionItsEventRaised()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();

        alice.Hold(1, false, 10, [new StoryWrite("v1062", "n7", "map:7:39:1"), new StoryWrite("s7096", "1", "map:7:39:1"), new StoryWrite("v3005", "n40", "map:7:39:1")]);
        alice.LoseRun(1, key => key.ToString() == "v3005");
        Pump();

        Assert.Equal([new("v3005", "n40")], bob.Take()!.Keys);
        Assert.Equal((0, 0), (alice.Held, alice.Unanswered));
    }

    /// <summary>
    /// Asserts that none of the writes of an event the crash guard ended after a script error reach
    /// another game, while the next event's do.
    /// </summary>
    [Fact]
    public void AnEventTheCrashGuardEnded_SendsNoneOfItsWrites()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();

        alice.Hold(1, false, 10, [new StoryWrite("v1062", "n7", "map:7:39:1"), new StoryWrite("s7096", "1", "map:7:39:1")]);
        alice.DropRun(1);
        alice.Hold(2, false, 12, [new StoryWrite("v1001", "n6", "map:7:40:1")]);
        alice.EndRun(2);
        Pump();

        Assert.Equal([new("v1001", "n6")], bob.Take()!.Keys);
        Assert.Equal((0, 0), (alice.Held, alice.Unanswered));
    }

    /// <summary>
    /// Asserts that a watcher of a telling keeps the story values the scene showed as the world's
    /// once the teller's event ended, and puts back none of them.
    /// </summary>
    [Fact]
    public void AWatcherOfAWonTelling_KeepsTheValuesTheSceneShowed()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        (StoryTrack alice, StoryTrack bob) = Watching();

        bob.View(0, [new(StoryKey.Variable(1062), "n0")]);
        alice.Hold(1, false, 10, [new StoryWrite("v1062", "n7", "map:7:39:1")]);
        alice.EndRun(1);
        alice.Tell(null, 7);
        Pump();
        bob.Watch(null);
        StoryTake laid = bob.Take()!;

        Assert.Equal([new("v1062", "n7")], laid.Keys);
        Assert.Equal([], bob.EndView(false, 30)!);
    }

    /// <summary>
    /// Asserts that a watcher of a telling whose raid boss fight the teller lost, which waits to be
    /// fought again, keeps none of the story values the scene showed before the battle once the
    /// telling ended, but the affection it raised, as the world keeps only that (user decisions
    /// 2026-11-13); while they watch, the scene's values stay.
    /// </summary>
    [Fact]
    public void AWatcherOfALostBossFight_KeepsOnlyTheAffectionTheSceneShowed()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        (StoryTrack alice, StoryTrack bob) = Watching();

        bob.View(0, [new(StoryKey.Variable(1062), "n0"), new(StoryKey.Variable(3005), "n30")]);
        alice.Hold(1, false, 10, [new StoryWrite("v1062", "n7", "map:7:39:1"), new StoryWrite("v3005", "n40", "map:7:39:1")]);
        alice.LoseRun(1, key => key.ToString() == "v3005");
        IReadOnlyList<KeyValuePair<StoryKey, string>>? whileWatching = bob.EndView(true, 20);
        alice.Tell(null, 7);
        Pump();
        bob.Watch(null);
        StoryTake laid = bob.Take()!;

        Assert.Null(whileWatching);
        Assert.Equal([new("v3005", "n40")], laid.Keys);
        Assert.Equal([new(StoryKey.Variable(1062), "n0")], bob.EndView(false, 30)!);
    }

    /// <summary>
    /// Asserts that the game's retry of a lost battle drops what the lost attempt's battle wrote,
    /// which the retry put back, while the event's writes before the battle and the won attempt's
    /// reach the other game as one batch at the event's end.
    /// </summary>
    [Fact]
    public void ARetriedBattle_SendsTheWonAttemptsWritesAlone()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();

        alice.Hold(1, false, 10, [new StoryWrite("v1062", "n7", "map:7:39:1")]);
        alice.Hold(1, false, 11, [new StoryWrite("s7096", "1", "game:troop")], battle: true);
        alice.RetryBattle(1);
        alice.Hold(1, false, 12, [new StoryWrite("v1001", "n6", "game:troop")], battle: true);
        alice.BattleGoesOn(1);
        alice.EndRun(1);
        Pump();

        Assert.Equal(["v1001 n6", "v1062 n7"], bob.Take()!.Keys.Select(key => $"{key.Key} {key.Value}").Order());
        Assert.Equal((0, 0), (alice.Held, alice.Unanswered));
    }

    /// <summary>
    /// Asserts F68's case, the Queen's Cup final lost in a loop: the step the loser's final set before
    /// Alma Elma's battle never reaches the world, and the world's Cup win reaches the loser, whose
    /// game no longer keeps that step as its own.
    /// </summary>
    [Fact]
    public void ALostCupFinal_TakesTheWorldsCupWinLater()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        alice.Take();
        bob.Take();

        alice.Hold(1, false, 10, [new StoryWrite("v1052", "n5", "map:483:86:1")]);
        alice.LoseRun(1, _ => false);
        int sent = alice.Unanswered;
        bob.Hold(1, false, 20, [new StoryWrite("v1052", "n5", "map:483:86:1"), new StoryWrite("v1052", "n6", "map:483:86:1")]);
        bob.EndRun(1);
        Pump();

        Assert.Equal(0, sent);
        Assert.Equal([new("v1052", "n6")], alice.Take()!.Keys);
    }

    /// <summary>
    /// Asserts that a save made while a story event runs keeps the event's writes so far, which
    /// reach the other game once the save loads after a crash.
    /// </summary>
    [Fact]
    public void ASaveMadeMidEvent_SendsTheEventsWritesAfterACrash()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();

        alice.Hold(1, false, 10, [new StoryWrite("v1062", "n7", "map:7:39:1")]);
        RubyValue saved = alice.SaveOutbox();
        Pump();
        StoryTake? before = bob.Take();
        Reload("a1", saved);

        Assert.Null(before);
        Assert.Equal([new("v1062", "n7")], bob.Take()!.Keys);
    }

    /// <summary>
    /// Asserts that a parallel event that never ends sends what it holds once it held it ten seconds.
    /// </summary>
    [Fact]
    public void AParallelLoop_SendsItsWritesAfterTenSeconds()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();

        alice.Hold(1, true, 100, [new StoryWrite("v1062", "n7", "ce:20")]);
        alice.SendLongHeld(100 + StoryTrack.ParallelHoldFrames - 1);
        Pump();
        StoryTake? early = bob.Take();
        alice.SendLongHeld(100 + StoryTrack.ParallelHoldFrames);
        Pump();

        Assert.Null(early);
        Assert.Equal([new("v1062", "n7")], bob.Take()!.Keys);
    }

    /// <summary>
    /// Asserts that the keys and values one game's scripts stage (a switch, a self switch, a whole
    /// number, a text, a Float and a frozen fight) reach the other game's scripts through the relay's
    /// track as the same values, the fight without the story values its record held (#92), and that a run handed over after them reaches the other game's replay with the
    /// same keys and start values.
    /// </summary>
    [Fact]
    public void TwoGames_CarryTheScriptsKeysAndValuesThroughTheRelaysTrack()
    {
        Assert.SkipWhen(relay is null, "Node is not installed.");
        StoryTrack alice = Join("a1", 0, true, StoryPlain.TextsOf(new RubyArray { new RubyArray { 1, 1001, 5 } }).ToDictionary(pair => pair.Key.ToString(), pair => pair.Value));
        StoryTrack bob = Join("b2", 1, false, []);
        alice.Take();
        bob.Take();
        RubyArray rows =
        [
            new RubyArray { 0, 7096, true }, new RubyArray { 2, new RubyArray { 231, 5, "B" }, true }, new RubyArray { 1, 1001, 6 },
            new RubyArray { 1, 1052, "アリス" }, new RubyArray { 1, 1062, new RubyHash { { "float", "2.5" } } },
            new RubyArray
            {
                3, 868, new RubyHash
                {
                    { "troop", 868 }, { "site", new RubyArray { "map", 138, 13, 1 } }, { "outer", new RubyArray { "map", 138, 13, 1 } }, { "scene", false },
                    { "tableau", new RubyArray { 138, new RubyArray { new RubyArray { 13, 32, 8, 2, 1, "$Sonya", 0, 0, 255, 0, 1, 1, 1 } }, new RubyArray() } },
                    { "spot", new RubyArray { 138, 30, 10, 8 } }, { "held", new RubyArray { new RubyArray { 1, 1075, 14 } } },
                }
            },
        ];
        RubyArray before = [new RubyArray { 0, 7096, false }, new RubyArray { 1, 1001, 5 }];
        RubyArray start = [new RubyArray { 1, 1052, "ルカ" }];

        alice.Write(StoryPlain.WritesOf(new RubyArray(rows.Select(row => (RubyValue)new RubyArray { row.AsArray()[0], row.AsArray()[1], row.AsArray()[2], new RubyArray { "map", 7, 39, 1 } }))));
        alice.Hand(ReplayEntry.Read(new RubyHash
        {
            { "id", "gift" }, { "site", new RubyArray { "map", 7, 39, 1 } }, { "stream", "story" }, { "scope", "world" }, { "opener", RubyNil.Value }, { "keys", before },
            { "place", new RubyArray { 5, 0, 0, 0 } }, { "start", start }, { "inputs", new RubyArray() }, { "derived", false },
        }), "Ana");
        Pump();
        RubyHash pushed = StoryPlain.TakeOf(bob.Take()!);
        RubyHash run = bob.NextRun()!.Write();
        rows[^1].AsArray()[2].AsHash()["held"] = new RubyArray();

        Assert.Equal(Sorted(rows), Sorted(pushed["keys"].AsArray()));
        Assert.Equal((Sorted(before), start), (Sorted(run["keys"].AsArray()), run["start"]));
    }

    /// <summary>
    /// Finds the repository's root folder above the tests.
    /// </summary>
    /// <returns>The folder, <see langword="null"/> when it is not found.</returns>
    private static string? RepositoryRoot()
    {
        for (DirectoryInfo? folder = new(AppContext.BaseDirectory); folder is not null; folder = folder.Parent)
        {
            if (File.Exists(Path.Combine(folder.FullName, "Relay", "core", "story_tracks.js")))
            {
                return folder.FullName;
            }
        }

        return null;
    }

    /// <summary>
    /// Makes the entry of a run of map 7's event 39 that changed variable 1001 from 5.
    /// </summary>
    /// <param name="id">The run's id.</param>
    /// <returns>The entry.</returns>
    private static ReplayEntry Run(string id)
    {
        StoryKey.TryParse("v1001", out StoryKey key);
        return new(id, ReplaySite.Page(7, 39, 0), "story", StoryScope.World, null, new Dictionary<StoryKey, string> { [key] = "n5" },
            new RunPlace([5, 0, 0, 0]), new Dictionary<StoryKey, string>(), [], false);
    }

    /// <summary>
    /// Orders rows by what they hold, as the relay may push them in another order.
    /// </summary>
    /// <param name="rows">The rows.</param>
    /// <returns>The rows in order.</returns>
    private static RubyArray Sorted(RubyArray rows) => new(rows.OrderBy(row => row.ToString(), StringComparer.Ordinal));

    /// <summary>
    /// Lets a game enter the world room, sync and hand the seed the relay asks for.
    /// </summary>
    /// <param name="player">The player's id.</param>
    /// <param name="seat">The game's seat.</param>
    /// <param name="fresh">Whether the game starts afresh.</param>
    /// <param name="seed">Its story.</param>
    /// <returns>The game's track.</returns>
    private StoryTrack Join(string player, int seat, bool fresh, Dictionary<string, string> seed)
    {
        var host = new Game(player);
        var track = new StoryTrack(host, () => $"{player}t");
        games[player] = (track, host);
        Step(new { op = "enter", player, seat });
        track.Enter(fresh, "w1");
        track.TakeLevel(new StoryLevel(10, null));
        track.Connection(true);
        Pump();
        Assert.True(track.NeedsSeed);
        track.Seed(seed);
        Pump();
        return track;
    }

    /// <summary>
    /// Joins two games, the first telling a story event the second watches.
    /// </summary>
    /// <returns>The teller's track and the watcher's.</returns>
    private (StoryTrack Teller, StoryTrack Watcher) Watching()
    {
        StoryTrack alice = Join("a1", 0, true, new Dictionary<string, string> { ["v1001"] = "n5" });
        StoryTrack bob = Join("b2", 1, false, new Dictionary<string, string> { ["v1001"] = "n5" });
        bob.Take();
        alice.Tell("map:7:39:1", 7);
        Pump();
        bob.Watch(0);
        Pump();
        return (alice, bob);
    }

    /// <summary>
    /// Ends a player's game, as a crash or the game closing does, and starts it again with a save
    /// loaded: the save's batches go to the new game's track before the story starts.
    /// </summary>
    /// <param name="player">The player's id.</param>
    /// <param name="saved">The batches the save kept, see <see cref="StoryTrack.SaveOutbox"/>.</param>
    /// <param name="connect">Whether the relay is in reach of the new game.</param>
    /// <returns>The new game's track.</returns>
    private StoryTrack Reload(string player, RubyValue saved, bool connect = true)
    {
        int seat = games.Keys.ToList().IndexOf(player);
        Step(new { op = "leave", player });
        var host = new Game(player);
        var track = new StoryTrack(host, () => $"{player}t");
        games[player] = (track, host);
        track.RestoreOutbox(saved);
        if (connect)
        {
            Step(new { op = "enter", player, seat });
        }

        track.Enter(false, "w1");
        track.TakeLevel(new StoryLevel(10, null));
        if (connect)
        {
            track.Connection(true);
            Pump();
        }

        return track;
    }

    /// <summary>
    /// Restarts the relay over its store: every game joins its world room again and syncs.
    /// </summary>
    private void Restart()
    {
        Step(new { op = "restart" });
        int seat = 0;
        foreach ((string player, (StoryTrack track, Game _)) in games)
        {
            Step(new { op = "enter", player, seat = seat++ });
            track.Connection(false);
            track.Connection(true);
        }

        Pump();
    }

    /// <summary>
    /// Hands the relay the frames the games sent, and the games the relay's answers, until none is left.
    /// </summary>
    private void Pump()
    {
        for (int round = 0; round < 20; round++)
        {
            (string Player, string Text)[] sent = [.. games.Values.SelectMany(game => game.Host.TakeSent().Select(text => (game.Host.Player, text)))];
            if (sent.Length == 0)
            {
                return;
            }

            foreach ((string player, string text) in sent)
            {
                Step(new { op = "frame", player, text = $"track {text}" });
            }
        }
    }

    /// <summary>
    /// Runs one step of the relay and hands each game the frames the relay sent it.
    /// </summary>
    /// <param name="step">The step.</param>
    private void Step(object step)
    {
        relay!.StandardInput.WriteLine(JsonSerializer.Serialize(step, step.GetType(), JsonSerializerOptions.Default));
        relay.StandardInput.Flush();
        while (relay.StandardOutput.ReadLine() is { } line)
        {
            using JsonDocument document = JsonDocument.Parse(line);
            JsonElement reply = document.RootElement;
            if (reply.TryGetProperty("done", out _))
            {
                return;
            }

            string player = reply.GetProperty("player").GetString()!;
            string text = reply.GetProperty("text").GetString()!;
            string json = text["track ".Length..];
            games[player].Host.Received.Add(json);
            games[player].Track.Receive(json);
        }
    }

    /// <summary>
    /// A game's side towards the relay: the frames its track sends, which the next pump hands over.
    /// </summary>
    /// <param name="player">The player's id.</param>
    private sealed class Game(string player) : IStoryTrackHost
    {
        /// <summary>
        /// The frames sent since the last pump.
        /// </summary>
        private readonly List<string> sent = [];

        /// <summary>
        /// Gets the player's id.
        /// </summary>
        public string Player { get; } = player;

        /// <summary>
        /// Gets the frames the relay sent the game.
        /// </summary>
        public List<string> Received { get; } = [];

        /// <inheritdoc />
        public bool Send(string json)
        {
            sent.Add(json);
            return true;
        }

        /// <inheritdoc />
        public void Log(string line)
        {
        }

        /// <summary>
        /// Takes the frames sent since the last time.
        /// </summary>
        /// <returns>The frames, oldest first.</returns>
        public string[] TakeSent()
        {
            string[] taken = [.. sent];
            sent.Clear();
            return taken;
        }
    }
}
