/*
*   Eject Commander v1.0
*   Admin tool to force the commander out of the chair, no vote needed.
*
*   Commands:
*     amx_ejectcomm            - eject the commander on every team
*     amx_ejectcomm <1|2>      - eject only the commander on that team
*     say /ejectcomm           - same as amx_ejectcomm (admins only)
*
*   Cvars:
*     amx_ejectcomm_block 60   - seconds an ejected player is blocked from
*                                re-entering the chair (0 = no block)
*
*   Access: ADMIN_KICK (flag "c")
*/

#include <amxmodx>
#include <amxmisc>
#include <fakemeta>
#include <ns>

#define PLUGIN  "Eject Commander"
#define VERSION "1.0"
#define AUTHOR  "CybaPunk+AI"

#define TASK_REEJECT 7310

new g_pBlockTime
new Float:g_fBlockedUntil[33]

public plugin_init()
{
	register_plugin(PLUGIN, VERSION, AUTHOR)

	register_concmd("amx_ejectcomm", "cmd_eject", ADMIN_KICK, "[team 1/2] - force the commander out of the chair")
	register_clcmd("say /ejectcomm", "cmd_say_eject")
	register_clcmd("say_team /ejectcomm", "cmd_say_eject")

	g_pBlockTime = register_cvar("amx_ejectcomm_block", "60")
}

public client_disconnected(id)
{
	g_fBlockedUntil[id] = 0.0
	remove_task(TASK_REEJECT + id)
}

// Console / rcon command
public cmd_eject(id, level, cid)
{
	if (!cmd_access(id, level, cid, 1))
		return PLUGIN_HANDLED

	new team = 0
	if (read_argc() > 1)
	{
		new arg[4]
		read_argv(1, arg, charsmax(arg))
		team = str_to_num(arg)
	}

	new ejected = eject_commanders(id, team)

	if (!ejected)
		console_print(id, "[EjectComm] No commander found%s.", team ? " on that team" : "")
	else
		console_print(id, "[EjectComm] Ejected %d commander(s).", ejected)

	return PLUGIN_HANDLED
}

// Chat command
public cmd_say_eject(id)
{
	if (!access(id, ADMIN_KICK))
	{
		client_print(id, print_chat, "[EjectComm] You don't have access to that.")
		return PLUGIN_HANDLED
	}

	if (!eject_commanders(id, 0))
		client_print(id, print_chat, "[EjectComm] No commander found.")

	return PLUGIN_HANDLED
}

eject_commanders(admin, team)
{
	new count, adminName[32], commName[32]

	if (admin)
		get_user_name(admin, adminName, charsmax(adminName))
	else
		copy(adminName, charsmax(adminName), "SERVER")

	new maxp = get_maxplayers()
	for (new i = 1; i <= maxp; i++)
	{
		if (!is_user_connected(i))
			continue
		if (ns_get_class(i) != CLASS_COMMANDER)
			continue
		if (team && pev(i, pev_team) != team)
			continue

		force_out(i)

		new Float:block = get_pcvar_float(g_pBlockTime)
		if (block > 0.0)
			g_fBlockedUntil[i] = get_gametime() + block

		get_user_name(i, commName, charsmax(commName))
		client_print(0, print_chat, "[EjectComm] %s was ejected from the command chair by %s.", commName, adminName)
		log_amx("%s ejected commander %s", adminName, commName)

		count++
	}
	return count
}

force_out(id)
{
	// Same command the client sends when leaving the chair, executed server-side.
	// Works on real players and bots.
	engclient_cmd(id, "stopcommandermode")
}

// NS module forward: fires when a player's class changes
public client_changeclass(id, newclass, oldclass)
{
	if (newclass != CLASS_COMMANDER)
		return

	if (get_gametime() < g_fBlockedUntil[id])
	{
		// Don't eject inside the forward itself, do it a tick later
		set_task(0.1, "task_reeject", TASK_REEJECT + id)
	}
}

public task_reeject(taskid)
{
	new id = taskid - TASK_REEJECT
	if (!is_user_connected(id) || ns_get_class(id) != CLASS_COMMANDER)
		return

	force_out(id)

	new secs = floatround(g_fBlockedUntil[id] - get_gametime(), floatround_ceil)
	client_print(id, print_chat, "[EjectComm] You were ejected. You can't command for another %d seconds.", secs)
}
