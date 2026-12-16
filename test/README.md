# Test plugin

`thc_verify.sp` adds server commands that test THC RPG with one T bot and one CT bot. It is not part of the
package.

    spcomp64 test/thc_verify.sp -othc_verify.smx

Server setup: `bot_enable "1"` and `bot_control "0"` in `configs/thc_rpg/core.txt` (bots may buy upgrades), then

    sv_cheats 1; bot_quota 2; bot_join_after_player 0; mp_roundtime 9; mp_freezetime 0; mp_restartgame 1
    bot_stop 1

Upgrades are bought with the plugin's admin commands, for example
`thc_rpg_credits set @t 100000` then `thc_rpg_forcepurchase @t vampire` up to its max level.

| Command | What it does |
|---|---|
| `tt_status` | Health, armor, speed, gravity, alpha, fire, move type, ammo, grenades and velocity of each bot |
| `tt_respawn` | Respawns both bots (passive upgrades apply at spawn) |
| `tt_hits <hits> [damage] [mode] [reverse]` | The T bot hits the CT bot (`reverse` 1: the other way round) with bullets (mode 0), the knife (1) or an HE grenade (2): average damage, shooter healed or hurt, both bots' state |
| `tt_hurt <t\|ct> <damage>` | The other bot hurts this one; state 0.1 s, 0.3 s and 5 s later |
| `tt_sethp <t\|ct> <health> [armor]` | Sets health and armor |
| `tt_setammo <t\|ct> <reserve>` | Sets the reserve ammo of the active weapon |
| `tt_event <event> <t\|ct> [weapon]` | Fires `weapon_fire`, `player_jump`, `smokegrenade_detonate`, `hegrenade_detonate` or `flashbang_detonate` for that bot (detonations at the other bot's feet) |

Hits are 1.05 seconds apart and go through the damage hooks (`SDKHooks_TakeDamage` with `bypassHooks` false);
the shooter's health is read one hit later, since some upgrades act after a delay.

## Results (CS:S 2025, SourceMod 1.12.0.7259)

- Every upgrade bought to its max level and checked: Speed+ 1.30, Health+ 190 HP, Gravity- 0.5, Stealth alpha 75,
  Damage+ +25 per 20 damage hit, Vampire 10 HP per hit, MirrorDamage 5 per hit back, FrostPistol and FrostNade
  speed 0.1, FireNade sets on fire, BouncyBullets pushes, Impulse 1.9 speed after a shot, Adrenaline 1.9 speed
  right after a hit, RegenerateHP and RegenerateArmor +10 in 5 s after a hit, RegenerateAmmo 10 to 25 in 6 s,
  RegenerateGrenade gives grenades back, PoisonSmoke hurts an enemy in the smoke. Medic needs two teammates and was
  not checked.
- Gravity and alpha back to normal after a reset; no credits taken at max level.
- XP: a level 1 bot killing a level 400 bot reaches level 6 (5 levels) instead of 21.
- Save and load in SQLite (bots by name), 8 minutes with 10 bots buying upgrades: no error.

## Results (CS:S build 11345315, update of December 15, 2026)

Metamod:Source 1.12.0-dev+1231, 32-bit server with SourceMod 1.12.0.7266 (plugin built with 1.12.0.7266) and 64-bit
server (`srcds_run_64`) with SourceMod 1.13.0.7509 x64 (plugin built with 1.13.0.7509). Same results on both:

- Every upgrade at its max level on both bots at once (Medic not checked): Health+ 190 HP, Speed+, Gravity- 0.5,
  Stealth alpha 75, Vampire heals the shooter, Damage+, BouncyBullets pushes, FireNade and FirePistol set on fire,
  FrostPistol speed 0.1, MirrorDamage hurts the shooter, Impulse 2.2 speed after a shot, RegenerateGrenade gives the
  grenades back, PoisonSmoke hurts the enemy, RegenerateArmor +10 in 5 s, RegenerateAmmo 3 to 18 in 7 s.
- 4 minutes with 10 bots: XP, levels and upgrades bought, saved in SQLite; no SourceMod error, no crash.

## Results (release zips, same game build and servers)

`THC-RPG-CSS-SM1.12.zip` on the 32-bit server and `THC-RPG-CSS-SM1.13-x64.zip` on the 64-bit server, each unzipped
as is into `cstrike`: the plugin loads, upgrades at their max level work as above (RegenerateAmmo 3 to 18), and in
4 minutes with 10 bots XP, levels and upgrades are saved to THC RPG's own SQLite file (no database entry); no
SourceMod error, no crash, no server restart. The zips alone, on a server with only Metamod:Source and SourceMod
(official builds, no setting changed): see the release notes.
