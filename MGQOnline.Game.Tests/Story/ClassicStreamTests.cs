//----------------------------------------------------------------
//  ClassicStreamTests.cs
//
//  Changelog:
//      Paulinchen  2026-11-13: Created
//
//----------------------------------------------------------------

using MGQOnline.Game.Story;

namespace MGQOnline.Game.Tests.Story;

/// <summary>
/// Covers the revisions of a Classic leader's story messages between a leader's game and a member's.
/// </summary>
public sealed class ClassicStreamTests
{
    /// <summary>
    /// Asserts that a member takes the leader's changes in order after the whole story, drops one
    /// taken already, asks for the whole story after a missed change and takes changes again once it
    /// came.
    /// </summary>
    [Fact]
    public void Member_TakesTheLeadersChangesInOrderAndAsksForTheWholeStoryAfterAGap()
    {
        var leader = new ClassicStream("a");
        var member = new ClassicStream("m");
        leader.Next();
        leader.Next();

        ClassicTake whole = member.Take("l", leader.Id, leader.Current, true, 1);
        ClassicTake next = member.Take("l", leader.Id, leader.Next(), false, 1);
        ClassicTake again = member.Take("l", leader.Id, leader.Current, false, 1);
        leader.Next();
        ClassicTake gap = member.Take("l", leader.Id, leader.Next(), false, 1);
        bool needed = member.NeedsWhole("l", 1);
        member.Take("l", leader.Id, leader.Current, true, 1);

        Assert.Equal((ClassicTake.Take, ClassicTake.Take, ClassicTake.Stale, ClassicTake.Ask, true), (whole, next, again, gap, needed));
        Assert.Equal((false, ClassicTake.Take), (member.NeedsWhole("l", 1), member.Take("l", leader.Id, leader.Next(), false, 1)));
    }

    /// <summary>
    /// Asserts that a member needs the whole story again after its world room connected anew, and
    /// that a change of a leader whose game started again, which counts from 1 again, asks for it.
    /// </summary>
    [Fact]
    public void Member_AsksForTheWholeStoryAfterAReconnectOrALeaderWhoseGameStartedAgain()
    {
        var member = new ClassicStream("m");
        member.Take("l", "a", 7, true, 1);
        bool reconnected = member.NeedsWhole("l", 2);
        member.Take("l", "a", 7, true, 2);

        Assert.Equal((true, false, ClassicTake.Ask), (reconnected, member.NeedsWhole("l", 2), member.Take("l", "b", 1, false, 2)));
    }
}
