//----------------------------------------------------------------
//  FrameTopics.cs
//
//  Changelog:
//      Paulinchen  2026-11-18: Created
//
//----------------------------------------------------------------

using System;
using MGQOnline.Bridge;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Frames;

namespace MGQOnline.Game.Topics;

/// <summary>
/// The bridge topic of the game's slow frames (<see cref="SlowFrames"/>), which core_frames.rbx
/// tells the game's facts through; each drain counts a frame, and the log gets one line a minute
/// with slow frames.
/// </summary>
public static class FrameTopics
{
    /// <summary>
    /// Takes what the scripts tell of the game, see <see cref="FrameFacts"/>: <c>scene</c>,
    /// <c>collections</c>, <c>members_here</c>, <c>members_elsewhere</c>, <c>away</c> and
    /// <c>gone</c> in; nothing out.
    /// </summary>
    public const string Facts = "frames.facts";

    /// <summary>
    /// Registers the topic and the count of each frame on a context.
    /// </summary>
    /// <param name="context">The context the handshake opened.</param>
    /// <param name="clock">Tells the time in milliseconds.</param>
    /// <param name="ownCollections">Tells the DLL's garbage collections since it started.</param>
    public static void Register(BridgeContext context, Func<long> clock, Func<int> ownCollections)
    {
        ArgumentNullException.ThrowIfNull(context);
        ArgumentNullException.ThrowIfNull(clock);
        ArgumentNullException.ThrowIfNull(ownCollections);
        var frames = new SlowFrames();
        context.Register(Facts, (_, request) =>
        {
            frames.Take(FactsOf(request.AsHash()));
            return null;
        });
        context.EveryFrame(drained =>
        {
            if (frames.Tick(clock(), ownCollections()) is { } line)
            {
                drained.Log.Write(line);
            }
        });
    }

    /// <summary>
    /// Reads the facts the scripts tell.
    /// </summary>
    /// <param name="fields">The request.</param>
    /// <returns>The facts.</returns>
    private static FrameFacts FactsOf(RubyHash fields) => new(
        fields["scene"].IsNil ? FrameFacts.None.Scene : fields["scene"].AsText(),
        fields["collections"].AsLong(),
        fields["members_here"].AsInt(),
        fields["members_elsewhere"].AsInt(),
        fields["away"].AsInt(),
        fields["gone"].AsInt());
}
