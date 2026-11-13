//----------------------------------------------------------------
//  directory.js
//
//  Changelog:
//      Paulinchen  2026-11-13: Told the world room each entering game's difficulty, squad settings and raid bosses, as it tells the mod settings
//      Paulinchen  2026-11-08: Kept the versions of the creator's copies of a world's required mods that the website has
//      Paulinchen  2026-11-06: Took the player's key from the X-MGQ-Player header only
//      Paulinchen  2026-11-05: Let every game the version gate passes into a Raid World and dropped the mod settings feature
//                            - Took the player's key and auth key from the headers only, never from the address
//                            - Listed the worlds without their mods unless told otherwise and dropped the limits of released games before 0.6.8
//      Paulinchen  2026-10-31: Told a world room the mod settings an edit changed, and who changed them, and named a world's settings to the world room that admits a game
//      Paulinchen  2026-10-23: Named the world's type to the world room that admits a game
//      Paulinchen  2026-10-22: Sent a released game to update at a world whose mod hashes or settings are longer than it holds
//                            - Took a world's mods up to 16000 characters and its mod hashes and settings up to 64000 each
//                            - Listed the worlds without their mods, mod hashes and settings for games that read them from the world's own route
//                            - Handed out one world by its id with everything the list names of it
//                            - Sent a released game to update at a world whose mods are longer than it holds
//      Paulinchen  2026-10-21: Let an admin's edit rename a world, feature or hide it, hand it to another creator, give it a new lock and set its game data, strict rule and mod hashes
//                            - Told the Raid World admin routes the admin's player id
//      Paulinchen  2026-10-14: Let every game give a Raid World a starting save
//      Paulinchen  2026-10-13: Kept a Classic world's raid bosses and told a world room after an edit that changed them
//                            - Kept a Raid World's squad settings and told a world room after an edit that changed them
//      Paulinchen  2026-10-12: Said the relay's update notice in the chat of every world with players online
//                            - Worked out the asking player's id before reading a world
//                            - Counted a new world against its address only after every refusal
//      Paulinchen  2026-10-10: Let a game that names the dev feature give a Raid World a starting save
//                            - Told a world room the name of a player of its world
//                            - Told a world room a Raid World's difficulty after an edit only when it changed
//      Paulinchen  2026-10-09: Kept whether a world turns its players' other mods off
//                            - Refused a world's mods past 300 characters
//                            - Told a world room whether a key is an admin's
//                            - Kept a Raid World's difficulty
//                            - Refused a Raid World with a starting save or a player's choice
//                            - Refused a world room's member question for a world whose starting save is still being uploaded
//      Paulinchen  2026-10-08: Told a world room whether a game is a player of its world
//                            - Kept a world's type and how a Raid World shares companions
//                            - Kept games that do not name Raid Worlds in X-MGQ-Features out of them
//                            - Kept the lines of a world's chat one after another
//                            - Answered an admin's line for a world deleted meanwhile with 404
//      Paulinchen  2026-10-07: Kept each world's chat
//                            - Took the auth key for a starting save from the X-MGQ-Auth header too
//                            - Answered a JSON body too long with 413 and an unknown sub-route with 404
//                            - Counted a world or a starting save against its address only once it passed every check
//                            - Kept at most 500 removed players per world
//                            - Read ids, hashes and texts through ids.js and answered through http.js
//      Paulinchen  2026-10-06: Took the player's key from the X-MGQ-Player header too
//                            - Limited making worlds, uploading starting saves and entering world rooms per address
//                            - Kept starting saves within a total budget and deleted worlds whose starting save did not come in time
//                            - Refused mod settings longer than 2000 characters and took mod names of up to 100 characters
//                            - Named why a player may not enter in a code of the refusal
//                            - Read JSON bodies of up to 32 KB
//                            - Kept up to 300 characters of the mods a world names
//                            - Let admins replace a world's mod settings too
//                            - Kept the hashes of a world's required mods outside the catalog and its mod settings
//      Paulinchen  2026-10-04: Left the mods, the game data and its rule out of a world's lock
//                            - Let a world's creator replace its game data
//                            - Listed the hidden worlds a player names by their ids
//                            - Let a world's creator or an admin change its seats, description and mods
//                            - Kept a world's description, mods, game data and whether only games with the same data may enter
//      Paulinchen  2026-10-02: Kept whether a world lets each new player choose where to start
//                            - Kept whether a world has no password and let admins make featured worlds
//                            - Listed when each player was last seen in a world
//      Paulinchen  2026-10-01: Named admins in the refusal of a delete and checked admin and banned ids as player ids
//      Paulinchen  2026-09-30: Listed every world for the relay's admins and let them delete any
//                            - Kept a world's starting save
//                            - Left hidden worlds out of the list for everyone but their players and named a world with its lock
//      Paulinchen  2026-09-29: Created
//
//----------------------------------------------------------------

// The world directory's rules, the same on every server: who sees, makes, enters, deletes or
// leaves out which world, and each world's chat as far as the relay sees it. The relay never
// learns a world's token or password: it keeps the token locked with the password, checks entering
// against a hash of a key only the token's holders can make, and gets starting saves encrypted.

import { badRequest, notFound, withJson } from "./http.js";
import { CONTROL_CHARACTERS, ID, cleanText, hexOf, isHash, isId } from "./ids.js";
import { MAX_CHAT_LENGTH, RATE_LIMITS, RateLimiter, VERSION, WORLD_SEATS } from "./relay.js";

/**
 * The limits the directory keeps.
 */
export const DIRECTORY_LIMITS = Object.freeze({
  maxNameLength: 32,
  maxDescriptionLength: 1000,
  // Far above any real list; games from 0.6.8 read a world's mods from its own route, not the list.
  maxModsLength: 16_000,
  maxModHashesLength: 64_000,
  maxModVersionsLength: 16_000,
  maxSettingsLength: 64_000,
  maxWorlds: 2000,
  maxWorldsPerCreator: 20,
  maxMembers: 200,
  maxBans: 500,
  maxListedIds: 50,
  // Games lock with 600 000 iterations, older released ones with 200 000.
  minIterations: 100_000,
  maxIterations: 5_000_000,
  maxLockHex: 512,
  maxStartBytes: 8 * 1024 * 1024,
  // All starting saves together, well below what the platform's storage takes.
  maxStartBytesTotal: 1024 * 1024 * 1024,
  // How long a world waits for its starting save before it is deleted.
  pendingMs: 10 * 60 * 1000,
  // A world's longest texts together, with room for JSON escapes.
  maxJsonLength: 256 * 1024,
  // Lines of a world's chat kept, the oldest forgotten first, and the longest line.
  maxChatLines: 200,
  maxChatLength: MAX_CHAT_LENGTH,
});

/**
 * The name an admin's line of a world's chat carries when the request names none.
 */
export const ADMIN_NAME = "Admin";

/**
 * The player id a line of the relay's own carries in a world's chat, which no player's id can be.
 */
export const RELAY_PLAYER = "relay";

/**
 * The codes a refusal names why with, which games tell their players apart.
 */
export const REFUSAL = Object.freeze({
  removed: "removed",
  members: "members",
  pending: "pending",
  rate: "rate",
  storage: "storage",
  raidStart: "raid_start",
});

/**
 * How far a world is with its starting save: it has none, its creator is still uploading it, or it is ready.
 */
export const START = Object.freeze({ none: "none", pending: "pending", ready: "ready" });

/**
 * A world's type: a Classic one, where each party plays its own story, or a Raid World, where the
 * whole world plays one. A world kept without a type is Classic.
 */
export const WORLD_TYPE = Object.freeze({ classic: "classic", raid: "raid" });

