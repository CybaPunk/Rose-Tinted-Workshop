/*
 * Lerk Spike 1.7 - gives lerks the spikegun back
 * Original 1.3 by Sandstorm (ns2amx era), rebuilt for AMX Mod X 1.10 / NS 3.3
 *
 * Cvars:
 *   lerkspike_enabled 1   - 1 = give lerks the spikegun, 0 = off
 *   lerkspike_mode    3   - where spikes go on the HUD:
 *                           0 = key 1, above bite
 *                           1 = key 1, below bite
 *                           2 = key 4, under primal scream
 *                           3 = key 5, on its own at the end
 *   lerkspike_debug   0   - 1 = log every WeaponList entry to the AMXX log
 *   lerkspike_bots    0   - 1 = bots get spikes too (NS 3.3 bot AI may not handle it)
 *
 * HUD changes only apply to players when they (re)connect.
 */

#include <amxmodx>
#include <ns>

#define WEAPON_SPIKE_ID 4   // weapon_spikegun

new g_pEnabled, g_pMode, g_pDebug, g_pBots

public plugin_init()
{
	register_plugin("lerkspike", "1.7", "Sandstorm / fixed")

	g_pEnabled = register_cvar("lerkspike_enabled", "1")
	g_pMode    = register_cvar("lerkspike_mode", "3")
	g_pDebug   = register_cvar("lerkspike_debug", "0")
	g_pBots    = register_cvar("lerkspike_bots", "0")
	register_cvar("lerkspike_version", "1.7", FCVAR_SERVER|FCVAR_SPONLY)

	// Lerk gets bite (weapon id 6) when it gestates/spawns -> hand out the spikegun
	register_event("WeapPickup", "lerkspawn", "b", "1=6")

	// Move spikes on the HUD (see lerkspike_mode)
	register_message(get_user_msgid("WeaponList"), "movespike")
}

public lerkspawn(id)
{
	if (!get_pcvar_num(g_pEnabled) || !is_user_alive(id))
		return PLUGIN_CONTINUE

	if (ns_get_class(id) != CLASS_LERK)
		return PLUGIN_CONTINUE

	// NS 3.3 bots don't know lerks have spikes - keep it off them unless asked
	if (is_user_bot(id) && !get_pcvar_num(g_pBots))
		return PLUGIN_CONTINUE

	if (!(user_weapon_bits(id) & (1 << WEAPON_SPIKE_ID)))
		ns_give_item(id, "weapon_spikegun")

	return PLUGIN_CONTINUE
}

public movespike(msg_id, msg_dest, msg_entity)
{
	new name[32]
	get_msg_arg_string(1, name, charsmax(name))

	if (get_pcvar_num(g_pDebug))
		log_amx("[lerkspike] WeaponList -> %s | slot %d | pos %d | id %d",
			name, get_msg_arg_int(6), get_msg_arg_int(7), get_msg_arg_int(8))

	new mode = get_pcvar_num(g_pMode)

	// NS 3.3 defaults: bite2gun = slot 0 pos 9, primalscream = slot 3 pos 4,
	// slot 4 (key 5) only holds marine grenade/mine (pos 0/1)
	if (equal(name, "weapon_spikegun"))
	{
		switch (mode)
		{
			case 0: { set_msg_arg_int(6, ARG_BYTE, 0); set_msg_arg_int(7, ARG_BYTE, 8); } // key 1, above bite
			case 1: { set_msg_arg_int(6, ARG_BYTE, 0); set_msg_arg_int(7, ARG_BYTE, 9); } // key 1, below bite
			case 2: { set_msg_arg_int(6, ARG_BYTE, 3); set_msg_arg_int(7, ARG_BYTE, 9); } // key 4, under primal scream
			default: { set_msg_arg_int(6, ARG_BYTE, 4); set_msg_arg_int(7, ARG_BYTE, 2); } // key 5, own slot at the end
		}
	}
	else if (mode == 1 && equal(name, "weapon_bite2gun"))
	{
		// Shift bite up one so spikes can sit underneath
		// (pos 8 is the grenade launcher's - marine only, never clashes on a lerk)
		set_msg_arg_int(7, ARG_BYTE, 8)
	}
	return PLUGIN_CONTINUE
}

stock user_weapon_bits(id)
{
	new w[32], num, bits
	get_user_weapons(id, w, num)
	for (new i = 0; i < num; i++)
		bits |= (1 << w[i])
	return bits
}
