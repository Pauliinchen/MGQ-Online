//----------------------------------------------------------------
//  StoryReplayTopicsTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Covered a Classic leader's revisions, a member's run numbers and open runs and a member's scene of their own carried between the games
//                            - Covered a member run at the reward page of the other side replaying the own side's page
//                            - Covered a member run sent without its number judged by the request alone
//                            - Covered a member run at a reward site that wrote only their own keys reaching the leader, and the reward sites named with the scopes
//                            - Covered the runs a player caught up with told in one notice once none of them is due
//                            - Covered the split party a save holds off its maps ending in a world alone
//                            - Covered what a replay leaves out, named from the channel tables
//                            - Dropped the check of the party chests a member behind played for a key item, which nothing asks for any more
//      Paulinchen  2026-12-20: Gave the save repair the collab's last step it reads
//      Paulinchen  2026-12-15: Took whether a run waits as an event
//      Paulinchen  2026-11-18: Covered a run that stopped with nothing of the player's own that can change being given up at once, and such a wait of an older save judged again
//      Paulinchen  2026-11-14: Covered the catch-up's look being told that a page of the history waiting in the log was derived already
//                            - Covered a key item the story gives again after the own runs used it up coming by its later gift
//                            - Covered a page of the history named by its site answering its choice by the branch that closes it
//                            - Covered a silent run of the history that would give back a key item a run of the player's own gave
//                            - Covered a silent run of the history given up for the tables at its first failure
//      Paulinchen  2026-11-13: Covered the other key item of a talk whose silent run was given up for one still deriving a run of its own
//                            - Expected a Raid World run that gave a key item to name the item in its entry
//                            - Covered a key item that never arrived coming back, and one the player sold or an own run used up before the track was known never coming back
//                            - Covered a told event giving the teller and a watcher its effects once
//                            - Covered a key item bought in a shop reaching another player once, never the buyer again
//                            - Covered a silent run of the history playing its own page, one every six frames, and given up for the tables after three failures
//                            - Expected the key items a replay handed back keeps alone with the change it keeps
//                            - Covered a key item lost from the bag coming back through a replay of the world's run that gave it, and the bag check giving up after three tries
//                            - Covered a run whose replay asks while another waits for the answer being held until it came
//                            - Covered a run whose replay cannot start being given up at once
//                            - Checked that the end of the replay that gives a run up answers one more run given up
//                            - Checked that the sync summary counts a run given up apart from those that wait
//                            - Took each run as the one due now of the save's log, kept until its replay ended, and covered a run that cannot be decided yet holding back no later run
//                            - Covered a run whose page shows by four of the receiver's values, all asked at once
//      Paulinchen  2026-11-12: Covered the replay of a found item's page and of a page that needs an item, neither waiting on what the receiver holds
//                            - Covered a save of 0.7.0.1 whose run waited on an item the player held
//                            - Covered a save of 0.7.0 whose run waited on everything the player held
//                            - Counted failed replays in place of replays that ran out of time
//                            - Covered a run given up after its third replay ran out of time, its count kept in the save, and a save that keeps no counts
//      Paulinchen  2026-11-11: Named the inputs by their commands' codes and numbers, and took runs without the shapes of the player's lists
//                            - Checked that an earlier release's entry takes the opener's answers by their new names, a number at its Input Number
//                            - Entered the story without a level, as the scripts now do
//      Paulinchen  2026-11-10: Covered a page of the player's history that waits being derived once
//      Paulinchen  2026-11-09: Covered a Raid World save that keeps no step of the own drops it passed nor of a run no player hands over
//      Paulinchen  2026-11-08: Moved to the MGQOnline.Multiplayer namespace
//      Paulinchen  2026-11-06: Covered a number replayed with the opener's answer beside a choice the receiver is asked
//                            - Covered another member's trade that gave a found item replayed the opener's way
//      Paulinchen  2026-11-05: Covered which of the leader's changes a member takes, over the topic
//                            - Handed and expected the keys, values, sites and things a replay reads as plain values, and read the entries of an earlier release's save
//                            - Covered a talk that gave a key item handed over in both world types, a Makina never, and the Medal King's run never
//                            - Covered a battle's drop of a key item reaching the other players in both world types, once, and never the player who won it
//      Paulinchen  2026-11-01: Covered a choice named by its place among the kept commands, with the shapes of the receiver's lists, and the side pick never handed over
//      Paulinchen  2026-10-31: Read a Classic party's scopes from a reviewed list that shares the story's progress and map 1
//                            - Covered story runs handed to the leader's story and the choices a receiver is asked
//                            - Created
//
//----------------------------------------------------------------

using System;
using System.Linq;
using System.Text;
using System.Text.Json;
using MGQOnline.Bridge;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Tests.Events;
using MGQOnline.Game.Topics;
using MGQOnline.Multiplayer.Network.World;
using MGQOnline.Multiplayer.Tests.Topics;
using MGQOnline.Multiplayer.Topics;
using static MGQOnline.Game.Tests.Events.TinyGame;

namespace MGQOnline.Multiplayer.Tests;

/// <summary>
/// Covers the bridge topics of a run handed over by replay in a Classic party: the entry a run
/// makes, the page a receiver plays or the wait, the notice and the save's log.
/// </summary>
public sealed class StoryReplayTopicsTests
{
    /// <summary>
    /// The reviewed list of a Classic world: switch 2045 a chest's, variable 57 a work key, the
    /// story's progress, the switches 300 to 305 and the self switches of map 1 the world's, the chest
    /// 1:7 a party chest, 1:11 where the player takes a side along, the Makina 700, the tent 1:17
    /// a reward site, and the tent 1:18 whose first page is Alice's side's and second Ilias's.
    /// </summary>
    private const string Mapping = """
        {"rev": 4, "tables": {"keys": [{"key": "s2045", "kind": "chest"}, {"key": "v57", "kind": "personal", "work": true}, {"key": "v1001", "kind": "shared"},
                    {"key": "s300", "kind": "shared"}, {"key": "s301", "kind": "shared"}, {"key": "s303", "kind": "shared"}, {"key": "s304", "kind": "shared"}, {"key": "s305", "kind": "shared"}],
         "events": [{"key": "ss1.*.*", "share": "shared"}], "party_chests": [{"key": "ss1.7.A"}],
         "side_events": [{"site": "map:1:11", "alice": {"skills": [], "companions": [5]}, "ilias": {"skills": [], "companions": []}, "choice": true, "marks": []}],
         "makina": [{"item": 700, "level": 6, "site": "map:215:23:1"}],
         "rewards": [{"kind": "skill", "id": 937, "amount": 1, "site": "map:1:17:1", "part": "1", "step": 8, "side": null, "marks": [], "ran": true},
                     {"kind": "skill", "id": 937, "amount": 1, "site": "map:1:18:1", "part": "1", "step": 8, "side": "alice", "marks": [], "ran": true},
                     {"kind": "skill", "id": 930, "amount": 1, "site": "map:1:18:2", "part": "1", "step": 8, "side": "ilias", "marks": [], "ran": true}]}, "index": null}
        """;

    /// <summary>
    /// The context the topics are registered on.
    /// </summary>
    private readonly BridgeContext _context = new(1, new QuietLog());

    /// <summary>
    /// The topics, for what the catch-up asks them directly.
    /// </summary>
    private readonly StoryTopics _topics;


    /// <summary>
    /// Initializes the topics over a Makina-shaped chest on map 1: page 1 reads the story's progress,
    /// gives the item, turns 2045 on and closes; page 2 shows once it closed. Beside it a story page
    /// that turns the world's switch 300 on and gives a potion, one that only turns 301 on, and one
    /// with two choices: the first one's answers turn on the player's own switch 1001 or 1002, the
    /// second one's the world's 303 or 304, each with the player's own 1003; and where the player
    /// takes a side along, which turns 300 on and gives a potion; the Medal King, whose common event
    /// 140 turns 300 on and gives a potion; a trade like the Fortune Teller's, whose first answer
    /// takes a wrist, gives the permit and turns B on; and a text that asks a number, then a choice
    /// between the world's 303 and 304, a draw and the world's 305; and a talk whose first page gives
    /// the found item 665, while its second, once the party holds it, turns 300 on and gives a potion;
    /// and a page that turns 301 on and shows only by the player's own switches 1004 and 1005, their
    /// variable 1006 at 2 and companion 7 in the party; and a tent like the first camp's, which
    /// teaches Luka the skill 937 and sets only the player's own variable 11, and one whose
    /// pages teach 937 on Alice's side and 930 on Ilias's, by the player's own switches 4 and 5.
    /// </summary>
    public StoryReplayTopicsTests()
    {
        int ids = 0;
        StoryTopics topics = _topics = StoryTopics.Register(_context, new WorldSession());
        topics.RelayOf = id => id == "w1" ? new Uri("ws://relay.test") : null;
        topics.Run = work => work();
        topics.FetchMapping = (_, _) => JsonDocument.Parse(Mapping);
        topics.NewEntryId = () => $"e{++ids}";
        GameEvents events = TinyEvents.Of(new TinyGame()
            .SwitchName(2045, "Initial Machine")
            .VariableName(1001, "Story")
            .MapEvent(1, 7, 0, 0,
                new TinyPage([C(111, 1, 1001, 0, 5, 1), C(126, 606, 0, 0, 1), C(121, 2045, 2045, 0), C(123, "A", 0)]),
                new TinyPage([], SelfSwitch: "A"))
            .MapEvent(1, 8, 1, 0, new TinyPage([C(121, 300, 300, 0), C(126, 1, 0, 0, 1)]))
            .MapEvent(1, 9, 2, 0, new TinyPage([C(121, 301, 301, 0)]))
            .MapEvent(1, 10, 3, 0, new TinyPage([
                C(102, "Yes", 2), C(402, 0, "Yes"), At(121, 1, 1001, 1001, 0), At(0, 1), C(402, 1, "No"), At(121, 1, 1002, 1002, 0), At(0, 1), C(404),
                C(102, "Yes", 2), C(402, 0, "Yes"), At(121, 1, 303, 303, 0), At(121, 1, 1003, 1003, 0), At(0, 1),
                C(402, 1, "No"), At(121, 1, 304, 304, 0), At(121, 1, 1003, 1003, 0), At(0, 1), C(404), C(121, 305, 305, 0)]))
            .MapEvent(1, 11, 4, 0, new TinyPage([C(121, 300, 300, 0), C(126, 1, 0, 0, 1)]))
            .Common(140, C(121, 300, 300, 0), C(126, 1, 0, 0, 1))
            .MapEvent(1, 12, 5, 0, new TinyPage([C(117, 140)]))
            .MapEvent(1, 13, 6, 0, new TinyPage([
                C(102, "Trade", 2), C(402, 0, "Trade"), At(126, 1, 1734, 1, 0, 1), At(126, 1, 610, 0, 0, 1), At(123, 1, "B", 0), At(0, 1), C(402, 1, "Decline"), At(0, 1), C(404)]))
            .MapEvent(1, 14, 7, 0, new TinyPage([
                C(101, "", 0, 0, 2), C(401, "How many?"), C(103, 200, 2),
                C(102, "Yes", 2), C(402, 0, "Yes"), At(121, 1, 303, 303, 0), At(0, 1), C(402, 1, "No"), At(121, 1, 304, 304, 0), At(0, 1), C(404),
                C(122, 201, 201, 0, 2, 1, 6), C(121, 305, 305, 0)]))
            .MapEvent(1, 15, 8, 0, new TinyPage([C(126, 665, 0, 0, 1)]), new TinyPage([C(121, 300, 300, 0), C(126, 1, 0, 0, 1)], Item: 665))
            .MapEvent(1, 16, 9, 0, new TinyPage([C(121, 300, 300, 0)]),
                new TinyPage([C(121, 301, 301, 0)], Switch1: 1004, Switch2: 1005, Variable: 1006, VariableValue: 2, Actor: 7))
            .MapEvent(1, 17, 10, 0, new TinyPage([C(318, 0, 1, 0, 937), C(122, 11, 11, 0, 0, 1)]))
            .MapEvent(1, 18, 11, 0, new TinyPage([C(318, 0, 1, 0, 937)], Switch1: 4), new TinyPage([C(318, 0, 1, 0, 930)], Switch1: 5)));
        topics.Events = () => events;
        Call(StoryTopics.MappingTopic, "w1");
        Drain(1);
        Drain(2);
        Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", RubyNil.Value }, { "place", new RubyArray { 5, 0, 0, 0 } } });
    }