/**
 * How a Raid World shares companions: not at all, its story companions, or its story companions
 * and battle recruits. A world kept without it, and every Classic one, shares none.
 */
export const SHARING = Object.freeze({ off: "off", story: "story", all: "all" });

/**
 * The difficulties a Raid World may set for every player, the game's own values of variable 902:
 * VERY EASY (-2) up to PARADOX (4). A world kept without one leaves each player their own.
 */
export const DIFFICULTY = Object.freeze({ min: -2, max: 4 });

/**
 * The word that starts the text frame telling every game of a Raid World its new difficulty.
 */
export const DIFFICULTY_TEXT = "difficulty";

/**
 * The ranges of a Raid World's squad settings: its formation size, 0 for the game's own, and how
 * many characters fight in the frontline of regular fights and of raids.
 */
export const SQUAD = Object.freeze({ originalFormation: 0, minFormation: 4, maxFormation: 8, minFront: 1, maxFront: 4 });

/**
 * The squad settings a Raid World kept without any plays with: Luka stays, a formation of four and
 * one character in the frontline of regular fights and of raids.
 */
export const SQUAD_DEFAULTS = Object.freeze({ luka: false, formation: 4, front: 1, raidFront: 1 });

/**
 * The word that starts the text frame telling every game of a Raid World its new squad settings.
 */
export const SQUAD_TEXT = "squad";

/**
 * The word that starts the text frame telling every game of a Classic world whether it fights raid
 * bosses now.
 */
export const RAID_BOSSES_TEXT = "raid_bosses";

/**
 * The word that starts the text frame telling every game of a world whether it turns other mods
 * off now, and which mods it names.
 */
export const MODS_RULE_TEXT = "mods_rule";

/**
 * The word that starts the text frame telling a game of a world the world's mod settings: as it
 * enters, and every game of the world once an edit changed them.
 */
export const MOD_SETTINGS_TEXT = "mod_settings";

/**
 * Who changed a world's mod settings, as the frame names it; nobody in the frame a game hears as it
 * enters.
 */
export const SETTINGS_BY = Object.freeze({ creator: "creator", admin: "admin", entering: "" });

/**
 * Lowercase hexadecimal of any length.
 */
const HEX = /^(?:[0-9a-f]{2})+$/;

/**
 * What tells one game's data from another's, as the creator's game wrote it; the relay only keeps it.
 */
const GAME_DATA = /^[0-9a-z:.]{1,160}$/;

/**
 * The hashes of a world's required mods the website does not have, as the creator's game wrote
 * them: "name=hash" pairs separated by semicolons.
 */
const MOD_HASHES = /^(?:[^=;\u0000-\u001f]{1,100}=[0-9a-f]{64})(?:;[^=;\u0000-\u001f]{1,100}=[0-9a-f]{64})*$/;

/**
 * The versions of the creator's copies of a world's required mods that the website has, as the
 * creator's game wrote them: "name=version" pairs separated by semicolons.
 */
const MOD_VERSIONS = /^(?:[^=;\u0000-\u001f]{1,100}=[0-9A-Za-z.+_-]{1,40})(?:;[^=;\u0000-\u001f]{1,100}=[0-9A-Za-z.+_-]{1,40})*$/;

/**
 * Hashes a text with SHA-256.
 *
 * @param {string} text The text.
 * @returns {Promise<string>} The hash as 64 lowercase hexadecimal characters.
 */
export async function sha256Hex(text) {
  return hexOf(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text)));
}

/**
 * Turns a player's key into the id everyone sees, which does not give the key away.
 *
 * @param {string} key The player's key.
 * @returns {Promise<string>} The player's id, 32 lowercase hexadecimal characters.
 */
export async function playerIdOf(key) {
  return (await sha256Hex(`mgqmp player ${key}`)).slice(0, 32);
}

/**
 * Reads the relay's admins from its settings: player ids, separated by commas or white space.
 *
 * @param {unknown} text The setting, undefined when it is not set.
 * @returns {string[]} The admins' player ids, empty for none; anything else in the setting is left out.
 */
export function parseAdmins(text) {
  return typeof text === "string" ? text.toLowerCase().split(/[\s,]+/).filter((id) => ID.test(id)) : [];
}

/**
 * Tidies a name someone chose: on one line, without control characters, trimmed and not too long.
 *
 * @param {unknown} name The name.
 * @param {typeof DIRECTORY_LIMITS} [limits] The limits.
 * @returns {string | null} The name, or null when nothing is left of it.
 */
export function cleanName(name, limits = DIRECTORY_LIMITS) {
  const cleaned = cleanText(name, limits.maxNameLength);
  return cleaned.length > 0 ? cleaned : null;
}

/**
 * @typedef {object} DirectoryStore Where the directory keeps its worlds, one entry each, and their starting saves.
 * @property {(id: string) => Promise<object | undefined>} get Reads a world's entry.
 * @property {(entry: object) => Promise<void>} put Writes a world's entry.
 * @property {(id: string) => Promise<void>} remove Deletes a world's entry, its starting save and its chat.
 * @property {() => Promise<object[]>} all Reads every world's entry.
 * @property {(id: string, bytes: Uint8Array) => Promise<void>} putStart Writes a world's starting save.
 * @property {(id: string) => Promise<Uint8Array | ReadableStream<Uint8Array> | undefined>} getStart Reads a world's starting save, or hands it out as a stream.
 * @property {(id: string, lines: object[]) => Promise<void>} putChat Writes a world's chat, every line kept.
 * @property {(id: string) => Promise<object[] | undefined>} getChat Reads a world's chat, undefined before its first line.
 */

/**
 * The world directory, over a store of world entries.
 */
export class Directory {
  /**
   * Creates the directory.
   *
   * @param {DirectoryStore} store Where the worlds and their starting saves are kept.
   * @param {{clock?: () => number, limits?: typeof DIRECTORY_LIMITS, admins?: string[], rates?: typeof RATE_LIMITS}} [options] The clock, limits and rate limits, which tests change, and the player ids of the relay's admins.
   */
  constructor(store, { clock = Date.now, limits = DIRECTORY_LIMITS, admins = [], rates = RATE_LIMITS } = {}) {
    this.store = store;
    this.clock = clock;
    this.limits = limits;
    this.admins = new Set(admins);
    this.rates = {
      creates: new RateLimiter(rates.creates, clock),
      starts: new RateLimiter(rates.starts, clock),
      joins: new RateLimiter(rates.joins, clock),
    };
    this.saying = Promise.resolve();
  }

  /**
   * Lists the worlds a player sees: every public world, the hidden ones the player joined or
   * names by their ids, which their creators hand out, or every world for an admin.
   *
   * @param {unknown} [key] The asking player's key; without one, only the public worlds and the named ones.
   * @param {unknown} [ids] The ids of hidden worlds to list too, separated by commas.
   * @param {boolean} [withMods] Whether each world comes with its mods, mod hashes and settings, as the website and the World Admin tool read them; else with how many mods it names, as games read it.
   * @returns {Promise<{status: number, body: object}>} The worlds, and whether the player is an admin.
   */
  async list(key, ids, withMods = true) {
    const named = new Set(typeof ids === "string" ? ids.split(",").filter((id) => ID.test(id)).slice(0, this.limits.maxListedIds) : []);
    const player = isId(key) ? await playerIdOf(key) : null;
    const admin = this.admins.has(player);
    const listed = (await this.entries()).filter((entry) => admin || !entry.hidden || (player && entry.members[player]) || named.has(entry.id));
    return { status: 200, body: { worlds: listed.map((entry) => (withMods ? publicView(entry) : listedView(entry))), admin } };
  }

