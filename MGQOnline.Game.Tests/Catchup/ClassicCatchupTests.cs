//----------------------------------------------------------------
//  ClassicCatchupTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-20: Checked that a member, also one as far along as the leader, gets a key item of the leader's history by a silent run of its event
//                            - Checked that a party chest the leader opened plays whole in the member's game only where it gave a key item the member lacks, with no run of the item alone, also for a member as far along
//      Paulinchen  2026-11-07: Walked a member past the Great Decision catching up with the rows of the leader's side
//      Paulinchen  2026-11-06: Dropped the checks that replayed recorded cases
//                            - Walked a member behind catching up with both sides' rows and their own side's
//      Paulinchen  2026-11-05: Replayed every call the script tests answer by its recorded answer, and what the catch-up reads over each table set
//                            - Replayed the recorded calls of the Classic catch-up, the side and the key item loan on the one engine
//                            - Created
//
//----------------------------------------------------------------

using System.Collections.Generic;
using System.Linq;
using System.Text.Json;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Catchup;
using MGQOnline.Game.Story;

namespace MGQOnline.Game.Tests.Catchup;

/// <summary>
/// Covers how a Classic party's member catches up with the leader's story on the one catch-up
/// engine.
/// </summary>
public sealed class ClassicCatchupTests
{
    /// <summary>
    /// Asserts that a member behind catches up with the skills the leader's story passed: those both
    /// sides get and those of the side the member took along, never the other side's.
    /// </summary>
    [Fact]
    public void MemberBehind_CatchesUpWithTheRowsOfBothSidesAndTheirOwn()
    {
        CatchupTables tables = Read("""
            {"rewards": [
              {"kind": "skill", "id": 13, "amount": 1, "site": "map:50:1:1", "part": "1", "step": 10, "side": null, "marks": [["v", 1001, 10]], "ran": true},
              {"kind": "skill", "id": 11, "amount": 1, "site": "map:50:3:1", "part": "1", "step": 10, "side": "alice", "marks": [["v", 1001, 10]], "ran": true},
              {"kind": "skill", "id": 12, "amount": 1, "site": "map:50:4:1", "part": "1", "step": 10, "side": "ilias", "marks": [["v", 1001, 10]], "ran": true}]}
            """);

        RubyArray actions = new CatchupEngine().Classic(tables, Request("alice"), ClassicParty.None)["actions"].AsArray();

        Assert.Equal([13L, 11L], Skills(actions));
    }

