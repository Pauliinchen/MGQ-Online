//----------------------------------------------------------------
//  PartyView.cs
//
//  Changelog:
//      Paulinchen  2026-11-16: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;
using MGQOnline.Game.Actors;

namespace MGQOnline.Game.Players;

/// <summary>
/// One character of an answer read: its build, its place in the formation and what it has now.
/// </summary>
/// <param name="Build">The character's build.</param>
/// <param name="Group">"front", "back" or "out".</param>
/// <param name="Now">Current HP and MP and the base, job and race exps; null while the answer had none readable.</param>
public sealed record ViewedMember(ActorBuild Build, string Group, IReadOnlyList<long>? Now);

/// <summary>
/// What the party view shows of a player it asked.
/// </summary>
/// <param name="State">"party", "battle", "story" or "data" once an answer was taken; else "away", "gone", "silent" or "reading".</param>
/// <param name="Members">The characters read, in the formation's order; none before a party was taken.</param>
/// <param name="Bytes">The answer's body in bytes.</param>
public sealed record ViewState(string State, IReadOnlyList<ViewedMember> Members, int Bytes);

/// <summary>
/// The ask and the answer of the party view between two games: the viewer asks the owner's game
/// for its party and waits on that ask; the owner's game answers at most once a second per asking
/// game; the viewer takes only the answer to the ask it waits on.
/// </summary>
public sealed class PartyView
{
    /// <summary>
    /// Frames in a second, by which the times count.
    /// </summary>
    public const long Second = 60;

    /// <summary>
    /// Frames after an ask until the view says the game did not answer.
    /// </summary>
    public const long SilentAfter = 5 * Second;

    /// <summary>
    /// The characters an answer carries at most.
    /// </summary>
    public const int MostCharacters = 14;

    /// <summary>
    /// The numbers of a <c>now</c> entry: HP, MP and the base, job and race exps.
    /// </summary>
    public const int NowFields = 5;

    /// <summary>
    /// The answer of a party.
    /// </summary>
    public const string PartyAnswer = "party";

    /// <summary>
    /// The answer while the owner's party is in a battle.
    /// </summary>
    public const string BattleAnswer = "battle";

    /// <summary>
    /// The answer while a story's party plays.
    /// </summary>
    public const string StoryAnswer = "story";

    /// <summary>
    /// The state of an answer whose game data differs, or which held no readable character.
    /// </summary>
    public const string DataState = "data";

    /// <summary>
    /// The state of a player whose connection was down at the ask.
    /// </summary>
    public const string AwayState = "away";

    /// <summary>
    /// The state of a player who left the world before an answer came.
    /// </summary>
    public const string GoneState = "gone";

    /// <summary>
    /// The state once five seconds passed without an answer.
    /// </summary>
    public const string SilentState = "silent";

    /// <summary>
    /// The state while the answer is awaited.
    /// </summary>
    public const string ReadingState = "reading";

    /// <summary>
    /// The group a character falls into when the answer named none.
    /// </summary>
    private const string Backline = "back";

    /// <summary>
    /// What starts the view's lines in the log.
    /// </summary>
    private const string LogTag = "party view: ";

    /// <summary>
    /// The groups an answer may name.
    /// </summary>
    private static readonly string[] Groups = ["front", Backline, "out"];

    /// <summary>
    /// Writes a line into the log.
    /// </summary>
    private readonly Action<string> log;

    /// <summary>
    /// The ask kept for each seat the player asked, by seat.
    /// </summary>
    private readonly Dictionary<long, Kept> asks = [];

    /// <summary>
    /// The frame each asking seat was last answered in, by seat.
    /// </summary>
    private readonly Dictionary<long, long> answered = [];

    /// <summary>
    /// The seats whose dropped asks or answers were logged, by what was dropped.
    /// </summary>
    private readonly HashSet<(string, long)> loggedDrops = [];

    /// <summary>
    /// The player's count of asks.
    /// </summary>
    private long count;

    /// <summary>
    /// Initializes the view's log.
    /// </summary>
    /// <param name="log">Writes a line into the log.</param>
    public PartyView(Action<string> log) => this.log = log ?? throw new ArgumentNullException(nameof(log));

