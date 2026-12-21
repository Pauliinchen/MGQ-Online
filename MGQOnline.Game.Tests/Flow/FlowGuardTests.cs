//----------------------------------------------------------------
//  FlowGuardTests.cs
//
//  Changelog:
//      Paulinchen  2026-12-21: Checked that a cut outside every scene of the player's own lays nothing beneath a watched scene
//      Paulinchen  2026-12-20: Checked that the player's own scene stands beneath a watched telling that shows the character, and that a cut telling says it restored the state before it
//                            - Checked that a move to a map the split party does not play on ends it, and that the warp ends nothing else
//                            - Checked that a watched scene cut after the player left their own scene keeps the character the guard showed
//      Paulinchen  2026-11-18: Checked that a watched telling that reached its end keeps what its scene set last
//      Paulinchen  2026-11-06: Dropped the checks that replayed recorded cases
//      Paulinchen  2026-11-05: Covered what an early end, a move away, a watched scene's end and an event kept from starting put back beyond the reported cases
//                            - Created
//
//----------------------------------------------------------------

using System;
using System.Collections.Generic;
using System.Linq;
using MGQOnline.Bridge.Ruby;
using MGQOnline.Game.Topics;

namespace MGQOnline.Game.Tests.Flow;

/// <summary>
/// Covers the one guard of the game's flow through its topics, as the scripts ask it: the player's
/// own scene stands while an ending's walk goes on, and an early end, a move away, a watched scene's
/// end and an event kept from starting put back what they changed and nothing that came before them.
/// </summary>
public sealed class FlowGuardTests
{
    /// <summary>
    /// The maps the split party plays on in these tests: two of the Chaos Domain.
    /// </summary>
    private static readonly HashSet<int> SplitPartyMaps = [1751, 1942];

    /// <summary>
    /// The context the topics answer on.
    /// </summary>
    private readonly TopicContext _topics = new();

    /// <summary>
    /// Registers the flow topics.
    /// </summary>
    public FlowGuardTests()
    {
        FlowTopics.Register(_topics.Context, SplitPartyMaps.Contains);
    }

    /// <summary>
    /// Asserts that the player's own scene stands while its ending leaves them hidden in a temporary
    /// party, and while a CG it showed stays, as a frozen fight's resumed scene leaves it, and closes
    /// once nothing it changed stands.
    /// </summary>
    [Fact]
    public void OwnScene_StandsWhileItsEndingWalkOrItsPicturesGoOn()
    {
        RubyHash start = State(hidden: false, tempParty: false, pictures: 20);
        Assert.True(Stands(start, State(hidden: true, tempParty: true, pictures: 20)));
        Assert.True(Stands(start, State(hidden: false, tempParty: false, 5, 20)));
        Assert.False(Stands(start, State(hidden: false, tempParty: false, pictures: 20)));
    }

    /// <summary>
    /// Asserts that the player's own scene that hid their character stands while a watched telling
    /// shows the character, since the telling's cut hides it again, and closes once the character
    /// beneath the telling shows too or the player went to another map (#104: the scene closed at the telling's show, and the cut left
    /// the character hidden).
    /// </summary>
    [Fact]
    public void OwnScene_StandsBeneathAWatchedSceneThatShowsTheCharacter()
    {
        RubyHash start = State(hidden: false, tempParty: false);
        RubyHash shown = State(hidden: false, tempParty: false);
        RubyHash watch = new() { { "screen", false }, { "hidden", true }, { "route", false }, { "pictures", new RubyArray() } };

        Assert.True(Stands(start, shown, watch, State(hidden: true, tempParty: false)));
        Assert.False(Stands(start, shown, watch, State(hidden: false, tempParty: false)));
        Assert.False(Stands(start, shown, watch, With(State(hidden: true, tempParty: false), ("map", 8))));
    }

    /// <summary>
    /// Asserts that a talk the mod ends early erases the picture it showed and brings back the light,
    /// the tint and the music it began with, while a talk on an ending's walk leaves the walk's
    /// temporary party and hidden character, unless its rest ends the party itself.
    /// </summary>
    [Fact]
    public void Cut_PutsBackWhatTheEventChangedButNotWhatCameBefore()
    {
        RubyHash began = With(State(hidden: false, tempParty: false, pictures: 20), ("music", Music("Castle")));
        RubyHash now = With(State(hidden: false, tempParty: false, 5, 20), ("brightness", 0), ("tone", Tone(-68, -68, -68, 0)), ("music", Music("Sad")));
        RubyHash talk = Plan(Ask("cut", now, began, owned: [5], rest: [Command(121, 2001, 2001, 0), Command(0)]));

        Assert.Equal([5], Numbers(talk["erase"]));
        Assert.True(talk["fade_in"].AsBool());
        Assert.Equal([0, 0, 0, 0], Numbers(talk["tone"]));
        Assert.Equal("Castle", talk["music"].AsArray()[0].AsText());

        RubyHash walk = State(hidden: true, tempParty: true, 6);
        RubyHash villager = Plan(Ask("cut", walk, walk, owned: [6], rest: [Command(0)]));
        RubyHash farewell = Plan(Ask("cut", walk, walk, owned: [6], rest: [Command(355, "$game_party.release_temp_actors"), Command(0)]));

        Assert.Equal([6], Numbers(villager["erase"]));
        Assert.True(villager["hidden"].IsNil);
        Assert.False(villager["release_party"].AsBool());
        Assert.True(farewell["release_party"].AsBool());
    }

