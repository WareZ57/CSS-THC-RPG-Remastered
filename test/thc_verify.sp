// thc_verify : server commands to test THC RPG on a server with one T bot and one CT bot (not part of the release)
#include <sourcemod>
#include <sdktools>
#include <sdkhooks>
#include <cstrike>

#pragma newdecls required

public Plugin myinfo =
{
    name = "THC RPG - Test - Verify",
    author = "THC RPG test suite",
    description = "Inspection and test commands for THC RPG"
};

#define VICTIM_HP 1000
#define SHOOTER_HP 50

int g_T, g_CT, g_Hits, g_Hit, g_DmgSum, g_HealSum, g_HurtSum, g_ErrLines;
float g_Damage;
int g_Mode;  // 0 bullet, 1 knife, 2 HE grenade
bool g_Reverse;

public void OnPluginStart()
{
    RegServerCmd("tt_status", Cmd_Status, "Health, armor, speed, gravity, alpha, fire state of every player");
    RegServerCmd("tt_respawn", Cmd_Respawn, "Respawns every player");
    RegServerCmd("tt_hits", Cmd_Hits, "tt_hits <hits> [damage] [mode 0 bullet/1 knife/2 HE] [reverse 0/1]: the T bot hits the CT bot (reverse: CT hits T)");
    RegServerCmd("tt_sethp", Cmd_SetHP, "tt_sethp <t|ct> <health> [armor]");
    RegServerCmd("tt_setammo", Cmd_SetAmmo, "tt_setammo <t|ct> <reserve>: reserve ammo of the active weapon");
    RegServerCmd("tt_hurt", Cmd_Hurt, "tt_hurt <t|ct> <damage>: the other bot hurts this one; state right after, 0.3 s and 5 s later");
    RegServerCmd("tt_event", Cmd_Event, "tt_event <weapon_fire|player_jump|smokegrenade_detonate|hegrenade_detonate|flashbang_detonate> <t|ct> [weapon]: fires a game event for that bot (detonations at the other bot's feet)");
}

int ErrorLogLines()
{
    char path[PLATFORM_MAX_PATH], date[16], line[512];
    FormatTime(date, sizeof(date), "%Y%m%d");
    BuildPath(Path_SM, path, sizeof(path), "logs/errors_%s.log", date);
    File f = OpenFile(path, "r");
    if (f == null)
        return 0;
    int n = 0;
    while (f.ReadLine(line, sizeof(line)))
        n++;
    delete f;
    return n;
}

void FindBots()
{
    g_T = g_CT = 0;
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || IsClientSourceTV(i))
            continue;
        if (GetClientTeam(i) == CS_TEAM_T) g_T = i;
        else if (GetClientTeam(i) == CS_TEAM_CT) g_CT = i;
    }
}

void State(int client, char[] buf, int len)
{
    bool alive = IsPlayerAlive(client);
    int weapon = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
    int clip = weapon > 0 ? GetEntProp(weapon, Prop_Send, "m_iClip1") : -1;
    int ammotype = weapon > 0 ? GetEntProp(weapon, Prop_Send, "m_iPrimaryAmmoType") : -1;  // -1: knife
    int reserve = ammotype >= 0 ? GetEntProp(client, Prop_Send, "m_iAmmo", _, ammotype) : -1;
    float vel[3];
    GetEntPropVector(client, Prop_Data, "m_vecVelocity", vel);
    // CS:S ammo types 11, 12, 13: HE, flashbang, smoke grenades
    Format(buf, len, "hp%d ap%d spd%.2f grav%.2f alpha%d fire%d move%d ammo%d/%d gren%d%d%d vel%.0f", alive ? GetClientHealth(client) : 0,
        GetEntProp(client, Prop_Send, "m_ArmorValue"), GetEntPropFloat(client, Prop_Data, "m_flLaggedMovementValue"),
        GetEntityGravity(client), GetEntData(client, GetEntSendPropOffs(client, "m_clrRender") + 3, 1),
        (GetEntityFlags(client) & FL_ONFIRE) ? 1 : 0, view_as<int>(GetEntityMoveType(client)), clip, reserve,
        GetEntProp(client, Prop_Send, "m_iAmmo", _, 11), GetEntProp(client, Prop_Send, "m_iAmmo", _, 12),
        GetEntProp(client, Prop_Send, "m_iAmmo", _, 13), GetVectorLength(vel));
}

