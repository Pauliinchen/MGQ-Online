//----------------------------------------------------------------
//  ClassicParty.cs
//
//  Changelog:
//      Paulinchen  2026-12-20: Left the party chests that gave key items to the silent runs of the history
//      Paulinchen  2026-11-05: Created
//
//----------------------------------------------------------------

using System;
using MGQOnline.Game.Story;

namespace MGQOnline.Game.Catchup;

/// <summary>
/// What the catch-up of a Classic party's member reads beyond its tables: who keeps each self switch
/// by the reviewed list.
/// </summary>
/// <param name="IsOwn">Reports whether the reviewed list keeps a self switch each member's own in a Classic party; false before the list came.</param>
public sealed record ClassicParty(Func<StoryKey, bool> IsOwn)
{
    /// <summary>
    /// A party of which nothing is known yet, before the list came: no key is a member's own.
    /// </summary>
    public static readonly ClassicParty None = new(_ => false);
}
