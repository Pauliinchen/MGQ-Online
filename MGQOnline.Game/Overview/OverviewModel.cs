//----------------------------------------------------------------
//  OverviewModel.cs
//
//  Changelog:
//      Paulinchen  2026-12-27: Handed the lists over as whole groups, whose folds, counts and labels are the Mod Framework's
//                            - Dropped the head's entry and the picks, which only the quests had
//      Paulinchen  2026-11-09: Handed the head's captioned values over apart from its lines
//                            - Handed the labels of every entry over, those of folded groups too
//      Paulinchen  2026-10-31: Created
//
//----------------------------------------------------------------

using System.Collections.Generic;

namespace MGQOnline.Game.Overview;

/// <summary>
/// A page's head: its title with a note at the right, the values with their captions under it,
/// then its lines. The scripts add how a character looks or an icon, and a grid.
/// </summary>
/// <param name="Title">The title, <see langword="null"/> where the scripts write it.</param>
/// <param name="Note">The note, <see langword="null"/> for none or where the scripts write it.</param>
/// <param name="Fields">The values with their captions.</param>
/// <param name="Lines">The lines.</param>
public sealed record OverviewHead(string? Title, string? Note, IReadOnlyList<OverviewField> Fields, IReadOnlyList<string> Lines);

/// <summary>
/// A value of a page's head with its caption before it, such as the players online.
/// </summary>
/// <param name="Caption">The caption.</param>
/// <param name="Value">The value.</param>
public sealed record OverviewField(string Caption, string Value);

/// <summary>
/// A group of a page's list, whose fold and count the Mod Framework's page view shows.
/// </summary>
/// <param name="Title">Its title, such as "Part 2".</param>
/// <param name="Folded">Whether it starts folded.</param>
/// <param name="Entries">Its entries.</param>
public sealed record OverviewGroup(string Title, bool Folded, IReadOnlyList<OverviewEntry> Entries);

/// <summary>
/// A page laid out with a head, a list and a reading pane.
/// </summary>
/// <param name="Head">Its head.</param>
/// <param name="None">What its list says without groups, <see langword="null"/> with any.</param>
/// <param name="Groups">Its list's groups.</param>
public sealed record OverviewModel(OverviewHead Head, string? None, IReadOnlyList<OverviewGroup> Groups);