  /**
   * Hands out one world with everything the list names of it, its mods, mod hashes and settings
   * included. Naming its id is enough, as it is for a hidden world in the list.
   *
   * @param {string} id The world.
   * @param {unknown} [key] The asking player's key, which tells whether the player is an admin.
   * @returns {Promise<{status: number, body: object}>} The world and whether the player is an admin, or 404.
   */
  async world(id, key) {
    const { entry, player, refusal } = await this.worldAndPlayer(id, key);
    return refusal ?? { status: 200, body: { world: publicView(entry), admin: this.admins.has(player) } };
  }

  /**
   * Hands out a world's locked token, which only its password opens, with what a player who
   * found it by its id alone needs to enter it.
   *
   * @param {string} id The world.
   * @returns {Promise<{status: number, body: object}>} The lock with the world's name, seats, starting save state, whether new players choose where to start, or why there is none.
   */
  async lock(id) {
    const entry = await this.load(id);
    return entry ? { status: 200, body: { ...entry.lock, name: entry.name, seats: entry.seats, start: entry.start ?? START.none, choose: entry.choose === true } } : noWorld();
  }

  /**
   * Makes a world.
   *
   * @param {object} request The world: id, name, seats, the creator's player key and name, the hash of the auth key, the lock, whether a starting save follows, whether it is hidden from the list, whether each new player chooses where to start, whether it has no password, whether it is featured, its description, the mods it needs, the creator's game data, whether only games with the same data may enter, the hashes of its required mods the website does not have, the versions of those it has, its mod settings, its type, how a Raid World shares companions, its difficulty, its squad settings, whether a Classic world fights raid bosses and whether it turns other mods off.
   * @param {string | null} [address] The asking game's address, whose worlds a rate limit counts; null for none.
   * @returns {Promise<{status: number, body: object}>} The world's id, or why it was refused.
   */
  async create(request, address = null) {
    const refusal = this.checkNewWorld(request);

    if (refusal) {
      return badRequest(refusal);
    }

    if (request.type === WORLD_TYPE.raid && request.choose === true) {
      return { status: 400, body: { error: "a Raid World takes no player's choice: every new player starts from the beginning or from its starting save", code: REFUSAL.raidStart } };
    }

    // Worked out before the worlds are read, since the digest lets another create in on Node.
    const creator = await playerIdOf(request.player);

    if (await this.load(request.id)) {
      return { status: 409, body: { error: "a world with this id exists" } };
    }

    const admin = this.admins.has(creator);
    const worlds = await this.entries();

    if (request.featured === true && !admin) {
      return { status: 403, body: { error: "only the relay's admins may make featured worlds" } };
    }

    if (worlds.length >= this.limits.maxWorlds) {
      return { status: 503, body: { error: "the directory is full" } };
    }

    if (!admin && worlds.filter((entry) => entry.creator.id === creator).length >= this.limits.maxWorldsPerCreator) {
      return { status: 429, body: { error: `a player may make at most ${this.limits.maxWorldsPerCreator} worlds` } };
    }

    // Counted only after every refusal, so a request the relay refuses anyway costs its address no turn.
    if (!this.rates.creates.take(address)) {
      return tooMany();
    }

    const now = this.clock();
    const creatorName = cleanName(request.playerName, this.limits);
    const raid = request.type === WORLD_TYPE.raid;

    await this.store.put({
      id: request.id,
      name: cleanName(request.name, this.limits),
      seats: request.seats,
      creator: { id: creator, name: creatorName },
      authHash: request.authHash,
      lock: { salt: request.lock.salt, iterations: request.lock.iterations, box: request.lock.box },
      start: request.start === true ? START.pending : START.none,
      hidden: request.hidden === true,
      choose: request.choose === true,
      open: request.open === true,
      featured: request.featured === true,
      description: cleanText(request.description, this.limits.maxDescriptionLength),
      mods: cleanMods(request.mods),
      data: request.data ?? "",
      strict: request.strict === true,
      modHashes: request.modHashes ?? "",
      modVersions: request.modVersions ?? "",
      settings: cleanSettings(request.settings),
      type: raid ? WORLD_TYPE.raid : WORLD_TYPE.classic,
      share: raid ? (request.share ?? SHARING.off) : SHARING.off,
      ...(raid && request.difficulty !== undefined ? { difficulty: request.difficulty } : {}),
      ...(raid && request.squad !== undefined ? { squad: cleanSquad(request.squad) } : {}),
      ...(!raid && request.raidBosses === true ? { raidBosses: true } : {}),
      otherModsOff: request.otherModsOff ?? raid,
      created: now,
      active: now,
      members: { [creator]: { name: creatorName, seen: now } },
      online: [],
      bans: [],
    });

    return { status: 201, body: { id: request.id } };
  }

  /**
   * Deletes a world for everyone, if the creator or an admin asks.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @returns {Promise<{status: number, body: object, close?: boolean}>} The answer, and whether the world room must close.
   */
  async remove(id, key) {
    const { entry, refusal } = await this.asCreatorOrAdmin(id, key);

    if (refusal) {
      return refusal;
    }

    await this.store.remove(entry.id);
    return { status: 200, body: { deleted: entry.id }, close: true };
  }

