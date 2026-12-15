/*
 * NS Surrender  v0.2
 * Team votes with /surrender or /gg. When enough of the team votes yes,
 * the team is wiped out so NS ends the round itself and the other team wins.
 *   Marines surrender -> command chairs + infantry portals destroyed, all marines killed
 *   Aliens surrender  -> hives destroyed, all aliens killed
 * A 20 second sweep re-kills anything rebuilt or respawned.
 *
 * Admins (flag d) skip the vote, timer and team minimum with /gg, or use
 * the console: amx_surrender <marine|alien>
 *
 * Cvars (put in amxx.cfg or server.cfg):
 *   ns_surrender_percent  "75"   % of the team that must vote
 *   ns_surrender_mintime  "1200" seconds into the round before voting opens
 *   ns_surrender_minteam  "1"    min HUMAN players on the team for voting to work
 *                                (bots aren't counted, so a lone human on a team of bots can surrender)
 *
 * Needs the ns module enabled in modules.ini.
 */

#include <amxmodx>
#include <amxmisc>
#include <ns>
#include <fakemeta>
#include <hamsandwich>

#define PLUGIN  "NS Surrender"
#define VERSION "0.2"

#define TEAM_MARINE 1
#define TEAM_ALIEN  2

new g_pcvPercent, g_pcvMinTime, g_pcvMinTeam
new bool:g_voted[33]
new g_sweepTeam, g_sweepCount
new bool:g_wasRound
new Float:g_roundStart

public plugin_init()
{
	register_plugin(PLUGIN, VERSION, "CybaPunk+AI")

	g_pcvPercent = register_cvar("ns_surrender_percent", "75")
	g_pcvMinTime = register_cvar("ns_surrender_mintime", "1200")
	g_pcvMinTeam = register_cvar("ns_surrender_minteam", "1")

	// admin force: amx_surrender <marine|alien>
	register_concmd("amx_surrender", "cmdAdminSurrender", ADMIN_BAN, "<marine|alien> - force a team to surrender")

	register_clcmd("say /surrender",      "cmdSurrender")
	register_clcmd("say_team /surrender", "cmdSurrender")
	register_clcmd("say /gg",             "cmdSurrender")
	register_clcmd("say_team /gg",        "cmdSurrender")

	// poll round state once a second (avoids relying on forward signatures)
	set_task(1.0, "taskRoundWatch", 0, _, _, "b")
}

public client_putinserver(id)
{
	g_voted[id] = false
}

public client_disconnected(id)
{
	g_voted[id] = false
}

public taskRoundWatch()
{
	new bool:inRound = bool:ns_round_in_progress()

	if (inRound && !g_wasRound)
	{
		// round just started
		g_roundStart = get_gametime()
		resetVotes()
	}
	else if (!inRound && g_wasRound)
	{
		resetVotes()
	}

	g_wasRound = inRound
}

resetVotes()
{
	for (new i = 1; i <= 32; i++)
		g_voted[i] = false
}

public cmdSurrender(id)
{
	new team = getTeam(id)

	if (team != TEAM_MARINE && team != TEAM_ALIEN)
	{
		client_print(id, print_chat, "[Surrender] You need to be on a team to vote.")
		return PLUGIN_HANDLED
	}

	// no surrender on Combat maps (applies to admins too; amx_surrender from the console still works)
	if (isCombatMap())
	{
		client_print(id, print_chat, "[Surrender] Surrender isn't available on Combat maps.")
		return PLUGIN_HANDLED
	}

	if (!ns_round_in_progress())
	{
		client_print(id, print_chat, "[Surrender] No round in progress.")
		return PLUGIN_HANDLED
	}

	// admins (flag d) skip the vote, timer and player minimum: instant surrender for their own team
	if (get_user_flags(id) & ADMIN_BAN)
	{
		new an[32]
		get_user_name(id, an, charsmax(an))
		client_print(0, print_chat, "[Surrender] Admin %s forced a surrender.", an)
		doSurrender(team)
		return PLUGIN_HANDLED
	}

	new Float:elapsed = get_gametime() - g_roundStart
	new minTime = get_pcvar_num(g_pcvMinTime)
	if (elapsed < float(minTime))
	{
		client_print(id, print_chat, "[Surrender] Too early. Voting opens in %d seconds.", floatround(float(minTime) - elapsed, floatround_ceil))
		return PLUGIN_HANDLED
	}

	new players = countTeam(team)
	if (players < get_pcvar_num(g_pcvMinTeam))
	{
		client_print(id, print_chat, "[Surrender] Not enough players on your team to vote.")
		return PLUGIN_HANDLED
	}

	if (g_voted[id])
	{
		client_print(id, print_chat, "[Surrender] You already voted.")
		return PLUGIN_HANDLED
	}

	g_voted[id] = true

	new votes  = countVotes(team)
	new needed = floatround(float(players) * float(get_pcvar_num(g_pcvPercent)) / 100.0, floatround_ceil)
	if (needed < 1)
		needed = 1

	new name[32]
	get_user_name(id, name, charsmax(name))

	new tn[12]
	teamNameStr(team, tn, charsmax(tn))

	client_print(0, print_chat, "[Surrender] %s voted to surrender (%s: %d/%d).", name, tn, votes, needed)

	if (votes >= needed)
		doSurrender(team)

	return PLUGIN_HANDLED
}

