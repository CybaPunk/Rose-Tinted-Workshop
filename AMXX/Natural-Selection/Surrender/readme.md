# NS Surrender

An AMX Mod X plugin for Natural Selection servers. Players type `/gg` in chat to vote to surrender. If enough of the team votes, the round ends and the other team wins.

**Version:** 0.2
**Author:** CybaPunk+AI

## Requirements

- A Natural Selection server (running on NS 3.3 beta 9)
- Metamod and AMX Mod X (running on 1.10)
- These AMX Mod X modules: `ns`, `fakemeta` and `hamsandwich`

## Files

| File | Goes in |
|---|---|
| `surrender.amxx` | `ns/addons/amxmodx/plugins/` |
| `surrender.sma` | Source code, not needed on the server |

## Install

1. If there's no `surrender.amxx` here, compile `surrender.sma` with the AMX Mod X web compiler.
2. Copy `surrender.amxx` to `ns/addons/amxmodx/plugins/`.
3. Add this line to the end of `ns/addons/amxmodx/configs/plugins.ini`:

   ```
   surrender.amxx
   ```

4. Open `ns/addons/amxmodx/configs/modules.ini` and make sure `ns` doesn't have a `;` in front of it.
5. Change map or restart the server.
6. Run `amxx plugins` in the server console. NS Surrender should show as `running`.

## Player commands

| Command | Where | What it does |
|---|---|---|
| `/gg` | Chat or team chat | Votes to surrender |
| `/surrender` | Chat or team chat | Same as `/gg` |

By default:

- Voting opens 20 minutes into the round.
- 75% of the team has to vote.
- Only human players count. Bots are ignored, so one player on a team of bots can surrender alone.
- Voting is turned off on Combat (`co_`) maps.

## Admin commands

These need admin flag `d`.

| Command | Where | What it does |
|---|---|---|
| `/gg` or `/surrender` | Chat or team chat | Surrenders your own team straight away, with no vote or timer |
| `amx_surrender marine` | Console | Forces the marines to surrender |
| `amx_surrender alien` | Console | Forces the aliens to surrender |

A round has to be in progress. `amx_surrender` also works on Combat maps, but the chat commands don't.

## Settings

The defaults are built in. To change one, put it in `ns/addons/amxmodx/configs/amxx.cfg`:

| Cvar | Default | What it does |
|---|---|---|
| `ns_surrender_percent` | `75` | Percentage of the team that has to vote |
| `ns_surrender_mintime` | `1200` | Seconds into the round before voting opens |
| `ns_surrender_minteam` | `1` | Minimum human players on the team for voting to work |

For example, to open voting after 10 minutes:

```
ns_surrender_mintime "600"
```

## What happens on a surrender

The plugin wipes out the surrendering team so that NS ends the round itself.

- **Marines:** command chairs and infantry portals are destroyed, resources are set to zero and all marines are killed.
- **Aliens:** hives are destroyed and all aliens are killed.

It repeats this every second for up to 20 seconds, in case anything is rebuilt or anyone respawns. Players on the surrendering team may get a death added to their score.

## Troubleshooting

- **"Too early" in chat:** voting hasn't opened yet. Lower `ns_surrender_mintime` if you want it sooner.
- **"No round in progress" in chat:** wait for the round to start.
- **Nothing happens on `/gg`:** run `amxx plugins` and check that NS Surrender is listed as `running`.
- **`bad load` in `amxx plugins`:** check the modules listed under Requirements are enabled, then recompile `surrender.sma` with the compiler that matches your AMX Mod X version.

## Support

Provided as is, with no support.
