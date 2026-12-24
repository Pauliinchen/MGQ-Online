//----------------------------------------------------------------
//  PartyViewTopics.cs
//
//  Changelog:
//      Paulinchen  2026-11-16: Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using MGQOnline.Bridge;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Actors;
using MGQOnline.Game.Players;

namespace MGQOnline.Game.Topics;

/// <summary>
/// The bridge topics of the party view's ask and answer between two games, see
/// <see cref="PartyView"/>, which ui_party_view.rbx asks. Times count the bridge's frames.
/// </summary>
public static class PartyViewTopics
{
    /// <summary>
    /// Asks a player's game for their party (viewer): <c>seat</c> and <c>away</c> in; <c>ask</c>
    /// (its number, nil when nothing was asked) and <c>fields</c> (the message's fields, nil when
    /// nothing goes out) out.
    /// </summary>
    public const string Ask = "party_view.ask";

    /// <summary>
    /// Tells what the owner's game answers an ask: <c>seat</c>, <c>battle</c> and <c>story</c> in;
    /// "battle", "story", "party", or nil to drop the ask, out.
    /// </summary>
    public const string Reply = "party_view.reply";

    /// <summary>
    /// Takes an answer (viewer): <c>seat</c>, <c>fields</c> (the answer's <c>party_view</c>,
    /// <c>ask</c>, <c>game</c>, <c>groups</c> and <c>now</c>), <c>body</c> and <c>game</c> (the
    /// player's own fingerprint) in; the view's state as <see cref="State"/> answers it, or nil when
    /// the answer was dropped, out.
    /// </summary>
    public const string Take = "party_view.take";

    /// <summary>
    /// Tells what the view of a seat shows (viewer): <c>seat</c> and <c>gone</c> in; <c>state</c>,
    /// <c>members</c> (each character's facts), <c>groups</c>, <c>now</c> (each entry, nil where it
    /// did not read) and <c>bytes</c> out.
    /// </summary>
    public const string State = "party_view.state";

    /// <summary>
    /// The field that marks the party view's messages.
    /// </summary>
    public const string Field = "party_view";

    /// <summary>
    /// Registers the topics on a context, over a view of the context's own.
    /// </summary>
    /// <param name="context">The context the handshake opened.</param>
    public static void Register(BridgeContext context)
    {
        ArgumentNullException.ThrowIfNull(context);
        var view = new PartyView(context.Log.Write);
        context.Register(Ask, (host, request) =>
        {
            RubyHash asked = request.AsHash();
            (long? ask, bool send) = view.Ask(asked["seat"].AsLong(), Flag(asked["away"]), host.Frame);
            RubyValue fields = send && ask is { } number ? new RubyHash { { Field, "ask" }, { "ask", number } } : RubyNil.Value;
            return new RubyHash { { "ask", ask is { } some ? (RubyValue)some : RubyNil.Value }, { "fields", fields } };
        });
        context.Register(Reply, (host, request) =>
        {
            RubyHash asked = request.AsHash();
            return view.Reply(asked["seat"].AsLong(), Flag(asked["battle"]), Flag(asked["story"]), host.Frame);
        });
        context.Register(Take, (host, request) =>
        {
            RubyHash asked = request.AsHash();
            RubyHash fields = asked["fields"].AsHash();
            byte[] body = asked["body"].IsNil ? [] : asked["body"].AsBytes().ToArray();
            ViewState? taken = view.Take(asked["seat"].AsLong(), fields[Field].AsText(), fields["ask"].AsLong(), fields["game"] is RubyString game ? game.AsText() : null,
                asked["game"].AsText(), GroupsOf(fields["groups"]), NowOf(fields["now"]), Encoding.UTF8.GetString(body), body.Length);
            return taken is null ? RubyNil.Value : StateOf(taken);
        });
        context.Register(State, (host, request) =>
        {
            RubyHash asked = request.AsHash();
            return StateOf(view.State(asked["seat"].AsLong(), Flag(asked["gone"]), host.Frame));
        });
    }

    /// <summary>
    /// Writes the view's state for the scripts.
    /// </summary>
    /// <param name="state">The state.</param>
    /// <returns><c>state</c>, <c>members</c>, <c>groups</c>, <c>now</c> and <c>bytes</c>.</returns>
    private static RubyHash StateOf(ViewState state) => new()
    {
        { "state", state.State },
        { "members", new RubyArray(state.Members.Select(member => (RubyValue)BuildPlain.ToPlain(member.Build))) },
        { "groups", new RubyArray(state.Members.Select(member => (RubyValue)member.Group)) },
        {
            "now", new RubyArray(state.Members.Select(member =>
                member.Now is { } now ? new RubyArray(now.Select(number => (RubyValue)number)) : (RubyValue)RubyNil.Value))
        },
        { "bytes", state.Bytes },
    };

    /// <summary>
    /// Reads an answer's groups.
    /// </summary>
    /// <param name="value">The groups, nil for none.</param>
    /// <returns>Each group, null where it is no text.</returns>
    private static List<string?> GroupsOf(RubyValue value) =>
        value is RubyArray groups ? [.. groups.Select(group => group is RubyString text ? text.AsText() : null)] : [];

    /// <summary>
    /// Reads an answer's <c>now</c> entries.
    /// </summary>
    /// <param name="value">The entries, nil for none.</param>
    /// <returns>Each entry, null where it does not read.</returns>
    private static List<IReadOnlyList<long>?> NowOf(RubyValue value) =>
        value is RubyArray entries
            ? [.. entries.Select(entry => PartyView.NowOf(entry is RubyArray numbers ? [.. numbers.Select(number => number is RubyInteger ? number.AsLong() : (long?)null)] : null))]
            : [];

    /// <summary>
    /// Reads a truth value that may be missing.
    /// </summary>
    /// <param name="value">The value, nil for false.</param>
    /// <returns>Whether it is true.</returns>
    private static bool Flag(RubyValue value) => value is RubyBool { Flag: true };
}