    /// <summary>
    /// Asserts that a member who answered the side question after the leader passed the Great
    /// Decision gets the Part 3 rows of the leader's side, the one the switches show, not of the
    /// side they picked.
    /// </summary>
    [Fact]
    public void MemberPastTheDecision_GetsThePartThreeRowsOfTheLeadersSide()
    {
        CatchupTables tables = Read("""
            {"rewards": [
              {"kind": "skill", "id": 21, "amount": 1, "site": "map:60:3:1", "part": "3", "step": 36, "side": "alice", "marks": [["v", 1001, 36]], "ran": true},
              {"kind": "skill", "id": 22, "amount": 1, "site": "map:60:4:1", "part": "3", "step": 36, "side": "ilias", "marks": [["v", 1001, 36]], "ran": true}]}
            """);
        RubyHash request = Request("alice");
        request["before"] = Story(35);
        request["leader"] = Story(40);
        request["leader"].AsHash()["s"] = new RubyArray { 5 };
        request["leader"].AsHash()["v"].AsArray().Add(new RubyArray { 1141, 1 });

        RubyArray actions = new CatchupEngine().Classic(tables, request, ClassicParty.None)["actions"].AsArray();

        Assert.Equal([22L], Skills(actions));
    }
    /// <summary>
    /// Asserts that a member gets a key item of the leader's history by a silent run of the event
    /// that gave it, which keeps the item alone, as a Raid World's history brings it: behind the
    /// leader, and as far along as the leader with nothing else of the history (#100: a member as far
    /// along lacked the Soul of the Warrior God the King of Remina gave the leader). An item the save
    /// was seen holding by that gift never comes back.
    /// </summary>
    [Fact]
    public void KeyItemOfTheLeadersHistory_ComesByASilentRunOfItsEvent()
    {
        CatchupTables tables = Read("""
            {"key_items": [{"item": 610, "amount": 1, "site": "map:5:9:1", "part": "1", "step": 10, "side": null, "marks": [["v", 1001, 10]], "ran": true}],
             "rewards": [{"kind": "skill", "id": 13, "amount": 1, "site": "map:50:1:1", "part": "1", "step": 10, "side": null, "marks": [["v", 1001, 10]], "ran": true}]}
            """);
        var run = new RubyHash { { "site", new RubyArray { "map", 5, 9, 1 } }, { "only", new RubyArray { new RubyArray { 610, 1 } } }, { "start", new RubyArray { new RubyArray { 1, 1001, 10 } } } };
        RubyHash alongside = Request(null);
        alongside["before"] = Story(20);
        alongside["items_only"] = true;

        RubyArray behind = new CatchupEngine().Classic(tables, Request(null), ClassicParty.None)["actions"].AsArray();
        RubyArray along = new CatchupEngine().Classic(tables, alongside, ClassicParty.None)["actions"].AsArray();
        RubyArray held = new CatchupEngine { KeyItemHeld = _ => true }.Classic(tables, alongside, ClassicParty.None)["actions"].AsArray();

        Assert.Contains(behind, action => IsRun(action, run));
        Assert.DoesNotContain(behind, action => action.AsArray() is [RubyString { Text: "give" }, RubyString { Text: "i" }, ..]);
        Assert.True(IsRun(Assert.Single(along, action => action.AsArray()[0].AsText() != "log"), run));
        Assert.DoesNotContain(held, action => action.AsArray()[0].AsText() == "replay");
    }

    /// <summary>
    /// Asserts that a party chest the leader's story opened plays whole in the game of a member
    /// behind where its page gave the leader a key item the member lacks, once, with no silent run
    /// of that item alone, one the world's chests list too, while a party chest that gave none stays
    /// shut and a closure of the member's own that is no chest plays (#100: like a Raid World). A
    /// member as far along as the leader gets that party chest whole too, and nothing else of it.
    /// </summary>
    [Fact]
    public void PartyChestsTheLeaderOpened_PlayWholeOnlyWhereTheyGaveAnItemTheMemberLacks()
    {
        CatchupTables tables = Read("""
            {"key_items": [{"item": 610, "amount": 1, "site": "map:5:9:1", "part": "1", "step": 10, "side": null, "marks": [["v", 1001, 10]], "ran": true}],
             "chests": [{"key": "ss6.4.A", "items": [611], "part": "1", "step": 12}],
             "party_chests": [{"key": "ss5.9.A"}, {"key": "ss6.4.A"}, {"key": "ss7.2.A"}]}
            """);
        RubyHash request = Request(null);
        request["leader"].AsHash()["ss"] = new RubyArray { new RubyArray { 5, 9, "A" }, new RubyArray { 6, 4, "A" }, new RubyArray { 7, 2, "A" }, new RubyArray { 8, 1, "A" } };
        request["items"].AsHash()["i611"] = 0;
        request["selves"] = new RubyHash { { "leader", request["leader"].AsHash()["ss"] }, { "own", new RubyArray() } };

        RubyHash[] Runs(RubyHash asked) => [.. new CatchupEngine().Classic(tables, asked, new ClassicParty(_ => true))["actions"].AsArray()
            .Select(action => action.AsArray()).Where(action => action[0].AsText() == "replay").Select(action => action[1].AsHash())];
        RubyHash[] behind = Runs(request);
        request["items_only"] = true;
        RubyHash[] along = Runs(request);

        Assert.Equal<RubyValue>([StoryPlain.Plain(StoryKey.SelfSwitch(6, 4, "A")), StoryPlain.Plain(StoryKey.SelfSwitch(5, 9, "A")), StoryPlain.Plain(StoryKey.SelfSwitch(8, 1, "A"))],
            behind.Select(run => run["chest"]));
        Assert.All(behind, run => Assert.True(run["only"].IsNil));
        Assert.Contains(along, run => run["chest"].Equals(StoryPlain.Plain(StoryKey.SelfSwitch(5, 9, "A"))) && run["only"].IsNil);
        Assert.DoesNotContain(along, run => run["chest"].Equals(StoryPlain.Plain(StoryKey.SelfSwitch(7, 2, "A"))) || run["chest"].Equals(StoryPlain.Plain(StoryKey.SelfSwitch(8, 1, "A"))));
    }

