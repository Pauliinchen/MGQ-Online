//----------------------------------------------------------------
//  TargetSelectionTests.cs
//
//  Changelog:
//      Paulinchen  2026-11-18: Dropped the selection ended by map clicks turned off
//      Paulinchen  2026-11-16: Created
//
//----------------------------------------------------------------

using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Topics;

namespace MGQOnline.Game.Tests.Players;

/// <summary>
/// Walks the Target frame's selection as ui_target_frame.rbx checks it.
/// </summary>
public sealed class TargetSelectionTests
{
    /// <summary>
    /// The context the topic answers on.
    /// </summary>
    private readonly TopicContext _topics = new();

    /// <summary>
    /// Registers the topic.
    /// </summary>
    public TargetSelectionTests()
    {
        TargetFrameTopics.Register(_topics.Context);
    }

    /// <summary>
    /// Asserts a player's way through selections: a select, the selected player on another map
    /// kept, another player replacing them, a miss ending it, a selected player who left kept
    /// greyed also once their seat is listed again until a miss, and leaving the world ending it.
    /// </summary>
    [Fact]
    public void Selection_EndsOnlyByAMissOrWhenNoClickCouldEndIt()
    {
        Assert.Equal(State(3, null, false), Check(3, "select"));
        Assert.Equal(State(3, null, false), Check(3, "check"));
        Assert.Equal(State(4, "another player selected", false), Check(4, "select", replacing: true));
        Assert.Equal(State(null, "a click on empty ground", false), Check(4, "miss"));

        Assert.Equal(State(5, null, true), Check(5, "check", listed: false));
        Assert.Equal(State(5, null, true), Check(5, "check", left: true));
        Assert.Equal(State(null, "a click on empty ground", true), Check(5, "miss", left: true));

        Assert.Equal(State(null, "you left the world", false), Check(6, "check", inWorld: false));
        Assert.Equal(State(null, null, false), Check(null, "miss"));
    }

    /// <summary>
    /// Names what the frame keeps.
    /// </summary>
    /// <param name="seat">The seat kept.</param>
    /// <param name="ended">Why the selection ended.</param>
    /// <param name="left">Whether it left the world.</param>
    /// <returns>The three as one value.</returns>
    private static (long? Seat, string? Ended, bool Left) State(long? seat, string? ended, bool left) => (seat, ended, left);

    /// <summary>
    /// Checks a selection through the topic.
    /// </summary>
    /// <param name="seat">The seat selected or picked.</param>
    /// <param name="why">Why it is checked.</param>
    /// <param name="replacing">Whether another player was selected before a select.</param>
    /// <param name="listed">Whether the player selected is still in the world.</param>
    /// <param name="left">Whether the selection left the world before.</param>
    /// <param name="inWorld">Whether the player is in a world.</param>
    /// <returns>The seat kept, why it ended and whether it left the world.</returns>
    private (long? Seat, string? Ended, bool Left) Check(long? seat, string why, bool replacing = false, bool listed = true, bool left = false, bool inWorld = true)
    {
        RubyHash answer = _topics.Value(TargetFrameTopics.Check, new RubyHash
        {
            { "seat", seat is { } some ? (RubyValue)some : RubyNil.Value }, { "why", why }, { "replacing", replacing }, { "listed", listed },
            { "left", left }, { "in_world", inWorld },
        }).AsHash();
        return (answer["seat"].IsNil ? null : answer["seat"].AsLong(), answer["ended"].IsNil ? null : answer["ended"].AsText(), answer["left"].AsBool());
    }
}
