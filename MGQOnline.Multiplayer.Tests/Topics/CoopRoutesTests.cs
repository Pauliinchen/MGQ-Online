//----------------------------------------------------------------
//  CoopRoutesTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-15: Walked an invite, a held encounter and a press of the Join Battle hotkey through the frame
//      Paulinchen  2026-11-08: Moved to the MGQOnline.Multiplayer namespace
//      Paulinchen  2026-11-05: Created
//
//----------------------------------------------------------------

using System.Collections.Generic;
using System.Linq;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Coop;
using MGQOnline.Multiplayer.Topics;

namespace MGQOnline.Multiplayer.Tests.Topics;

/// <summary>
/// Walks the co-op messages another player sends through the world room's gates into the DLL's
/// co-op topics: those the matchmaking takes itself, those it hands the scripts, and those the map's
/// gate drops outside a Raid World.
/// </summary>
public sealed class CoopRoutesTests
{
    /// <summary>
    /// The seat of the other player, a member of the player's party.
    /// </summary>
    private const int MemberSeat = 2;

    /// <summary>
    /// The seat of another player outside the party.
    /// </summary>
    private const int StrangerSeat = 4;

    /// <summary>
    /// The party the member made, which the player joined.
    /// </summary>
    private const string PartyId = "id-member0p1";

    /// <summary>
    /// The co-op topics over the room <see cref="World"/> makes.
    /// </summary>
    private TopicCaller _topics = new(_ => { });

    /// <summary>
    /// Asserts that a Classic world drops a stranger's co-op message through the map's gate, while a
    /// party member's late join by choice passes to the scripts.
    /// </summary>
    [Fact]
    public void ClassicWorld_MapGate_PassesOnlyAMembersLateJoin()
    {
        OverviewTestRoom world = World(raid: false);

        world.Receive(StrangerSeat, ("map_coop", "invite"), ("mmap", "3"), ("bid", "c1"), ("troop", "40"), ("seats", "0"), ("map", "3"));
        world.Receive(StrangerSeat, ("map_coop", "off"), ("mmap", "3"), ("bid", "c1"));
        Assert.Empty(_topics.Drain());

        world.Receive(MemberSeat, ("map_coop", "off"), ("mmap", "3"), ("bid", "c2"));
        (string topic, RubyValue payload) = Assert.Single(_topics.Drain());
        Assert.Equal(CoopRoomTopics.MessageEvent, topic);
        Assert.Equal((MemberSeat, "off", "c2"), (payload.AsHash()["seat"].AsInt(), Field(payload, "coop"), Field(payload, "bid")));
    }

    /// <summary>
    /// Asserts that a Raid World takes any player's invite through the map's gate itself, telling
    /// the scripts only the status with the invite that waits, and hands them a request to join its
    /// running battle.
    /// </summary>
    [Fact]
    public void RaidWorld_MapGate_KeepsAnInviteAndHandsOverARequest()
    {
        OverviewTestRoom world = World(raid: true);

        world.Receive(StrangerSeat, ("map_coop", "invite"), ("mmap", "3"), ("bid", "r1"), ("troop", "40"), ("seats", "0"), ("map", "3"));
        (string topic, RubyValue status) = Assert.Single(_topics.Drain());
        Assert.Equal(CoopRoomTopics.StatusEvent, topic);
        Assert.Equal((StrangerSeat, "r1"), (status.AsHash()["waiting"].AsHash()["seat"].AsInt(), status.AsHash()["waiting"].AsHash()["bid"].AsText()));

        world.Receive(StrangerSeat, ("map_coop", "hot"), ("mmap", "3"), ("bid", "own1"), ("troop", "50"), ("seats", ""), ("map", "3"));
        (topic, RubyValue request) = Assert.Single(_topics.Drain());
        Assert.Equal((CoopRoomTopics.MessageEvent, "hot", "own1"), (topic, Field(request, "coop"), Field(request, "bid")));
    }

    /// <summary>
    /// Asserts that the answer of a running battle's host the player never asked stays with the DLL's
    /// asking side, past the party's gate as past the map's, and reaches no script.
    /// </summary>
    [Fact]
    public void AnswerToAnAsk_StaysWithTheAskingSide()
    {
        OverviewTestRoom world = World(raid: true);

        world.Receive(StrangerSeat, ("map_coop", "hot_no"), ("mmap", "3"), ("bid", "r2"));
        world.Receive(MemberSeat, ("coop", "hot_ok"), ("party", PartyId), ("bid", "r2"));

        Assert.DoesNotContain(_topics.Drain(), sent => sent.Topic == CoopRoomTopics.MessageEvent);
    }

