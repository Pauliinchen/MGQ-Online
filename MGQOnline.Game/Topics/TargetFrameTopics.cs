//----------------------------------------------------------------
//  TargetFrameTopics.cs
//
//  Changelog:
//      Paulinchen  2026-11-18: Dropped the check for map clicks turned off
//      Paulinchen  2026-11-16: Created
//
//----------------------------------------------------------------

using System;
using MGQOnline.Bridge;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Players;

namespace MGQOnline.Game.Topics;

/// <summary>
/// The bridge topic of the Target frame's selection, see <see cref="TargetSelection"/>, which
/// ui_target_frame.rbx asks.
/// </summary>
public static class TargetFrameTopics
{
    /// <summary>
    /// Checks the selection: <c>seat</c> (the seat selected or picked, nil for none), <c>why</c>
    /// ("select", "miss" or "check"), <c>replacing</c>, <c>listed</c>, <c>left</c> and
    /// <c>in_world</c> in; <c>seat</c>, <c>ended</c> and <c>left</c> out.
    /// </summary>
    public const string Check = "target_frame.check";

    /// <summary>
    /// Registers the topic on a context.
    /// </summary>
    /// <param name="context">The context the handshake opened.</param>
    public static void Register(BridgeContext context)
    {
        ArgumentNullException.ThrowIfNull(context);
        context.Register(Check, (_, request) =>
        {
            RubyHash asked = request.AsHash();
            TargetState state = TargetSelection.Check(asked["seat"].IsNil ? null : asked["seat"].AsLong(), WhyOf(asked["why"].AsText()),
                Flag(asked["replacing"]), Flag(asked["listed"]), Flag(asked["left"]), Flag(asked["in_world"]));
            return new RubyHash
            {
                { "seat", state.Seat is { } seat ? (RubyValue)seat : RubyNil.Value }, { "ended", state.Ended }, { "left", state.Left },
            };
        });
    }

    /// <summary>
    /// Reads why the selection is checked.
    /// </summary>
    /// <param name="why">Its name.</param>
    /// <returns>The reason; an unknown name is a plain check.</returns>
    private static TargetCheck WhyOf(string why) => why switch
    {
        "select" => TargetCheck.Select,
        "miss" => TargetCheck.Miss,
        _ => TargetCheck.Check,
    };

    /// <summary>
    /// Reads a truth value that may be missing.
    /// </summary>
    /// <param name="value">The value, nil for false.</param>
    /// <returns>Whether it is true.</returns>
    private static bool Flag(RubyValue value) => value is RubyBool { Flag: true };
}
