//----------------------------------------------------------------
//  FrontlinePreviewTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Checked every place of the frontline, the own lead too
//      Paulinchen  2026-11-16: Created
//
//----------------------------------------------------------------

using System.Linq;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Topics;

namespace MGQOnline.Game.Tests.Squads;

/// <summary>
/// Covers the frontline the party frames of the Mod Framework's Bar show, as ui_party_frames.rbx
/// asks it: the examples of the Overworld bar spec's section 15.16, each place with the own lead.
/// </summary>
public sealed class FrontlinePreviewTests
{
    /// <summary>
    /// The context the topics answer on.
    /// </summary>
    private readonly TopicContext _topics = new();

    /// <summary>
    /// Registers the topics.
    /// </summary>
    public FrontlinePreviewTests()
    {
        SquadTopics.Register(_topics.Context);
    }

    /// <summary>
    /// Asserts the frames as a party grows: alone the player's first four characters, in a Raid World
    /// of a Frontline of 2 the first two; in a party of two each player's two first, the leader's
    /// first, whoever leads; in a party of three the leader's two and each other player's first; in a
    /// party of four each player's lead character; a member who brings fewer characters than their
    /// share leaves a place empty, and one whose game listed none yet fills their whole share.
    /// </summary>
    [Fact]
    public void Frames_ShowTheJoinedFrontline()
    {
        Assert.Equal(["me 0", "me 1", "me 2", "me 3"], Frames(null, ("me", false, 6)));
        RubyHash raid = SquadTopics.ValueOf("0 4 2 1")!;
        Assert.Equal(["me 0", "me 1"], Frames(raid, ("me", false, 2)));

        Assert.Equal(["me 0", "me 1", "b 0", "b 1"], Frames(null, ("me", true, 4), ("b", false, 4)));
        Assert.Equal(["b 0", "b 1", "me 0", "me 1"], Frames(null, ("me", false, 4), ("b", true, 4)));
        Assert.Equal(["a 0", "a 1", "c 0", "me 0"], Frames(null, ("a", true, 4), ("me", false, 4), ("c", false, 4)));
        Assert.Equal(["a 0", "b 0", "c 0", "me 0"], Frames(null, ("c", false, 4), ("b", false, 4), ("me", false, 4), ("a", true, 4)));

        Assert.Equal(["b 0", "me 0", "me 1"], Frames(null, ("me", false, 4), ("b", true, 1)));
        Assert.Equal(["b 0", "b 1", "me 0", "me 1"], Frames(null, ("me", false, 4), ("b", true, null)));
        RubyHash shares = _topics.Value(SquadTopics.Frontline, Request(null, ("me", false, 4), ("b", true, 1))).AsHash();
        Assert.Equal(["1 1", "0 2"], shares["shares"].AsArray().Select(share => $"{share.AsArray()[0].AsInt()} {share.AsArray()[1].AsInt()}"));
    }

    /// <summary>
    /// Asks the frames and names each as its player's id and the character's place.
    /// </summary>
    /// <param name="rules">The Raid World's squad rules, null outside one.</param>
    /// <param name="players">Each player's id, whether they lead and the characters they listed.</param>
    /// <returns>Such as "b 0" for the lead character of the player "b".</returns>
    private string[] Frames(RubyHash? rules, params (string Id, bool Leads, int? Count)[] players)
    {
        RubyHash answer = _topics.Value(SquadTopics.Frontline, Request(rules, players)).AsHash();
        return [.. answer["frames"].AsArray().Select(frame => $"{players[frame.AsArray()[0].AsInt()].Id} {frame.AsArray()[1].AsInt()}")];
    }

    /// <summary>
    /// Writes the topic's request.
    /// </summary>
    /// <param name="rules">The Raid World's squad rules, null outside one.</param>
    /// <param name="players">Each player's id, whether they lead and the characters they listed.</param>
    /// <returns>The request.</returns>
    private static RubyHash Request(RubyHash? rules, params (string Id, bool Leads, int? Count)[] players) => new()
    {
        { "rules", rules is null ? RubyNil.Value : rules },
        { "players", new RubyArray(players.Select(player => (RubyValue)new RubyArray { player.Id, player.Leads, player.Count is { } count ? count : RubyNil.Value })) },
    };
}