public cmdAdminSurrender(id, level, cid)
{
	if (!cmd_access(id, level, cid, 2))
		return PLUGIN_HANDLED

	if (!ns_round_in_progress())
	{
		console_print(id, "[Surrender] No round in progress.")
		return PLUGIN_HANDLED
	}

	new arg[16]
	read_argv(1, arg, charsmax(arg))

	if (equali(arg, "marine") || equali(arg, "marines"))
		doSurrender(TEAM_MARINE)
	else if (equali(arg, "alien") || equali(arg, "aliens"))
		doSurrender(TEAM_ALIEN)
	else
		console_print(id, "Usage: amx_surrender <marine|alien>")

	return PLUGIN_HANDLED
}

// get_user_team doesn't work in NS (no TeamInfo message), read the team off the entity instead
// NS: 0 = ready room, 1 = marines, 2 = aliens, 3 = spectator
getTeam(id)
{
	new t = pev(id, pev_team)

	if (t == TEAM_MARINE || t == TEAM_ALIEN)
		return t

	return 0
}

// Combat maps are the co_ ones (co_levelname). Check the map name as well as the module.
bool:isCombatMap()
{
	new map[32]
	get_mapname(map, charsmax(map))

	if (equali(map, "co_", 3))
		return true

	return bool:ns_is_combat()
}

countTeam(team)
{
	new n = 0
	for (new i = 1; i <= 32; i++)
	{
		// humans only: bots can't vote, so they don't count towards the threshold
		if (is_user_connected(i) && !is_user_bot(i) && getTeam(i) == team)
			n++
	}
	return n
}

countVotes(team)
{
	new n = 0
	for (new i = 1; i <= 32; i++)
	{
		if (g_voted[i] && is_user_connected(i) && getTeam(i) == team)
			n++
	}
	return n
}

stock teamNameStr(team, out[], len)
{
	copy(out, len, (team == TEAM_MARINE) ? "Marines" : "Aliens")
}

doSurrender(team)
{
	new tn[12]
	teamNameStr(team, tn, charsmax(tn))
	client_print(0, print_chat, "[Surrender] %s have surrendered, restarting round.", tn)

	// big centre-screen announcement (marines = blue, aliens = orange)
	if (team == TEAM_MARINE)
		set_hudmessage(80, 160, 255, -1.0, 0.25, 0, 0.0, 5.0, 0.2, 0.5, 4)
	else
		set_hudmessage(255, 140, 40, -1.0, 0.25, 0, 0.0, 5.0, 0.2, 0.5, 4)
	show_hudmessage(0, "%s HAVE SURRENDERED^nRESTARTING ROUND", tn)

	// a team only loses when its structures AND all its players are gone,
	// so kill both now, then keep sweeping for 20s in case anything comes back
	killStructures(team)
	if (team == TEAM_MARINE)
		zeroMarineRes()
	killTeam(team)

	g_sweepTeam = team
	g_sweepCount = 0
	remove_task(7734)
	set_task(1.0, "taskSweep", 7734, _, _, "b")

	resetVotes()
}

killStructures(team)
{
	if (team == TEAM_MARINE)
	{
		// marines only lose once the chairs AND infantry portals are gone
		killByClass("team_command")
		killByClass("team_infportal")
	}
	else
	{
		killByClass("team_hive")
	}
}

killByClass(const classname[])
{
	new ent = 0
	while ((ent = engfunc(EngFunc_FindEntityByString, ent, "classname", classname)) > 0)
	{
		if (pev_valid(ent))
			ExecuteHamB(Ham_TakeDamage, ent, 0, 0, 100000.0, 0)
	}
}

zeroMarineRes()
{
	for (new i = 1; i <= 32; i++)
	{
		if (is_user_connected(i) && getTeam(i) == TEAM_MARINE)
			ns_set_res(i, 0.0)
	}
}

// runs every second for up to 20s after a surrender
public taskSweep()
{
	g_sweepCount++

	if (!ns_round_in_progress() || g_sweepCount > 20)
	{
		remove_task(7734)
		return
	}

	killStructures(g_sweepTeam)
	if (g_sweepTeam == TEAM_MARINE)
		zeroMarineRes()
	killTeam(g_sweepTeam)
}

killTeam(team)
{
	for (new i = 1; i <= 32; i++)
	{
		if (is_user_alive(i) && getTeam(i) == team)
			dllfunc(DLLFunc_ClientKill, i)
	}
}