    /// <summary>
    /// Asserts that a member who follows the leader's story takes a change of a key the reviewed list
    /// makes the world's, but not a choice's outcome their own story keeps, a key the party or the
    /// player keeps, nor a switch beyond their game.
    /// </summary>
    [Fact]
    public void ClassicFollow_TakesTheWorldsKeysButChoicesOwnKeysAndKeysBeyondTheGame()
    {
        RubyArray keys =
        [
            new RubyArray { 0, 300 }, new RubyArray { 0, 301 }, new RubyArray { 0, 2045 }, new RubyArray { 1, 57 }, new RubyArray { 0, 9000 },
            new RubyArray { 2, new RubyArray { 1, 8, "A" } },
        ];
        var request = new RubyHash
        {
            { "keys", keys }, { "choices", new RubyHash { { "s", new RubyArray { 301 } }, { "v", new RubyArray() } } }, { "sizes", new RubyArray { 5000, 3000 } },
        };

        RubyValue follows = Call(StoryTopics.ClassicFollowTopic, request);

        Assert.Equal(new RubyArray { true, false, false, false, false, true }, follows);
    }

    /// <summary>
    /// Asserts that the leader's story judges a member's run sent without its number against the
    /// request's own changes, beside a numbered run judged by its number, instead of refusing the request.
    /// </summary>
    [Fact]
    public void ClassicMerge_JudgesARunWithoutItsNumberByTheRequestsChanges()
    {
        RubyHash Run(int key)
        {
            RubyHash entry = Entry();
            entry["keys"] = new RubyArray { Row(Switch(key), true) };
            return entry;
        }

        var request = new RubyHash
        {
            { "member", "m1" }, { "writes", new RubyArray { new RubyArray { 0, 300, false, true } } }, { "runs", new RubyArray { Run(301), Run(300), Run(301) } },
            { "numbers", new RubyArray { 7 } }, { "open", new RubyArray() },
        };

        RubyHash merged = Call(StoryTopics.ClassicMergeTopic, request).AsHash();

        Assert.Equal((new RubyArray { true }, new RubyArray { false, true, false }), (merged["takes"], merged["keeps"]));
    }

    /// <summary>
    /// Asserts that the story's messages keep what they carry on the way between the games: a
    /// member takes the leader's whole story and the change after it in order, the leader takes a
    /// member's request with its run's number and the runs still open, and a member's scene of their
    /// own reads as a flag.
    /// </summary>
    [Fact]
    public void ClassicMessages_KeepTheirRevisionsRunNumbersAndOwnSceneOnTheWay()
    {
        var leader = new BridgeContext(2, new QuietLog());
        StoryTopics.Register(leader, new WorldSession());
        RubyHash Sent(RubyHash fields) => MessageTopics.HashOf(MessageTopics.FieldsOf(fields));
        RubyHash Numbered(string story, bool whole) =>
            Sent(new RubyHash { { "story", story }, { "rev", Call(leader, StoryTopics.ClassicRevisionTopic, new RubyHash { { "whole", whole } }) } });
        string Take(RubyHash message) =>
            Call(StoryTopics.ClassicTakeTopic, new RubyHash { { "leader", "l1" }, { "revision", message["rev"] }, { "whole", message["story"].AsText() == "full" } }).AsText();

        Numbered("keys", false);
        RubyHash full = Numbered("full", true);
        RubyHash delta = Numbered("delta", false);
        RubyHash request = Sent(new RubyHash { { "story", "req" }, { "numbers", new RubyArray { 7 } }, { "open", new RubyArray { 7 } }, { "oscene", true } });
        RubyHash merged = Call(StoryTopics.ClassicMergeTopic, new RubyHash
        {
            { "member", "m1" }, { "writes", new RubyArray() }, { "runs", new RubyArray { Entry() } }, { "numbers", request["numbers"] }, { "open", request["open"] },
        }).AsHash();

        Assert.Equal(("take", "take"), (Take(full), Take(delta)));
        Assert.Equal((1, true), (merged["keeps"].AsArray().Count, request["oscene"] is RubyBool { Flag: true }));
    }

    /// <summary>
    /// Asserts that a member's run of the tent, a place the reward table lists, which wrote only the
    /// member's own keys, still goes to the leader's story, which keeps it and replays it in another
    /// game than the member's, while such a run of a page the table does not list goes nowhere, and
    /// one of the tent whose world key the story did not take is dropped as anywhere else (#106).
    /// </summary>
    [Fact]
    public void Ran_HandsAMembersRunAtARewardSiteToTheLeader()
    {
        RubyArray own = [Change(Variable(11), 0, 1)];
        RubyValue Keeps(RubyHash run) => Call(StoryTopics.ClassicMergeTopic, new RubyHash
        {
            { "member", "m1" }, { "writes", new RubyArray() }, { "runs", new RubyArray { run } }, { "numbers", new RubyArray { 7 } }, { "open", new RubyArray() },
        }).AsHash()["keeps"];

        bool asked = Answered(Page(1, 17, 1));
        RubyHash tent = Ran(own, site: Page(1, 17, 1), owner: false).AsHash();
        RubyHash elsewhere = OtherMembers(tent);
        elsewhere["site"] = Page(1, 9, 1);
        RubyHash stale = OtherMembers(tent);
        stale["keys"] = new RubyArray { Row(Switch(301), false) };

        Assert.Equal((true, "world", "story:lead"), (asked, tent["scope"].AsText(), tent["stream"].AsText()));
        Assert.Equal((new RubyArray { true }, new RubyArray { false }, new RubyArray { false }), (Keeps(tent), Keeps(elsewhere), Keeps(stale)));
        Assert.Equal(("done", "replay"), (Take(tent, [])["do"].AsText(), Take(OtherMembers(tent), [])["do"].AsText()));
        Assert.False(Answered(Page(1, 9, 1)));
        Assert.True(Ran(own, site: Page(1, 9, 1), owner: false).IsNil);
    }

    /// <summary>
    /// Asserts that a member's run at their side's reward page reaches a leader of the other side,
    /// whose game plays their own side's page of the event instead of waiting for a page it never
    /// shows ("Own side's tent", user 2026-12-21).
    /// </summary>
    [Fact]
    public void Take_PlaysTheOwnSidesPageOfAMembersRunAtTheOtherSidesRewardPage()
    {
        RubyHash tent = Entry();
        tent["site"] = Page(1, 18, 1);
        tent["stream"] = "story:lead";
        tent["scope"] = "world";
        tent["keys"] = new RubyArray();

        RubyHash asked = Take(tent, []);
        RubyHash ilias = Take(tent, [Row(Switch(4), false), Row(Switch(5), true)]);

        Assert.Equal(new RubyArray { Switch(4), Switch(5) }, asked["needs"]);
        Assert.Equal(("replay", 2L), (ilias["do"].AsText(), ilias["page"].AsLong()));
    }

    /// <summary>
    /// Asserts that the scripts get the scopes, with the reward sites, and the keys a run of the chest
    /// carries: the world's progress and the event's other self switches, not the party's chest keys.
    /// </summary>
    [Fact]
    public void Scopes_NameWhatTheReplayReadsAtTheRunsStart()
    {
        RubyHash scopes = Call(StoryTopics.ReplayScopesTopic, new RubyHash { { "party", true } }).AsHash();
        RubyValue reads = Call(StoryTopics.ReplayReadsTopic, new RubyHash { { "site", Page(1, 7, 1) }, { "party", true } });

        Assert.Equal((2, 1, 0), (scopes["switches"].AsBytes().Span[2045], scopes["variables"].AsBytes().Span[57], scopes["self_default"].AsInt()));
        Assert.Equal((new RubyArray { new RubyArray { 1, 7, "A", 2 } }, new RubyArray { Page(1, 17, 1), Page(1, 18, 1), Page(1, 18, 2) }), (scopes["keys"], scopes["rewards"]));
        Assert.Equal(new RubyArray { Self(1, 7, "B"), Self(1, 7, "C"), Self(1, 7, "D"), Variable(1001) }, reads);
    }

    /// <summary>
    /// Asserts that a run that changed a party key makes an entry for the party, which never reaches
    /// its own opener, and that a run of the player's own keys makes none.
    /// </summary>
    [Fact]
    public void Ran_HandsAPartyChestToTheParty()
    {
        RubyHash entry = Ran([Change(Self(1, 7, "A"), false, true), Change(Switch(2045), false, true), Change(Variable(9), 0, 1)]).AsHash();

        Assert.Equal(("e1", "party", "party:1"), (entry["id"].AsText(), entry["scope"].AsText(), entry["stream"].AsText()));
        Assert.Equal(new RubyArray { Row(Switch(2045), false), Row(Self(1, 7, "A"), false) }, entry["keys"]);
        Assert.Equal("done", Take(entry, [])["do"].AsText());
        Assert.True(Ran([Change(Variable(9), 1, 2)]).IsNil);
    }

