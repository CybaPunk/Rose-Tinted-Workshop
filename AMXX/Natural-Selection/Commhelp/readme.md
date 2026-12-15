Comm Help

An AMX Mod X plugin for Natural Selection servers. Players type /help in chat to see the list of bot commander commands.

The list is read from a text file, so you can change it any time without recompiling.

Version: 1.0
Author: CybaPunk+AI

Requirements
A Natural Selection server (running on NS 3.3 beta 9)
Metamod and AMX Mod X (running on 1.10)
Files
File	Goes in
commhelp.amxx	ns/addons/amxmodx/plugins/
commhelp.txt	ns/addons/amxmodx/configs/
commhelp.sma	Source code, not needed on the server
Install
If there's no commhelp.amxx here, compile commhelp.sma with the AMX Mod X web compiler.
Copy commhelp.amxx to ns/addons/amxmodx/plugins/.
Copy commhelp.txt to ns/addons/amxmodx/configs/.
Add this line to the end of ns/addons/amxmodx/configs/plugins.ini:
commhelp.amxx
Change map or restart the server.
Run amxx plugins in the server console. Comm Help should show as running.
Commands
Command	Where	What it does
/help	Chat or team chat	Shows the command list
/commands	Chat or team chat	Same as /help
commhelp	Player's console	Same as /help

The list is sent as a MOTD window and also printed to the player's console. If no window appears, open the console with ~ to read it.

Settings

Put this in ns/addons/amxmodx/configs/amxx.cfg:

Cvar	Default	What it does
amx_commhelp_advert	1	Reminds players about /help 25 seconds after they join. Set to 0 to turn it off.
Editing the list

Edit ns/addons/amxmodx/configs/commhelp.txt. Use plain text and keep it short. Example:

=== BOT COMMANDER COMMANDS ===
Type these in normal chat.
Stand where you want it dropped.

comm tf        Turret Factory
comm turret    Turret (next to a built TF)
comm welder    Welder
comm shotgun   Shotgun
comm mines     Mines

The plugin only displays this list. The commands themselves are handled by the bot commander, so they need a server with bots that support them.

Troubleshooting
"Help file missing" in chat: commhelp.txt isn't in ns/addons/amxmodx/configs/, or the name is wrong.
Nothing happens on /help: run amxx plugins and check that Comm Help is listed as running.
bad load in amxx plugins: recompile commhelp.sma with the compiler that matches your AMX Mod X version.
Support

Provided as is, with no support.