  /**
   * Changes what of a world may change after it was made, if the creator or an admin asks: its
   * seats, its description, the mods it needs, its mod settings, a Raid World's difficulty and
   * squad settings, whether a Classic world fights raid bosses and whether it turns other mods off.
   * Games already in the world stay when the seats become fewer.
   * Its game data and its mods' hashes and versions only the creator or an admin replaces. Only an admin
   * renames it, features or hides it, hands it to another of its players, gives it a new lock and
   * sets its strict rule; for anyone else these fields stay as they are, as they always did.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @param {any} changes Whichever of `seats`, `description`, `mods`, `data`, `modHashes`, `modVersions`, `settings`, `difficulty`, `squad`, `raidBosses` and `otherModsOff` change, and for an admin `name`, `featured`, `hidden`, `strict`, `creator` (a player's id), `lock` and `open`.
   * @returns {Promise<{status: number, body: object, difficulty?: number, squad?: {luka: boolean, formation: number, front: number, raidFront: number}, raidBosses?: boolean, modsRule?: {off: boolean, mods: string}, modSettings?: {by: string, settings: string}}>} The answer, the difficulty, the squad settings and whether it fights raid bosses, which every game in the world room must be told when they changed, whether the world turns other mods off with its mods, which every game must be told when either changed, and its mod settings with who changed them, which every game must be told when they changed.
   */
  async edit(id, key, changes) {
    const { entry, player, refusal } = await this.asCreatorOrAdmin(id, key);

    if (refusal) {
      return refusal;
    }

    const { seats, description, mods, data, modHashes, modVersions, settings, difficulty, squad, raidBosses, otherModsOff } = changes ?? {};
    const admin = this.admins.has(player);
    const settled = admin ? this.adminChanges(entry, changes ?? {}) : { changes: {} };

    if (settled.refusal) {
      return settled.refusal;
    }

    if (data !== undefined && (typeof data !== "string" || !GAME_DATA.test(data))) {
      return badRequest("the game data must be 1 to 160 lowercase letters, digits, colons and dots");
    }

    if (modHashes !== undefined && !this.modHashesOk(modHashes)) {
      return badRequest("the mod hashes must be name=hash pairs separated by semicolons");
    }

    if (modVersions !== undefined && !this.modVersionsOk(modVersions)) {
      return badRequest("the mod versions must be name=version pairs separated by semicolons");
    }

    if (settings !== undefined && !this.settingsOk(settings)) {
      return badRequest(`the mod settings must be a text of at most ${this.limits.maxSettingsLength} characters`);
    }

    if ((data !== undefined || modHashes !== undefined || modVersions !== undefined) && player !== entry.creator.id && !admin) {
      return { status: 403, body: { error: "only the world's creator or an admin may replace its game data, mod hashes and mod versions" } };
    }

    if (seats !== undefined && (!Number.isInteger(seats) || seats < WORLD_SEATS.min || seats > WORLD_SEATS.max)) {
      return badRequest(`the seats must be ${WORLD_SEATS.min} to ${WORLD_SEATS.max}`);
    }

    if ((description !== undefined && typeof description !== "string") || (mods !== undefined && typeof mods !== "string")) {
      return badRequest("the description and the mods must be texts");
    }

    if (mods !== undefined && !this.modsOk(mods)) {
      return badRequest(`the mods must be a text of at most ${this.limits.maxModsLength} characters`);
    }

    if (otherModsOff !== undefined && typeof otherModsOff !== "boolean") {
      return badRequest("otherModsOff must be true or false");
    }

    if (difficulty !== undefined && entry.type !== WORLD_TYPE.raid) {
      return badRequest("only a Raid World sets a difficulty");
    }

    if (difficulty !== undefined && !difficultyOk(difficulty)) {
      return badRequest(`the difficulty must be a whole number from ${DIFFICULTY.min} to ${DIFFICULTY.max}`);
    }

    if (squad !== undefined && entry.type !== WORLD_TYPE.raid) {
      return badRequest("only a Raid World sets squad settings");
    }

    if (squad !== undefined && !squadOk(squad)) {
      return badRequest(SQUAD_REFUSAL);
    }

    if (raidBosses !== undefined && typeof raidBosses !== "boolean") {
      return badRequest("raidBosses must be true or false");
    }

    if (raidBosses !== undefined && entry.type === WORLD_TYPE.raid) {
      return badRequest("only a Classic world sets raid bosses");
    }

    const rule = { off: otherModsOffOf(entry), mods: entry.mods ?? "" };
    const settingsBefore = entry.settings ?? "";
    const settingsBy = admin && player !== entry.creator.id ? SETTINGS_BY.admin : SETTINGS_BY.creator;
    const difficultyChanged = difficulty !== undefined && difficulty !== entry.difficulty;
    const newSquad = squad !== undefined ? cleanSquad(squad) : undefined;
    const squadChanged = newSquad !== undefined && !sameSquad(newSquad, entry.squad ?? SQUAD_DEFAULTS);
    const raidBossesChanged = raidBosses !== undefined && raidBosses !== (entry.raidBosses === true);

    if (seats !== undefined) entry.seats = seats;
    if (description !== undefined) entry.description = cleanText(description, this.limits.maxDescriptionLength);
    if (mods !== undefined) entry.mods = cleanMods(mods);
    if (data !== undefined) entry.data = data;
    if (modHashes !== undefined) entry.modHashes = modHashes;
    if (modVersions !== undefined) entry.modVersions = modVersions;
    if (settings !== undefined) entry.settings = cleanSettings(settings);
    if (difficulty !== undefined) entry.difficulty = difficulty;
    if (newSquad !== undefined) entry.squad = newSquad;
    if (raidBosses !== undefined) entry.raidBosses = raidBosses;
    if (otherModsOff !== undefined) entry.otherModsOff = otherModsOff;
    Object.assign(entry, settled.changes);

    const modsRule = { off: otherModsOffOf(entry), mods: entry.mods ?? "" };
    const ruleChanged = modsRule.off !== rule.off || modsRule.mods !== rule.mods;
    const settingsChanged = (entry.settings ?? "") !== settingsBefore;

    await this.store.put(entry);
    return { status: 200, body: { edited: entry.id }, ...(difficultyChanged ? { difficulty } : {}), ...(squadChanged ? { squad: newSquad } : {}), ...(raidBossesChanged ? { raidBosses } : {}), ...(ruleChanged ? { modsRule } : {}), ...(settingsChanged ? { modSettings: { by: settingsBy, settings: entry.settings } } : {}) };
  }

  /**
   * Checks the fields of an edit only an admin changes and makes what they change of the world.
   *
   * @param {object} entry The world's entry.
   * @param {any} changes The edit, see edit.
   * @returns {{changes: object, refusal?: undefined} | {refusal: {status: number, body: object}}} The fields to set on the entry, or why the edit is refused.
   */
  adminChanges(entry, changes) {
    const { name, featured, hidden, strict, creator, lock, open } = changes;
    const flags = { featured, hidden, strict, open };
    const set = {};

    if (name !== undefined && !cleanName(name, this.limits)) {
      return { refusal: badRequest("the world needs a name") };
    }

    for (const [field, value] of Object.entries(flags)) {
      if (value !== undefined && typeof value !== "boolean") {
        return { refusal: badRequest(`${field} must be true or false`) };
      }
    }

    // The games enter an open world with the empty password, so its lock must open with it.
    if (open !== undefined && lock === undefined) {
      return { refusal: badRequest("open changes only together with a new lock") };
    }

    if (lock !== undefined && this.lockError(lock)) {
      return { refusal: badRequest(this.lockError(lock)) };
    }

    if (creator !== undefined && (!isId(creator) || !entry.members[creator] || entry.bans.includes(creator))) {
      return { refusal: badRequest("the new creator must be the id of a player of the world whom the creator did not remove") };
    }

    if (name !== undefined) set.name = cleanName(name, this.limits);
    if (lock !== undefined) set.lock = { salt: lock.salt, iterations: lock.iterations, box: lock.box };
    if (creator !== undefined) set.creator = { id: creator, name: entry.members[creator].name };

    for (const [field, value] of Object.entries(flags)) {
      if (value !== undefined) set[field] = value;
    }

    return { changes: set };
  }

  /**
   * Removes a player from a world and keeps them out, if the creator asks.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @param {unknown} target The id of the player to remove.
   * @returns {Promise<{status: number, body: object, kick?: string}>} The answer, and the player whose connection must close.
   */
  async ban(id, key, target) {
    const { entry, refusal } = await this.asCreator(id, key);

    if (refusal) {
      return refusal;
    }

    if (!isId(target) || target === entry.creator.id) {
      return badRequest("the player to remove must be another player's id");
    }

    if (!entry.bans.includes(target)) {
      if (entry.bans.length >= this.limits.maxBans) {
        return { status: 429, body: { error: `a world may keep at most ${this.limits.maxBans} removed players` } };
      }

      entry.bans.push(target);
    }

    delete entry.members[target];
    entry.online = entry.online.filter((player) => player !== target);

    await this.store.put(entry);
    return { status: 200, body: { removed: target }, kick: target };
  }

  /**
   * Decides whether a game may take a seat in a world room.
   *
   * @param {string} id The world.
   * @param {unknown} key The player's key.
   * @param {unknown} auth The auth key the player's game made from the world's token.
   * @param {string | null} [address] The game's address, whose entering a rate limit counts; null for none.
   * @returns {Promise<{status: number, body: object, seats?: number, player?: string, type?: string, settings?: string, told?: string[]}>} The world's seats, the player's id, the world's type, its mod settings and the frames of its settings an entering game is told, see enteringTexts; or why not.
   */
  async admit(id, key, auth, address = null) {
    if (!this.rates.joins.take(address)) {
      return tooMany();
    }

    const { entry, player, refusal } = await this.asPlayer(id, key, auth);

    if (refusal) {
      return refusal;
    }

    if (entry.start === START.pending) {
      return { status: 409, body: { error: "the world's starting save is still being uploaded", code: REFUSAL.pending } };
    }

    return { status: 200, body: { seats: entry.seats, player }, seats: entry.seats, player, type: entry.type ?? WORLD_TYPE.classic, settings: entry.settings ?? "", told: enteringTexts(entry) };
  }