    /// <summary>
    /// Asserts that a run that changed a world key goes to its story's stream, a party chest's too,
    /// with every party and world key it changed as its step; the owner of the story keeps its step
    /// claimed by it, while a member's step waits for the owner's entry.
    /// </summary>
    [Fact]
    public void Ran_HandsARunThatChangedAWorldKeyToTheStorysStream()
    {
        RubyHash entry = Ran([Change(Self(1, 7, "A"), false, true), Change(Switch(2045), false, true), Change(Variable(1001), 5, 6)]).AsHash();
        RubyHash member = Ran([Change(Self(1, 7, "A"), false, true), Change(Variable(1001), 6, 7)], owner: false).AsHash();

        Assert.Equal(("world", "story:lead"), (entry["scope"].AsText(), entry["stream"].AsText()));
        Assert.Equal(new RubyArray { Row(Switch(2045), false), Row(Self(1, 7, "A"), false), Row(Variable(1001), 5) }, entry["keys"]);
        Assert.Equal("done", Take(entry, [])["do"].AsText());
        Assert.Equal("done", Take(member, [])["do"].AsText());
    }

    /// <summary>
    /// Asserts that a story run that changed a world key and gives goes to the story's stream for
    /// everyone who keeps that story, and that one that gives nothing makes no entry, its keys
    /// travelling by value alone.
    /// </summary>
    [Fact]
    public void Ran_HandsAStoryRunThatGivesToTheStorysStream()
    {
        RubyHash entry = Ran([Change(Switch(300), false, true)], site: Page(1, 8, 1)).AsHash();

        Assert.Equal(("world", "story:lead"), (entry["scope"].AsText(), entry["stream"].AsText()));
        Assert.Equal(new RubyArray { Row(Switch(300), false) }, entry["keys"]);
        Assert.True(Ran([Change(Switch(301), false, true)], site: Page(1, 9, 1)).IsNil);
    }

    /// <summary>
    /// Asserts that the replay of a run leaves out the opener's answer of a choice whose answers do
    /// different things to the receiver's own keys, so the receiver is asked it, and keeps the
    /// answer of one whose answers differ only in the world's keys, and every other input, a number
    /// too, which the receiver is never asked (user decision 2026-11-06).
    /// </summary>
    [Fact]
    public void Take_AsksTheReceiverAChoiceWhoseAnswersDifferInTheirOwnKeys()
    {
        RubyArray asked = [new RubyArray { new RubyArray { Page(1, 10, 1), 102, 0 }, 0, "choice", 1 }];
        RubyArray kept = [new RubyArray { new RubyArray { Page(1, 10, 1), 102, 1 }, 0, "choice", 0 }, new RubyArray { new RubyArray { Page(1, 10, 1), 103, 0 }, 0, "number", 50 },
            new RubyArray { new RubyArray { Page(1, 10, 1), 122, 0 }, 0, "rand", 3 }];
        RubyHash entry = Entry();
        entry["site"] = Page(1, 10, 1);
        entry["stream"] = "story:lead";
        entry["scope"] = "world";
        entry["keys"] = new RubyArray { Row(Switch(305), false) };
        entry["inputs"] = new RubyArray(asked.Concat(kept));

        Call(StoryTopics.ReplayScopesTopic, new RubyHash { { "party", true } });

        Assert.Equal(kept, Take(entry, [])["inputs"]);
    }

    /// <summary>
    /// Asserts that an entry an earlier release handed over, its inputs named by their commands'
    /// places among the kept commands, takes the opener's choice, draw and number by their new
    /// names, the number at its Input Number though the earlier release named it by the text.
    /// </summary>
    [Fact]
    public void Take_NamesAnEarlierReleasesInputsAnew()
    {
        RubyHash entry = Entry();
        entry["site"] = Page(1, 14, 1);
        entry["stream"] = "story:lead";
        entry["scope"] = "world";
        entry["keys"] = new RubyArray { Row(Switch(305), false) };
        entry["inputs"] = new RubyArray
        {
            new RubyArray { "map:1:14:1@0", 0, "number", 12 }, new RubyArray { "map:1:14:1@2", 0, "choice", 1 }, new RubyArray { "map:1:14:1@8", 0, "rand", 3 },
        };
        Call(StoryTopics.ReplayScopesTopic, new RubyHash { { "party", true } });

        RubyHash taken = Take(entry, []);

        RubyArray renamed =
        [
            new RubyArray { new RubyArray { Page(1, 14, 1), 103, 0 }, 0, "number", 12 }, new RubyArray { new RubyArray { Page(1, 14, 1), 102, 0 }, 0, "choice", 1 },
            new RubyArray { new RubyArray { Page(1, 14, 1), 122, 0 }, 0, "rand", 3 },
        ];
        Assert.Equal(("replay", renamed, renamed), (taken["do"].AsText(), taken["inputs"], taken["recorded"]));
    }

    /// <summary>
    /// Asserts that a run where the player takes a side along is never handed over, though it changed
    /// a world key and gives, and that an entry of it an earlier build handed over is done at once.
    /// </summary>
    [Fact]
    public void Ran_NeverHandsOverWhereThePlayerTakesASideAlong()
    {
        RubyHash entry = Entry();
        entry["site"] = Page(1, 11, 1);
        entry["stream"] = "story:lead";
        entry["scope"] = "world";
        entry["keys"] = new RubyArray { Row(Switch(300), false) };

        Assert.Equal("done", Take(entry, [])["do"].AsText());
        Assert.True(Ran([Change(Switch(300), false, true)], site: Page(1, 11, 1)).IsNil);
    }

    /// <summary>
    /// Asserts that a member who looted the chest alone before joining the party gets nothing of the
    /// run another member's game hands over: their own step of the chest is claimed by it.
    /// </summary>
    [Fact]
    public void Take_IsDoneForAMemberWhoLootedTheChestAlone()
    {
        Ran([Change(Self(1, 7, "A"), false, true)], null);

        Assert.Equal("done", Take(Entry(), [])["do"].AsText());
    }

    /// <summary>
    /// Asserts that a member whose save started its log past the place of the run gets nothing of
    /// it: they played that far before the log.
    /// </summary>
    [Fact]
    public void Take_IsDoneForAMemberAheadOfTheRun()
    {
        Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", RubyNil.Value }, { "place", new RubyArray { 9, 0, 0, 0 } } });

        Assert.Equal("done", Take(Entry(), [])["do"].AsText());
    }

    /// <summary>
    /// Asserts that two members who open the chest at once each hold it once: the other's run finds
    /// the player's own chest closed and waits, since the player's own step is claimed by their own
    /// entry in the party's stream.
    /// </summary>
    [Fact]
    public void Take_WaitsForAMemberWhoOpenedTheChestAtTheSameTime()
    {
        Ran([Change(Self(1, 7, "A"), false, true), Change(Switch(2045), false, true)]);

        Assert.Equal("pending", Take(Entry(), [Row(Self(1, 7, "A"), true)])["do"].AsText());
    }

    /// <summary>
    /// Asserts that a receiver asks for the values it lacks, replays the page their game shows,
    /// and waits while their own chest shows another page until that changes.
    /// </summary>
    [Fact]
    public void Take_ReplaysThePageTheReceiverShowsOrWaits()
    {
        RubyHash entry = Entry();
        RubyHash other = OtherMembers(entry);

        Assert.Equal(new RubyHash { { "needs", new RubyArray { Self(1, 7, "A") } } }, Take(entry, []));
        Assert.Equal(new RubyHash { { "do", "replay" }, { "page", 1 }, { "sibling", false }, { "inputs", new RubyArray() }, { "recorded", new RubyArray() } }, Take(entry, [Row(Self(1, 7, "A"), false)]));
        Assert.Equal("pending", Take(other, [Row(Self(1, 7, "A"), true)])["do"].AsText());
        Assert.Equal(new RubyArray(), Call(StoryTopics.ReplayDueTopic, new RubyHash { { "values", new RubyArray { Row(Self(1, 7, "A"), true) } } }));
        Assert.Equal(new RubyArray { other }, Call(StoryTopics.ReplayDueTopic, new RubyHash { { "values", new RubyArray { Row(Self(1, 7, "A"), false) } } }));
    }

    /// <summary>
    /// Asserts that a run the player's game cannot decide yet, a choice before who keeps each key
    /// was read, holds back no later run: the run after it is replayed meanwhile, and the held run
    /// once who keeps each key was read.
    /// </summary>
    [Fact]
    public void Next_PassesARunThatCannotBeDecidedYet()
    {
        RubyHash choice = Entry();
        choice["id"] = "c1";
        choice["site"] = Page(1, 10, 1);
        choice["stream"] = "story:lead";
        choice["scope"] = "world";
        choice["keys"] = new RubyArray { Row(Switch(305), false) };
        choice["inputs"] = new RubyArray { new RubyArray { new RubyArray { Page(1, 10, 1), 102, 0 }, 0, "choice", 1 } };
        Call(StoryTopics.ReplayQueueTopic, choice);
        Call(StoryTopics.ReplayQueueTopic, Entry());
        RubyHash Next(RubyArray values) => Call(StoryTopics.ReplayNextTopic, new RubyHash { { "values", values } }).AsHash();

        RubyHash first = Next([]);
        RubyHash later = Next([Row(Self(1, 7, "A"), false)]);
        Call(StoryTopics.ReplayScopesTopic, new RubyHash { { "party", true } });
        RubyHash held = Next([]);

        Assert.Equal(new RubyArray { Self(1, 7, "A") }, first["needs"]);
        Assert.Equal(("x1", "replay"), (later["entry"].AsHash()["id"].AsText(), later["do"].AsText()));
        Assert.Equal(("c1", "replay"), (held["entry"].AsHash()["id"].AsText(), held["do"].AsText()));
    }