public Action Cmd_Status(int args)
{
    char buf[128];
    for (int i = 1; i <= MaxClients; i++)
    {
        if (!IsClientInGame(i) || GetClientTeam(i) < 2)
            continue;
        State(i, buf, sizeof(buf));
        PrintToServer("%2d %-14N t%d %s %s", i, i, GetClientTeam(i), IsPlayerAlive(i) ? "A" : "D", buf);
    }
    return Plugin_Handled;
}

public Action Cmd_Respawn(int args)
{
    for (int i = 1; i <= MaxClients; i++)
        if (IsClientInGame(i) && GetClientTeam(i) >= 2)
            CS_RespawnPlayer(i);
    return Plugin_Handled;
}

// The two bots face each other 120 units apart, in front of where the T bot stands
void FaceToFace(int a, int b)
{
    float pos[3], ang[3], fwd[3], pos2[3], ang2[3];
    GetClientAbsOrigin(a, pos);
    GetClientEyeAngles(a, ang);
    ang[0] = 0.0;
    GetAngleVectors(ang, fwd, NULL_VECTOR, NULL_VECTOR);
    pos2 = pos;
    pos2[0] += fwd[0] * 120.0;
    pos2[1] += fwd[1] * 120.0;
    ang2 = ang;
    ang2[1] += 180.0;
    TeleportEntity(a, NULL_VECTOR, ang, view_as<float>({0.0, 0.0, 0.0}));
    TeleportEntity(b, pos2, ang2, view_as<float>({0.0, 0.0, 0.0}));
}

public Action Cmd_Hits(int args)
{
    FindBots();
    if (!g_T || !g_CT)
    {
        PrintToServer("tt_hits: needs one T and one CT");
        return Plugin_Handled;
    }
    char arg[16];
    g_Hits = 8; g_Damage = 20.0; g_Mode = 0; g_Reverse = false;
    if (args >= 1) { GetCmdArg(1, arg, sizeof(arg)); g_Hits = StringToInt(arg); }
    if (args >= 2) { GetCmdArg(2, arg, sizeof(arg)); g_Damage = StringToFloat(arg); }
    if (args >= 3) { GetCmdArg(3, arg, sizeof(arg)); g_Mode = StringToInt(arg); }
    if (args >= 4) { GetCmdArg(4, arg, sizeof(arg)); g_Reverse = StringToInt(arg) != 0; }
    g_Hit = g_DmgSum = g_HealSum = g_HurtSum = 0;
    g_ErrLines = ErrorLogLines();
    CreateTimer(1.05, Timer_Hit, _, TIMER_REPEAT);
    return Plugin_Handled;
}

// Hits are 1.05 s apart; the shooter's health is read one step later (delayed effects)
public Action Timer_Hit(Handle timer)
{
    int shooter = g_Reverse ? g_CT : g_T, target = g_Reverse ? g_T : g_CT;
    if (!IsClientInGame(shooter) || !IsClientInGame(target))
        return Plugin_Stop;
    if (g_Hit > 0)
    {
        int sh = IsPlayerAlive(shooter) ? GetClientHealth(shooter) : 0;
        if (sh > SHOOTER_HP) g_HealSum += sh - SHOOTER_HP;
        else g_HurtSum += SHOOTER_HP - sh;
    }
    if (g_Hit == g_Hits)
    {
        char a[128], b[128];
        State(shooter, a, sizeof(a));
        State(target, b, sizeof(b));
        PrintToServer("tt_hits: %d hits of %.0f%s: dmg avg %.1f, shooter healed %d, shooter hurt %d | shooter %s | target %s | errors %d",
            g_Hits, g_Damage, g_Mode == 1 ? " (knife)" : g_Mode == 2 ? " (HE)" : "", float(g_DmgSum) / g_Hits, g_HealSum, g_HurtSum, a, b, ErrorLogLines() - g_ErrLines);
        return Plugin_Stop;
    }
    if (!IsPlayerAlive(target)) CS_RespawnPlayer(target);
    if (!IsPlayerAlive(shooter)) CS_RespawnPlayer(shooter);
    FaceToFace(shooter, target);
    if (g_Mode == 1)
    {
        // the knife must be the active weapon (player_hurt reports the active weapon)
        int knife = GetPlayerWeaponSlot(shooter, CS_SLOT_KNIFE);
        if (knife > 0)
            SetEntPropEnt(shooter, Prop_Send, "m_hActiveWeapon", knife);
    }
    SetEntProp(target, Prop_Send, "m_ArmorValue", 0);
    SetEntityHealth(target, VICTIM_HP);
    SetEntityHealth(shooter, SHOOTER_HP);
    int weapon = GetEntPropEnt(shooter, Prop_Send, "m_hActiveWeapon");
    int inflictor = shooter;
    if (g_Mode == 2)
    {
        // a grenade projectile as inflictor: player_hurt then reports "hegrenade"
        inflictor = CreateEntityByName("hegrenade_projectile");
        DispatchSpawn(inflictor);
        SetEntPropEnt(inflictor, Prop_Send, "m_hOwnerEntity", shooter);
        weapon = -1;
    }
    float hitpos[3], force[3];
    GetClientEyePosition(target, hitpos);
    hitpos[2] -= GetRandomFloat(0.0, 30.0);
    force[0] = GetRandomFloat(-500.0, 500.0);
    SDKHooks_TakeDamage(target, inflictor, shooter, g_Damage, g_Mode == 1 ? DMG_SLASH : g_Mode == 2 ? DMG_BLAST : DMG_BULLET, weapon, force, hitpos, false);
    if (g_Mode == 2)
        AcceptEntityInput(inflictor, "Kill");
    g_DmgSum += VICTIM_HP - (IsPlayerAlive(target) ? GetClientHealth(target) : 0);
    g_Hit++;
    return Plugin_Continue;
}

