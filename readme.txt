=====================================================================
 Lerk Spike 1.7  -  gives lerks the spikegun back
 For Natural Selection 3.3 / 3.2 with AMX Mod X 1.10
=====================================================================

 Original plugin (1.3) by Sandstorm, from the ns2amx days.
 Rebuilt as source for AMX Mod X 1.10 and NS 3.3 for The Umbra Core
 (Keeping The Past Playable).


---------------------------------------------------------------------
 WHAT IT DOES
---------------------------------------------------------------------

 When a player gestates into a lerk, they get the spikegun as well as
 their normal weapons (bite, spores, umbra, primal scream). It's the
 old "lerk spikes" setup from earlier NS versions.

 The plugin can also move the spikegun around on the weapon HUD, so
 it doesn't clash with bite. See lerkspike_mode below.

 Works on both ns_ and co_ maps.


---------------------------------------------------------------------
 REQUIREMENTS
---------------------------------------------------------------------

 - Natural Selection 3.3 (tested on 3.3 beta 9). Ran on 3.2.0 as well.
 - Metamod
 - AMX Mod X 1.10 (tested on 1.10.0.5474)
 - The AMXX "ns" module enabled (it normally is on an NS server)


---------------------------------------------------------------------
 INSTALL
---------------------------------------------------------------------

 1. Compile lerkspike.sma with the AMX Mod X 1.10 compiler. You can
    use compile.exe / compile.sh in addons/amxmodx/scripting/, or
    the online compiler on the AMX Mod X website. You'll get
    lerkspike.amxx.

 2. Upload lerkspike.amxx to:
        ns/addons/amxmodx/plugins/

 3. Open ns/addons/amxmodx/configs/plugins.ini and add this line:
        lerkspike.amxx

 4. Make sure the ns module is on. In
    ns/addons/amxmodx/configs/modules.ini the "ns" line must not
    have a ; in front of it.

 5. Restart the server, or change map.

 6. Check it loaded. In the server console, type:
        amx_plugins
    and look for "lerkspike 1.7". Or type:
        amx_cvar lerkspike_version
    It should say 1.7.


---------------------------------------------------------------------
 SETTINGS (CVARS)
---------------------------------------------------------------------

 To keep these settings, put them in ns/addons/amxmodx/configs/amxx.cfg.
 To change them live, use amx_cvar <name> <value>.

 lerkspike_enabled  1   1 = lerks get the spikegun
                        0 = off

 lerkspike_mode     3   Where spikes go on the weapon HUD:
                        0 = key 1, above bite
                        1 = key 1, below bite (bite moves up one)
                        2 = key 4, under primal scream
                        3 = key 5, on its own (recommended)

 lerkspike_bots     0   1 = bots get spikes too
                        0 = human lerks only
                        NS 3.3's built-in bots don't know lerks have
                        spikes, so leave this at 0 unless you want to
                        test it.

 lerkspike_debug    0   1 = write every weapon HUD entry to the AMXX
                        log when a player connects. Only for working
                        out HUD positions, so leave it at 0.

 IMPORTANT: a change to lerkspike_mode only shows up for a player
 after they reconnect (or type "retry"). The game sends the weapon
 HUD layout once, at connect.


---------------------------------------------------------------------
 NOTES
---------------------------------------------------------------------

 - Mode 3 is the one that's been played and tested the most. It
   doesn't touch any other weapon. Marines' key 5 holds the grenade
   and mine at positions 0 and 1, and spikes sit at position 2, so
   nothing overlaps. Marines never get spikes anyway.

 - Only lerks get the spikegun. Other lifeforms see no change.

 - The plugin doesn't use files, admin commands, sockets or anything
   outside the game. It just gives the weapon and adjusts the HUD.


---------------------------------------------------------------------
 VERSION HISTORY
---------------------------------------------------------------------

 1.3  Original by Sandstorm (compiled .amx, ns2amx compatibility).
      Broken on AMXX 1.10: the HUD move never ran.
 1.4-1.6  Rebuilt from scratch as .sma for AMXX 1.10 / NS 3.3.
      HUD positions fixed for NS 3.3. lerkspike_mode and
      lerkspike_debug added.
 1.7  Added lerkspike_bots (bots skipped by default).
