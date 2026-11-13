//----------------------------------------------------------------
//  StoryTrack.View.cs
//
//  Changelog:
//      Paulinchen  2026-11-13: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;

namespace MGQOnline.Game.Story;

/// <summary>
/// The story values a teller's scene lays over the player's while they watch it: a view of the
/// scene (sync plan rule R4), which the relay's values replace once the telling ended.
/// </summary>
/// <remarks>
/// The teller's run reaches the relay only once its event ends, and a lost raid boss fight that
/// waits to be fought again drops all of it but the keys the whole world keeps, so a watcher who
/// kept the scene's values would keep values the world never took.
/// </remarks>
public sealed partial class StoryTrack
{
    /// <summary>
    /// The frames a view waits at most, once the player no longer watches, for the relay's word that
    /// the telling ended and for the track it ended at, as long as the player's story events wait.
    /// </summary>
    public const long ViewEndFrames = 600;

    /// <summary>
    /// The keys the watched scene laid over the player's story, each with the player's value before
    /// the first, but those a take of the relay laid since.
    /// </summary>
    private readonly Dictionary<StoryKey, string> viewed = [];

    /// <summary>
    /// How many tellings of others the relay told the end of, by the teller's seat.
    /// </summary>
    private readonly Dictionary<int, long> toldCount = [];

    /// <summary>
    /// The seat of the teller whose scene laid the view, <see langword="null"/> for none known.
    /// </summary>
    private int? viewSeat;

    /// <summary>
    /// How many tellings of that teller had ended as the view began.
    /// </summary>
    private long viewEndedBefore;

    /// <summary>
    /// The frame the player stopped watching the scene, <see langword="null"/> while they watch.
    /// </summary>
    private long? unwatchedAt;

    /// <summary>
    /// Notes the story values a teller's scene lays over the player's story while they watch it,
    /// each key with the player's value before; a key the view holds keeps its first value before.
    /// </summary>
    /// <param name="seat">The teller's seat, <see langword="null"/> for none known.</param>
    /// <param name="before">The keys with the player's values before.</param>
    public void View(int? seat, IEnumerable<KeyValuePair<StoryKey, string>> before)
    {
        if (viewed.Count == 0)
        {
            viewSeat = seat;
            viewEndedBefore = seat is { } teller ? toldCount.GetValueOrDefault(teller) : 0;
        }

        unwatchedAt = null;
        foreach ((StoryKey key, string value) in before)
        {
            viewed.TryAdd(key, value);
        }
    }

    /// <summary>
    /// Ends the view once the player no longer watches the scene, the relay told the telling's end
    /// and the game took the track it ended at, or <see cref="ViewEndFrames"/> after they stopped
    /// watching: each key the relay did not lay since goes back to its value before, and every
    /// other one holds the relay's value already.
    /// </summary>
    /// <param name="watching">Whether the player still watches the scene.</param>
    /// <param name="frame">The bridge's frame.</param>
    /// <returns>The keys to put back with their values; <see langword="null"/> while the view holds.</returns>
    public IReadOnlyList<KeyValuePair<StoryKey, string>>? EndView(bool watching, long frame)
    {
        if (viewed.Count == 0)
        {
            ForgetView();
            return [];
        }

        if (watching)
        {
            unwatchedAt = null;
            return null;
        }

        unwatchedAt ??= frame;
        bool ended = viewSeat is { } seat && toldCount.GetValueOrDefault(seat) > viewEndedBefore && told.TryGetValue(seat, out long rev) && rev <= TakenRev;
        if (!ended && frame - unwatchedAt.Value < ViewEndFrames)
        {
            return null;
        }

        KeyValuePair<StoryKey, string>[] back = [.. viewed.OrderBy(pair => pair.Key.ToString(), StringComparer.Ordinal)];
        host.Log($"story track: the telling the player watched ended{(ended ? string.Empty : $", without the relay's word within {ViewEndFrames / 60} s")}: " +
            $"put back the {back.Length} story value(s) its scene laid over the player's that the world did not take ({Short(string.Join(", ", back.Select(pair => pair.Key)))})");
        ForgetView();
        return back;
    }

    /// <summary>
    /// Leaves the keys a take of the relay lays to the relay's values: all of them for a whole track.
    /// </summary>
    /// <param name="whole">Whether the take is a whole track.</param>
    /// <param name="keys">The keys it lays.</param>
    private void ViewLaid(bool whole, IEnumerable<KeyValuePair<string, string>> keys)
    {
        if (whole)
        {
            viewed.Clear();
            return;
        }

        foreach ((string text, string _) in keys)
        {
            if (StoryKey.TryParse(text, out StoryKey key))
            {
                viewed.Remove(key);
            }
        }
    }

    /// <summary>
    /// Forgets the view.
    /// </summary>
    private void ForgetView()
    {
        viewed.Clear();
        viewSeat = null;
        viewEndedBefore = 0;
        unwatchedAt = null;
    }
}