int BotOf(const char[] team)
{
    FindBots();
    return StrEqual(team, "t", false) ? g_T : g_CT;
}

public Action Cmd_SetHP(int args)
{
    char team[8], arg[16];
    GetCmdArg(1, team, sizeof(team));
    int client = BotOf(team);
    if (!client)
        return Plugin_Handled;
    GetCmdArg(2, arg, sizeof(arg));
    SetEntityHealth(client, StringToInt(arg));
    if (args >= 3)
    {
        GetCmdArg(3, arg, sizeof(arg));
        SetEntProp(client, Prop_Send, "m_ArmorValue", StringToInt(arg));
    }
    return Plugin_Handled;
}

public Action Cmd_Event(int args)
{
    char name[64], team[8], weapon[32];
    GetCmdArg(1, name, sizeof(name));
    GetCmdArg(2, team, sizeof(team));
    GetCmdArg(3, weapon, sizeof(weapon));
    int client = BotOf(team);
    int other = client == g_T ? g_CT : g_T;
    if (!client || !other)
        return Plugin_Handled;
    Event event = CreateEvent(name, true);
    if (event == null)
    {
        PrintToServer("tt_event: unknown event %s", name);
        return Plugin_Handled;
    }
    event.SetInt("userid", GetClientUserId(client));
    event.SetString("weapon", weapon);
    float pos[3];
    GetClientAbsOrigin(other, pos);
    event.SetFloat("x", pos[0]);
    event.SetFloat("y", pos[1]);
    event.SetFloat("z", pos[2]);
    event.Fire();
    return Plugin_Handled;
}

int g_HurtClient;

public Action Cmd_Hurt(int args)
{
    char team[8], arg[16];
    GetCmdArg(1, team, sizeof(team));
    GetCmdArg(2, arg, sizeof(arg));
    int victim = BotOf(team);
    int attacker = victim == g_T ? g_CT : g_T;
    if (!victim || !attacker)
        return Plugin_Handled;
    float hitpos[3];
    GetClientEyePosition(victim, hitpos);
    SDKHooks_TakeDamage(victim, attacker, attacker, StringToFloat(arg), DMG_BULLET, GetEntPropEnt(attacker, Prop_Send, "m_hActiveWeapon"), view_as<float>({100.0, 0.0, 0.0}), hitpos, false);
    g_HurtClient = victim;
    CreateTimer(0.1, Timer_HurtState, 1);
    CreateTimer(0.3, Timer_HurtState, 3);
    CreateTimer(5.0, Timer_HurtState, 50);
    return Plugin_Handled;
}

public Action Timer_HurtState(Handle timer, int tenths)
{
    char buf[160];
    if (IsClientInGame(g_HurtClient))
    {
        State(g_HurtClient, buf, sizeof(buf));
        PrintToServer("tt_hurt: +%.1f s %s", tenths / 10.0, buf);
    }
    return Plugin_Stop;
}

public Action Cmd_SetAmmo(int args)
{
    char team[8], arg[16];
    GetCmdArg(1, team, sizeof(team));
    GetCmdArg(2, arg, sizeof(arg));
    int client = BotOf(team);
    int weapon = client ? GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon") : -1;
    if (weapon <= 0)
        return Plugin_Handled;
    int ammotype = GetEntProp(weapon, Prop_Send, "m_iPrimaryAmmoType");
    if (ammotype >= 0)
        SetEntProp(client, Prop_Send, "m_iAmmo", StringToInt(arg), _, ammotype);
    return Plugin_Handled;
}
