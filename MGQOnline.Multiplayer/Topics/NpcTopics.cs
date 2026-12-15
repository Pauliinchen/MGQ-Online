//----------------------------------------------------------------
//  NpcTopics.cs
//
//  Changelog:
//      Paulinchen  2026-12-15: Ran the NPCs in the frame step over what the scripts told last and posted what it found once it changed
//      Paulinchen  2026-11-11: Answered a frame only when the events are needed or the revision changed since the frame answered last
//      Paulinchen  2026-11-08: Moved to the MGQOnline.Multiplayer namespace
//      Paulinchen  2026-11-05: Took the events of a snapshot as [id, x, y, direction, page] each
//      Paulinchen  2026-10-30: Created
//
//----------------------------------------------------------------

using System.Collections.Generic;
using System.Linq;
using MGQOnline.Bridge;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Npcs;
using MGQOnline.Game.World;

namespace MGQOnline.Multiplayer.Topics;

/// <summary>
/// The bridge topics of the NPCs players share on a map (<see cref="NpcSync"/>): who shares the map
/// and its Map Owner, as the scripts tell it once it changed, the Map Owner's events when the frame
/// asks for them, and the events the player's game follows.
/// </summary>
internal sealed class NpcTopics
{
    /// <summary>
    /// Takes who shares the map, once it changed: {"map", "owner" (the Map Owner's seat, -1 for the
    /// player, nil while nobody shares the map), "arrivals" ({seat => when they came onto the map},
    /// the others sharing it)} in.
    /// </summary>
    public const string UpdateTopic = "npcs.update";

    /// <summary>
    /// The event of what the frame found, once it changed: {"snapshot" (whether the Map Owner's
    /// events are needed now), "revision" (of the events followed)}.
    /// </summary>
    public const string DueEvent = "npcs.due";

    /// <summary>
    /// Takes the Map Owner's events: {"map", "events" ("id:x,y,d,page" joined by ";")} in; {"turned"
    /// ([[id, page before, page now], ...], the pages that changed in what went to everyone)} out.
    /// </summary>
    public const string SnapshotTopic = "npcs.snapshot";

    /// <summary>
    /// Reads the events the player's game follows: {"revision", "whole" (whether a whole map came
    /// since the last read), "targets" ({id => [x, y, d, page]})} out.
    /// </summary>
    public const string TargetsTopic = "npcs.targets";

    /// <summary>
    /// The NPCs of the world.
    /// </summary>
    private readonly NpcSync npcs;

    /// <summary>
    /// The map the scripts told last, <see langword="null"/> before the first.
    /// </summary>
    private long? map;

    /// <summary>
    /// The Map Owner's seat the scripts told last, -1 for the player, <see langword="null"/> while nobody shares the map.
    /// </summary>
    private int? owner;

    /// <summary>
    /// The others sharing the map with when they came onto it, as the scripts told them last.
    /// </summary>
    private List<(int Seat, string Since)> sharing = [];

    /// <summary>
    /// Initializes the topics over the NPCs.
    /// </summary>
    /// <param name="npcs">The NPCs of the world.</param>
    private NpcTopics(NpcSync npcs) => this.npcs = npcs;

    /// <summary>
    /// Registers the topics on a context, over a room.
    /// </summary>
    /// <param name="context">The context the handshake opened.</param>
    /// <param name="room">The room the map is shared in.</param>
    /// <returns>The NPCs, for tests.</returns>
    public static NpcSync Register(BridgeContext context, WorldRoom room)
    {
        var topics = new NpcTopics(new NpcSync(room));
        context.Register(UpdateTopic, (_, request) => topics.Take(request.AsHash()));
        context.Register(SnapshotTopic, (_, request) => SnapshotOf(topics.npcs, request.AsHash()));
        context.Register(TargetsTopic, (_, _) => TargetsOf(topics.npcs));
        context.EveryFrame(drained => topics.Step(drained, room.InWorld));
        return topics.npcs;
    }

    /// <summary>
    /// Takes who shares the map, see <see cref="UpdateTopic"/>.
    /// </summary>
    /// <param name="request">What the scripts tell.</param>
    /// <returns><see langword="null"/>, no reply.</returns>
    private RubyValue? Take(RubyHash request)
    {
        map = request["map"].AsLong();
        owner = request["owner"].IsNil ? null : request["owner"].AsInt();
        sharing = [];
        if (!request["arrivals"].IsNil)
        {
            foreach (KeyValuePair<RubyValue, RubyValue> arrival in request["arrivals"].AsHash())
            {
                sharing.Add((arrival.Key.AsInt(), arrival.Value.AsText()));
            }
        }

        return null;
    }

    /// <summary>
    /// Runs a frame of the map told last, which nobody shares outside a world, and posts what it found.
    /// </summary>
    /// <param name="context">The context of the frame.</param>
    /// <param name="inWorld">Whether a world is open.</param>
    private void Step(BridgeContext context, bool inWorld)
    {
        if (map is not { } onMap)
        {
            return;
        }

        NpcFrame frame = npcs.Update(onMap, inWorld ? owner : null, sharing);
        context.Events.PostChanged(DueEvent, new RubyHash { { "snapshot", frame.Snapshot }, { "revision", frame.Revision } });
    }

    /// <summary>
    /// Takes the Map Owner's events, see <see cref="SnapshotTopic"/>.
    /// </summary>
    /// <param name="npcs">The NPCs.</param>
    /// <param name="request">The map and the events.</param>
    /// <returns>The answer.</returns>
    private static RubyHash SnapshotOf(NpcSync npcs, RubyHash request)
    {
        List<(long, IReadOnlyList<long>)> events = [.. request["events"].AsArray().Select(entry => entry.AsArray())
            .Select(entry => (entry[0].AsLong(), (IReadOnlyList<long>)[.. entry.Skip(1).Select(value => value.AsLong())]))];
        IReadOnlyList<NpcTurn> turned = npcs.Snapshot(request["map"].AsLong(), events);
        return new RubyHash { { "turned", new RubyArray(turned.Select(turn => (RubyValue)new RubyArray { turn.Id, turn.From, turn.To })) } };
    }

    /// <summary>
    /// Reads the events followed, see <see cref="TargetsTopic"/>.
    /// </summary>
    /// <param name="npcs">The NPCs.</param>
    /// <returns>The answer.</returns>
    private static RubyHash TargetsOf(NpcSync npcs)
    {
        var targets = new RubyHash();
        foreach (KeyValuePair<long, long[]> target in npcs.Targets)
        {
            targets.Add(target.Key, new RubyArray(target.Value.Select(value => (RubyValue)value)));
        }

        return new RubyHash { { "revision", npcs.Revision }, { "whole", npcs.TakeWhole() }, { "targets", targets } };
    }
}