    /// <summary>
    /// Asserts that a cut of an event whose start the guard read lays its tint and character beneath a
    /// watched scene, while a cut outside every scene of the player's own lays nothing there, as the
    /// state now may hold the watched scene's own hidden character.
    /// </summary>
    [Fact]
    public void Cut_LaysBeneathAWatchedSceneOnlyTheStateItsEventBeganFrom()
    {
        RubyHash now = State(hidden: true, tempParty: false);

        RubyHash own = Plan(Ask("cut", now, State(hidden: false, tempParty: false), rest: [Command(0)]));
        RubyHash none = Plan(Ask("cut", now, null, rest: [Command(0)]));

        Assert.False(own["beneath"].AsHash()["hidden"].AsBool());
        Assert.True(none["beneath"].IsNil);
    }

    /// <summary>
    /// Asserts that moving the player away with no scene of their own under way leaves their
    /// temporary party and hidden character, while leaving a scene a frozen fight's resume put back
    /// erases its CG and ends the party it began without.
    /// </summary>
    [Fact]
    public void Leave_TakesThePlayerOutOfTheirOwnSceneAlone()
    {
        RubyHash place = Plan(Ask("leave", State(hidden: true, tempParty: true), null, whole: false, elsewhere: false));
        RubyHash resumed = Plan(Ask("leave", State(hidden: false, tempParty: true, 7), State(hidden: false, tempParty: false), whole: false, elsewhere: true));

        Assert.True(place["hidden"].IsNil);
        Assert.False(place["release_party"].AsBool());
        Assert.Equal([7], Numbers(resumed["erase"]));
        Assert.True(resumed["release_party"].AsBool());
    }

    /// <summary>
    /// Asserts that a watched scene's end gives back the tint and the hidden character the player had
    /// on the map it began on, and on another map takes its tint off and shows the character, as an
    /// ending that still plays there in the teller's game would leave them; only the former restores them.
    /// </summary>
    [Fact]
    public void Watched_PutsBackTheMapsOwnTintOrNoneOnAnotherMap()
    {
        RubyHash before = With(State(hidden: true, tempParty: false), ("tone", Tone(-34, -34, -34, 0)));
        RubyHash tinted = With(State(hidden: true, tempParty: false), ("tone", Tone(-68, -68, 0, 0)));
        RubyHash watch = new() { { "screen", true }, { "hidden", true }, { "route", false }, { "pictures", new RubyArray() } };

        RubyHash here = Plan(Ask("watched", tinted, before, watch: watch));
        RubyHash elsewhere = Plan(Ask("watched", With(tinted, ("map", 8)), before, watch: watch));

        Assert.Equal([-34, -34, -34, 0], Numbers(here["tone"]));
        Assert.True(here["hidden"].IsNil);
        Assert.Equal([0, 0, 0, 0], Numbers(elsewhere["tone"]));
        Assert.False(elsewhere["hidden"].AsBool());
        Assert.Equal([true, false], [here["restored"].AsBool(), elsewhere["restored"].AsBool()]);
    }

    /// <summary>
    /// Asserts that a watched telling that reached its end leaves the character and the tint as the
    /// scene set them last, though the player's own event had hidden the character before the scene
    /// reached them (#90: the boat's scene showed the party at its end and the guard hid them again),
    /// while a cut one puts back the state before it and says it restored it.
    /// </summary>
    [Fact]
    public void Watched_EndedTelling_KeepsWhatTheSceneSetLast()
    {
        RubyHash before = State(hidden: true, tempParty: false);
        RubyHash now = With(State(hidden: false, tempParty: false), ("tone", Tone(-68, -68, 0, 0)));
        RubyHash Watch(bool ended) => new()
        {
            { "screen", true }, { "hidden", true }, { "route", false }, { "pictures", new RubyArray() },
            { "ended", ended }, { "last_hidden", false }, { "last_tone", Tone(-68, -68, 0, 0) },
        };

        RubyHash ended = Plan(Ask("watched", now, before, watch: Watch(ended: true)));
        RubyHash cut = Plan(Ask("watched", now, before, watch: Watch(ended: false)));

        Assert.True(ended["hidden"].IsNil);
        Assert.True(ended["tone"].IsNil);
        Assert.True(cut["hidden"].AsBool());
        Assert.Equal([0, 0, 0, 0], Numbers(cut["tone"]));
        Assert.Equal([false, true], [ended["restored"].AsBool(), cut["restored"].AsBool()]);
    }

