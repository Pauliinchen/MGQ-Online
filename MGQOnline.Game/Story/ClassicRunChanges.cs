//----------------------------------------------------------------
//  ClassicRunChanges.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Kept a member's run at a place the game's reward table lists
//      Paulinchen  2026-12-20: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;

namespace MGQOnline.Game.Story;

/// <summary>
/// Holds, as a Classic party's leader, the keys each member's requests changed in the leader's story
/// while each run of theirs played, by which the story judges the run once it ends (see
/// <see cref="ClassicMerge.KeepsRun"/>).
/// </summary>
/// <remarks>
/// A member's game sends its writes while a run still plays and the run at its end, so a long run,
/// such as the first camp's tent, comes in a later request than the writes that changed the story.
/// </remarks>
public sealed class ClassicRunChanges
{
    /// <summary>
    /// The keys changed while each run played, by the run's number in the member's game, by member.
    /// </summary>
    private readonly Dictionary<string, Dictionary<long, HashSet<StoryKey>>> _members = new(StringComparer.Ordinal);

    /// <summary>
    /// Notes a key a member's request changed in the leader's story for each run of theirs that
    /// played while the request's writes were made.
    /// </summary>
    /// <param name="member">The member.</param>
    /// <param name="open">The numbers of the member's runs that played.</param>
    /// <param name="key">The key.</param>
    public void Changed(string member, IEnumerable<long> open, StoryKey key)
    {
        ArgumentNullException.ThrowIfNull(open);
        if (!_members.TryGetValue(member, out Dictionary<long, HashSet<StoryKey>>? runs))
        {
            _members[member] = runs = [];
        }

        foreach (long run in open)
        {
            if (!runs.TryGetValue(run, out HashSet<StoryKey>? keys))
            {
                runs[run] = keys = [];
            }

            keys.Add(key);
        }
    }

    /// <summary>
    /// Reports whether the leader's story keeps a member's run that ended, judged against the keys
    /// changed while it played, which are then forgotten.
    /// </summary>
    /// <param name="member">The member.</param>
    /// <param name="run">The run's number in the member's game.</param>
    /// <param name="keys">The keys the run wrote.</param>
    /// <param name="scopeOf">Who keeps a key in a Classic party, at the run's site.</param>
    /// <param name="rewardSite">Whether the run's site is a place the game's reward table lists.</param>
    /// <returns>Whether it keeps it.</returns>
    public bool Keeps(string member, long run, IEnumerable<StoryKey> keys, Func<StoryKey, StoryScope> scopeOf, bool rewardSite)
    {
        HashSet<StoryKey> changed = [];
        if (_members.TryGetValue(member, out Dictionary<long, HashSet<StoryKey>>? runs) && runs.Remove(run, out HashSet<StoryKey>? held))
        {
            changed = held;
        }

        return ClassicMerge.KeepsRun(keys, changed.Contains, scopeOf, rewardSite);
    }

    /// <summary>
    /// Forgets the keys of a member's runs that no longer play, such as one cut off without an end.
    /// </summary>
    /// <param name="member">The member.</param>
    /// <param name="open">The numbers of the member's runs that still play.</param>
    public void Ended(string member, IReadOnlySet<long> open)
    {
        ArgumentNullException.ThrowIfNull(open);
        if (_members.TryGetValue(member, out Dictionary<long, HashSet<StoryKey>>? runs))
        {
            runs.Keys.Where(run => !open.Contains(run)).ToList().ForEach(run => runs.Remove(run));
        }
    }

    /// <summary>
    /// Forgets every member but those who follow the leader's story now, as when a member left the
    /// party or it closed.
    /// </summary>
    /// <param name="members">The members who follow it.</param>
    public void Keep(IReadOnlySet<string> members)
    {
        ArgumentNullException.ThrowIfNull(members);
        foreach (string member in _members.Keys.Where(member => !members.Contains(member)).ToList())
        {
            _members.Remove(member);
        }
    }
}
