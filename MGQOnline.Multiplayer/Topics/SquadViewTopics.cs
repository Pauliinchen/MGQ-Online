//----------------------------------------------------------------
//  SquadViewTopics.cs
//
//  Changelog:
//      Paulinchen  2026-12-15: Read the squad in the frame step over what the scripts told last and posted it once it changed
//      Paulinchen  2026-11-11: Answered the squad only once it changed since the squad answered last
//      Paulinchen  2026-11-08: Moved to the MGQOnline.Multiplayer namespace
//      Paulinchen  2026-10-30: Created
//
//----------------------------------------------------------------

using MGQOnline.Bridge;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Squads;
using MGQOnline.Game.World;

namespace MGQOnline.Multiplayer.Topics;

/// <summary>
/// The bridge topic of the player's squad over the party (<see cref="SquadView"/>), which the
/// scripts read once a frame.
/// </summary>
internal sealed class SquadViewTopics
{
    /// <summary>
    /// The topic that takes what the squad reads of the player, once it changed: {"max"
    /// (party_member_max), "own_mode" (the player's choice of followers), "raid", "raid_fight",
    /// "rules" (the Raid World's squad rules by their names, nil outside one)}; and the event of the
    /// squad, once it changed: {"share" ([front, bench], nil outside a party in a Classic world),
    /// "mode", "squads"}, nil while no world is open.
    /// </summary>
    public const string ViewTopic = "squad.view";

    /// <summary>
    /// The room the party plays in.
    /// </summary>
    private readonly WorldRoom room;

    /// <summary>
    /// What the scripts told of the player last, <see langword="null"/> before the first.
    /// </summary>
    private RubyHash? told;

    /// <summary>
    /// Initializes the topic over a room.
    /// </summary>
    /// <param name="room">The room the party plays in.</param>
    private SquadViewTopics(WorldRoom room) => this.room = room;

    /// <summary>
    /// Registers the topic and the frame step on a context, over a room.
    /// </summary>
    /// <param name="context">The context the handshake opened.</param>
    /// <param name="room">The room the party plays in.</param>
    public static void Register(BridgeContext context, WorldRoom room)
    {
        var topics = new SquadViewTopics(room);
        context.Register(ViewTopic, (_, request) =>
        {
            topics.told = request.AsHash();
            return null;
        });
        context.EveryFrame(drained => drained.Events.PostChanged(ViewTopic, topics.View()));
    }

    /// <summary>
    /// Reads the player's squad, see <see cref="ViewTopic"/>.
    /// </summary>
    /// <returns>The squad, nil while no world is open.</returns>
    private RubyValue View()
    {
        if (!room.InWorld || told is not { } request)
        {
            return RubyNil.Value;
        }

        SquadRules rules = SquadRules.Default;
        if (request["rules"] is RubyHash named)
        {
            rules = new SquadRules(named["luka"].AsBool(), named["formation"].AsInt(), named["front"].AsInt(), named["raid_front"].AsInt());
        }

        SquadViewState view = SquadView.Of(room, request["max"].AsInt(), request["own_mode"].AsInt(), request["raid"].AsBool(), request["raid_fight"].AsBool(), rules);
        return new RubyHash
        {
            { "share", view.Share is { } share ? new RubyArray { share.Front, share.Bench } : RubyNil.Value },
            { "mode", view.Mode },
            { "squads", view.Squads },
        };
    }
}