    /// <summary>
    /// Asserts that leaving the player's own scene while a watched scene plays names the shown
    /// character as what goes beneath it, also where the watched scene keeps the character itself,
    /// so the watched scene's end, cut as the teller moves maps before the player's follow landed,
    /// keeps the character shown (#104: the ghost ship's own scene hid it and it came back hidden).
    /// </summary>
    [Fact]
    public void Leave_WhileAWatchedScenePlays_KeepsTheCharacterShownAtItsCut()
    {
        RubyHash start = State(hidden: false, tempParty: false);
        RubyHash hidden = State(hidden: true, tempParty: false);
        RubyHash Watch(bool touched) => new() { { "screen", false }, { "hidden", touched }, { "route", false }, { "pictures", new RubyArray() } };

        RubyHash left = Plan(Ask("leave", hidden, start, watch: Watch(touched: false)));
        RubyHash kept = Plan(Ask("leave", hidden, start, watch: Watch(touched: true)));

        Assert.False(left["hidden"].AsBool());
        Assert.True(kept["hidden"].IsNil);
        Assert.False(kept["beneath"].AsHash()["hidden"].AsBool());

        // The watched scene's state before takes what goes beneath it, as coop_scene.rbx does.
        RubyHash before = With(hidden, ("hidden", left["beneath"].AsHash()["hidden"]));
        RubyHash cut = Plan(Ask("watched", start, before, watch: Watch(touched: true)));

        Assert.True(cut["hidden"].IsNil);
    }

    /// <summary>
    /// Asserts that the split party ends as the player moves to a map it does not play on (#98: a warp
    /// left it on, and the Chaos Domain's entrance looped), and stays on a move on the same map or to
    /// another map of the Chaos Domain, as a teleport to a member inside it.
    /// </summary>
    [Fact]
    public void Leave_ToAnotherMap_EndsTheSplitParty()
    {
        RubyHash split = With(State(hidden: false, tempParty: false), ("split_party", true));

        Assert.True(Plan(Ask("leave", split, null, elsewhere: true))["end_split_party"].AsBool());
        Assert.True(Plan(Ask("leave", split, null, elsewhere: true, to: 1002))["end_split_party"].AsBool());
        Assert.False(Plan(Ask("leave", split, null, elsewhere: true, to: 1942))["end_split_party"].AsBool());
        Assert.False(Plan(Ask("leave", split, null, elsewhere: false))["end_split_party"].AsBool());
    }

    /// <summary>
    /// Asserts that the game's warp off the Chaos Domain ends the split party and leaves the rest as the
    /// game has it, a temporary party and a hidden character too (#98: the user decided only the
    /// split party ends on leaving).
    /// </summary>
    [Fact]
    public void Warp_EndsTheSplitPartyAlone()
    {
        RubyHash held = With(State(hidden: true, tempParty: true), ("split_party", true));

        RubyHash plan = Plan(Ask("warp", held, held, to: 1002));
        RubyHash inside = Plan(Ask("warp", held, held, to: 1942));

        Assert.Equal((true, false, true), (plan["end_split_party"].AsBool(), plan["release_party"].AsBool(), plan["hidden"].IsNil));
        Assert.False(inside["end_split_party"].AsBool());
    }

    /// <summary>
    /// Asserts that an event kept from starting lifts the bans its commands would lift, the escape
    /// spell's switch among them, and none they would set.
    /// </summary>
    [Fact]
    public void Skip_LiftsTheBansTheEventWouldLift()
    {
        RubyHash now = With(State(hidden: false, tempParty: false), ("bans", new RubyArray { "escape", "menu", "save" }));
        RubyHash plan = Plan(Ask("skip", now, null, rest: [Command(121, 90, 99, 1), Command(134, 1), Command(135, 0), Command(0)]));

        Assert.Equal(["escape", "save"], plan["lift"].AsArray().Select(ban => ban.AsText()));
    }

    /// <summary>
    /// Asks whether the player's own scene stands.
    /// </summary>
    /// <param name="start">The state the scene began from.</param>
    /// <param name="now">The state now.</param>
    /// <param name="watch">What a watched scene that still plays shows, <see langword="null"/> for none.</param>
    /// <param name="beneath">The state beneath that scene, <see langword="null"/> for none.</param>
    /// <returns>The answer.</returns>
    private bool Stands(RubyHash start, RubyHash now, RubyHash? watch = null, RubyHash? beneath = null) => _topics.Value(FlowTopics.StandsTopic, new RubyHash
    {
        { "start", start }, { "now", now }, { "watch", watch is null ? RubyNil.Value : watch }, { "beneath", beneath is null ? RubyNil.Value : beneath },
    }).AsBool();

