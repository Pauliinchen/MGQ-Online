//----------------------------------------------------------------
//  HudTopicsTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-15: Covered the arrows' players as events
//      Paulinchen  2026-11-08: Moved to the MGQOnline.Multiplayer namespace
//      Paulinchen  2026-11-07: Checked for no arrows with Assert.Empty
//      Paulinchen  2026-11-01: Asked for the arrows without the strip at the top and the player's sprite
//      Paulinchen  2026-10-31: Created
//
//----------------------------------------------------------------

using MGQOnline.Bridge;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Raid;
using MGQOnline.Multiplayer.Network.World;
using MGQOnline.Multiplayer.Topics;

namespace MGQOnline.Multiplayer.Tests.Topics;

/// <summary>
/// Covers the topics of the map's and the battle's display: a tier's
/// bar on the map with its numbers and share written, the arrows' players, and no topic left
/// that lays out an arrow, which the Mod Framework's markers do.
/// </summary>
public sealed class HudTopicsTests
{
    /// <summary>
    /// The topics over a room of their own and empty raid pools.
    /// </summary>
    private readonly TopicCaller _caller = new(context =>
        HudTopics.Register(context, WorldRoomTopics.Register(context, new WorldSession(), _ => { }).Room, new PoolLedger(() => 0)));

    /// <summary>
    /// Asserts that a tier's bar on the map shows each enemy whole at its raid max HP, lettered.
    /// </summary>
    [Fact]
    public void MapBar_AnswersATiersBarWithItsNumbers()
    {
        RubyArray bar = _caller.Call(HudTopics.MapBarTopic, new RubyHash
        {
            { "title", "Archangel" },
            { "keys", RubyNil.Value },
            { "enemies", new RubyArray([new RubyArray(["Seraph", 40_000L]), new RubyArray(["Seraph", 40_000L])]) },
            { "factor", 50L },
            { "letters", RubyNil.Value },
        })!.AsArray();

        Assert.Equal("Archangel", bar[0].AsText());
        RubyArray first = bar[1].AsArray()[0].AsArray();
        Assert.Equal("Seraph A", first[0].AsText());
        Assert.Equal(2_000_000, first[2].AsLong());
        Assert.Equal("2,000,000 / 2,000,000", first[3].AsText());
        Assert.Equal("100.0%", first[4].AsText());
    }

    /// <summary>
    /// Asserts that the arrows' players are told once as a player walks off the screen, and none once
    /// the map's sprites are gone.
    /// </summary>
    [Fact]
    public void Arrows_TellThePlayersOffTheScreenOnceTheyChange()
    {
        var world = new OverviewTestRoom(raid: true);
        var topics = new TopicCaller(context => HudTopics.Register(context, world.Room, new PoolLedger(() => 0)));
        world.Tell(4, ("id", "id-far"), ("name", "Far"), ("map", "3"));
        topics.Drain();

        topics.Call(HudTopics.ArrowsTopic, new RubyHash
        {
            { "reason", RubyNil.Value },
            { "screen", new RubyArray([640L, 480L]) },
            { "ghosts", new RubyHash { { 4, new RubyArray { 900, 240, 12, "white" } } } },
        });

        Assert.Equal((HudTopics.ArrowsTopic, (RubyValue)new RubyArray([4L])), Assert.Single(topics.Drain()));
        Assert.Empty(topics.Drain());
        topics.Call(HudTopics.ArrowsTopic);
        Assert.Equal((HudTopics.ArrowsTopic, (RubyValue)new RubyArray()), Assert.Single(topics.Drain()));
    }

    /// <summary>
    /// Asserts that the arrows' pictures are no topic of the HUD's any more.
    /// </summary>
    [Fact]
    public void ArrowPicture_IsNoTopic()
    {
        Assert.Equal(BridgeEnvelope.UnknownTopic, _caller.Refusal("hud.arrow_picture", new RubyArray([0L, 40L])));
    }
}