  /**
   * Tells whether a game holds a world's token and was not removed from it, for the routes a world
   * room answers itself, such as a Raid World's story; unlike admit, no rate limit counts it.
   *
   * A world still waiting for its starting save is refused as admit refuses it, since a
   * sweep of a stale world removes only its entry and would leave a story or boss pool behind.
   *
   * @param {string} id The world.
   * @param {unknown} key The player's key.
   * @param {unknown} auth The auth key the player's game made from the world's token.
   * @returns {Promise<{status: number, body: object, player?: string, name?: string | null, type?: string, authHash?: string}>} The player's id and name (null before the player first entered the world), the world's type and the hash of its auth key, which the world room keeps to check later requests itself; or why not.
   */
  async member(id, key, auth) {
    const { entry, player, refusal } = await this.asPlayer(id, key, auth);

    if (refusal) {
      return refusal;
    }

    if (entry.start === START.pending) {
      return { status: 409, body: { error: "the world's starting save is still being uploaded", code: REFUSAL.pending } };
    }

    const type = entry.type ?? WORLD_TYPE.classic;
    const name = entry.members[player]?.name ?? null;
    return { status: 200, body: { player, type }, player, name, type, authHash: entry.authHash };
  }

  /**
   * Tells whether a key is one of the relay's admins', for the admin routes a world room answers
   * itself, such as a Raid World's boss pools.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @returns {Promise<{status: number, body: object, type?: string, player?: string}>} The world's type and the admin's player id, or 404 for no world and 403 for anyone but an admin.
   */
  async raidAdmin(id, key) {
    const { entry, player, refusal } = await this.worldAndPlayer(id, key);

    if (refusal) {
      return refusal;
    }

    if (!this.admins.has(player)) {
      return { status: 403, body: { error: "only the relay's admins may do this" } };
    }

    const type = entry.type ?? WORLD_TYPE.classic;
    return { status: 200, body: { type }, type, player };
  }

  /**
   * Keeps a world's starting save, which its creator uploads once, right after making the world.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @param {Uint8Array | null} bytes The starting save, encrypted by the creator's game; null when it was too large to read.
   * @param {string | null} [address] The asking game's address, whose uploads a rate limit counts; null for none.
   * @returns {Promise<{status: number, body: object}>} The answer.
   */
  async putStart(id, key, bytes, address = null) {
    const { entry, refusal } = await this.asCreator(id, key);

    if (refusal) {
      return refusal;
    }

    if (entry.start !== START.pending) {
      return { status: 409, body: { error: "the world takes no starting save" } };
    }

    if (!bytes || bytes.length === 0 || bytes.length > this.limits.maxStartBytes) {
      return { status: 413, body: { error: `the starting save must be 1 to ${this.limits.maxStartBytes} bytes` } };
    }

    // Counted only now, so an upload the relay refuses anyway costs its address no turn.
    if (!this.rates.starts.take(address)) {
      return tooMany();
    }

    // A save kept without its size counts as nothing.
    const used = (await this.entries()).reduce((total, world) => total + (world.startBytes ?? 0), 0);

    if (used + bytes.length > this.limits.maxStartBytesTotal) {
      return { status: 507, body: { error: "the relay has no room for more starting saves", code: REFUSAL.storage } };
    }

    await this.store.putStart(entry.id, bytes);
    entry.start = START.ready;
    entry.startBytes = bytes.length;
    await this.store.put(entry);
    return { status: 200, body: { bytes: bytes.length } };
  }

  /**
   * Hands a world's starting save to one of its players.
   *
   * @param {string} id The world.
   * @param {unknown} key The player's key.
   * @param {unknown} auth The auth key the player's game made from the world's token.
   * @returns {Promise<{status: number, body: object, bytes?: Uint8Array | ReadableStream<Uint8Array>}>} The starting save, or why not.
   */
  async getStart(id, key, auth) {
    const { entry, refusal } = await this.asPlayer(id, key, auth);

    if (refusal) {
      return refusal;
    }

    const bytes = entry.start === START.ready ? await this.store.getStart(entry.id) : undefined;
    return bytes ? { status: 200, body: {}, bytes } : { status: 404, body: { error: "the world has no starting save" } };
  }

  /**
   * Notes who is in a world's room now, as the room reports after every change, and when those
   * who left were last seen.
   *
   * @param {string} id The world.
   * @param {{player: string, name: string}[]} online The players in the room.
   * @returns {Promise<{status: number, body: object}>} The answer.
   */
  async presence(id, online) {
    const entry = await this.load(id);

    if (!entry) {
      return noWorld();
    }

    const now = this.clock();

    for (const player of entry.online) {
      if (entry.members[player]) {
        entry.members[player].seen = now;
      }
    }

    entry.online = [];

    for (const { player, name } of online) {
      if (entry.bans.includes(player) || entry.online.includes(player)) {
        continue;
      }

      entry.members[player] = { name: cleanName(name, this.limits) ?? entry.members[player]?.name ?? "?", seen: now };
      entry.online.push(player);
    }

    if (online.length > 0) {
      entry.active = now;
    }

    await this.store.put(entry);
    return { status: 200, body: { online: entry.online.length } };
  }

  /**
   * Keeps a line of a world's chat: one a game in the world room mirrored, or one an admin said.
   *
   * @param {string} id The world.
   * @param {{player: string, name: string}} who The sender's player id and name.
   * @param {unknown} text The line.
   * @param {boolean} [admin] Whether an admin said it from outside the game.
   * @returns {Promise<object | null>} The line as kept, with its number; null for a world the directory lacks or an empty line.
   */
  say(id, who, text, admin = false) {
    // Each line reads and rewrites the whole chat, so lines said at once wait for each other.
    const kept = this.saying.then(() => this.keepLine(id, who, text, admin));
    this.saying = kept.catch(() => {});
    return kept;
  }

  /**
   * Keeps a line of a world's chat, once the lines said before it are kept.
   *
   * @param {string} id The world.
   * @param {{player: string, name: string}} who The sender's player id and name.
   * @param {unknown} text The line.
   * @param {boolean} admin Whether an admin said it from outside the game.
   * @returns {Promise<object | null>} The line as kept, with its number; null for a world the directory lacks or an empty line.
   */
  async keepLine(id, who, text, admin) {
    const entry = await this.load(id);
    const line = cleanText(text, this.limits.maxChatLength);

    if (!entry || line.length === 0) {
      return null;
    }

    const lines = (await this.store.getChat(entry.id)) ?? [];
    const kept = { n: (lines.at(-1)?.n ?? 0) + 1, at: this.clock(), player: who.player, name: cleanName(who.name, this.limits) ?? "?", text: line, admin };

    lines.push(kept);
    await this.store.putChat(entry.id, lines.slice(-this.limits.maxChatLines));
    return kept;
  }

  /**
   * Hands out a world's chat as the relay saw it, to its creator or an admin.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @param {unknown} [after] The number of the last line the asker has; only later ones are handed out.
   * @returns {Promise<{status: number, body: object}>} The lines, oldest first, each with `n`, `at`, `player`, `name`, `text` and `admin`.
   */
  async chat(id, key, after) {
    const { entry, refusal } = await this.asCreatorOrAdmin(id, key);

    if (refusal) {
      return refusal;
    }

    const known = Number.isInteger(Number(after)) ? Number(after) : 0;
    const lines = ((await this.store.getChat(entry.id)) ?? []).filter((line) => line.n > known);
    return { status: 200, body: { lines } };
  }

