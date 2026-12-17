Map List Generator

An AMX Mod X plugin that writes mapcycle.txt for you. Each time the server starts, it scans the maps folder and lists every map it finds, sorted A-Z.

Upload a new map, restart the server and it's in the rotation.

Version: 1.0
Author: Claude + CybaPunk

Based on Random Mapcycle 2.1, with no shuffle.

Requirements
A Counter-Strike 1.6 server
Metamod and AMX Mod X (built with the 1.8 compiler)

No extra AMX Mod X modules are needed.

Files
File	Goes in
maplist_gen.amxx	cstrike/addons/amxmodx/plugins/
maplist_gen.sma	Source code, not needed on the server
Before you install

This plugin overwrites mapcycle.txt every time the server starts. Any changes you make to that file by hand will be lost on the next restart.

The first time it runs, it copies your original list to mapcycle_backup.txt. It only does this once, and it never overwrites an existing backup.

Install
If there's no maplist_gen.amxx here, compile maplist_gen.sma with the AMX Mod X web compiler.
Copy maplist_gen.amxx to cstrike/addons/amxmodx/plugins/.
Add this line to the end of cstrike/addons/amxmodx/configs/plugins.ini:
maplist_gen.amxx
Restart the server.
Run amxx plugins in the server console. Map List Generator should show as running.
Open cstrike/mapcycle.txt and check that your maps are listed.
How it works

On server startup, the plugin:

Backs up mapcycle.txt to mapcycle_backup.txt, if there's no backup yet.
Scans cstrike/maps/ for .bsp files.
Skips duplicates and any map the server says isn't valid.
Sorts the list A-Z, ignoring upper and lower case.
Writes the list to mapcycle.txt.

It runs once per server startup, not on every map change. If it finds no maps, it leaves mapcycle.txt alone.

Adding and removing maps
Add a map: upload the .bsp to cstrike/maps/ and restart the server.
Remove a map: move or delete its .bsp and restart the server. Every valid map in the folder is included, and there's no exclude list.

To update the list without a restart, run this in the server console and then change map:

mlg_done 0
Limits
Up to 2048 maps. To raise this, change MAX_MAPS in maplist_gen.sma and recompile.
Map names can be up to 31 characters.
It always writes to mapcycle.txt. If your server's mapcyclefile setting points to another file, the list won't be used.
Uninstall
Remove maplist_gen.amxx from plugins.ini, or put a ; in front of it.
To get your old list back, copy the contents of mapcycle_backup.txt into mapcycle.txt.
Restart the server.
Troubleshooting

Messages from this plugin start with [MLG] in the AMX Mod X logs, in cstrike/addons/amxmodx/logs/.

"No maps found": there are no valid .bsp files in cstrike/maps/.
"Couldn't write mapcycle.txt": the server doesn't have permission to change the file. Check that it isn't read-only.
"Hit MAX_MAPS": you have more maps than the limit. See Limits above.
A new map isn't listed: restart the server, and check the file is in cstrike/maps/ and ends in .bsp.
Support

Provided as is, with no support.
