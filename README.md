# THC RPG (Total HardCore RPG) for SourceMod 1.12

**Requires** Metamod:Source 1.12 and SourceMod: 1.12 or later on the 32-bit server, the 64-bit SourceMod 1.13 on the
64-bit server.

THC RPG 0.8.3 stable, the Counter-Strike: Source RPG mod by **ArsiRC** (2009-2011), updated for **SourceMod 1.12**
and Counter-Strike: Source as of 2025. Players earn XP to level up and receive credits to buy 23 upgrades.

The original 0.8.3 no longer compiles with current SourceMod. This version compiles again (SourceMod 1.12 and 1.13,
no warning), fixes the bugs reported back then (XP exploit, memory leaks, plugin stopping without a database entry)
and several others found by testing every upgrade on a server. See [CHANGELOG.md](CHANGELOG.md).

## Install

1. Install [Metamod:Source](https://www.metamodsource.net/downloads.php?branch=stable) 1.12 and
   [SourceMod](https://www.sourcemod.net/downloads.php?branch=stable): 1.12 or later on the 32-bit server
   (`srcds_run`), the 64-bit build of 1.13 on the 64-bit server (`srcds_run_64`).
2. Download the zip of your server from the
   [latest release](https://github.com/WareZ57/CSS-THC-RPG-Remastered/releases/latest): `THC-RPG-CSS-SM1.12.zip`
   (32-bit server) or `THC-RPG-CSS-SM1.13-x64.zip` (64-bit server).
3. Unzip it into the server's `cstrike` folder (it holds an `addons` folder) and restart. Nothing to edit: without a
   database entry, THC RPG saves to its own SQLite file (see "Database").

To build the package yourself: `SPCOMP=/path/to/sourcemod-1.12/addons/sourcemod/scripting/spcomp64 tools/build.sh`
(the package is in `build/package`). Use the SourceMod **1.12** compiler for the 32-bit server: plugins built with
1.13 do not load on SourceMod 1.12.

### 64-bit server

Since the update of December 15, 2026, the Counter-Strike: Source dedicated server comes with Valve's 64-bit launcher
(`srcds_run_64`). THC RPG runs on it unchanged with Metamod:Source 1.12 and the 64-bit SourceMod 1.13, with the
plugin built by the SourceMod **1.13** compiler: that is `THC-RPG-CSS-SM1.13-x64.zip`, or build it with
`SPCOMP=/path/to/sourcemod-1.13/addons/sourcemod/scripting/spcomp64 tools/build.sh`.
Tested on the game build of that update with SourceMod 1.13.0.7509, see [test/README.md](test/README.md).

### Database

THC RPG uses the `thc_rpg` entry of `addons/sourcemod/configs/databases.cfg` if there is one (MySQL or SQLite):

    "thc_rpg"
    {
        "driver"    "mysql"
        "host"      "localhost"
        "database"  "thc_rpg"
        "user"      "..."
        "pass"      "..."
    }

Without it, it creates its own SQLite database, `addons/sourcemod/data/sqlite/thc_rpg.sq3` (the original plugin
stopped). Players are saved by SteamID in the `STEAM_0:X:Y` format, as in databases of the time; bots by name.

## Settings

`addons/sourcemod/configs/thc_rpg/core.txt` (XP, credits, bots, sounds) and one file per upgrade in the same folder
(`disable`, `maxlevel`, `cost`, `icost` and the upgrade's own values). Bots don't earn upgrades by default
(`bot_enable`).

## Players

Chat: `rpgmenu` (or `rpg`) for the menu (buy and sell upgrades, stats, reset), `rpgrank`, `rpgstats`, `rpgtop10`.

| Upgrade | Short name | Max level | Effect |
|---|---|---|---|
| Adrenaline | `adren` | 6 | Faster for a moment when hurt |
| BouncyBullets | `bouncyb` | 5 | Shots push the enemy |
| Damage+ | `damage` | 5 | Extra damage |
| FireNade | `firenade` | 10 | HE grenades set enemies on fire |
| FirePistol | `firep` | 10 | Pistol shots set enemies on fire |
| FrostNade | `frostnade` | 10 | HE grenades freeze enemies |
| FrostPistol | `frostp` | 10 | Pistol shots freeze enemies |
| Gravity- | `gravity` | 10 | Lower gravity |
| Health+ | `health` | 6 | More health |
| IceStab | `icestab` | 3 | Knife stabs freeze the enemy |
| Impulse | `impulse` | 6 | Faster when shooting |
| LongJump | `longjump` | 5 | Longer jumps |
| Medic | `medic` | 5 | Heals nearby teammates |
| MirrorDamage | `mirrordmg` | 5 | Part of the damage taken goes back to the attacker |
| PoisonSmoke | `poisonsm` | 5 | Smoke grenades hurt enemies inside the smoke |
| PositionSwap | `posswap` | 5 | Chance to swap places with the attacker |
| RegenerateAmmo | `regen_ammo` | 5 | Ammo of the active gun comes back |
| RegenerateArmor | `regen_armor` | 5 | Armor comes back |
| RegenerateGrenade | `regen_gren` | 10 | Chance to get the grenade back |
| RegenerateHP | `regen_hp` | 5 | Health comes back |
| Speed+ | `speed` | 6 | Faster |
| Stealth | `stealth` | 5 | Partly invisible |
| Vampire | `vampire` | 10 | Part of the damage dealt heals you |

## Admins

Admin flag `q` by default (`admin_flags` in `core.txt`); `rpgmenu` has an admin menu. Console commands
(`<target>` is a name, `@all`, `@t` or `@ct`; `<action>` is `set`, `add` or `take`):

    thc_rpg_xp <action> <target> <amount>          thc_rpg_forcepurchase <target> <upgrade short name>
    thc_rpg_level <action> <target> <amount>       thc_rpg_forcesell <target> <upgrade short name>
    thc_rpg_credits <action> <target> <amount>     thc_rpg_resetplayer <name | STEAM_0:X:Y | [U:1:Z]>
    thc_rpg_resetallplayers                        thc_rpg_resetdb

## Credits

- **ArsiRC**: THC RPG, 2009-2011 ([AlliedModders thread](https://forums.alliedmods.net/showthread.php?t=123596)).
- **Greyscale**: the project base (module, event, config, log and translation managers) THC RPG is built on.
- **exvel**: `colors.inc`. **psychonic**: `loghelper.inc`.

The original 0.8.3 stable archive is in [original/](original) and is the first commit of this repository.

License: GNU General Public License v3 ([LICENSE](LICENSE)).