  /**
   * Says a line in a world's chat as an admin, which every game in the world room is told.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @param {unknown} text The line.
   * @param {unknown} [name] The name the line carries, ADMIN_NAME when left out.
   * @returns {Promise<{status: number, body: object, say?: {name: string, text: string}}>} The line as kept, and what the world room must tell every game.
   */
  async sayAsAdmin(id, key, text, name) {
    const { entry, player, refusal } = await this.worldAndPlayer(id, key);

    if (refusal) {
      return refusal;
    }

    if (!this.admins.has(player)) {
      return { status: 403, body: { error: "only an admin says something in a world's chat from outside the game" } };
    }

    if (typeof text !== "string" || cleanText(text, this.limits.maxChatLength).length === 0) {
      return badRequest(`the line must be a text of 1 to ${this.limits.maxChatLength} characters`);
    }

    const line = await this.say(entry.id, { player, name: cleanName(name, this.limits) ?? ADMIN_NAME }, text, true);

    // The world may have been deleted while the line waited for the ones before it.
    if (!line) {
      return noWorld();
    }

    return { status: 200, body: { line }, say: { name: line.name, text: line.text } };
  }

  /**
   * Says a line of the relay's own, such as the update notice, in the chat of every world with
   * players online, as an admin's line.
   *
   * @param {string} name The name the line carries.
   * @param {string} text The line.
   * @returns {Promise<{id: string, name: string, text: string}[]>} The lines as kept, with the world each world room must tell.
   */
  async announce(name, text) {
    const said = [];

    for (const entry of await this.entries()) {
      if (entry.online.length === 0) {
        continue;
      }

      const line = await this.say(entry.id, { player: RELAY_PLAYER, name }, text, true);

      if (line) {
        said.push({ id: entry.id, name: line.name, text: line.text });
      }
    }

    return said;
  }

  /**
   * Reads a world's entry, deleting a world whose starting save did not come in time.
   *
   * @param {unknown} id The world.
   * @returns {Promise<object | undefined>} The entry, undefined when there is none.
   */
  async load(id) {
    const entry = isId(id) ? await this.store.get(id) : undefined;

    if (entry && this.stale(entry)) {
      await this.store.remove(entry.id);
      return undefined;
    }

    return entry;
  }

  /**
   * Reads every world's entry, deleting the worlds whose starting save did not come in time.
   *
   * @returns {Promise<object[]>} The entries.
   */
  async entries() {
    const kept = [];

    for (const entry of await this.store.all()) {
      if (this.stale(entry)) {
        await this.store.remove(entry.id);
      } else {
        kept.push(entry);
      }
    }

    return kept;
  }

  /**
   * Tells whether a world still waits for its starting save past the time it has, which happens
   * when its creator's game stopped between making it and uploading the save.
   *
   * @param {object} entry The world's entry.
   * @returns {boolean} Whether it does.
   */
  stale(entry) {
    return entry.start === START.pending && this.clock() - entry.created >= this.limits.pendingMs;
  }

  /**
   * Finds a world for a player who holds its token and was not removed from it.
   *
   * @param {string} id The world.
   * @param {unknown} key The player's key.
   * @param {unknown} auth The auth key the player's game made from the world's token.
   * @returns {Promise<{entry?: object, player?: string, refusal?: {status: number, body: object}}>} The world and the player's id, or why the player may not.
   */
  async asPlayer(id, key, auth) {
    const entry = await this.load(id);

    if (!entry) {
      return { refusal: noWorld() };
    }

    if (!isId(key) || !isHash(auth)) {
      return { refusal: badRequest("a player key and an auth key are needed") };
    }

    if ((await sha256Hex(auth)) !== entry.authHash) {
      return { refusal: { status: 401, body: { error: "the world's token does not match" } } };
    }

    const player = await playerIdOf(key);

    if (entry.bans.includes(player)) {
      return { refusal: { status: 403, body: { error: "the creator removed this player from the world", code: REFUSAL.removed } } };
    }

    if (!entry.members[player] && Object.keys(entry.members).length >= this.limits.maxMembers) {
      return { refusal: { status: 403, body: { error: "the world has as many players as it may", code: REFUSAL.members } } };
    }

    return { entry, player };
  }

  /**
   * Finds a world for its creator.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @returns {Promise<{entry?: object, player?: string, refusal?: {status: number, body: object}}>} The world and the creator's id, or why the player may not act on it.
   */
  async asCreator(id, key) {
    const { entry, player, refusal } = await this.worldAndPlayer(id, key);

    if (refusal) {
      return { refusal };
    }

    if (player !== entry.creator.id) {
      return { refusal: { status: 403, body: { error: "only the world's creator may do this" } } };
    }

    return { entry, player };
  }

  /**
   * Finds a world for its creator or one of the relay's admins.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @returns {Promise<{entry?: object, player?: string, refusal?: {status: number, body: object}}>} The world and the asking player's id, or why the player may not act on it.
   */
  async asCreatorOrAdmin(id, key) {
    const { entry, player, refusal } = await this.worldAndPlayer(id, key);

    if (refusal) {
      return { refusal };
    }

    if (player !== entry.creator.id && !this.admins.has(player)) {
      return { refusal: { status: 403, body: { error: "only the world's creator or an admin may do this" } } };
    }

    return { entry, player };
  }

  /**
   * Finds a world and the id of the player asking about it.
   *
   * @param {string} id The world.
   * @param {unknown} key The asking player's key.
   * @returns {Promise<{entry?: object, player?: string | null, refusal?: {status: number, body: object}}>} The world and the player's id, null for a key that is no player key, or why there is no world.
   */
  async worldAndPlayer(id, key) {
    // The digest lets other requests in on Node, so it comes before the world is read and changed.
    const player = isId(key) ? await playerIdOf(key) : null;
    const entry = await this.load(id);

    if (!entry) {
      return { refusal: noWorld() };
    }

    return { entry, player };
  }

  /**
   * Checks a new world's fields.
   *
   * @param {any} request The new world.
   * @returns {string | null} What is wrong with it, or null.
   */
  checkNewWorld(request) {
    if (!request || typeof request !== "object") return "the world must be a JSON object";
    if (!isId(request.id)) return "the id must be 32 lowercase hexadecimal characters";
    if (!cleanName(request.name, this.limits)) return "the world needs a name";
    if (!Number.isInteger(request.seats) || request.seats < WORLD_SEATS.min || request.seats > WORLD_SEATS.max) return `the seats must be ${WORLD_SEATS.min} to ${WORLD_SEATS.max}`;
    if (!isId(request.player)) return "the creator's player key is missing";
    if (!cleanName(request.playerName, this.limits)) return "the creator needs a name";
    if (!isHash(request.authHash)) return "the auth hash must be 64 lowercase hexadecimal characters";
    if (this.lockError(request.lock)) return this.lockError(request.lock);
    if (request.start !== undefined && typeof request.start !== "boolean") return "start must be true or false";
    if (request.hidden !== undefined && typeof request.hidden !== "boolean") return "hidden must be true or false";
    if (request.choose !== undefined && typeof request.choose !== "boolean") return "choose must be true or false";
    if (request.open !== undefined && typeof request.open !== "boolean") return "open must be true or false";
    if (request.featured !== undefined && typeof request.featured !== "boolean") return "featured must be true or false";
    if (request.description !== undefined && typeof request.description !== "string") return "the description must be a text";
    if (request.mods !== undefined && !this.modsOk(request.mods)) return `the mods must be a text of at most ${this.limits.maxModsLength} characters`;
    if (request.data !== undefined && (typeof request.data !== "string" || !GAME_DATA.test(request.data))) return "the game data must be 1 to 160 lowercase letters, digits, colons and dots";
    if (request.strict !== undefined && typeof request.strict !== "boolean") return "strict must be true or false";
    if (request.modHashes !== undefined && !this.modHashesOk(request.modHashes)) return "the mod hashes must be name=hash pairs separated by semicolons";
    if (request.modVersions !== undefined && !this.modVersionsOk(request.modVersions)) return "the mod versions must be name=version pairs separated by semicolons";
    if (request.settings !== undefined && !this.settingsOk(request.settings)) return `the mod settings must be a text of at most ${this.limits.maxSettingsLength} characters`;
    if (request.type !== undefined && !Object.values(WORLD_TYPE).includes(request.type)) return `the type must be ${Object.values(WORLD_TYPE).join(" or ")}`;
    if (request.share !== undefined && !Object.values(SHARING).includes(request.share)) return `the companion sharing must be ${Object.values(SHARING).join(", ")}`;
    if (request.difficulty !== undefined && !difficultyOk(request.difficulty)) return `the difficulty must be a whole number from ${DIFFICULTY.min} to ${DIFFICULTY.max}`;
    if (request.squad !== undefined && !squadOk(request.squad)) return SQUAD_REFUSAL;
    if (request.raidBosses !== undefined && typeof request.raidBosses !== "boolean") return "raidBosses must be true or false";
    if (request.otherModsOff !== undefined && typeof request.otherModsOff !== "boolean") return "otherModsOff must be true or false";
    return null;
  }

