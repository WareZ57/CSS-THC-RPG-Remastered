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
