/*
 * ============================================================================
 *
 *  SourceMod Project Base
 *
 *  File:          wrappers.inc
 *  Type:          Base
 *  Description:   Contains simple native wrappers for the plugin.
 *
 *  Copyright (C) 2009-2011  Greyscale
 *
 *  This program is free software: you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation, either version 3 of the License, or
 *  (at your option) any later version.
 *
 *  This program is distributed in the hope that it will be useful,
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *  GNU General Public License for more details.
 *
 *  You should have received a copy of the GNU General Public License
 *  along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * ============================================================================
 */

/**
 * Wrappers for some non-client specific print natives that will prefix project-specific text on each message.
 * These should only be used if the plugin name needs to be prefixed onto the message. 
 */

stock Project_PrintToServer(const String:text[], any:...)
{
    decl String:formatted[512];
    VFormat(formatted, sizeof(formatted), text, 2);
    Format(formatted, sizeof(formatted), PROJECT_SERVER_PREFIX);
    PrintToServer(formatted);
}

/**
 * Wrapper of CreateConVar to prefix the cvars with the project's shortname.
 * Use <prefix> in the description to print the value of PROJECT_CVAR_PREFIX.
 * 
 * See native CreateConVar.
 */
stock Handle:Project_CreateConVar(const String:name[], const String:defaultValue[], const String:description[]="", flags=0, bool:hasMin=false, Float:min=0.0, bool:hasMax=false, Float:max=0.0)
{
    decl String:project_cvarname[64];
    Format(project_cvarname, sizeof(project_cvarname), "%s_%s", PROJECT_CVAR_PREFIX, name);
    
    // If the cvar exists, don't create it, return its handle.
    // This is useful because if multiple parts of the project create the same cvar, they can share the one that already exists.
    new Handle:cvar = FindConVar(project_cvarname);
    if (cvar != INVALID_HANDLE)
        return cvar;
    
    // Replace the define name with the actual cvar prefix.
    decl String:fmtdescription[1024];
    strcopy(fmtdescription, sizeof(fmtdescription), description);
    ReplaceString(fmtdescription, sizeof(fmtdescription), "<prefix>", PROJECT_CVAR_PREFIX, false);
    
    return CreateConVar(project_cvarname, defaultValue, fmtdescription, flags, hasMin, min, hasMax, max);
}

/**
 * Wrapper of RegServerCmd to prefix the commands with the project's shortname.
 * Use <prefix> in the description to print the value of PROJECT_CMD_PREFIX.
 * 
 * See native RegServerCmd.
 */
stock Project_RegServerCmd(const String:cmd[], SrvCmd:callback, const String:description[]="", flags=0)
{
    decl String:project_cmdname[64];
    Format(project_cmdname, sizeof(project_cmdname), "%s_%s", PROJECT_CMD_PREFIX, cmd);
    
    // Replace the define name with the actual server cmd prefix.
    decl String:fmtdescription[1024];
    strcopy(fmtdescription, sizeof(fmtdescription), description);
    ReplaceString(fmtdescription, sizeof(fmtdescription), "<prefix>", PROJECT_CMD_PREFIX, false);
    
    RegServerCmd(project_cmdname, callback, fmtdescription, flags);
}

/**
 * Wrapper of RegConsoleCmd to prefix the commands with the project's shortname.
 * 
 * See native RegConsoleCmd.
 */
stock Project_RegConsoleCmd(const String:cmd[], ConCmd:callback, const String:description[]="", flags=0)
{
    decl String:project_cmdname[64];
    Format(project_cmdname, sizeof(project_cmdname), "%s_%s", PROJECT_CMD_PREFIX, cmd);
    
    // Replace the define name with the actual server cmd prefix.
    decl String:fmtdescription[1024];
    strcopy(fmtdescription, sizeof(fmtdescription), description);
    ReplaceString(fmtdescription, sizeof(fmtdescription), "<prefix>", PROJECT_CMD_PREFIX, false);
    
    RegConsoleCmd(project_cmdname, callback, fmtdescription, flags);
}

/**
 * Event data are any-typed arrays that may hold a string: its bytes packed 4 per cell, the way the old compilers
 * let strcopy and GetEventString write into them. Current compilers no longer accept an any[] where a char[] is
 * expected, so these two copy a string into and out of that layout explicitly.
 */

/**
 * Copies a string into an any-typed array (4 bytes per cell).
 * 
 * @param dest      The any-typed array.
 * @param cells     Size of dest, in cells.
 * @param source    The string to copy.
 */
stock Project_StringToCells(any:dest[], cells, const String:source[])
{
    new maxbytes = cells * 4 - 1;
    new i;
    for (new c = 0; c < cells; c++)
        dest[c] = 0;
    for (i = 0; i < maxbytes && source[i]; i++)
        dest[i / 4] |= (source[i] & 0xFF) << ((i % 4) * 8);
}

/**
 * Copies a string out of an any-typed array (4 bytes per cell).
 * 
 * @param source    The any-typed array.
 * @param cells     Size of source, in cells.
 * @param dest      Output string.
 * @param maxlen    Size of dest.
 */
stock Project_CellsToString(const any:source[], cells, String:dest[], maxlen)
{
    new i;
    for (i = 0; i < maxlen - 1 && i < cells * 4; i++)
    {
        dest[i] = (source[i / 4] >> ((i % 4) * 8)) & 0xFF;
        if (!dest[i])
            break;
    }
    dest[i] = 0;
}
