# Changelog

## 0.8.3 for SourceMod 1.12 – 2026-12-16

Checked with the Counter-Strike: Source update of December 15, 2026 (game build 11345315); the plugin is unchanged.
It has no game offset or signature of its own, and the SourceMod data it relies on still matches the new build.

- 32-bit server, SourceMod 1.12: works as before.
- 64-bit server: works with Metamod:Source 1.12 and the 64-bit SourceMod 1.13 when built with the SourceMod 1.13
  compiler (README, "64-bit server"). Test results in [test/README.md](test/README.md).
- First release packages, to unzip into `cstrike`: `THC-RPG-CSS-SM1.12.zip` (32-bit server, built with SourceMod
  1.12) and `THC-RPG-CSS-SM1.13-x64.zip` (64-bit server, built with SourceMod 1.13). The README links to them.

## 0.8.3 for SourceMod 1.12 – 2026-10-28

THC RPG 0.8.3 stable (2011) updated for SourceMod 1.12 (and 1.13 dev) and Counter-Strike: Source as of 2025. Every
upgrade was tested on a CS:S server with bots, see [test/README.md](test/README.md).

### Compilation

The original no longer compiled with SourceMod 1.11 or later. It now builds without error or warning with the
SourceMod 1.12 and 1.13 compilers (the release is built with 1.12: 1.13 builds do not load on SourceMod 1.12).

- The project base stored module data in array-based enum structs (`ModuleData`, `ConfigData`, `CoreConfigs`,
  `UpgradeConfigs`), removed from the language: they are real `enum struct`s now, with key enums for the generic
  readers and writers.
- Function IDs and strings were stored in any-typed arrays, no longer allowed: functions are kept in typed arrays,
  strings in event data are copied explicitly.
- Two functions crashed the SourceMod 1.13 compiler ("Binary validation failed"): rewritten.
- Deprecated natives replaced (`GetClientAuthString`, `FindSendPropOffs`).

### Fixes

- **XP exploit** (reported on AlliedModders): when a kill gave several levels at once, every level cost the
  required XP of the current level. A level 1 player killing a level 400 player gained 20 levels instead of 5.
  The required XP now rises by `exp_inc` at each level gained. Taking XP below 0 added XP instead of removing it.
- **Memory leaks** (reported): the data array of every player was never freed (disconnect, map change, reset), nor
  the data packs of PoisonSmoke and RegenerateAmmo, nor some SQL results.
- **The plugin stopped** when `databases.cfg` had no `thc_rpg` entry: it now uses its own SQLite database. A new,
  empty database was reported as an error at the first start.
- **SteamIDs**: the engine's own format is now `[U:1:...]` on CS:S, which would have lost every player saved in an
  existing database; players are saved as `STEAM_0:X:Y` again.
- **Buying an upgrade at max level** took the credits and kept the max level.
- **Gravity and invisibility** stayed after a reset or a sale of Gravity- or Stealth.
- **Interlocked upgrades** (upgrades that can't be combined) were never read: the check always passed.
- **Sounds** (purchase, sale, error, reset, Vampire) were run on the server instead of being sent to the player:
  players never heard them, and a bot buying many upgrades at once was kicked ("too many commands").
- **PositionSwap and RegenerateGrenade**: their chance went down with the level (1 in 12 at max level, 3 in 12 at
  level 1). It now grows with the level, up to 50% at max level.
- **PoisonSmoke** also hurt teammates (unless `freeforall`), unlike every other upgrade.
- **`bot_maxlevel`** compared the levels gained at once instead of the level: bots were never reset.
- **SQL**: a player name (LAN players, bots) went into the queries as is, so a quote broke them (SQL injection);
  two resets close together inserted the same player twice (duplicate rows).
- Admin commands `thc_rpg_xp`, `thc_rpg_level` and `thc_rpg_credits` showed the change instead of the new value;
  `thc_rpg_resetplayer` also accepts `[U:1:Z]`; resetting a player who wasn't loaded raised an error.
