//----------------------------------------------------------------
//  SlowFrames.cs
//
//  Changelog:
//      Paulinchen  2026-11-18: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

namespace MGQOnline.Game.Frames;

/// <summary>
/// What the scripts tell of the game about once a second, which the slow frames after it are
/// counted under.
/// </summary>
/// <param name="Scene">The scene's class, such as "Scene_Map".</param>
/// <param name="Collections">The game's own garbage collections since it started, Ruby's GC.count.</param>
/// <param name="MembersHere">The other party members on the player's map.</param>
/// <param name="MembersElsewhere">The other party members on another map.</param>
/// <param name="Away">The other players whose connection is down and who are kept for the grace.</param>
/// <param name="Gone">The other players who left the world since the last facts.</param>
public sealed record FrameFacts(string Scene, long Collections, int MembersHere, int MembersElsewhere, int Away, int Gone)
{
    /// <summary>
    /// Gets the facts before the scripts told any.
    /// </summary>
    public static FrameFacts None { get; } = new("an unknown scene", 0, 0, 0, 0, 0);
}

/// <summary>
/// Counts the game's slow frames by the time between two drains of the bridge, once a frame, and
/// sums them up in one line a minute: how many took longer than <see cref="SlowMilliseconds"/>, the
/// longest, the garbage collections of the game and the DLL in that minute, the scenes, whether
/// party members shared the player's map, and the players away or gone. A minute without a slow
/// frame writes nothing.
/// </summary>
public sealed class SlowFrames
{
    /// <summary>
    /// A frame that takes longer than this is slow: three frames of the game's 60 a second.
    /// </summary>
    public const long SlowMilliseconds = 50;

    /// <summary>
    /// The milliseconds one line sums up.
    /// </summary>
    public const long MinuteMilliseconds = 60_000;

    /// <summary>
    /// The slow frames of the minute by the scene they came in.
    /// </summary>
    private readonly Dictionary<string, int> _scenes = new(StringComparer.Ordinal);

    /// <summary>
    /// The facts the scripts told last.
    /// </summary>
    private FrameFacts _facts = FrameFacts.None;

    /// <summary>
    /// The time of the last frame, <see langword="null"/> before the first.
    /// </summary>
    private long? _last;

    /// <summary>
    /// The time the minute began.
    /// </summary>
    private long _minuteStart;

    /// <summary>
    /// The DLL's garbage collections as the minute began.
    /// </summary>
    private int _ownCollectionsStart;

    /// <summary>
    /// The game's garbage collections the first facts of the minute told, <see langword="null"/> before them.
    /// </summary>
    private long? _collectionsStart;

    /// <summary>
    /// The slow frames of the minute.
    /// </summary>
    private int _slow;

    /// <summary>
    /// The longest frame of the minute, in milliseconds.
    /// </summary>
    private long _longest;

    /// <summary>
    /// The slow frames of the minute while party members shared the player's map, all of them.
    /// </summary>
    private int _together;

    /// <summary>
    /// The slow frames of the minute while a party member was on another map.
    /// </summary>
    private int _apart;

    /// <summary>
    /// The most players away at once in the minute.
    /// </summary>
    private int _away;

    /// <summary>
    /// The players who left the world in the minute.
    /// </summary>
    private int _gone;

    /// <summary>
    /// Takes what the scripts told of the game.
    /// </summary>
    /// <param name="facts">The facts.</param>
    public void Take(FrameFacts facts)
    {
        ArgumentNullException.ThrowIfNull(facts);
        _facts = facts;
        _collectionsStart ??= facts.Collections;
        _away = Math.Max(_away, facts.Away);
        _gone += facts.Gone;
    }

    /// <summary>
    /// Counts a frame that just ended.
    /// </summary>
    /// <param name="now">The time now, in milliseconds.</param>
    /// <param name="ownCollections">The DLL's garbage collections since it started.</param>
    /// <returns>The line of the minute that ended with this frame, <see langword="null"/> while it runs on
    /// or when it had no slow frame.</returns>
    public string? Tick(long now, int ownCollections)
    {
        if (_last is not { } last)
        {
            _last = now;
            Begin(now, ownCollections);
            return null;
        }

        _last = now;
        long took = now - last;
        if (took > SlowMilliseconds)
        {
            Count(took);
        }

        if (now - _minuteStart < MinuteMilliseconds)
        {
            return null;
        }

        string? line = _slow == 0 ? null : Line(ownCollections - _ownCollectionsStart);
        Begin(now, ownCollections);
        return line;
    }

    /// <summary>
    /// Counts a slow frame under the facts told last.
    /// </summary>
    /// <param name="took">The milliseconds it took.</param>
    private void Count(long took)
    {
        _slow++;
        _longest = Math.Max(_longest, took);
        _scenes[_facts.Scene] = _scenes.GetValueOrDefault(_facts.Scene) + 1;
        if (_facts.MembersElsewhere > 0)
        {
            _apart++;
        }
        else if (_facts.MembersHere > 0)
        {
            _together++;
        }
    }

    /// <summary>
    /// Begins a minute with nothing counted.
    /// </summary>
    /// <param name="now">The time now, in milliseconds.</param>
    /// <param name="ownCollections">The DLL's garbage collections since it started.</param>
    private void Begin(long now, int ownCollections)
    {
        _minuteStart = now;
        _ownCollectionsStart = ownCollections;
        _collectionsStart = _facts == FrameFacts.None ? null : _facts.Collections;
        _slow = 0;
        _longest = 0;
        _together = 0;
        _apart = 0;
        _away = _facts.Away;
        _gone = 0;
        _scenes.Clear();
    }

    /// <summary>
    /// Writes the line of the minute.
    /// </summary>
    /// <param name="ownCollections">The DLL's garbage collections in the minute.</param>
    /// <returns>The line.</returns>
    private string Line(int ownCollections)
    {
        long collections = _collectionsStart is { } start ? _facts.Collections - start : 0;
        string scenes = string.Join(", ", _scenes.OrderByDescending(scene => scene.Value).ThenBy(scene => scene.Key, StringComparer.Ordinal).Select(scene => $"{scene.Key} {scene.Value}"));
        return string.Create(CultureInfo.InvariantCulture,
            $"slow frames in the last minute: {_slow} over {SlowMilliseconds} ms, the longest {_longest} ms; {collections} game and {ownCollections} DLL garbage collections; "
            + $"in {scenes}; with party members on the player's map in {_together}, on another map in {_apart}; {_away} player(s) away, {_gone} gone");
    }
}