    /// <summary>
    /// Asserts that a run whose replay asks the player while another replay waits for their answer
    /// is held until that answer came: the scripts hear of no run to take while they ask, and of it
    /// again once they no longer do.
    /// </summary>
    [Fact]
    public void Next_HoldsARunThatAsksWhileAnotherWaitsForTheAnswer()
    {
        RubyHash Asking(string id)
        {
            RubyHash entry = Entry();
            entry["id"] = id;
            entry["site"] = Page(1, 10, 1);
            entry["stream"] = "story:lead";
            entry["scope"] = "world";
            entry["keys"] = new RubyArray { Row(Switch(305), false) };
            entry["inputs"] = new RubyArray { new RubyArray { new RubyArray { Page(1, 10, 1), 102, 0 }, 0, "choice", 1 } };
            return entry;
        }

        Call(StoryTopics.ReplayScopesTopic, new RubyHash { { "party", true } });
        Call(StoryTopics.ReplayQueueTopic, Asking("a1"));
        Call(StoryTopics.ReplayQueueTopic, Asking("a2"));
        long frame = 0;
        RubyValue Take() => Call(StoryTopics.ReplayNextTopic, new RubyHash { { "values", new RubyArray() } });
        bool? Waits(bool asking)
        {
            Call(StoryTopics.ReplayAskingTopic, asking);
            return Drain(++frame, StoryTopics.ReplayWaitsEvent)?.AsBool();
        }

        void Done(RubyValue entry, bool later) => Call(StoryTopics.ReplayDoneTopic, later
            ? new RubyHash { { "entry", entry }, { "later", true } }
            : new RubyHash
            {
                { "entry", entry }, { "reached", true }, { "before", new RubyArray { Row(Switch(305), false) } }, { "reads", new RubyArray() }, { "had", new RubyArray() },
                { "has", new RubyArray() },
            });

        Assert.True(Waits(asking: false));
        RubyValue first = Take().AsHash()["entry"];
        Assert.Null(Waits(asking: true));
        RubyValue second = Take().AsHash()["entry"];
        Done(second, later: true);
        Assert.False(Waits(asking: true));
        RubyValue whileAsking = Take();
        Done(first, later: false);
        Assert.True(Waits(asking: false));
        RubyHash answered = Take().AsHash();

        Assert.Equal(("a1", "a2"), (first.AsHash()["id"].AsText(), second.AsHash()["id"].AsText()));
        Assert.True(whileAsking.IsNil);
        Assert.Equal(("a2", "replay"), (answered["entry"].AsHash()["id"].AsText(), answered["do"].AsText()));
    }

    /// <summary>
    /// Asserts that a run whose page shows by four of the receiver's own values asks for all four at
    /// once and is replayed at the next ask, within the three asks the scripts make; asked one
    /// condition after another, it never was.
    /// </summary>
    [Fact]
    public void Take_AsksEveryValueThePageReadsAtOnce()
    {
        RubyHash entry = Entry();
        entry["site"] = Page(1, 16, 2);
        entry["keys"] = new RubyArray { Row(Switch(301), false) };
        RubyArray companion = ["actor", 7];

        RubyHash first = Take(entry, []);
        RubyHash second = Take(entry, [Row(companion, true), Row(Switch(1004), true), Row(Switch(1005), true), Row(Variable(1006), 2)]);

        Assert.Equal(new RubyArray { companion, Switch(1004), Switch(1005), Variable(1006) }, first["needs"]);
        Assert.Equal(("replay", 2L), (second["do"].AsText(), second["page"].AsLong()));
    }

    /// <summary>
    /// Asserts that a replay never waits on what the receiver holds through a page's item condition
    /// (user decision 2026-11-12): the page that needs the item is replayed as the opener's game
    /// showed it, and the page that gives it is replayed too, as the opener's game passed over the
    /// later page that needs it.
    /// </summary>
    [Fact]
    public void Take_PicksThePageOfAnItemConditionAsTheOpenersGameDid()
    {
        RubyHash needsItem = OtherMembers(Ran([Change(Switch(300), false, true)], site: Page(1, 15, 2)).AsHash());
        RubyHash givesItem = OtherMembers(Ran([], site: Page(1, 15, 1), found: [new RubyArray { 665, 1 }]).AsHash());
        givesItem["id"] = "x8";

        RubyHash Replay(int page) => new() { { "do", "replay" }, { "page", page }, { "sibling", false }, { "inputs", new RubyArray() }, { "recorded", new RubyArray() } };

        Assert.Equal(Replay(2), Take(needsItem, []));
        Assert.Equal(Replay(1), Take(givesItem, []));
    }

    /// <summary>
    /// Asserts that a replay that reached the step tells the one notice and is logged, so the save's
    /// log, read back at the next load, knows the entry as done.
    /// </summary>
    [Fact]
    public void Done_TellsTheNoticeAndKeepsTheStepInTheSave()
    {
        RubyHash entry = Entry();
        RubyArray had = [new RubyArray { "g", 500, "G", true }];
        RubyArray has = [new RubyArray { "g", 500, "G", true }, new RubyArray { "k606", 1, "Makina", false }];

        RubyHash done = Call(StoryTopics.ReplayDoneTopic, new RubyHash
        {
            { "entry", entry }, { "reached", true }, { "before", new RubyArray { Row(Self(1, 7, "A"), false), Row(Switch(2045), true) } }, { "reads", new RubyArray() },
            { "had", had }, { "has", has },
        }).AsHash();
        RubyValue saved = Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value);
        Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", saved }, { "place", RubyNil.Value } });

