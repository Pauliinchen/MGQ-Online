//----------------------------------------------------------------
//  SaveRepair.cs
//
//  Changelog:
//      Paulinchen  2026-12-20: Ended the split party a save holds off the maps it plays on
//                            - Told when the release of a party waits for the player to leave the map that may still play it
//                            - Released the collab party a save holds after the collab's end
//      Paulinchen  2026-10-31: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;
using MGQOnline.Data.Events;

namespace MGQOnline.Game.Story;

/// <summary>
/// The one-time repair of saves: where a chest the 0.6.9.2 chest path left stuck holds its self
/// switch on and its switch off, which the plain game never leaves (see the generator's
/// RepairPairs, "Issue 73 chest effects.md", E2), the switch is turned on, in a world only the
/// player's own; and a save that holds the collab's temporary party after the collab's end, which
/// its last event never released for a member of a Classic party (#101, #102), releases it as that
/// event does; and a save that holds the game's split party off the maps it plays on, which a move
/// out of it left on (#98), ends it as the Arrival Point's Escape does. It changes no item or
/// variable.
/// </summary>
public static class SaveRepair
{
    /// <summary>
    /// Names the keys the repair reads of a save: each pair's self switch and switch the player owns.
    /// </summary>
    /// <param name="pairs">The pairs of the events database.</param>
    /// <param name="own">Tells whether a key is the player's own.</param>
    /// <returns>The keys, each once.</returns>
    public static IReadOnlyList<StoryKey> Keys(IReadOnlyList<RepairPairRow> pairs, Func<StoryKey, bool> own)
    {
        ArgumentNullException.ThrowIfNull(pairs);
        ArgumentNullException.ThrowIfNull(own);
        return [.. Owned(pairs, own).SelectMany(pair => new[] { pair.Close, pair.Switch }).Distinct()];
    }

    /// <summary>
    /// Lists the switches the repair turns on in a save: those of the pairs the player owns whose
    /// self switch the save holds on and whose switch it holds off.
    /// </summary>
    /// <param name="pairs">The pairs of the events database.</param>
    /// <param name="own">Tells whether a key is the player's own.</param>
    /// <param name="on">Tells whether the save holds a key on.</param>
    /// <returns>The switches, each once, in order.</returns>
    public static IReadOnlyList<int> Switches(IReadOnlyList<RepairPairRow> pairs, Func<StoryKey, bool> own, Func<StoryKey, bool> on)
    {
        ArgumentNullException.ThrowIfNull(on);
        return [.. Owned(pairs, own).Where(pair => on(pair.Close) && !on(pair.Switch)).Select(pair => pair.Switch.Id).Distinct().Order()];
    }

    /// <summary>
    /// Gets the collab's last step, which the repair reads of a save.
    /// </summary>
    public static StoryKey CollabStep => StoryKey.Variable(StoryIds.CollabVariables[^1]);

    /// <summary>
    /// Tells whether the repair releases a save's temporary party: it holds a companion of the
    /// collab while the collab's last step stands at its end and the player is off the collab's
    /// maps, whose own events may still take its companions along.
    /// </summary>
    /// <param name="collabStep">The collab's last step in the save, see <see cref="CollabStep"/>.</param>
    /// <param name="party">The companions of the save's temporary party, empty while none plays.</param>
    /// <param name="onCollabMap">Whether the player stands on a map of the collab.</param>
    /// <returns>Whether it releases it.</returns>
    public static bool ReleasesCollabParty(int collabStep, IReadOnlyCollection<int> party, bool onCollabMap) => !onCollabMap && HoldsCollabParty(collabStep, party);

    /// <summary>
    /// Tells whether a save's split party ends: it is on while the player stands off the maps it plays
    /// on, or lands off them, which the repair and the guard of the game's flow both judge so.
    /// </summary>
    /// <param name="splitParty">Whether the save's split party is on.</param>
    /// <param name="onSplitPartyMap">Whether the player stands or lands on a map the split party plays on, as the events database lists them.</param>
    /// <returns>Whether it ends it.</returns>
    public static bool EndsSplitParty(bool splitParty, bool onSplitPartyMap) => splitParty && !onSplitPartyMap;

    /// <summary>
    /// Tells whether the repair waits until the player leaves the map: the save holds the collab's
    /// party past its end on a map of the collab, or the split party on a map it plays on, which the
    /// repair releases or ends once the player stands elsewhere and the game did not end it first.
    /// </summary>
    /// <param name="collabStep">The collab's last step in the save, see <see cref="CollabStep"/>.</param>
    /// <param name="party">The companions of the save's temporary party, empty while none plays.</param>
    /// <param name="onCollabMap">Whether the player stands on a map of the collab.</param>
    /// <param name="splitParty">Whether the save's split party is on.</param>
    /// <param name="onSplitPartyMap">Whether the player stands on a map the split party plays on.</param>
    /// <returns>Whether it waits.</returns>
    public static bool Waits(int collabStep, IReadOnlyCollection<int> party, bool onCollabMap, bool splitParty, bool onSplitPartyMap) =>
        (onCollabMap && HoldsCollabParty(collabStep, party)) || (splitParty && onSplitPartyMap);

    /// <summary>
    /// Tells whether a save holds a companion of the collab in its temporary party while the collab's
    /// last step stands at its end.
    /// </summary>
    /// <param name="collabStep">The collab's last step in the save.</param>
    /// <param name="party">The companions of the save's temporary party.</param>
    /// <returns>Whether it does.</returns>
    private static bool HoldsCollabParty(int collabStep, IReadOnlyCollection<int> party)
    {
        ArgumentNullException.ThrowIfNull(party);
        return collabStep >= StoryIds.CollabEnd && party.Any(id => id >= StoryIds.CollabCompanions[0] && id <= StoryIds.CollabCompanions[1]);
    }

    /// <summary>
    /// Lists the pairs whose keys the player owns, as keys.
    /// </summary>
    /// <param name="pairs">The pairs.</param>
    /// <param name="own">Tells whether a key is the player's own.</param>
    /// <returns>Each pair's self switch and switch.</returns>
    private static IEnumerable<(StoryKey Close, StoryKey Switch)> Owned(IReadOnlyList<RepairPairRow> pairs, Func<StoryKey, bool> own)
    {
        ArgumentNullException.ThrowIfNull(pairs);
        ArgumentNullException.ThrowIfNull(own);
        return pairs.Select(pair => (Close: StoryKey.SelfSwitch(pair.MapId, pair.EventId, pair.Letter), Switch: StoryKey.Switch(pair.SwitchId)))
            .Where(pair => own(pair.Close) && own(pair.Switch));
    }
}