    /// <summary>
    /// Asks a player's game for their party, unless their connection is down or the same seat was
    /// asked less than a second ago, whose ask the view keeps waiting on.
    /// </summary>
    /// <param name="seat">The player's seat.</param>
    /// <param name="away">Whether their connection is down.</param>
    /// <param name="frame">The bridge's frame.</param>
    /// <returns>The ask's number and whether it goes out; the number is null when nothing was asked.</returns>
    public (long? Ask, bool Send) Ask(long seat, bool away, long frame)
    {
        if (away)
        {
            asks[seat] = new Kept(0, frame, true);
            return (null, false);
        }

        if (asks.TryGetValue(seat, out Kept? kept) && !kept.Away && frame - kept.Frame >= 0 && frame - kept.Frame < Second)
        {
            return (kept.Number, false);
        }

        asks[seat] = new Kept(++count, frame, false);
        return (count, true);
    }

    /// <summary>
    /// Tells what the owner's game answers an ask: a battle before a story party before the party;
    /// nothing to a seat answered less than a second ago, which guards against a flood.
    /// </summary>
    /// <param name="seat">The asking seat.</param>
    /// <param name="battle">Whether the owner's party is in a battle.</param>
    /// <param name="story">Whether a story's party plays.</param>
    /// <param name="frame">The bridge's frame.</param>
    /// <returns><see cref="BattleAnswer"/>, <see cref="StoryAnswer"/>, <see cref="PartyAnswer"/>, or null to drop the ask.</returns>
    public string? Reply(long seat, bool battle, bool story, long frame)
    {
        if (answered.TryGetValue(seat, out long last) && frame - last >= 0 && frame - last < Second)
        {
            LogDrop("ask", seat, $"dropped an ask from seat {seat}: asked again within a second");
            return null;
        }

        answered[seat] = frame;
        return battle ? BattleAnswer : story ? StoryAnswer : PartyAnswer;
    }

    /// <summary>
    /// Takes the answer of a player's game to the ask the view keeps for their seat, however late;
    /// any other answer is dropped. A party reads only from a game of the same data, character by
    /// character, a line that does not read dropped with its group and its <c>now</c> entry.
    /// </summary>
    /// <param name="seat">The answering seat.</param>
    /// <param name="answer">The answer: what <see cref="Reply"/> told the owner.</param>
    /// <param name="ask">The ask it answers.</param>
    /// <param name="game">The owner's fingerprint, null without one.</param>
    /// <param name="ours">The player's own fingerprint.</param>
    /// <param name="groups">The groups, one per character.</param>
    /// <param name="now">The <c>now</c> entries, one per character, each null where it does not read.</param>
    /// <param name="body">The build text.</param>
    /// <param name="bytes">The body's size in bytes.</param>
    /// <returns>The view's state, null when the answer was dropped.</returns>
    public ViewState? Take(long seat, string answer, long ask, string? game, string ours, IReadOnlyList<string?> groups, IReadOnlyList<IReadOnlyList<long>?> now,
                           string body, int bytes)
    {
        ArgumentNullException.ThrowIfNull(groups);
        ArgumentNullException.ThrowIfNull(now);
        if (!asks.TryGetValue(seat, out Kept? kept) || kept.Away || kept.Number != ask)
        {
            LogDrop("answer", seat, $"dropped an answer from seat {seat}: no ask waits for it");
            return null;
        }

        kept.Taken = answer switch
        {
            BattleAnswer or StoryAnswer => new ViewState(answer, [], bytes),
            PartyAnswer when game != ours => DataOf(seat, $"game data differs (theirs {game}, ours {ours})", bytes),
            PartyAnswer => Read(seat, groups, now, body, bytes),
            _ => DataOf(seat, $"an answer of no known kind: {answer}", bytes),
        };
        return kept.Taken;
    }

