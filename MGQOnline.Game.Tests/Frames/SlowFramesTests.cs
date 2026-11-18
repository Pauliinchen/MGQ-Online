//----------------------------------------------------------------
//  SlowFramesTests.cs
//
//  Changelog:
//      Paulinchen  2026-11-18: Created
//
//----------------------------------------------------------------

using System;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Topics;

namespace MGQOnline.Game.Tests.Frames;

/// <summary>
/// Covers the count of slow frames through its topic and the drain, as the game runs them: a minute
/// with slow frames writes one line of what they came under, a smooth minute writes none.
/// </summary>
public sealed class SlowFramesTests
{
    /// <summary>
    /// The context the topic answers on.
    /// </summary>
    private readonly TopicContext _topics = new();

    /// <summary>
    /// The time the clock tells, in milliseconds.
    /// </summary>
    private long _now = 5_000;

    /// <summary>
    /// The DLL's garbage collections the counter tells.
    /// </summary>
    private int _collections = 10;

    /// <summary>
    /// The frame the next drain passes.
    /// </summary>
    private long _frame;

    /// <summary>
    /// Registers the topic on a clock and a count of collections the test moves.
    /// </summary>
    public SlowFramesTests()
    {
        FrameTopics.Register(_topics.Context, () => _now, () => _collections);
    }

    /// <summary>
    /// Asserts that a minute in which the player's party split over two maps and a member's
    /// connection dropped writes one line with its slow frames, the longest, the collections, the
    /// scenes and the party's places, and that the smooth minute after it writes nothing (#96).
    /// </summary>
    [Fact]
    public void Minute_WithSlowFrames_WritesOneLineOfWhatTheyCameUnder()
    {
        Frame(16);
        Tell("Scene_Map", collections: 100, here: 1, elsewhere: 0, away: 0, gone: 0);
        Frame(70);
        Tell("Scene_Map", collections: 103, here: 0, elsewhere: 1, away: 1, gone: 1);
        Frame(120);
        Frame(16);
        Tell("Scene_Menu", collections: 105, here: 0, elsewhere: 1, away: 0, gone: 0);
        _collections = 12;
        Frame(55);
        while (_now < 66_000)
        {
            Frame(16);
        }

        Assert.Equal(
            ["slow frames in the last minute: 3 over 50 ms, the longest 120 ms; 5 game and 2 DLL garbage collections; in Scene_Map 2, Scene_Menu 1; "
             + "with party members on the player's map in 1, on another map in 2; 1 player(s) away, 1 gone"],
            _topics.Log.Lines);

        while (_now < 132_000)
        {
            Frame(16);
        }

        Assert.Single(_topics.Log.Lines);
    }

    /// <summary>
    /// Tells the facts as core_frames.rbx does.
    /// </summary>
    /// <param name="scene">The scene.</param>
    /// <param name="collections">The game's garbage collections since it started.</param>
    /// <param name="here">The party members on the player's map.</param>
    /// <param name="elsewhere">The party members on another map.</param>
    /// <param name="away">The players away.</param>
    /// <param name="gone">The players gone since the last facts.</param>
    private void Tell(string scene, long collections, int here, int elsewhere, int away, int gone) => _topics.Value(FrameTopics.Facts, new RubyHash
    {
        { "scene", scene }, { "collections", collections }, { "members_here", here }, { "members_elsewhere", elsewhere }, { "away", away }, { "gone", gone },
    });

    /// <summary>
    /// Ends a frame that took some milliseconds, draining the bridge as the game does.
    /// </summary>
    /// <param name="took">The frame's milliseconds.</param>
    private void Frame(long took)
    {
        _now += took;
        _topics.Context.Drain(++_frame, new byte[1024]);
    }
}