    /// <summary>
    /// Tells whether an action is a run.
    /// </summary>
    /// <param name="action">The action.</param>
    /// <param name="run">The run's fields.</param>
    /// <returns>Whether it is.</returns>
    private static bool IsRun(RubyValue action, RubyHash run) => action.AsArray() is [RubyString { Text: "replay" }, var fields, ..] && fields.Equals(run);

    /// <summary>
    /// Asserts that the Noble Orb the leader bought from the Medal King (job item 662, switch 2336)
    /// is left out of a Classic member's catch-up, which his gift alone gives.
    /// </summary>
    [Fact]
    public void NobleOrb_IsLeftToTheMedalKingsGift()
    {
        CatchupTables tables = Read("""
            {"rewards": [{"kind": "item", "id": 662, "amount": 1, "site": "ce:140", "part": "1", "step": 13, "side": null, "marks": [["v", 1001, 13], ["s", 2336]], "ran": true}],
             "prize_switches": [{"switch": 2336}]}
            """);
        RubyHash request = Request(null);
        request["leader"].AsHash()["s"] = new RubyArray { 2336 };

        RubyArray actions = new CatchupEngine().Classic(tables, request, ClassicParty.None)["actions"].AsArray();

        Assert.DoesNotContain(actions, action => action.AsArray()[0].AsText() == "give");
    }

    /// <summary>
    /// Makes the request of a member at step 5 behind a leader at step 20, who holds none of items 610
    /// and 662.
    /// </summary>
    /// <param name="pick">The side the member took along, <see langword="null"/> while unknown.</param>
    /// <returns>The request.</returns>
    private static RubyHash Request(string? pick) => new()
    {
        { "before", Story(5) }, { "leader", Story(20) }, { "pick", pick is null ? RubyNil.Value : pick }, { "roster", new RubyArray() },
        { "items", new RubyHash { { "i610", 0 }, { "i662", 0 } } },
    };

    /// <summary>
    /// Lists the skills a catch-up's actions give.
    /// </summary>
    /// <param name="actions">The actions.</param>
    /// <returns>The skills, in their order.</returns>
    private static IEnumerable<long> Skills(RubyArray actions) =>
        actions.Select(action => action.AsArray()).Where(action => action[0].AsText() == "give" && action[1].AsText() == "skill").Select(action => action[2].AsLong());

    /// <summary>
    /// Makes a story at a step of the main story.
    /// </summary>
    /// <param name="step">The main story's progress.</param>
    /// <returns>The story as the snapshot holds it.</returns>
    private static RubyHash Story(long step) => new()
    {
        { "s", new RubyArray() }, { "v", new RubyArray { new RubyArray { 1001, step } } }, { "ss", new RubyArray() },
    };

    /// <summary>
    /// Reads rows.
    /// </summary>
    /// <param name="json">The rows by table.</param>
    /// <returns>The tables.</returns>
    private static CatchupTables Read(string json)
    {
        using JsonDocument document = JsonDocument.Parse(json);
        return CatchupTables.Read(document.RootElement);
    }
}