    /// <summary>
    /// Asserts that the frame keeps an invite while an event runs, tells the scripts once it is ready
    /// as the player is free, hands it over when they take it, and tells them no more afterwards.
    /// </summary>
    [Fact]
    public void Invite_OnceThePlayerIsFree_IsReadyForTheScriptsToTake()
    {
        OverviewTestRoom world = World(raid: false);
        _topics.Call(CoopRoomTopics.FrameTopic, Facts(interpreter: true));
        world.Receive(MemberSeat, ("coop", "invite"), ("party", PartyId), ("bid", "i1"), ("troop", "40"), ("seats", "0"), ("map", "3"));

        Assert.False(Status(_topics.Drain())!["ready"].AsBool());
        Assert.Null(Status(_topics.Drain()));

        _topics.Call(CoopRoomTopics.FrameTopic, Facts());
        Assert.True(Status(_topics.Drain())!["ready"].AsBool());
        RubyHash taken = _topics.Call(CoopRoomTopics.PollTopic, new RubyHash { { "facts", Facts() } })!.AsHash();

        RubyHash step = Assert.Single(taken["actions"].AsArray()).AsHash();
        Assert.Equal(("accept", MemberSeat, "i1"), (step["kind"].AsText(), step["seat"].AsInt(), Field(step, "bid")));
        Assert.False(Status(_topics.Drain())!["ready"].AsBool());
    }

    /// <summary>
    /// Asserts that a held encounter waits only while the map runs, is ready as the busy member comes
    /// back, and is dropped when an event started before the scripts took it.
    /// </summary>
    [Fact]
    public void HeldEncounter_WaitsForTheMemberAndGivesWayToAnEvent()
    {
        OverviewTestRoom world = World(raid: true);
        Member(world, "menu");
        _topics.Call(CoopRoomTopics.FrameTopic, Facts());
        RubyHash held = _topics.Call(CoopRoomTopics.OfferTopic, Encounter())!.AsHash();

        Assert.Equal("held", Assert.Single(held["actions"].AsArray()).AsHash()["kind"].AsText());
        Assert.True(Status(_topics.Drain())!["holding"].AsBool());
        _topics.Call(CoopRoomTopics.FrameTopic, Facts(onMap: false));
        Assert.All(Enumerable.Range(0, CoopMatchmaking.HoldFrames + 1), _ => Assert.Null(Status(_topics.Drain())));

        Member(world, "map");
        _topics.Call(CoopRoomTopics.FrameTopic, Facts());
        Assert.True(Status(_topics.Drain())!["ready"].AsBool());
        RubyHash taken = _topics.Call(CoopRoomTopics.PollTopic, new RubyHash { { "facts", Facts(interpreter: true) } })!.AsHash();

        Assert.Empty(taken["actions"].AsArray());
        Assert.Equal((false, false), (taken["holding"].AsBool(), taken["ready"].AsBool()));
    }

    /// <summary>
    /// Asserts that the join prompt is told once as a battle near opens, and that a press asks its
    /// host in the next frame, while one beside a frozen fight alone is answered for the scripts to
    /// start it and one that finds nothing tells why.
    /// </summary>
    [Fact]
    public void JoinPress_AsksTheHostOrIsAnsweredInTheNextFrame()
    {
        OverviewTestRoom world = World(raid: true);
        _topics.Call(CoopRoomTopics.FrameTopic, Facts());
        _topics.Call(CoopRoomTopics.JoinFrameTopic, Prompt(new RubyArray { 126, "Morrigan", 1, 1 }));
        Assert.Equal(126, Payload(_topics.Drain(), CoopRoomTopics.JoinPromptEvent)!.AsHash()["freeze"].AsArray()[0].AsInt());
        Assert.Null(Payload(_topics.Drain(), CoopRoomTopics.JoinPromptEvent));

        _topics.Call(CoopRoomTopics.JoinPressTopic);
        Assert.Equal("Morrigan", Payload(_topics.Drain(), CoopRoomTopics.JoinAnswerEvent)!.AsHash()["freeze"].AsArray()[1].AsText());
        Assert.Null(Payload(_topics.Drain(), CoopRoomTopics.JoinAnswerEvent));

        world.Tell(StrangerSeat, ("id", "id-stranger"), ("name", "Stranger"), ("map", "3"), ("x", "2"), ("y", "0"), ("scene", "battle"), ("rb", "b1"), ("rbh", "4"), ("rbn", "1"), ("rbs", "open"));
        Assert.Equal("b1", Payload(_topics.Drain(), CoopRoomTopics.JoinPromptEvent)!.AsHash()["target"].AsArray()[1].AsText());
        _topics.Call(CoopRoomTopics.JoinPressTopic);
        List<(string Topic, RubyValue Payload)> asked = _topics.Drain();
        Assert.True(Status(asked)!["join_waits"].AsBool());
        Assert.Null(Payload(asked, CoopRoomTopics.JoinAnswerEvent));

        _topics.Call(CoopRoomTopics.JoinPressTopic);
        Assert.Equal("the player waits for an answer", Payload(_topics.Drain(), CoopRoomTopics.JoinAnswerEvent)!.AsHash()["busy_reason"].AsText());
    }