  /**
   * Checks a world's lock: the token encrypted with a key from the password, as the games make it.
   *
   * @param {any} lock The lock: `salt`, `iterations` and `box`.
   * @returns {string | null} What is wrong with it, or null.
   */
  lockError(lock) {
    if (!lock || typeof lock !== "object" || !isId(lock.salt)) return "the lock needs a salt of 32 lowercase hexadecimal characters";
    if (!Number.isInteger(lock.iterations) || lock.iterations < this.limits.minIterations || lock.iterations > this.limits.maxIterations) return "the lock's iterations are out of range";
    if (typeof lock.box !== "string" || !HEX.test(lock.box) || lock.box.length > this.limits.maxLockHex) return "the lock's box must be lowercase hexadecimal";
    return null;
  }

  /**
   * Checks the mods a world names, which are refused rather than cut, since a cut name would turn
   * off a mod the creator named.
   *
   * @param {unknown} text The mods, empty for none.
   * @returns {boolean} Whether they are as they should be.
   */
  modsOk(text) {
    return typeof text === "string" && [...cleanMods(text)].length <= this.limits.maxModsLength;
  }

  /**
   * Checks the hashes of a world's required mods the website does not have.
   *
   * @param {unknown} text The hashes, empty for none.
   * @returns {boolean} Whether they are as they should be.
   */
  modHashesOk(text) {
    return typeof text === "string" && text.length <= this.limits.maxModHashesLength && (text === "" || MOD_HASHES.test(text));
  }

  /**
   * Checks the versions of a world's required mods the website has.
   *
   * @param {unknown} text The versions, empty for none.
   * @returns {boolean} Whether they are as they should be.
   */
  modVersionsOk(text) {
    return typeof text === "string" && text.length <= this.limits.maxModVersionsLength && (text === "" || MOD_VERSIONS.test(text));
  }

  /**
   * Checks a world's mod settings, which are refused rather than cut, since a cut value reads as another value.
   *
   * @param {unknown} text The settings, empty for none.
   * @returns {boolean} Whether they are as they should be.
   */
  settingsOk(text) {
    return typeof text === "string" && [...cleanSettings(text)].length <= this.limits.maxSettingsLength;
  }
}

/**
 * Checks a Raid World's difficulty.
 *
 * @param {unknown} value The difficulty.
 * @returns {boolean} Whether it is one of the game's difficulties.
 */
function difficultyOk(value) {
  return Number.isInteger(value) && value >= DIFFICULTY.min && value <= DIFFICULTY.max;
}

/**
 * Writes the text frame that tells every game of a Raid World its new difficulty.
 *
 * @param {number} difficulty The difficulty.
 * @returns {string} The frame.
 */
export function difficultyText(difficulty) {
  return `${DIFFICULTY_TEXT} ${difficulty}`;
}

/**
 * Why a Raid World's squad settings were refused.
 */
const SQUAD_REFUSAL = `the squad must be an object of luka (true or false), formation (${SQUAD.originalFormation} or ${SQUAD.minFormation} to ${SQUAD.maxFormation}), front and raidFront (${SQUAD.minFront} to ${SQUAD.maxFront})`;

/**
 * Checks a Raid World's squad settings.
 *
 * @param {any} value The squad settings.
 * @returns {boolean} Whether they are within SQUAD.
 */
function squadOk(value) {
  return value !== null && typeof value === "object" && !Array.isArray(value)
    && typeof value.luka === "boolean"
    && Number.isInteger(value.formation)
    && (value.formation === SQUAD.originalFormation || (value.formation >= SQUAD.minFormation && value.formation <= SQUAD.maxFormation))
    && frontOk(value.front)
    && frontOk(value.raidFront);
}

/**
 * Checks how many characters fight in a Raid World's frontline.
 *
 * @param {unknown} value The count.
 * @returns {boolean} Whether it is within SQUAD.
 */
function frontOk(value) {
  return Number.isInteger(value) && value >= SQUAD.minFront && value <= SQUAD.maxFront;
}

/**
 * Keeps only the fields of checked squad settings.
 *
 * @param {{luka: boolean, formation: number, front: number, raidFront: number}} squad The squad settings, see squadOk.
 * @returns {{luka: boolean, formation: number, front: number, raidFront: number}} The squad settings as kept.
 */
function cleanSquad(squad) {
  return { luka: squad.luka, formation: squad.formation, front: squad.front, raidFront: squad.raidFront };
}

/**
 * Compares two squad settings field by field.
 *
 * @param {{luka: boolean, formation: number, front: number, raidFront: number}} a The one squad settings.
 * @param {{luka: boolean, formation: number, front: number, raidFront: number}} b The other squad settings.
 * @returns {boolean} Whether they are the same.
 */
function sameSquad(a, b) {
  return a.luka === b.luka && a.formation === b.formation && a.front === b.front && a.raidFront === b.raidFront;
}

/**
 * Writes the text frame that tells every game of a Raid World its new squad settings.
 *
 * @param {{luka: boolean, formation: number, front: number, raidFront: number}} squad The squad settings.
 * @returns {string} The frame.
 */
export function squadText(squad) {
  return `${SQUAD_TEXT} ${squad.luka ? 1 : 0} ${squad.formation} ${squad.front} ${squad.raidFront}`;
}

/**
 * Writes the text frames of a world's settings that every game hears as it enters the world room,
 * as when they changed, so a change it missed while away reaches it: a Raid World's difficulty
 * (when it sets one) and squad settings, a Classic world's raid bosses.
 *
 * @param {object} entry The world entry.
 * @returns {string[]} The frames.
 */
export function enteringTexts(entry) {
  if (entry.type !== WORLD_TYPE.raid) {
    return [raidBossesText(entry.raidBosses === true)];
  }

  return [...(difficultyOk(entry.difficulty) ? [difficultyText(entry.difficulty)] : []), squadText(squadOk(entry.squad) ? cleanSquad(entry.squad) : SQUAD_DEFAULTS)];
}

/**
 * Writes the text frame that tells every game of a Classic world whether it fights raid bosses now.
 *
 * @param {boolean} on Whether it fights raid bosses.
 * @returns {string} The frame.
 */
export function raidBossesText(on) {
  return `${RAID_BOSSES_TEXT} ${on ? 1 : 0}`;
}

/**
 * Writes the text frame that tells every game of a world whether it turns other mods off now, and
 * which mods it names.
 *
 * @param {boolean} off Whether the world turns other mods off.
 * @param {string} mods The world's mods as kept, which hold no tab or line break.
 * @returns {string} The frame.
 */
