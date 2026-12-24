//----------------------------------------------------------------
//  PartyViewTests.cs
//
//  Changelog:
//      Paulinchen  2026-11-16: Read each answer back as a message carries it
//                            - Created
//
//----------------------------------------------------------------

using System;
using System.Globalization;
using System.Linq;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Actors;
using MGQOnline.Game.Players;
using MGQOnline.Game.Topics;

namespace MGQOnline.Game.Tests.Players;

/// <summary>
/// Walks the party view's ask and answer between a viewer's game and an owner's game as
/// ui_party_view.rbx asks the topics on both sides.
/// </summary>
public sealed class PartyViewTests
{
    /// <summary>
    /// The fingerprint both games share.
    /// </summary>
    private const string Fingerprint = "3:3,201,101";

    /// <summary>
    /// The viewer's seat, from which the owner is asked.
    /// </summary>
    private const int ViewerSeat = 1;

    /// <summary>
    /// The owner's seat.
    /// </summary>
    private const int OwnerSeat = 3;

    /// <summary>
    /// The viewer's game.
    /// </summary>
    private readonly TopicContext _viewer = Game();

    /// <summary>
    /// The owner's game.
    /// </summary>
    private readonly TopicContext _owner = Game();

    /// <summary>
    /// Asserts that an ask answered with a Raid squad of nine reads back with each group and
    /// <c>now</c> entry kept with its character, a line that cannot be read dropped with both, and a
    /// <c>now</c> entry that does not read dropped alone.
    /// </summary>
    [Fact]
    public void Answer_KeepsEachGroupAndNowWithItsCharacter()
    {
        RubyHash ask = AskOwner(0);
        Assert.Equal("party", Reply(ask, 0));

        string[] lines = [.. Enumerable.Range(1, 9).Select(Line)];
        lines[4] = "member=broken";
        string[] groups = ["front", "front", "front", "front", "back", "back", "back", "out", "out"];
        RubyArray now = [.. Enumerable.Range(1, 9).Select(id => (RubyValue)new RubyArray { id * 100, id == 3 ? -1 : 10, 0, 5, 7 })];
        RubyHash state = TakeAnswer(ask, "party", Fingerprint, groups, now, string.Join("\n", lines));

        Assert.Equal("party", state["state"].AsText());
        Assert.Equal([1, 2, 3, 4, 6, 7, 8, 9], state["members"].AsArray().Select(member => member.AsHash()["actor"].AsInt()));
        Assert.Equal(["front", "front", "front", "front", "back", "back", "out", "out"], state["groups"].AsArray().Select(group => group.AsText()));
        Assert.True(state["now"].AsArray()[2].IsNil);
        Assert.Equal(new RubyArray { 600, 10, 0, 5, 7 }, state["now"].AsArray()[4]);
        Assert.Equal("party", View(0)["state"].AsText());
    }

    /// <summary>
    /// Asserts that an owner whose party fights answers "battle", which the viewer shows.
    /// </summary>
    [Fact]
    public void OwnerInABattle_AnswersBattle()
    {
        RubyHash ask = AskOwner(0);
        Assert.Equal("battle", Reply(ask, 0, battle: true, story: true));
        Assert.Equal("battle", TakeAnswer(ask, "battle", null, [], [], string.Empty)["state"].AsText());
    }

    /// <summary>
    /// Asserts the security gate: two asks within a second send one, the view waiting on the first;
    /// the owner drops a second ask from one seat within a second, logged once, and answers again a
    /// second later.
    /// </summary>
    [Fact]
    public void AsksWithinASecond_SendOneAndTheOwnerDropsAFlood()
    {
        RubyHash first = AskOwner(0);
        RubyHash again = _viewer.Value(PartyViewTopics.Ask, new RubyHash { { "seat", OwnerSeat }, { "away", false } }).AsHash();
        Assert.Equal((1, true), (first["ask"].AsInt(), !first["fields"].IsNil));
        Assert.Equal((1, true), (again["ask"].AsInt(), again["fields"].IsNil));

        Assert.Equal("party", Reply(first, 0));
        Assert.True(_owner.Value(PartyViewTopics.Reply, new RubyHash { { "seat", ViewerSeat } }).IsNil);
        Assert.True(_owner.Value(PartyViewTopics.Reply, new RubyHash { { "seat", ViewerSeat } }).IsNil);
        Assert.Single(_owner.Log.Lines, line => line == "party view: dropped an ask from seat 1: asked again within a second");
        Assert.Equal("party", Reply(first, PartyView.Second));
    }

    /// <summary>
    /// Asserts that an answer from a game of other data shows as differing data.
    /// </summary>
    [Fact]
    public void OtherFingerprint_ShowsDataDiffers()
    {
        RubyHash ask = AskOwner(0);
        Assert.Equal("data", TakeAnswer(ask, "party", "3:3,202,101", ["front"], [], Line(1))["state"].AsText());
    }

