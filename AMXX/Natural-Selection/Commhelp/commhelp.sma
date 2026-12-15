/*
*   Comm Help v1.0
*   Type /help (or /commands) in chat to see the bot commander commands.
*
*   The text comes from:  ns/addons/amxmodx/configs/commhelp.txt
*   Edit that file any time, no recompile needed.
*
*   Shows the list in a MOTD window AND prints it to the player's console
*   (in case the MOTD window doesn't show).
*
*   Cvars:
*     amx_commhelp_advert 1     - remind players about /help after they join
*/

#include <amxmodx>
#include <amxmisc>

#define PLUGIN  "Comm Help"
#define VERSION "1.0"
#define AUTHOR  "CybaPunk"

#define HELP_FILE "addons/amxmodx/configs/commhelp.txt"

new p_advert

public plugin_init()
{
	register_plugin(PLUGIN, VERSION, AUTHOR)

	register_clcmd("say /help", "cmd_help")
	register_clcmd("say_team /help", "cmd_help")
	register_clcmd("say /commands", "cmd_help")
	register_clcmd("say_team /commands", "cmd_help")
	register_clcmd("commhelp", "cmd_help") // console command too

	p_advert = register_cvar("amx_commhelp_advert", "1")
}

public client_putinserver(id)
{
	if (get_pcvar_num(p_advert) && !is_user_bot(id))
		set_task(25.0, "task_advert", id)
}

public client_disconnected(id)
{
	remove_task(id)
}

public task_advert(id)
{
	if (is_user_connected(id))
		client_print(id, print_chat, "[Server] Type /help to see the bot commander commands.")
}

public cmd_help(id)
{
	if (!file_exists(HELP_FILE))
	{
		client_print(id, print_chat, "[Server] Help file missing: %s", HELP_FILE)
		return PLUGIN_HANDLED
	}

	// MOTD window
	show_motd(id, HELP_FILE, "Bot Commander Commands")

	// Console copy
	new line[192], len, i = 0
	console_print(id, "")
	while (read_file(HELP_FILE, i++, line, charsmax(line), len))
		console_print(id, "%s", line)
	console_print(id, "")

	client_print(id, print_chat, "[Server] Command list shown. Also printed in your console (~).")
	return PLUGIN_HANDLED
}