export function modsRuleText(off, mods) {
  return `${MODS_RULE_TEXT} ${off ? 1 : 0}\t${mods}`;
}

/**
 * Writes the text frame that tells a game of a world the world's mod settings.
 *
 * @param {string} by Who changed them, see SETTINGS_BY.
 * @param {string} settings The settings as kept, which hold no tab or line break.
 * @returns {string} The frame.
 */
export function modSettingsText(by, settings) {
  return `${MOD_SETTINGS_TEXT} ${by}\t${settings}`;
}

/**
 * Counts the mods a world names, as the games split them: at each semicolon, without the marks
 * of required and essential mods, and leaving out empty names.
 *
 * @param {string} mods The world's mods as kept.
 * @returns {number} How many.
 */
export function modsCountOf(mods) {
  return mods.split(";").filter((mod) => mod.trim().replace(/^[!?]\s*/, "").length > 0).length;
}

/**
 * Tells whether a world turns its players' other mods off.
 *
 * @param {object} entry The world's entry.
 * @returns {boolean} Whether it does; a world kept without the setting does when it is a Raid World.
 */
function otherModsOffOf(entry) {
  return typeof entry.otherModsOff === "boolean" ? entry.otherModsOff : entry.type === WORLD_TYPE.raid;
}

/**
 * Tidies the mods a world names: on one line, without control characters and trimmed, but never cut.
 *
 * @param {unknown} text The mods.
 * @returns {string} The mods, empty for none.
 */
function cleanMods(text) {
  return cleanText(text, Infinity);
}

/**
 * Tidies a world's mod settings: without control characters, but otherwise as written, since a
 * text value may end in a space.
 *
 * @param {unknown} text The settings.
 * @returns {string} The settings, empty for none.
 */
function cleanSettings(text) {
  return typeof text === "string" ? text.replace(CONTROL_CHARACTERS, "") : "";
}

/**
 * Answers a request to the directory's public routes.
 *
 * @param {Directory} directory The directory.
 * @param {string} method The HTTP method.
 * @param {URL} url The request's address.
 * @param {() => Promise<string | null>} readBody Reads the request's body as text, null when it is too large to read.
 * @param {(limit: number) => Promise<Uint8Array | null>} readBytes Reads the request's body as bytes, null when it is longer than the limit.
 * @param {{player?: string | null, auth?: string | null, address?: string | null, modsListed?: boolean}} [client] The PLAYER_HEADER and AUTH_HEADER of the request, the address it came from, and whether the list names each world's mods, mod hashes and settings, as it does only when told so.
 * @returns {Promise<{status: number, body: object, bytes?: Uint8Array | ReadableStream<Uint8Array>, close?: boolean, kick?: string, difficulty?: number, squad?: object, raidBosses?: boolean, modsRule?: {off: boolean, mods: string}, modSettings?: {by: string, settings: string}, id?: string}>} The answer, sent as the bytes when there are any, and what the platform layer must do beyond it for the world with that id.
 */
export async function handleDirectoryRequest(directory, method, url, readBody, readBytes, client = {}) {
  const parts = url.pathname.split("/").filter((part) => part.length > 0);
  const header = client.player || null;
  const address = client.address ?? null;
  const json = (handle) => withJson(readBody, directory.limits.maxJsonLength, handle);

  if (parts[0] !== VERSION || parts[1] !== "worlds") {
    return notFound("route");
  }

  if (parts.length === 2 && method === "GET") {
    return directory.list(header, url.searchParams.get("ids"), client.modsListed === true);
  }

  if (parts.length === 3 && method === "GET") {
    return directory.world(parts[2], header);
  }

  if (parts.length === 2 && method === "POST") {
    return json((body) => directory.create(body && typeof body === "object" ? { ...body, player: header } : body, address));
  }

  if (parts.length === 4 && parts[3] === "lock" && method === "GET") {
    return directory.lock(parts[2]);
  }

  if (parts.length === 4 && parts[3] === "delete" && method === "POST") {
    return json(async (body) => ({ ...(await directory.remove(parts[2], header)), id: parts[2] }));
  }

  if (parts.length === 4 && parts[3] === "edit" && method === "POST") {
    return json(async (body) => ({ ...(await directory.edit(parts[2], header, body)), id: parts[2] }));
  }

  if (parts.length === 4 && parts[3] === "ban" && method === "POST") {
    return json(async (body) => ({ ...(await directory.ban(parts[2], header, body?.target)), id: parts[2] }));
  }

  if (parts.length === 4 && parts[3] === "start" && method === "POST") {
    return directory.putStart(parts[2], header, await readBytes(directory.limits.maxStartBytes), address);
  }

  if (parts.length === 4 && parts[3] === "start" && method === "GET") {
    return directory.getStart(parts[2], header, client.auth || null);
  }

  if (parts.length === 4 && parts[3] === "chat" && method === "GET") {
    return directory.chat(parts[2], header, url.searchParams.get("after"));
  }

  if (parts.length === 4 && parts[3] === "chat" && method === "POST") {
    return json(async (body) => ({ ...(await directory.sayAsAdmin(parts[2], header, body?.text, body?.name)), id: parts[2] }));
  }

  return notFound("route");
}

/**
 * Makes the view of a world everyone may see: no hashes, no lock, and players by id, name and when they were last seen.
 *
 * @param {object} entry The world entry.
 * @returns {object} The view.
 */
export function publicView(entry) {
  const members = Object.entries(entry.members).map(([id, member]) => ({ id, name: member.name, online: entry.online.includes(id), seen: member.seen }));

  return {
    id: entry.id,
    name: entry.name,
    seats: entry.seats,
    creator: entry.creator,
    start: entry.start ?? START.none,
    hidden: entry.hidden === true,
    choose: entry.choose === true,
    open: entry.open === true,
    featured: entry.featured === true,
    description: entry.description ?? "",
    mods: entry.mods ?? "",
    data: entry.data ?? "",
    strict: entry.strict === true,
    modHashes: entry.modHashes ?? "",
    modVersions: entry.modVersions ?? "",
    settings: entry.settings ?? "",
    type: entry.type ?? WORLD_TYPE.classic,
    share: entry.type === WORLD_TYPE.raid ? (entry.share ?? SHARING.off) : SHARING.off,
    ...(entry.type === WORLD_TYPE.raid && difficultyOk(entry.difficulty) ? { difficulty: entry.difficulty } : {}),
    ...(entry.type === WORLD_TYPE.raid && squadOk(entry.squad) ? { squad: cleanSquad(entry.squad) } : {}),
    ...(entry.type !== WORLD_TYPE.raid ? { raidBosses: entry.raidBosses === true } : {}),
    otherModsOff: otherModsOffOf(entry),
    online: entry.online.length,
    created: entry.created,
    active: entry.active,
    members,
  };
}

/**
 * Makes the view of a world the list hands games, which read its mods from the world's own route:
 * the public view without its mods, mod hashes, mod versions and settings, which may be long, and
 * with how many mods it names.
 *
 * @param {object} entry The world entry.
 * @returns {object} The view.
 */
export function listedView(entry) {
  const { mods, modHashes, modVersions, settings, ...view } = publicView(entry);
  return { ...view, modsCount: modsCountOf(mods) };
}

/**
 * The answer for a world that does not exist.
 *
 * @returns {{status: number, body: object}} The answer.
 */
function noWorld() {
  return notFound("world");
}

/**
 * The answer for an address that asked more often than a rate limit lets it.
 *
 * @returns {{status: number, body: object}} The answer.
 */
function tooMany() {
  return { status: 429, body: { error: "too many requests from this address, try again later", code: REFUSAL.rate } };
}
