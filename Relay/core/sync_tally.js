//----------------------------------------------------------------
//  sync_tally.js
//
//  Changelog:
//      Paulinchen  2026-11-13: Created
//
//----------------------------------------------------------------

// What the relay refused, dropped or took once already of the games' shared story writes, run
// entries and boss pool reports, counted per world and written as one line per world each minute,
// so a game sending the same thing again and again shows in the log without flooding it. The lines
// name players, keys, runs and bosses by their ids only.

/**
 * The most ids one count names; the rest are counted alone.
 */
const MAX_IDS = 5;

/**
 * Counts what the relay refused, dropped or took once already, per world, and writes the counts.
 */
export class SyncTally {
  /**
   * Makes a tally.
   *
   * @param {{info: (line: string) => void}} log The log.
   * @param {() => number} [clock] The clock.
   */
  constructor(log, clock = Date.now) {
    /** The log. */
    this.log = log;
    /** The clock. */
    this.clock = clock;
    /** The counts since the last write, by world, then by what and why: how many, the ids named and whether more were left out. */
    this.worlds = new Map();
    /** When the counts written next began. */
    this.since = clock();
  }

  /**
   * Counts one thing the relay refused, dropped or took once already.
   *
   * @param {string} world The world.
   * @param {string} what What it was: `write`, `key`, `run` or `boss`.
   * @param {string} why Why, such as the code the relay answered.
   * @param {string} id The id it names: a player, a player's key, a run or a boss.
   */
  note(world, what, why, id) {
    const counts = this.worlds.get(world) ?? this.worlds.set(world, new Map()).get(world);
    const name = `${what} ${why}`;
    const count = counts.get(name) ?? counts.set(name, { count: 0, ids: new Set(), more: false }).get(name);
    count.count++;

    if (count.ids.size < MAX_IDS) {
      count.ids.add(id);
    } else if (!count.ids.has(id)) {
      count.more = true;
    }
  }

  /**
   * Writes one line per world with what it counted since the last write, and starts counting anew.
   */
  flush() {
    const seconds = Math.max(1, Math.round((this.clock() - this.since) / 1000));
    this.since = this.clock();

    for (const [world, counts] of this.worlds) {
      const parts = [...counts].map(([name, { count, ids, more }]) => `${name} ${count} (${[...ids].join(", ")}${more ? ", ..." : ""})`);
      this.log.info(`${new Date(this.since).toISOString()} world ${world} in the last ${seconds} s: ${parts.join("; ")}`);
    }

    this.worlds.clear();
  }
}
