//----------------------------------------------------------------
//  GatherCallsTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-20: Checked that the leader's story waits for a member inside a scene of their own, which the call leaves alone
//                            - Checked that it waits five minutes at most, and not for a scene that left only a temporary party
//      Paulinchen  2026-11-06: Recorded the calls from GatherCalls, the script that recorded them being gone
//                            - Dropped the checks that replayed recorded cases
//      Paulinchen  2026-10-31: Took calls, follows and offers without a warp ban
//      Paulinchen  2026-10-28: Created
//
//----------------------------------------------------------------

using System.Collections.Generic;
using System.Linq;
using MGQOnline.Game.Flow;
using MGQOnline.Game.Telling;

namespace MGQOnline.Game.Tests.Telling;

/// <summary>
/// Covers the calls of a story: the bans a call keeps, a Raid World's follow taken and the wait for
/// a member inside a scene of their own.
/// </summary>
public sealed class GatherCallsTests
{
    /// <summary>
    /// Asserts that a ban kept for the map a call leads to comes with the call taken, and that
    /// taking a Raid World's follow still names its teller afterwards, until which the calls are
    /// not idle.
    /// </summary>
    [Fact]
    public void Take_HandsTheBansKeptAndKeepsTheFollowTaken()
    {
        var calls = new GatherCalls();
        calls.Followed("Teller", "t", new GatherPlace(8, 1, 2, 2), true, 100);
        bool kept = calls.KeepBan(94, true, 8);
        bool ignored = calls.KeepBan(94, false, 9);
        GatherTaken? taken = calls.Take(true, 150);

        Assert.Equal((true, false), (kept, ignored));
        Assert.Equal("t", taken!.Call.Id);
        Assert.Equal(new Dictionary<int, bool> { [94] = true }, taken.Bans);
        Assert.Equal(("t", false), (calls.FollowTaken(150 + GatherCalls.CallLapseFrames - 1)!.Id, calls.Idle(150 + GatherCalls.CallLapseFrames - 1)));
        Assert.Equal((null, true), (calls.FollowTaken(150 + GatherCalls.CallLapseFrames), calls.Idle(150 + GatherCalls.CallLapseFrames)));
    }

    /// <summary>
    /// Asserts that the leader's story waits past its time for a member inside a scene of their own,
    /// telling the leader once, and that the leader's call leaves the member there until it ends
    /// (#106: the call pulled a member out of the first camp before its tent, so nobody got the camp
    /// skill); the time runs again once the scene ended.
    /// </summary>
    [Fact]
    public void Hold_WaitsForAMemberInsideASceneOfTheirOwn()
    {
        var leader = new GatherCalls();
        var member = new GatherCalls();
        var place = new GatherPlace(29, 8, 57, 2);
        string[] missing = ["Member"];
        leader.Hold(0);
        member.Called("Leader", "l", place, false, false, 0);
        long late = GatherCalls.HoldFrames * 2;

        HoldStep first = leader.Holding(true, false, missing, missing, late);
        HoldStep again = leader.Holding(true, false, missing, missing, late + 1);
        GatherPlace? inside = member.Come(GatherCalls.GatherFrames, true, true);
        GatherPlace? outside = member.Come(GatherCalls.GatherFrames, true, false);
        HoldStep after = leader.Holding(true, false, missing, [], late + GatherCalls.HoldFrames);
        HoldStep lapsed = leader.Holding(true, false, missing, [], late + 1 + GatherCalls.HoldFrames);

        Assert.Equal((true, "Waiting for Member to finish a scene of their own."), (first.Wait, first.Notice));
        Assert.Equal((true, null), (again.Wait, again.Notice));
        Assert.Equal((null, place), (inside, outside));
        Assert.True(after.Wait);
        Assert.Equal((false, "The story starts without Member."), (lapsed.Wait, lapsed.Notice));
    }

    /// <summary>
    /// Asserts that the leader's story waits for a member inside a scene of their own at most
    /// <see cref="GatherCalls.OwnSceneHoldFrames"/>, as when the member is away from the keyboard
    /// in the middle of it, and then starts without them.
    /// </summary>
    [Fact]
    public void Hold_StartsWithoutAMemberInsideASceneOfTheirOwnOnceItsTimeRanOut()
    {
        var leader = new GatherCalls();
        string[] missing = ["Member"];
        leader.Hold(0);

        HoldStep waiting = leader.Holding(true, false, missing, missing, GatherCalls.OwnSceneHoldFrames - 1);
        HoldStep capped = leader.Holding(true, false, missing, missing, GatherCalls.OwnSceneHoldFrames);

        Assert.True(waiting.Wait);
        Assert.Equal((false, "The story starts without Member."), (capped.Wait, capped.Notice));
    }

    /// <summary>
    /// Asserts that a member whose own scene left only a temporary party, as a member's story holds
    /// one for a whole chapter, keeps the leader's story waiting no longer than its usual time, while
    /// one that keeps their followers hidden, as the first camp until its tent, does.
    /// </summary>
    [Fact]
    public void Hold_DoesNotWaitForAMemberHoldingATemporaryParty()
    {
        var start = new FlowState(406, FlowState.FullBrightness, false, FlowTone.None, false, true, false, null, new HashSet<string>(), false, new HashSet<int>());
        string[] missing = ["Member"];
        var party = new GatherCalls();
        var camp = new GatherCalls();
        party.Hold(0);
        camp.Hold(0);

        HoldStep inParty = party.Holding(true, false, missing, FlowGuard.Hides(start, start with { TempParty = true }) ? missing : [], GatherCalls.HoldFrames);
        HoldStep inCamp = camp.Holding(true, false, missing, FlowGuard.Hides(start, start with { Followers = false }) ? missing : [], GatherCalls.HoldFrames);

        Assert.Equal((false, "The story starts without Member."), (inParty.Wait, inParty.Notice));
        Assert.True(inCamp.Wait);
    }
}
