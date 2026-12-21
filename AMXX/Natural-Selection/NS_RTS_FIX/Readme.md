# NS Roll the Dice (fixed)

Players type `rtd` or `rollthedice` in chat to roll for a random prize, good or bad.

This is the original NS Roll the Dice 0.9.0 with one bug fixed and `rtd` added as a chat command. Everything else works as the original authors wrote it.

**Version:** 0.9.0 (fix)
**Original authors:** White Panther and mICKE
**Fix and `rtd` command:** code by Claude (Anthropic's AI), idea by CybaPunk

## What was changed

Prize messages stopped at the first empty player slot, so on a server that wasn't full, players in higher slots never saw them. Now everyone on a team gets them.

The fix is one word in `print_to_client`: `return` became `continue`.

Players can also type `rtd` to roll, on top of the original commands.

The plugin still reports itself as 0.9.0, so go by the `ns_rtd_fix` filename to tell it from the original.

## Requirements

- A Natural Selection server (running on NS 3.3 beta 9)
- Metamod and AMX Mod X (running on 1.10)
- The Engine, FakeMeta and NS modules that come with AMX Mod X

## Files

| File | Goes in |
|---|---|
| `ns_rtd_fix.amxx` | `ns/addons/amxmodx/plugins/` |
| `ns_rtd_fix.sma` | Source code, not needed on the server |

## Install

1. If there's no `ns_rtd_fix.amxx` here, compile `ns_rtd_fix.sma` with the AMX Mod X web compiler.
2. Copy `ns_rtd_fix.amxx` to `ns/addons/amxmodx/plugins/`.
3. Add this line to the end of `ns/addons/amxmodx/configs/plugins.ini`:

   ```
   ns_rtd_fix.amxx
   ```

4. If the original Roll the Dice is listed there too, remove its line. Only run one of them.
5. Change map or restart the server.
6. Run `amxx plugins` in the server console. NS Roll the Dice should show as `running`.

## Player commands

Type these in chat or team chat, with no `/` and all in lowercase.

| Command | What it does |
|---|---|
| `rtd`, `rollthedice`, `rolldice` or `roll the dice` | Roll for a prize |
| `vote_rtd`, `vote_roll` or `vote_dice` | Start a vote to turn Roll the Dice on or off |

## Admin commands

These need the `m` access flag (`ADMIN_LEVEL_A`).

| Command | What it does |
|---|---|
| `amx_rollthedice on` / `off` | Turns Roll the Dice on or off |
| `amx_rollthedice_cvar list` | Lists every setting and its current value |
| `amx_rollthedice_cvar <setting> <value>` | Changes a setting |

## Prizes

- **Good:** godmode, noclip, speed boost, stealth, 1000 health (1700 for onos), super armour
- **Bad:** slowed down, drunk, 1 health, slapped, slap disease, instant death, time bomb, buried
- **Just for fun:** glowing, throwing chickens (or headcrabs), nothing at all
- **Gear:** heavy armour, jetpack, weapons, or another lifeform's abilities for aliens. One of these rolls swaps your weapon for a crappy one.

## Settings

Put these in `ns/addons/amxmodx/configs/amxx.cfg`:

| Cvar | Default | What it does |
|---|---|---|
| `rtd_play_mode` | `3` | Where it runs: `1` = co_ maps, `2` = ns_ maps, `3` = both, `4` = admins only |
| `rtd_vote_mode` | `1` | Who can vote: `0` = off, `1` = co_ maps, `2` = ns_ maps, `3` = both, `4` = admins only |
| `rtd_time` | `90` | Seconds between rolls |
| `rtd_god_time` | `15` | Godmode seconds. `0` disables the prize. |
| `rtd_noclip_time` | `10` | Noclip seconds. `0` disables the prize. |
| `rtd_stealth_time` | `0` | Stealth seconds. See Known quirks. |
| `rtd_drunken_time` | `0` | Drunk seconds. `0` = no time limit. |
| `rtd_timebomb_time` | `15` | Seconds until the time bomb explodes |
| `rtd_timebomb_range` | `400` | Time bomb radius |
| `rtd_speed_boost` | `130` | Speed added by the speed boost |
| `rtd_speed_reduce` | `80` | Speed taken off by the slowdown |
| `rtd_chicks` | `200` | Number of chickens shown in the prize message |
| `rtd_slap_each_sec` | `5` | Seconds between slap disease slaps |

There are also damage settings for each class (`rtd_..._slap_dmg` and `rtd_..._slap_disease`). Use `amx_rollthedice_cvar list` to see them.

To keep it off normal NS maps, use:

```
rtd_play_mode 1
```

## Known quirks

These come from the original and were left alone:

- **Stealth does nothing by default.** `0` is meant to be "no time limit", but the code skips the prize, so the player gets nothing and no message. Set `rtd_stealth_time` to `2` or higher to make it work.
- **Votes are hard to pass with bots.** A vote needs half of everyone on the server, and bots count towards that total but don't vote.
- **The chicken count is only text.** `rtd_chicks` changes the message, but 100 are always thrown.
- **Drunk may not move players.** It relies on sending movement commands to the player's game, which newer Half-Life versions can block.

## Troubleshooting

- **"Roll the Dice is disabled or not allowed in current play mode":** check `rtd_play_mode`, or turn it back on with `amx_rollthedice on`.
- **`bad load` in `amxx plugins`:** recompile `ns_rtd_fix.sma` with the compiler that matches your AMX Mod X version.

## Credits

- **White Panther and mICKE:** original plugin
- **Depot, CheesyPeteza and Ludwig van:** credited by the original authors for their help and code
- **Claude (Anthropic's AI):** wrote the prize message fix, the `rtd` command and this README
- **CybaPunk:** had the idea for this version and runs it on The Umbra Core For The Rose Tinted Society Gaming Community
  

Original Version Can Always Be Obtained Here https://forums.alliedmods.net/showthread.php?p=68761

## Support

Provided as is, with no support.
