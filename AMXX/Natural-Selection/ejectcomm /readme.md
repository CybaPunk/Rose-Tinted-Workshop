# Eject Commander

Lets an admin force the commander out of the command chair, with no vote needed. Works on real players and bots.

**Version:** 1.0
**Author:** code by Claude (Anthropic's AI), idea by CybaPunk

## Requirements

- A Natural Selection server (running on NS 3.3 beta 9)
- Metamod and AMX Mod X (running on 1.10)
- The FakeMeta and NS modules that come with AMX Mod X

## Files

| File | Goes in |
|---|---|
| `ejectcomm.amxx` | `ns/addons/amxmodx/plugins/` |
| `ejectcomm.sma` | Source code, not needed on the server |

## Install

1. If there's no `ejectcomm.amxx` here, compile `ejectcomm.sma` with the AMX Mod X web compiler.
2. Copy `ejectcomm.amxx` to `ns/addons/amxmodx/plugins/`.
3. Add this line to the end of `ns/addons/amxmodx/configs/plugins.ini`. It has to match the file name exactly.

   ```
   ejectcomm.amxx
   ```

4. Change map or restart the server.
5. Run `amxx plugins` in the server console. Eject Commander should show as `running`.

## Commands

These need the `c` access flag (`ADMIN_KICK`).

| Command | Where | What it does |
|---|---|---|
| `/ejectcomm` | Chat or team chat | Ejects the commander on every team |
| `amx_ejectcomm` | Console or rcon | Same as `/ejectcomm` |
| `amx_ejectcomm 1` | Console or rcon | Ejects only team 1's commander (marines) |
| `amx_ejectcomm 2` | Console or rcon | Ejects only team 2's commander, for maps where that team has one |

Everyone sees a chat message saying who was ejected and by which admin. It's also written to the AMX Mod X log.

## Settings

Put this in `ns/addons/amxmodx/configs/amxx.cfg`:

| Cvar | Default | What it does |
|---|---|---|
| `amx_ejectcomm_block` | `60` | Seconds an ejected player is kept out of the chair. `0` turns the block off. |

If they get back in too early, they're put straight out again and told how long is left. The block is cleared if they leave the server or the map changes.

## How it works

The plugin runs the game's own `stopcommandermode` command for the player, the same one their game sends when they leave the chair themselves.

## Troubleshooting

- **"No commander found":** nobody is in the chair on that team. Combat (co_) maps don't have a commander.
- **"You don't have access to that":** the admin is missing the `c` flag in `users.ini`.
- **`bad load` in `amxx plugins`:** recompile `ejectcomm.sma` with the compiler that matches your AMX Mod X version.

## Credits

- **Claude (Anthropic's AI):** wrote the plugin and this README
- **CybaPunk:** had the idea, tested it and runs it on The Umbra Core For The Rose Tinted Society Community

## Support

Provided as is, with no support.
