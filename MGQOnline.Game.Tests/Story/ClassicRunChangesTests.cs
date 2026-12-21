//----------------------------------------------------------------
//  ClassicRunChangesTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Told the judge that the runs stand at no reward site
//      Paulinchen  2026-12-20: Created
//
//----------------------------------------------------------------

using System.Collections.Generic;
using MGQOnline.Game.Story;

namespace MGQOnline.Game.Tests.Story;

/// <summary>
/// Covers how a Classic leader's story judges a member's runs by the keys changed while each played.
/// </summary>
public sealed class ClassicRunChangesTests
{
    /// <summary>
    /// Asserts that a member's run is kept by a key a request of theirs changed while it played, in
    /// an earlier request than its end (#106: the first camp's tent, whose switch reached the leader
    /// before the run, was dropped, so the leader never got the camp skill), but neither by a change
    /// made while it did not play, nor by another member's, nor after the member left.
    /// </summary>
    [Fact]
    public void Run_KeptByTheChangesMadeWhileItPlayed()
    {
        StoryKey camp = StoryKey.Switch(100);
        StoryKey stale = StoryKey.Switch(200);
        static StoryScope ScopeOf(StoryKey key) => StoryScope.World;
        var changes = new ClassicRunChanges();

        changes.Changed("member", [], stale);
        changes.Changed("member", [7], camp);
        changes.Changed("other", [7], stale);
        changes.Ended("member", new HashSet<long> { 7 });

        Assert.False(changes.Keeps("member", 5, [stale], ScopeOf, false));
        Assert.True(changes.Keeps("member", 7, [camp], ScopeOf, false));
        Assert.False(changes.Keeps("member", 7, [camp], ScopeOf, false));

        changes.Changed("member", [8], stale);
        changes.Ended("member", new HashSet<long>());
        Assert.False(changes.Keeps("member", 8, [stale], ScopeOf, false));

        changes.Changed("member", [10], camp);
        changes.Keep(new HashSet<string> { "other" });
        Assert.False(changes.Keeps("member", 10, [camp], ScopeOf, false));
    }
}