    /// <summary>
    /// Writes a state of the player on a lit map as the scripts read it.
    /// </summary>
    /// <param name="hidden">Whether the player's character is hidden.</param>
    /// <param name="tempParty">Whether a temporary party plays.</param>
    /// <param name="pictures">The pictures shown.</param>
    /// <returns>The state.</returns>
    private static RubyHash State(bool hidden, bool tempParty, params int[] pictures) => new()
    {
        { "map", 5 }, { "brightness", 255 }, { "fading_in", false }, { "tone", new RubyArray { 0, 0, 0, 0 } }, { "hidden", hidden },
        { "followers", true }, { "temp_party", tempParty }, { "music", RubyNil.Value }, { "bans", new RubyArray() }, { "route", false },
        { "pictures", new RubyArray(pictures.Select(number => (RubyValue)number)) },
    };

    /// <summary>
    /// Asks the guard for its plan.
    /// </summary>
    /// <param name="request">The request.</param>
    /// <returns>The plan.</returns>
    private RubyHash Plan(RubyHash request) => _topics.Value(FlowTopics.PlanTopic, request).AsHash();

    /// <summary>
    /// Writes a request for a plan as the scripts write it.
    /// </summary>
    /// <param name="cut">How the mod interrupted the flow.</param>
    /// <param name="now">The state now.</param>
    /// <param name="before">The state before, <see langword="null"/> for none.</param>
    /// <param name="owned">The pictures the event showed.</param>
    /// <param name="rest">The commands the event would still run.</param>
    /// <param name="whole">Whether every scene of the player's own goes.</param>
    /// <param name="elsewhere">Whether the player goes to another map.</param>
    /// <param name="watch">What a watched scene shows, <see langword="null"/> for none.</param>
    /// <param name="to">The map a move lands on, <see langword="null"/> when unknown.</param>
    /// <returns>The request.</returns>
    private static RubyHash Ask(string cut, RubyHash now, RubyHash? before, int[]? owned = null, RubyArray[]? rest = null, bool whole = false, bool elsewhere = false,
                                RubyHash? watch = null, int? to = null) => new()
    {
        { "cut", cut }, { "now", now }, { "before", before is null ? RubyNil.Value : before },
        { "owned", new RubyArray((owned ?? []).Select(number => (RubyValue)number)) }, { "rest", new RubyArray(rest ?? []) },
        { "whole", whole }, { "elsewhere", elsewhere }, { "to", to is { } map ? (RubyValue)map : RubyNil.Value }, { "watch", watch is null ? RubyNil.Value : watch },
    };

    /// <summary>
    /// Writes an event command as the scripts hand it: its code, no indent and its parameters.
    /// </summary>
    /// <param name="code">The command's code.</param>
    /// <param name="parameters">Its parameters, numbers or a script's text.</param>
    /// <returns>The command.</returns>
    private static RubyArray Command(int code, params RubyValue[] parameters) => [code, 0, new RubyArray(parameters)];

    /// <summary>
    /// Writes a tint as the scripts hand it.
    /// </summary>
    /// <param name="red">Its red.</param>
    /// <param name="green">Its green.</param>
    /// <param name="blue">Its blue.</param>
    /// <param name="gray">Its gray.</param>
    /// <returns>The tint.</returns>
    private static RubyArray Tone(int red, int green, int blue, int gray) => [red, green, blue, gray];

    /// <summary>
    /// Writes a piece of music playing as the scripts hand it.
    /// </summary>
    /// <param name="name">Its name.</param>
    /// <returns>The music at full volume and pitch.</returns>
    private static RubyArray Music(string name) => [name, 100, 100];

    /// <summary>
    /// Copies a state with some of its fields set otherwise.
    /// </summary>
    /// <param name="state">The state.</param>
    /// <param name="fields">The fields and their values.</param>
    /// <returns>The copy.</returns>
    private static RubyHash With(RubyHash state, params (string Name, RubyValue Value)[] fields)
    {
        var copy = new RubyHash();
        foreach (var pair in state)
        {
            copy[pair.Key] = pair.Value;
        }

        foreach ((string name, RubyValue value) in fields)
        {
            copy[name] = value;
        }

        return copy;
    }

    /// <summary>
    /// Reads a list of whole numbers.
    /// </summary>
    /// <param name="value">The list.</param>
    /// <returns>The numbers.</returns>
    private static int[] Numbers(RubyValue value) => [.. value.AsArray().Select(number => number.AsInt())];
}