    /// <summary>
    /// Writes the facts of a player walking map 3, as the scripts stage them.
    /// </summary>
    /// <param name="onMap">Whether the map ran since the last frame.</param>
    /// <param name="interpreter">Whether an event runs.</param>
    /// <returns>The facts.</returns>
    private static RubyHash Facts(bool onMap = true, bool interpreter = false) => new()
    {
        { "map", 3 }, { "x", 0 }, { "y", 0 }, { "seats", new RubyArray() }, { "interpreter", interpreter }, { "on_map", onMap },
    };

    /// <summary>
    /// Writes a random encounter the game set up, as the scripts hand it over.
    /// </summary>
    /// <returns>The encounter.</returns>
    private static RubyHash Encounter() => new()
    {
        { "facts", Facts() }, { "troop", 50 }, { "escape", true }, { "encounter", true }, { "encountering", true }, { "rates", new RubyArray() }, { "invite_fields", new RubyArray() },
        { "leading", RubyNil.Value },
    };

    /// <summary>
    /// Writes what the join prompt reads of a map with a frozen fight while nothing keeps the player busy.
    /// </summary>
    /// <param name="frozen">The fight: [troop, name, x, y].</param>
    /// <returns>The map.</returns>
    private static RubyHash Prompt(RubyArray frozen) => new() { { "reads", true }, { "frozen", new RubyArray { frozen } } };

    /// <summary>
    /// Finds the last event of a topic.
    /// </summary>
    /// <param name="events">The events.</param>
    /// <param name="topic">The topic.</param>
    /// <returns>Its payload, <see langword="null"/> for none.</returns>
    private static RubyValue? Payload(List<(string Topic, RubyValue Payload)> events, string topic) => events.LastOrDefault(sent => sent.Topic == topic).Payload;

    /// <summary>
    /// Finds the matchmaking's status among events.
    /// </summary>
    /// <param name="events">The events.</param>
    /// <returns>The status, <see langword="null"/> when it was not told.</returns>
    private static RubyHash? Status(List<(string Topic, RubyValue Payload)> events) => Payload(events, CoopRoomTopics.StatusEvent)?.AsHash();

    /// <summary>
    /// Lets the member of the player's party tell their state.
    /// </summary>
    /// <param name="world">The room.</param>
    /// <param name="scene">What they do, such as "map".</param>
    private static void Member(OverviewTestRoom world, string scene) =>
        world.Tell(MemberSeat, ("id", "id-member"), ("name", "Member"), ("map", "3"), ("x", "1"), ("y", "0"), ("scene", scene), ("party", PartyId));

    /// <summary>
    /// Makes the room with the co-op topics on it: the player on seat 0 of map 3, in the party of a
    /// member at seat 2, and a stranger at seat 4, both on map 3.
    /// </summary>
    /// <param name="raid">Whether the world is a Raid World.</param>
    /// <returns>The room.</returns>
    private OverviewTestRoom World(bool raid)
    {
        var world = new OverviewTestRoom(raid);
        _topics = new TopicCaller(context => CoopRoomTopics.Register(context, world.Room));
        world.Connect(0);
        Member(world, "map");
        world.Tell(StrangerSeat, ("id", "id-stranger"), ("name", "Stranger"), ("map", "3"), ("x", "2"), ("y", "0"), ("scene", "map"));
        world.Room.Party.Join(world.Room.Peers.Single(peer => peer.Seat == MemberSeat));
        _topics.Drain();
        return world;
    }

    /// <summary>
    /// Reads a field of a co-op message the scripts are handed.
    /// </summary>
    /// <param name="payload">The event's payload: "seat" and "fields".</param>
    /// <param name="key">The field.</param>
    /// <returns>Its text.</returns>
    private static string Field(RubyValue payload, string key) => payload.AsHash()["fields"].AsHash()[key].AsText();
}