    /// <summary>
    /// Tells what the view of a seat shows now.
    /// </summary>
    /// <param name="seat">The seat.</param>
    /// <param name="gone">Whether the player asked left the world.</param>
    /// <param name="frame">The bridge's frame.</param>
    /// <returns>The state: the answer taken, else away, else gone, else silent five seconds after the ask, else reading.</returns>
    public ViewState State(long seat, bool gone, long frame)
    {
        if (!asks.TryGetValue(seat, out Kept? kept))
        {
            return new ViewState(gone ? GoneState : ReadingState, [], 0);
        }

        if (kept.Taken is { } taken)
        {
            return taken;
        }

        string state = kept.Away ? AwayState : gone ? GoneState : frame - kept.Frame >= SilentAfter ? SilentState : ReadingState;
        return new ViewState(state, [], 0);
    }

    /// <summary>
    /// Reads a <c>now</c> entry: five whole numbers of zero or more.
    /// </summary>
    /// <param name="numbers">The entry's numbers, null for none.</param>
    /// <returns>The entry, null for one that does not read.</returns>
    public static IReadOnlyList<long>? NowOf(IReadOnlyList<long?>? numbers) =>
        numbers is { Count: NowFields } && numbers.All(number => number is >= 0) ? [.. numbers.Select(number => number!.Value)] : null;

    /// <summary>
    /// Reads a party's characters, line by line.
    /// </summary>
    /// <param name="seat">The answering seat, for the log.</param>
    /// <param name="groups">The groups.</param>
    /// <param name="now">The <c>now</c> entries.</param>
    /// <param name="body">The build text.</param>
    /// <param name="bytes">The body's size in bytes.</param>
    /// <returns>The state: the party, or <see cref="DataState"/> without a readable character.</returns>
    private ViewState Read(long seat, IReadOnlyList<string?> groups, IReadOnlyList<IReadOnlyList<long>?> now, string body, int bytes)
    {
        var members = new List<ViewedMember>();
        List<string> lines = BuildText.Split(body, '\n');
        for (int place = 0; place < Math.Min(lines.Count, MostCharacters); place++)
        {
            List<ActorBuild> read = BuildText.Read(lines[place], 1, line => log($"{LogTag}seat {seat}: {line}"));
            if (read.Count == 0)
            {
                continue;
            }

            string group = place < groups.Count && Groups.Contains(groups[place]) ? groups[place]! : Backline;
            members.Add(new ViewedMember(read[0], group, place < now.Count ? now[place] : null));
        }

        return members.Count == 0 ? DataOf(seat, "no character of the answer reads", bytes) : new ViewState(PartyAnswer, members, bytes);
    }

    /// <summary>
    /// Logs why an answer shows as differing data.
    /// </summary>
    /// <param name="seat">The answering seat.</param>
    /// <param name="why">Why.</param>
    /// <param name="bytes">The body's size in bytes.</param>
    /// <returns>The state <see cref="DataState"/>.</returns>
    private ViewState DataOf(long seat, string why, int bytes)
    {
        log($"{LogTag}seat {seat}: {why}");
        return new ViewState(DataState, [], bytes);
    }

    /// <summary>
    /// Logs a drop once per seat and kind.
    /// </summary>
    /// <param name="kind">What was dropped.</param>
    /// <param name="seat">The seat.</param>
    /// <param name="line">The line.</param>
    private void LogDrop(string kind, long seat, string line)
    {
        if (loggedDrops.Add((kind, seat)))
        {
            log(LogTag + line);
        }
    }

    /// <summary>
    /// An ask kept for a seat.
    /// </summary>
    /// <param name="number">The ask's number, 0 for none.</param>
    /// <param name="frame">The frame it went out in.</param>
    /// <param name="away">Whether the player's connection was down, so nothing was asked.</param>
    private sealed class Kept(long number, long frame, bool away)
    {
        /// <summary>
        /// Gets the ask's number.
        /// </summary>
        public long Number { get; } = number;

        /// <summary>
        /// Gets the frame it went out in.
        /// </summary>
        public long Frame { get; } = frame;

        /// <summary>
        /// Gets a value indicating whether the player's connection was down at the ask.
        /// </summary>
        public bool Away { get; } = away;

        /// <summary>
        /// Gets or sets the answer taken, null before one.
        /// </summary>
        public ViewState? Taken { get; set; }
    }
}