    /// <summary>
    /// Asserts that without an answer the view reads "silent" five seconds after the ask, and an
    /// answer that comes later still shows the party, while an answer to no ask is dropped.
    /// </summary>
    [Fact]
    public void NoAnswer_TurnsSilentThenALateAnswerShows()
    {
        RubyHash ask = AskOwner(0);
        Assert.Equal("reading", View(PartyView.SilentAfter - 1)["state"].AsText());
        Assert.Equal("silent", View(PartyView.SilentAfter)["state"].AsText());

        Assert.True(_viewer.Value(PartyViewTopics.Take, Answer(new RubyHash { { "party_view", "party" }, { "ask", 7 } }, Line(1))).IsNil);
        Assert.Equal("party", TakeAnswer(ask, "party", Fingerprint, ["front"], [], Line(1))["state"].AsText());
        Assert.Contains("party view: dropped an answer from seat 3: no ask waits for it", _viewer.Log.Lines);
    }

    /// <summary>
    /// Makes one game's topics.
    /// </summary>
    /// <returns>The game's context.</returns>
    private static TopicContext Game()
    {
        var game = new TopicContext();
        PartyViewTopics.Register(game.Context);
        return game;
    }

    /// <summary>
    /// Writes a member line of a character at level 1.
    /// </summary>
    /// <param name="actor">The actor's id.</param>
    /// <returns>The line.</returns>
    private static string Line(int actor) => $"member={actor};1" + new string(';', BuildText.FieldCount - 2);

    /// <summary>
    /// Moves a game to a frame of the bridge.
    /// </summary>
    /// <param name="game">The game.</param>
    /// <param name="frame">The frame.</param>
    private static void At(TopicContext game, long frame) => game.Context.Drain(frame, new byte[1024]);

    /// <summary>
    /// Asks the owner from the viewer's game at a frame.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <returns>The ask's number and fields.</returns>
    private RubyHash AskOwner(long frame)
    {
        At(_viewer, frame);
        return _viewer.Value(PartyViewTopics.Ask, new RubyHash { { "seat", OwnerSeat }, { "away", false } }).AsHash();
    }

    /// <summary>
    /// Has the owner's game answer an ask at a frame.
    /// </summary>
    /// <param name="ask">The ask, as the viewer sent it.</param>
    /// <param name="frame">The frame.</param>
    /// <param name="battle">Whether the owner's party fights.</param>
    /// <param name="story">Whether a story's party plays.</param>
    /// <returns>The answer's kind, null when dropped.</returns>
    private string? Reply(RubyHash ask, long frame, bool battle = false, bool story = false)
    {
        Assert.Equal(new RubyHash { { "party_view", "ask" }, { "ask", ask["ask"] } }, ask["fields"]);
        At(_owner, frame);
        RubyValue answer = _owner.Value(PartyViewTopics.Reply, new RubyHash { { "seat", ViewerSeat }, { "battle", battle }, { "story", story } });
        return answer.IsNil ? null : answer.AsText();
    }

    /// <summary>
    /// Has the viewer's game take an answer as it arrives: its fields written and read back as a
    /// message carries them, the ask's number read as ui_party_view.rbx reads it.
    /// </summary>
    /// <param name="ask">The ask it answers.</param>
    /// <param name="kind">The answer's kind.</param>
    /// <param name="game">The owner's fingerprint, null for none.</param>
    /// <param name="groups">The groups.</param>
    /// <param name="now">The <c>now</c> entries.</param>
    /// <param name="body">The build text.</param>
    /// <returns>The view's state.</returns>
    private RubyHash TakeAnswer(RubyHash ask, string kind, string? game, string[] groups, RubyArray now, string body)
    {
        var fields = new RubyHash
        {
            { "party_view", kind }, { "ask", ask["ask"] }, { "game", game }, { "groups", new RubyArray(groups.Select(group => (RubyValue)group)) }, { "now", now },
        };
        RubyHash arrived = MessageTopics.HashOf(MessageTopics.FieldsOf(fields));
        arrived["ask"] = long.Parse(arrived["ask"].AsText(), CultureInfo.InvariantCulture);
        return _viewer.Value(PartyViewTopics.Take, Answer(arrived, body)).AsHash();
    }

    /// <summary>
    /// Writes the request that takes an answer.
    /// </summary>
    /// <param name="fields">The answer's fields.</param>
    /// <param name="body">Its body.</param>
    /// <returns>The request.</returns>
    private static RubyHash Answer(RubyHash fields, string body) =>
        new() { { "seat", OwnerSeat }, { "fields", fields }, { "body", body }, { "game", Fingerprint } };

    /// <summary>
    /// Reads what the viewer's view shows at a frame.
    /// </summary>
    /// <param name="frame">The frame.</param>
    /// <returns>The state.</returns>
    private RubyHash View(long frame)
    {
        At(_viewer, frame);
        return _viewer.Value(PartyViewTopics.State, new RubyHash { { "seat", OwnerSeat }, { "gone", false } }).AsHash();
    }
}