        Assert.Equal("Ana opened a chest for the party: Makina.", done["notice"].AsText());
        Assert.Equal("done", Take(entry, [])["do"].AsText());
    }

    /// <summary>
    /// Asserts that a run handed to the player that waits to be taken is kept in the save's log, so a
    /// save made before it is taken, or while its replay runs, hands it back at its load, and that the
    /// replay's end takes it off the queue.
    /// </summary>
    [Fact]
    public void Queue_KeepsTheRunsWaitingToBeTakenInTheSave()
    {
        RubyHash entry = Entry();
        RubyValue Reload() => Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value) }, { "place", RubyNil.Value } });

        Call(StoryTopics.ReplayQueueTopic, entry);
        RubyValue queued = Reload();
        Take(entry, [Row(Self(1, 7, "A"), false)]);
        RubyValue playing = Reload();
        Call(StoryTopics.ReplayDoneTopic, new RubyHash
        {
            { "entry", entry }, { "reached", true }, { "before", new RubyArray() }, { "reads", new RubyArray() }, { "had", new RubyArray() }, { "has", new RubyArray() },
        });

        Assert.Equal(new RubyArray { entry }, queued);
        Assert.Equal(new RubyArray { entry }, playing);
        Assert.Equal(new RubyArray(), Reload());
    }

    /// <summary>
    /// Asserts that a save of an earlier release, whose log keeps a waiting run's keys and start
    /// values as texts by name, hands that run back as values, and is saved again in the new form.
    /// </summary>
    [Fact]
    public void Log_ReadsTheWaitingRunsOfAnEarlierReleasesSave()
    {
        Call(StoryTopics.ReplayQueueTopic, Entry());
        RubyHash saved = Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value).AsHash();
        RubyHash old = OtherMembers(Entry());
        old["id"] = "x1";
        old["keys"] = new RubyHash { { "s2045", "0" }, { "ss1.7.A", "0" } };
        old["start"] = new RubyHash { { "v1001", "n5" } };
        old["site"] = "map:1:7:1";
        saved["queued"] = new RubyArray { old };

        RubyValue queued = Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", saved }, { "place", RubyNil.Value } });
        RubyHash again = Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value).AsHash();

        Assert.Equal(new RubyArray { Entry() }, queued);
        Assert.Equal(new RubyArray { Entry() }, again["queued"]);
    }

    /// <summary>
    /// Asserts that an entry crosses to another game as one text and comes back the same, but for its
    /// opener, whom the receiver names.
    /// </summary>
    [Fact]
    public void Wire_CarriesAnEntryToAnotherGame()
    {
        RubyHash entry = Entry();
        RubyValue text = Call(StoryTopics.ReplayWireTopic, entry);
        RubyHash back = Call(StoryTopics.ReplayUnwireTopic, text).AsHash();

        entry["opener"] = RubyNil.Value;
        Assert.Equal(entry, back);
    }

    /// <summary>
    /// Asserts that the repair asks for the save's values of the chest and its switch, turns on 2045
    /// of a save whose chest is shut without it, and leaves a save the plain game made alone, in a
    /// Classic world too, whose chest keys are the player's own. The split party a save holds off its
    /// maps ends in a world alone (lead decision 2026-12-21).
    /// </summary>
    [Fact]
    public void Repair_TurnsOnTheSwitchOfAChestLeftShutWithoutIt()
    {
        RubyHash Ask(bool world, RubyArray values, bool split = false) =>
            Call(StoryTopics.RepairTopic, new RubyHash { { "world", world }, { "raid", false }, { "values", values }, { "split_party", split }, { "map", 1 } }).AsHash();
        RubyArray done = [Row(Self(1, 7, "A"), true), Row(Switch(2045), true), Row(Variable(1212), 0)];

        Assert.Equal(new RubyHash { { "needs", new RubyArray { Self(1, 7, "A"), Switch(2045), Variable(1212) } } }, Ask(false, []));
        Assert.Equal(new RubyArray { 2045 }, Ask(false, [Row(Self(1, 7, "A"), true), Row(Switch(2045), false), Row(Variable(1212), 0)])["switches"]);
        Assert.Equal(new RubyArray(), Ask(false, done)["switches"]);
        Assert.Equal(new RubyArray { 2045 }, Ask(true, [Row(Self(1, 7, "A"), true), Row(Switch(2045), false), Row(Variable(1212), 0)])["switches"]);
        Assert.Equal((false, true), (Ask(false, done, split: true)["end_split_party"].AsBool(), Ask(true, done, split: true)["end_split_party"].AsBool()));
    }

    /// <summary>
    /// Asserts that the scripts leave out of a replay what the channel tables class as the
    /// presentation or the opener's play alone: a picture, the map's zoom and the split party's start
    /// (#98: a replay must never start a split party in a watcher's game), but neither a choice, a
    /// switch, a call on a receiver nor a class.
    /// </summary>
    [Fact]
    public void Closed_NamesThePresentationAndThePlayAlone()
    {
        RubyHash closed = Call(StoryTopics.ReplayClosedTopic, RubyNil.Value).AsHash();
        long[] codes = [.. closed["codes"].AsArray().Select(code => code.AsLong())];
        string[] functions = [.. closed["functions"].AsArray().Select(name => name.AsText())];

        Assert.Equal((true, false, false), (codes.Contains(231), codes.Contains(102), codes.Contains(121)));
        Assert.Equal((true, true), (functions.Contains("map_zoom"), functions.Contains("start_multiparty")));
        Assert.DoesNotContain(functions, name => name.Contains('.', StringComparison.Ordinal) || char.IsUpper(name[0]));
    }

    /// <summary>
    /// Asserts that a chest of the player's own history is played from their own values: its page is
    /// the one that closes it, its party key is no start value, and it is taken like any entry.
    /// </summary>
    [Fact]
    public void Derive_PlaysTheChestThatClosesFromThePlayersOwnValues()
    {
        RubyHash derived = Call(StoryTopics.ReplayDeriveTopic, new RubyHash { { "chest", Self(1, 7, "A") }, { "closes", new RubyArray { Self(1, 7, "A") } }, { "party", true } }).AsHash();

        Assert.Equal(("derived:map:1:7:1", "derived", true), (derived["id"].AsText(), derived["stream"].AsText(), derived["derived"] is RubyBool { Flag: true }));
        Assert.Equal((new RubyArray { Row(Self(1, 7, "A"), false) }, new RubyArray()), (derived["keys"], derived["start"]));
        Assert.Equal("replay", Take(derived, [Row(Self(1, 7, "A"), false), Row(Variable(1001), 5)])["do"].AsText());
    }

    /// <summary>
    /// Asserts that the runs a catch-up hands the player tell what they gave in one notice, summed by
    /// item, which the ask for the next run answers once no run is due any more, instead of one
    /// notice each (a catch-up of 95 runs showed 95 notices in a row).
    /// </summary>
    [Fact]
    public void Done_TellsTheRunsThePlayerCaughtUpWithInOneNotice()
    {
        RubyHash Chest(int eventId, string letter) => Call(StoryTopics.ReplayDeriveTopic, new RubyHash { { "chest", Self(1, eventId, letter) }, { "party", true } }).AsHash();
        RubyArray values = [Row(Self(1, 7, "A"), false), Row(Self(1, 13, "B"), false), Row(Variable(1001), 5)];
        RubyValue Run() => Call(StoryTopics.ReplayNextTopic, new RubyHash { { "values", values } });
        RubyValue Played(RubyHash entry, RubyArray had, RubyArray has) => Call(StoryTopics.ReplayDoneTopic, new RubyHash
        {
            { "entry", entry }, { "reached", true }, { "before", new RubyArray() }, { "reads", new RubyArray() }, { "had", had }, { "has", has },
        }).AsHash()["notice"];
        RubyHash first = Chest(7, "A");
        RubyHash second = Chest(13, "B");
        Call(StoryTopics.ReplayQueueTopic, first);
        Call(StoryTopics.ReplayQueueTopic, second);
        RubyArray stone = [new RubyArray { "i665", 1, "Wind Stone", false }];

        Run();
        RubyValue firstNotice = Played(first, [], stone);
        Run();
        RubyValue lastNotice = Played(second, stone, [new RubyArray { "i665", 2, "Wind Stone", false }, new RubyArray { "i666", 1, "Seed of Race", false }]);
        RubyValue summed = Run();

        Assert.Equal((true, true), (firstNotice.IsNil, lastNotice.IsNil));
        Assert.Equal(new RubyHash { { "notice", "Caught up: Wind Stone x2, Seed of Race." } }, summed);
        Assert.True(Run().IsNil);
    }

    /// <summary>
    /// Asserts that a page of the player's history the catch-up names, whose replay did not reach its
    /// step, is derived once and waits until what it read changes (issue 81: a Makina chest the player
    /// could not unlock yet was derived and queued twice a second), and that the catch-up's look is
    /// told it was derived, so it names it no more (a look naming it was never quiet and asked again
    /// twice a second).
    /// </summary>
    [Fact]
    public void Derive_LeavesAPageThatDidNotCloseWaitingUntilWhatItReadChanges()
    {
        RubyHash request = new() { { "site", Page(1, 7, 1) }, { "closes", new RubyArray { Self(1, 7, "A") } }, { "party", true } };
        bool derivedBefore = _topics.ReplayDerived(request);
        RubyHash derived = Call(StoryTopics.ReplayDeriveTopic, request).AsHash();
        Call(StoryTopics.ReplayQueueTopic, derived);
        Take(derived, [Row(Self(1, 7, "A"), false), Row(Variable(1001), 3)]);
        Call(StoryTopics.ReplayDoneTopic, new RubyHash
        {
            { "entry", derived }, { "reached", false }, { "before", new RubyArray() }, { "reads", new RubyArray { Row(Variable(1001), 3) } },
            { "had", new RubyArray() }, { "has", new RubyArray() },
        });

        Assert.Equal((false, true), (derivedBefore, _topics.ReplayDerived(request)));
        Assert.Equal(new RubyHash { { "waits", "derived:map:1:7:1" } }, Call(StoryTopics.ReplayDeriveTopic, request));
        Assert.Equal(new RubyArray { derived }, Call(StoryTopics.ReplayDueTopic, new RubyHash { { "values", new RubyArray { Row(Variable(1001), 5) } } }));
    }

    /// <summary>
    /// Asserts that a page of the player's history whose replay fails is tried again when what it
    /// read changes, its count kept in a save made while it waits to be taken, and that after the
    /// third failure it is never due nor derived again (U26: the Queen's Cup final froze the game in
    /// each session it was retried, and a script error restaged it on every change of its reads),
    /// which the sync summary counts as given up, not waiting, and the replay's end answers as one
    /// more run given up, which has the catch-up look again.
    /// </summary>
    [Fact]
    public void Done_GivesUpARunAfterItsThirdReplayFailed()
    {
        RubyHash request = new() { { "site", Page(1, 7, 1) }, { "closes", new RubyArray { Self(1, 7, "A") } }, { "party", true } };
        RubyHash derived = Call(StoryTopics.ReplayDeriveTopic, request).AsHash();
        Call(StoryTopics.ReplayQueueTopic, derived);
        RubyValue Due(int story) => Call(StoryTopics.ReplayDueTopic, new RubyHash { { "values", new RubyArray { Row(Variable(1001), story) } } });
        long Fail(int story)
        {
            Take(derived, [Row(Self(1, 7, "A"), false), Row(Variable(1001), story)]);
            return Call(StoryTopics.ReplayDoneTopic, new RubyHash
            {
                { "entry", derived }, { "reached", false }, { "failed", true }, { "before", new RubyArray() }, { "reads", new RubyArray { Row(Variable(1001), story) } },
                { "had", new RubyArray() }, { "has", new RubyArray() },
            }).AsHash()["given_up"].AsLong();
        }

        long givenUpFirst = Fail(3);
        RubyValue dueAgain = Due(4);
        RubyValue reloaded = Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value) }, { "place", RubyNil.Value } });
        Fail(4);
        Due(5);
        long givenUpThird = Fail(5);

        Assert.Equal((0L, 1L), (givenUpFirst, givenUpThird));
        Assert.Equal(new RubyArray { derived }, dueAgain);
        Assert.Equal(new RubyArray { derived }, reloaded);
        Assert.Equal(new RubyArray(), Due(6));
        Assert.Equal("0 replays waiting, 1 given up, 0 repaired", Call(StoryTopics.SyncTopic, RubyNil.Value).AsText());
        Assert.Equal(new RubyHash { { "waits", "derived:map:1:7:1" } }, Call(StoryTopics.ReplayDeriveTopic, request));
        Assert.Equal("pending", Take(derived, [Row(Self(1, 7, "A"), false), Row(Variable(1001), 6)])["do"].AsText());
    }

    /// <summary>
    /// Asserts that a key item a run of the world's track gave that never arrived in the bag comes
    /// back through a replay of that run at a quiet look, after a save and load too: the look asks how
    /// many the bag holds, hands the run back first with that item alone to give back, without a
    /// notice, and counts it as a repair; a bag that holds the item hands nothing back.
    /// </summary>
    [Fact]
    public void Due_ReplaysTheRunThatGaveAKeyItemThatNeverArrived()
    {
        RubyHash entry = WorldGift();
        Assert.Equal("replay", Take(entry, [])["do"].AsText());
        Done(entry, true, [new RubyArray { 613, 1 }]);
        Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value) }, { "place", RubyNil.Value } });

        RubyValue asked = Call(StoryTopics.ReplayDueTopic, new RubyHash { { "values", new RubyArray() } });
        RubyValue lacking = Bag(0);
        RubyHash repair = Next();
        RubyHash done = Done(entry, true, [new RubyArray { 613, 1 }]);

        Assert.Equal(new RubyHash { { "needs", new RubyArray { new RubyArray { "bag", 613 } } } }, asked);
        Assert.Equal(new RubyArray { entry }, lacking);
        Assert.Equal(("replay", new RubyArray { new RubyArray { 613, 1 } }), (repair["do"].AsText(), repair["only"]));
        Assert.True(done["notice"].IsNil);
        Assert.Equal("0 replays waiting, 0 given up, 1 repaired", Call(StoryTopics.SyncTopic, RubyNil.Value).AsText());
        Assert.Equal(new RubyArray(), Bag(1));
    }

    /// <summary>
    /// Asserts that a key item a run of the world's track gave, which a look found in the bag, never
    /// comes back once the player sold it, after a save and load too: the loss is the player's own.
    /// </summary>
    [Fact]
    public void Due_NeverGivesBackAKeyItemThePlayerSoldAfterItArrived()
    {
        RubyHash entry = WorldGift();
        Take(entry, []);
        Done(entry, true, [new RubyArray { 613, 1 }]);

        RubyValue arrived = Bag(1);
        RubyValue sold = Bag(0);
        Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value) }, { "place", RubyNil.Value } });

        Assert.Equal((new RubyArray(), new RubyArray()), (arrived, sold));
        Assert.Equal(new RubyArray(), Bag(0));
    }

    /// <summary>
    /// Asserts that a key item a run of the player's own used up before the relay placed them on a
    /// track, which hands that run to no stream, is not given back by the bag check.
    /// </summary>
    [Fact]
    public void Due_NeverGivesBackAKeyItemAnOwnRunUsedUpBeforeTheTrackWasKnown()
    {
        RubyHash entry = WorldGift();
        Take(entry, []);
        Done(entry, true, [new RubyArray { 613, 1 }]);

        RubyValue unsent = RaidRan([new RubyArray { 613, -1 }], track: null);

        Assert.True(unsent.IsNil);
        Assert.Equal(new RubyArray(), Bag(0));
    }

    /// <summary>
    /// Asserts that a silent run of the history before the world's log, the talk that gives the found
    /// item 665, plays its own page keeping that item alone, at most one every six frames; and that
    /// its first failure gives it up for the catch-up's tables, which the save keeps, so it is derived
    /// no more, while the talk's other key item still derives a run of its own.
    /// </summary>
    [Fact]
    public void History_PlaysItsOwnPageAndIsGivenUpForTheTablesAtItsFirstFailure()
    {
        RubyHash Derive(int eventId, int item = 665) => Call(StoryTopics.ReplayDeriveTopic, new RubyHash
        {
            { "site", Page(1, eventId, 1) }, { "party", false }, { "only", new RubyArray { new RubyArray { item, 1 } } }, { "start", new RubyArray { Row(Variable(1001), 3) } },
        }).AsHash();

        RubyHash talk = Derive(15);
        Call(StoryTopics.ReplayQueueTopic, talk);
        Call(StoryTopics.ReplayQueueTopic, Derive(8));
        Drain(10);
        RubyHash first = Next();
        RubyHash tooSoon = Call(StoryTopics.ReplayNextTopic, new RubyHash { { "values", new RubyArray() } }) as RubyHash ?? [];
        Done(talk, false, [], failed: true);

        Assert.Equal(("derived:item:665:map:1:15:1", "replay", 1L, new RubyArray { new RubyArray { 665, 1 } }), (talk["id"].AsText(), first["do"].AsText(), first["page"].AsLong(), first["only"]));
        Assert.False(tooSoon.ContainsKey("do"));
        Assert.True(Derive(15).ContainsKey("waits"));
        Assert.Equal("derived:item:666:map:1:15:1", Derive(15, 666)["id"].AsText());
        Assert.Equal(new RubyArray { new RubyArray { 665, 1 } }, Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value).AsHash()["history_given_up"]);
    }

    /// <summary>
    /// Asserts that a silent run of the history waiting to give back the found item 665, which a run of
    /// the player's own gave meanwhile and the player sold since, is done without a replay, and that
    /// the save keeps the item as held.
    /// </summary>
    [Fact]
    public void History_NeverGivesBackAKeyItemARunOfThePlayersOwnGave()
    {
        RubyHash talk = Call(StoryTopics.ReplayDeriveTopic, new RubyHash
        {
            { "site", Page(1, 15, 1) }, { "party", false }, { "only", new RubyArray { new RubyArray { 665, 1 } } }, { "start", new RubyArray() },
        }).AsHash();
        Call(StoryTopics.ReplayQueueTopic, talk);
        RaidRan([new RubyArray { 665, 1 }], site: Page(1, 15, 1));
        Drain(10);

        Assert.Equal("done", Next()["do"].AsText());
        Assert.Equal(new RubyArray { new RubyArray { 665, "map:1:15" } }, Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value).AsHash()["held_gifts"]);
    }

    /// <summary>
    /// Asserts that a key item the story gives again after a use, as 508 at 2:31, comes by the silent
    /// run of its later gift for a player whose own runs got it by its first gift and used it up.
    /// </summary>
    [Fact]
    public void History_GivesAKeyItemTheStoryGivesAgainAfterTheOwnRunsUsedItUp()
    {
        RaidRan([new RubyArray { 665, 1 }], site: Page(1, 15, 1));
        RaidRan([new RubyArray { 665, -1 }], site: Page(1, 8, 1));
        RubyHash regift = Call(StoryTopics.ReplayDeriveTopic, new RubyHash
        {
            { "site", Page(1, 16, 1) }, { "party", false }, { "only", new RubyArray { new RubyArray { 665, 1 } } }, { "start", new RubyArray() },
        }).AsHash();
        Call(StoryTopics.ReplayQueueTopic, regift);
        Drain(10);
        RubyHash next = Next();

        Assert.Equal(("replay", new RubyArray { new RubyArray { 665, 1 } }), (next["do"].AsText(), next["only"]));
    }

    /// <summary>
    /// Asserts that the bag check gives a key item up once three replays of the run that gave it did
    /// not give it back, so a run that cannot give it again is not replayed for good.
    /// </summary>
    [Fact]
    public void Due_GivesUpAKeyItemAfterThreeReplaysGaveNothingBack()
    {
        RubyHash entry = WorldGift();
        Take(entry, []);
        Done(entry, true, [new RubyArray { 613, 1 }]);

        for (int tries = 0; tries < 3; tries++)
        {
            Assert.Equal(new RubyArray { entry }, Bag(0));
            Assert.Equal("replay", Next()["do"].AsText());
            Done(entry, false, [], failed: true);
        }

        Assert.Equal(new RubyArray(), Bag(0));
        Assert.Equal("0 replays waiting, 0 given up, 0 repaired", Call(StoryTopics.SyncTopic, RubyNil.Value).AsText());
    }

    /// <summary>
    /// Asserts that a run whose replay cannot start, its list missing from the player's game, is
    /// given up at once, as it read nothing that could wake it: the replay's end answers one more run
    /// given up, the sync summary counts it given up, not waiting, and it is never taken again.
    /// </summary>
    [Fact]
    public void Done_GivesUpARunWhoseReplayCannotStart()
    {
        RubyHash entry = Entry();
        Take(entry, [Row(Self(1, 7, "A"), false)]);

        RubyHash done = Call(StoryTopics.ReplayDoneTopic, new RubyHash
        {
            { "entry", entry }, { "reached", false }, { "unplayable", "no list to replay at [\"map\", 1, 7, 1]" }, { "before", new RubyArray() }, { "reads", new RubyArray() },
            { "had", new RubyArray() }, { "has", new RubyArray() },
        }).AsHash();

        Assert.Equal(1L, done["given_up"].AsLong());
        Assert.Equal("0 replays waiting, 1 given up, 0 repaired", Call(StoryTopics.SyncTopic, RubyNil.Value).AsText());
        Assert.Equal("pending", Take(entry, [Row(Self(1, 7, "A"), false)])["do"].AsText());
    }

    /// <summary>
    /// Asserts that a run of the world's track whose replay stopped short of its step having read
    /// nothing of the player's own is given up at once, so the catch-up pays its site from the tables
    /// (#89: Galda's landing waited for good with no reads), and that such a wait an older save kept
    /// is taken again on load and given up under the current rules.
    /// </summary>
    [Fact]
    public void Done_GivesUpARunThatStoppedWithNothingOfThePlayersOwnThatCanChange()
    {
        RubyHash landing = WorldGift();
        Assert.Equal("replay", Take(landing, [])["do"].AsText());
        RubyHash stopped = Done(landing, false, []);

        Assert.Equal(1L, stopped["given_up"].AsLong());
        Assert.Equal(new[] { "map:1:8:1" }, _topics.GivenUpSites);
        Assert.Equal("0 replays waiting, 1 given up, 0 repaired", Call(StoryTopics.SyncTopic, RubyNil.Value).AsText());

        RubyHash older = WorldGift();
        older["id"] = "w6";
        Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", RubyNil.Value }, { "place", RubyNil.Value } });
        Take(older, []);
        Call(StoryTopics.ReplayDoneTopic, new RubyHash
        {
            { "entry", older }, { "reached", false }, { "before", new RubyArray() }, { "reads", new RubyArray { Row(Variable(1001), 3) } },
            { "had", new RubyArray() }, { "has", new RubyArray() },
        });
        RubyHash saved = Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value).AsHash();
        saved["pending"] = new RubyArray(saved["pending"].AsArray().Select(run => (RubyValue)new RubyArray { run.AsArray()[0], new RubyHash() }));

        RubyValue judgedAgain = Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", saved }, { "place", RubyNil.Value } });
        Assert.Equal(new RubyArray { older }, judgedAgain);
        Assert.Equal("replay", Next()["do"].AsText());
        Assert.Equal(2L, Done(older, false, [])["given_up"].AsLong());
        Assert.Equal(new[] { "map:1:8:1" }, _topics.GivenUpSites);
    }

    /// <summary>
    /// Asserts that the log of a save made before failed replays were counted loads with its steps
    /// and the run that waits to be taken, and that a replay that kept its changes before it failed
    /// counts as replayed, so its gains are not given twice.
    /// </summary>
    [Fact]
    public void Log_ReadsASaveWithoutCountsOfFailedReplays()
    {
        RubyHash entry = Entry();
        Call(StoryTopics.ReplayDoneTopic, new RubyHash
        {
            { "entry", entry }, { "reached", true }, { "failed", true }, { "before", new RubyArray { Row(Self(1, 7, "A"), false), Row(Switch(2045), true) } },
            { "reads", new RubyArray() }, { "had", new RubyArray() }, { "has", new RubyArray() },
        });
        Call(StoryTopics.ReplayQueueTopic, entry);
        RubyHash saved = Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value).AsHash();
        bool counted = saved.Remove("failures");

        RubyValue queued = Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", saved }, { "place", RubyNil.Value } });

        Assert.True(counted);
        Assert.Equal(new RubyArray { entry }, queued);
        Assert.Equal("done", Take(entry, [])["do"].AsText());
    }

    /// <summary>
    /// Asserts that a save of 0.7.0 whose run waited on everything the player held, and one of
    /// 0.7.0.1 whose run waited on an item the player held besides a key, load with those runs
    /// waiting to be taken once more, since no replay waits on what the player holds anymore (user
    /// decision 2026-11-12).
    /// </summary>
    [Fact]
    public void Load_TakesARunThatWaitedOnWhatThePlayerHeldOnceMore()
    {
        Call(StoryTopics.ReplayQueueTopic, Entry());
        Call(StoryTopics.ReplayQueueTopic, OtherMembers(Entry()));
        RubyHash saved = Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value).AsHash();
        RubyArray written = saved["queued"].AsArray();
        saved["pending"] = new RubyArray
        {
            new RubyArray { written[0], new RubyHash { { "holdings", "0123456789ABCDEF" } } },
            new RubyArray { written[1], new RubyHash { { "item514", "0" }, { "ss1.7.A", "0" } } },
        };
        saved["queued"] = new RubyArray();

        RubyValue queued = Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", saved }, { "place", RubyNil.Value } });

        Assert.Equal(new RubyArray { Entry(), OtherMembers(Entry()) }, queued);
    }

    /// <summary>
    /// Asserts that a chest of the player's history with a trade plays the way its own letter shut
    /// it: the trade is answered, not asked, so a player caught up past the Fortune Teller gets the
    /// permit (user decision 2026-11-05).
    /// </summary>
    [Fact]
    public void Derive_AnswersAChestsTradeTheWayItsLetterShutIt()
    {
        RubyArray traded = [new RubyArray { new RubyArray { Page(1, 13, 1), 102, 0 }, 0, "choice", 0 }];
        Call(StoryTopics.ReplayScopesTopic, new RubyHash { { "party", true } });

        RubyHash derived = Call(StoryTopics.ReplayDeriveTopic, new RubyHash { { "chest", Self(1, 13, "B") }, { "party", true } }).AsHash();
        RubyHash taken = Take(derived, [Row(Self(1, 13, "B"), false)]);

        Assert.Equal(traded, derived["inputs"]);
        Assert.Equal(("replay", traded), (taken["do"].AsText(), taken["inputs"]));
    }

    /// <summary>
    /// Asserts that a page of the player's history named by its site, as the catch-up names the event
    /// of a Makina the world's level gives ("Give them to me / Not interested"), answers its choice by
    /// the branch that turns on the self switch closing it, so its run asks the player nothing.
    /// </summary>
    [Fact]
    public void Derive_AnswersAPagesChoiceByTheBranchThatClosesIt()
    {
        Call(StoryTopics.ReplayScopesTopic, new RubyHash { { "party", true } });

        RubyHash derived = Call(StoryTopics.ReplayDeriveTopic, new RubyHash { { "site", Page(1, 13, 1) }, { "party", true } }).AsHash();

        Assert.Equal(new RubyArray { new RubyArray { new RubyArray { Page(1, 13, 1), 102, 0 }, 0, "choice", 0 } }, derived["inputs"]);
    }

    /// <summary>
    /// Asserts that another member's trade like the Fortune Teller's, whose run gave the permit, is
    /// replayed with the opener's answer instead of asking the receiver, since a found item reaches
    /// every player (user decision 2026-11-05).
    /// </summary>
    [Fact]
    public void Take_AnswersTheTradeOfARunThatGaveAFoundItemTheOpenersWay()
    {
        RubyArray traded = [new RubyArray { new RubyArray { Page(1, 13, 1), 102, 0 }, 0, "choice", 0 }];
        Call(StoryTopics.ReplayScopesTopic, new RubyHash { { "party", true } });
        RubyHash entry = OtherMembers(Ran([Change(Self(1, 13, "B"), false, true)], site: Page(1, 13, 1), found: [new RubyArray { 610, 1 }]).AsHash());
        entry["inputs"] = traded;

        RubyHash taken = Take(entry, [Row(Self(1, 13, "B"), false)]);

        Assert.Equal(("replay", traded), (taken["do"].AsText(), taken["inputs"]));
    }

    /// <summary>
    /// Asserts that a talk that gave a key item, and changed only the player's own keys, still goes to
    /// the party, and is replayed by a member who lacks it (user decision 2026-11-04).
    /// </summary>
    [Fact]
    public void Ran_HandsATalkThatGaveAKeyItemToTheParty()
    {
        RubyHash entry = Ran([Change(Variable(9), 0, 1)], site: Page(1, 9, 1), found: [new RubyArray { 613, 1 }]).AsHash();

        Assert.Equal(("party", "party:1", true), (entry["scope"].AsText(), entry["stream"].AsText(), entry["found"] is RubyBool { Flag: true }));
        Assert.Equal(new RubyArray(), entry["keys"]);
        Assert.Equal("done", Take(entry, [])["do"].AsText());
        Assert.Equal("replay", Take(OtherMembers(entry), [])["do"].AsText());
    }

    /// <summary>
    /// Asserts that in a Raid World a talk that gave a key item goes to the player's track as the
    /// world's, naming the item, while one that gave a Makina, which every player gets by level, goes nowhere.
    /// </summary>
    [Fact]
    public void Ran_HandsARaidTalkThatGaveAKeyItemToTheWorldButNoMakina()
    {
        RubyHash entry = RaidRan([new RubyArray { 613, 1 }]).AsHash();

        Assert.Equal(("world", "t2", true), (entry["scope"].AsText(), entry["stream"].AsText(), entry["found"] is RubyBool { Flag: true }));
        Assert.Equal(new RubyArray { new RubyArray { 613, 1 } }, entry["gives"]);
        Assert.True(RaidRan([new RubyArray { 700, 1 }]).IsNil);
    }

    /// <summary>
    /// Asserts that the Medal King's run is never handed over, though it changed a world key and
    /// gives: his free gift reaches every player by its own rule.
    /// </summary>
    [Fact]
    public void Ran_NeverHandsOverTheMedalKingsRun()
    {
        Assert.True(Ran([Change(Switch(300), false, true)], site: Page(1, 12, 1)).IsNil);
    }

    /// <summary>
    /// Asserts that a battle's drop of a key item reaches the other members of a Classic party like a
    /// found item's run (user decision 2026-11-05): the player who won it never takes it back, another
    /// member's game gets the item once with its notice, and a save made after it knows it as done.
    /// </summary>
    [Fact]
    public void Drop_HandsAKeyItemFromABattleToTheParty()
    {
        RubyHash entry = Call(StoryTopics.ReplayDropTopic, Drop(true, [new RubyArray { 613, 1 }])).AsHash();
        RubyHash other = OtherMembers(entry);
        other["opener"] = "Ana";
        RubyHash crossed = Call(StoryTopics.ReplayUnwireTopic, Call(StoryTopics.ReplayWireTopic, other)).AsHash();
        crossed["opener"] = "Ana";

        RubyHash gain = Take(crossed, []);
        RubyHash done = Call(StoryTopics.ReplayDoneTopic, new RubyHash
        {
            { "entry", crossed }, { "reached", true }, { "before", new RubyArray() }, { "reads", new RubyArray() },
            { "had", new RubyArray() }, { "has", new RubyArray { new RubyArray { "i613", 1, "Colosseum Pass", false } } },
        }).AsHash();
        Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value) }, { "place", RubyNil.Value } });

        Assert.Equal(("party", "party:1", new RubyArray { "game", "drop" }), (entry["scope"].AsText(), entry["stream"].AsText(), entry["site"]));
        Assert.Equal("done", Take(entry, [])["do"].AsText());
        Assert.Equal(("gain", new RubyArray { new RubyArray { 613, 1 } }), (gain["do"].AsText(), gain["items"]));
        Assert.Equal("Ana won a battle drop for everyone: Colosseum Pass.", done["notice"].AsText());
        Assert.Equal("done", Take(crossed, [])["do"].AsText());
    }

    /// <summary>
    /// Asserts that in a Raid World a battle's drop of a key item goes to the player's track as the
    /// world's; another player's drop that the world's track hands on gives its item, though the
    /// player's own drop stands at the same site, and the player's own comes back as done; a drop of
    /// a Makina, which every player gets by level, goes nowhere.
    /// </summary>
    [Fact]
    public void Drop_HandsARaidDropToTheWorldButNoMakina()
    {
        RubyHash entry = Call(StoryTopics.ReplayDropTopic, Drop(false, [new RubyArray { 613, 1 }])).AsHash();
        RubyHash others = OtherMembers(entry);
        others["stream"] = "world";
        RubyHash back = OtherMembers(others);
        back["id"] = entry["id"];

        Assert.Equal(("world", "t2"), (entry["scope"].AsText(), entry["stream"].AsText()));
        Assert.Equal("gain", Take(others, [])["do"].AsText());
        Assert.Equal("done", Take(back, [])["do"].AsText());
        Assert.True(Call(StoryTopics.ReplayDropTopic, Drop(false, [new RubyArray { 700, 1 }])).IsNil);
    }

    /// <summary>
    /// Asserts that a key item bought in a shop reaches the other players of a Raid World as a
    /// battle's drop does (user decision 2026-11-13): it goes to the player's track as the world's,
    /// another player's game gains it once with its notice, and the buyer's own comes back as done.
    /// </summary>
    [Fact]
    public void Shop_HandsABoughtKeyItemToTheOtherPlayersOnce()
    {
        RubyHash entry = Call(StoryTopics.ReplayShopTopic, Drop(false, [new RubyArray { 613, 1 }])).AsHash();
        RubyHash other = OtherMembers(entry);
        other["stream"] = "world";
        RubyHash crossed = Call(StoryTopics.ReplayUnwireTopic, Call(StoryTopics.ReplayWireTopic, other)).AsHash();
        crossed["opener"] = "Ana";
        RubyHash back = OtherMembers(entry);
        back["id"] = entry["id"];

        RubyHash gain = Take(crossed, []);
        RubyHash done = Call(StoryTopics.ReplayDoneTopic, new RubyHash
        {
            { "entry", crossed }, { "reached", true }, { "before", new RubyArray() }, { "reads", new RubyArray() },
            { "had", new RubyArray() }, { "has", new RubyArray { new RubyArray { "i613", 1, "Colosseum Pass", false } } },
        }).AsHash();

        Assert.Equal(("world", "t2", new RubyArray { "game", "shop" }), (entry["scope"].AsText(), entry["stream"].AsText(), entry["site"]));
        Assert.Equal(("gain", new RubyArray { new RubyArray { 613, 1 } }), (gain["do"].AsText(), gain["items"]));
        Assert.Equal("Ana bought for everyone: Colosseum Pass.", done["notice"].AsText());
        Assert.Equal("done", Take(crossed, [])["do"].AsText());
        Assert.Equal("done", Take(back, [])["do"].AsText());
    }

    /// <summary>
    /// Asserts that a Raid World save keeps no step of a run of a page no player hands over, nor of
    /// the player's own drops on the world's track once the track handed them back at or below the
    /// save's cursor; those drops still come back as done until then.
    /// </summary>
    [Fact]
    public void LogSave_KeepsNoStepOfARaidRunNobodyHandsOverNorOfOwnDropsPassed()
    {
        Call(StoryTopics.EnterTopic, new RubyHash { { "world", "w1" }, { "fresh", false } });
        RubyValue plainPage = RaidRan([], [Change(Switch(301), false, true)], "world");
        RubyHash drop = Call(StoryTopics.ReplayDropTopic, Drop(false, [new RubyArray { 613, 1 }], "world")).AsHash();
        RubyHash back = OtherMembers(drop);
        back["id"] = drop["id"];
        back["stream"] = "raid:w1:world";
        back["n"] = 3;
        Call(StoryTopics.ReplayQueueTopic, back);
        string taken = Take(back, [])["do"].AsText();

        RubyHash saved = Call(StoryTopics.ReplayLogSaveTopic, RubyNil.Value).AsHash();

        Assert.True(plainPage.IsNil);
        Assert.Equal("done", taken);
        Assert.Equal(new RubyArray(), saved["steps"]);
    }

    /// <summary>
    /// Asserts that a story event told in a Raid World gives each player its effects once: the
    /// teller's own run comes back from the world's track as done, though another player's run of
    /// the same page waited in the teller's log as they told it, and a watcher, whose watching showed
    /// the scene but gave nothing of the player's own, replays it once and never again.
    /// </summary>
    [Fact]
    public void Telling_GivesTheTellerAndAWatcherTheEventOnce()
    {
        RubyHash waiting = WorldGift();
        waiting["n"] = 1;
        Take(waiting, []);
        Done(waiting, false, []);
        RubyHash told = RaidRan([], [Change(Switch(300), false, true)], "world", Page(1, 8, 1)).AsHash();
        told["stream"] = "raid:w1:world";
        told["n"] = 2;

        string teller = Take(told, [])["do"].AsText();
        Call(StoryTopics.ReplayLogTopic, new RubyHash { { "log", RubyNil.Value }, { "place", new RubyArray { 5, 0, 0, 0 } } });
        string watcher = Take(told, [])["do"].AsText();
        Done(told, true, []);
        string again = Take(told, [])["do"].AsText();

        Assert.Equal(("done", "replay", "done"), (teller, watcher, again));
    }

    /// <summary>
    /// Makes the entry of a run of the world's track in a Raid World that turned the world's 300 on
    /// and gave a key item.
    /// </summary>
    /// <returns>The entry.</returns>
    private static RubyHash WorldGift() => new()
    {
        { "id", "w5" }, { "site", Page(1, 8, 1) }, { "stream", "raid:w1:world" }, { "scope", "world" }, { "opener", "Ana" },
        { "keys", new RubyArray { Row(Switch(300), false) } }, { "place", new RubyArray { 5, 0, 0, 0 } }, { "start", new RubyArray() }, { "inputs", new RubyArray() },
        { "derived", false }, { "found", true },
    };

    /// <summary>
    /// Takes the run due now of the save's log, without values.
    /// </summary>
    /// <returns>The answer.</returns>
    private RubyHash Next() => Call(StoryTopics.ReplayNextTopic, new RubyHash { { "values", new RubyArray() } }).AsHash();

    /// <summary>
    /// Ends a replay, its holdings left out.
    /// </summary>
    /// <param name="entry">The run's entry.</param>
    /// <param name="reached">Whether it reached its step and kept what it did.</param>
    /// <param name="found">The found items it gave or used up: [[item, change], ...].</param>
    /// <param name="failed">Whether it failed.</param>
    /// <returns>The answer.</returns>
    private RubyHash Done(RubyHash entry, bool reached, RubyArray found, bool failed = false) => Call(StoryTopics.ReplayDoneTopic, new RubyHash
    {
        { "entry", entry }, { "reached", reached }, { "failed", failed }, { "before", new RubyArray() }, { "reads", new RubyArray() },
        { "had", new RubyArray() }, { "has", new RubyArray() }, { "found", found },
    }).AsHash();

    /// <summary>
    /// Has a quiet moment look at the runs that wait with how many of the key item 613 the bag holds.
    /// </summary>
    /// <param name="count">How many it holds.</param>
    /// <returns>The entries handed back.</returns>
    private RubyValue Bag(int count) => Call(StoryTopics.ReplayDueTopic, new RubyHash { { "values", new RubyArray { new RubyArray { "bag", 613, count } } } });

    /// <summary>
    /// Makes the entry of a run another member's game made of the chest.
    /// </summary>
    /// <returns>The entry.</returns>
    private static RubyHash Entry() => new()
    {
        { "id", "x1" }, { "site", Page(1, 7, 1) }, { "stream", "party:1" }, { "scope", "party" }, { "opener", "Ana" },
        { "keys", new RubyArray { Row(Switch(2045), false), Row(Self(1, 7, "A"), false) } }, { "place", new RubyArray { 5, 0, 0, 0 } },
        { "start", new RubyArray { Row(Variable(1001), 5) } }, { "inputs", new RubyArray() }, { "derived", false },
    };

    /// <summary>
    /// Ends a run of a page the player's game ran as a member of a Classic party, the chest by default.
    /// </summary>
    /// <param name="changed">The keys it changed, see <see cref="Change"/>.</param>
    /// <param name="party">The party's stream, <see langword="null"/> for a player alone.</param>
    /// <param name="site">The page it ran, the chest's unless given.</param>
    /// <param name="owner">Whether the player owns the story's stream, as its leader.</param>
    /// <returns>The answer.</returns>
    /// <param name="found">The found items it gave: [[item, change], ...], <see langword="null"/> for none.</param>
    private RubyValue Ran(RubyArray changed, string? party = "party:1", RubyArray? site = null, bool owner = true, RubyArray? found = null) => Call(StoryTopics.ReplayRanTopic, new RubyHash
    {
        { "site", site ?? Page(1, 7, 1) }, { "party", true }, { "stream", "story:lead" }, { "party_stream", party is null ? RubyNil.Value : party }, { "owner", owner },
        { "changed", changed }, { "found", found is null ? RubyNil.Value : found }, { "start", new RubyArray { Row(Variable(1001), 5) } }, { "place", new RubyArray { 5, 0, 0, 0 } },
        { "inputs", new RubyArray() }, { "opener", "Ana" },
    });

    /// <summary>
    /// Ends a run of a page the player's game ran as a member of a Classic party that changed no
    /// shared key and gave no found item.
    /// </summary>
    /// <param name="site">The page it ran.</param>
    /// <returns>Whether the run still goes to <see cref="StoryTopics.ReplayRanTopic"/>.</returns>
    private bool Answered(RubyArray site) =>
        Call(StoryTopics.ReplayAnsweredTopic, new RubyHash { { "site", site }, { "party", true }, { "inputs", new RubyArray() } }) is RubyBool { Flag: true };

    /// <summary>
    /// Ends a run of a Raid World player's talk, on their own track and changing no shared key unless given.
    /// </summary>
    /// <param name="found">The found items it gave: [[item, change], ...].</param>
    /// <param name="changed">The keys it changed, see <see cref="Change"/>.</param>
    /// <param name="track">The track the player plays, <see langword="null"/> before the relay placed them.</param>
    /// <param name="site">The page it ran, the talk's unless given.</param>
    /// <returns>The answer.</returns>
    private RubyValue RaidRan(RubyArray found, RubyArray? changed = null, string? track = "t2", RubyArray? site = null) => Call(StoryTopics.ReplayRanTopic, new RubyHash
    {
        { "site", site ?? Page(1, 9, 1) }, { "party", false }, { "stream", track is null ? RubyNil.Value : track }, { "party_stream", RubyNil.Value }, { "owner", false }, { "changed", changed ?? [] },
        { "found", found }, { "start", new RubyArray() }, { "place", new RubyArray { 5, 0, 0, 0 } }, { "inputs", new RubyArray() }, { "opener", "Ana" },
    });

    /// <summary>
    /// Hands over the drops of a battle the player won, as a member of a Classic party or on their own
    /// track of a Raid World.
    /// </summary>
    /// <param name="classic">Whether the world is a Classic world.</param>
    /// <param name="found">The found items the drops gave: [[item, change], ...].</param>
    /// <param name="track">The track the player plays in a Raid World.</param>
    /// <returns>The request.</returns>
    private static RubyHash Drop(bool classic, RubyArray found, string track = "t2") => new()
    {
        { "party", classic }, { "stream", classic ? RubyNil.Value : track }, { "party_stream", classic ? "party:1" : RubyNil.Value }, { "found", found }, { "opener", RubyNil.Value },
    };

    /// <summary>
    /// Makes an entry as another member's game would hand it: the same run under another id.
    /// </summary>
    /// <param name="entry">The entry.</param>
    /// <returns>The other member's entry.</returns>
    private static RubyHash OtherMembers(RubyHash entry)
    {
        var other = new RubyHash();
        foreach ((RubyValue key, RubyValue value) in entry)
        {
            other.Add(key, value);
        }

        other["id"] = "x9";
        return other;
    }

    /// <summary>
    /// Hands the player's game an entry, which the save's log answers as the run due now.
    /// </summary>
    /// <param name="entry">The entry.</param>
    /// <param name="values">The rows of the receiver's values the request holds.</param>
    /// <returns>The answer, without the entry it names and the count of runs given up.</returns>
    private RubyHash Take(RubyHash entry, RubyArray values)
    {
        Call(StoryTopics.ReplayQueueTopic, entry);
        RubyHash answer = Call(StoryTopics.ReplayNextTopic, new RubyHash { { "values", values } }).AsHash();
        if (answer.TryGetValue("entry", out RubyValue? taken))
        {
            Assert.Equal(entry["id"], taken.AsHash()["id"]);
            answer.Remove("entry");
            answer.Remove("given_up");
        }

        return answer;
    }

    /// <summary>
    /// Names a map event's page as the scripts hand a site over.
    /// </summary>
    /// <param name="map">The map.</param>
    /// <param name="eventId">The event.</param>
    /// <param name="page">The page, from 1.</param>
    /// <returns>["map", map, event, page].</returns>
    private static RubyArray Page(int map, int eventId, int page) => ["map", map, eventId, page];

    /// <summary>
    /// Names a switch as the scripts hand it over.
    /// </summary>
    /// <param name="id">The switch.</param>
    /// <returns>[0, id].</returns>
    private static RubyArray Switch(int id) => [0, id];

    /// <summary>
    /// Names a variable as the scripts hand it over.
    /// </summary>
    /// <param name="id">The variable.</param>
    /// <returns>[1, id].</returns>
    private static RubyArray Variable(int id) => [1, id];

    /// <summary>
    /// Names a self switch as the scripts hand it over.
    /// </summary>
    /// <param name="map">The map.</param>
    /// <param name="eventId">The event.</param>
    /// <param name="letter">The letter.</param>
    /// <returns>[2, [map, event, letter]].</returns>
    private static RubyArray Self(int map, int eventId, string letter) => [2, new RubyArray { map, eventId, letter }];

    /// <summary>
    /// Writes a key with its value as a row.
    /// </summary>
    /// <param name="key">The key.</param>
    /// <param name="value">The value.</param>
    /// <returns>[kind, key, value].</returns>
    private static RubyArray Row(RubyArray key, RubyValue value) => [key[0], key[1], value];

    /// <summary>
    /// Writes a key a run changed with its values before and after.
    /// </summary>
    /// <param name="key">The key.</param>
    /// <param name="before">Its value before.</param>
    /// <param name="after">Its value after.</param>
    /// <returns>[kind, key, before, after].</returns>
    private static RubyArray Change(RubyArray key, RubyValue before, RubyValue after) => [key[0], key[1], before, after];

    /// <summary>
    /// Calls a topic and reads the value it answers.
    /// </summary>
    /// <param name="topic">The topic.</param>
    /// <param name="request">The request.</param>
    /// <returns>The value, nil for no reply.</returns>
    private RubyValue Call(string topic, RubyValue request) => Call(_context, topic, request);

    /// <summary>
    /// Calls a topic of a game's context and takes its value, asserting it answered.
    /// </summary>
    /// <param name="context">The game's context.</param>
    /// <param name="topic">The topic.</param>
    /// <param name="request">The request.</param>
    /// <returns>The value, nil for no reply.</returns>
    private static RubyValue Call(BridgeContext context, string topic, RubyValue request)
    {
        byte[] buffer = new byte[256 * 1024];
        int length = context.Call(Encoding.UTF8.GetBytes(topic), request.IsNil ? [] : RubyMarshal.Write(request), buffer);
        if (length == 0)
        {
            return RubyNil.Value;
        }

        RubyHash envelope = RubyMarshal.Read(buffer.AsSpan(0, length)).AsHash();
        Assert.True(RubyBool.True.Equals(envelope["ok"]), envelope.ToString());
        return envelope["value"];
    }

    /// <summary>
    /// Drains a frame.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <param name="topic">The topic of the event to read, <see langword="null"/> for none.</param>
    /// <returns>The event's payload, <see langword="null"/> when the frame posted none.</returns>
    private RubyValue? Drain(long frame, string? topic = null)
    {
        byte[] buffer = new byte[256 * 1024];
        int length = _context.Drain(frame, buffer);
        return length == 0 ? null : RubyMarshal.Read(buffer.AsSpan(0, length)).AsArray().LastOrDefault(entry => entry.AsArray()[0].AsText() == topic)?.AsArray()[1];
    }

    /// <summary>
    /// A log that keeps nothing.
    /// </summary>
    private sealed class QuietLog : IBridgeLog
    {
        /// <inheritdoc />
        public void Write(string line)
        {
        }
    }
}
