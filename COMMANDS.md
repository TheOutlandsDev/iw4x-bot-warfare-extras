# IW4x / MW2 bot command guide

These commands describe the installed local Bot Warfare 2.3.0 customization and the supplied presets. Some options are read at map initialization, bot initialization, or the next periodic difficulty refresh. Restart the map or respawn bots when a change is not applied immediately. Use the host/server console. Game startup, IW4x compatibility, and menu access were not runtime-tested during preparation.

## Load the mod and preset

Load `mp_bots` through your IW4x mod selection, or use the IW4x launch argument `+set fs_game mods/mp_bots` with your existing launcher. After placing the preset files alongside the generated IWD, run:

```text
exec randomPUB.cfg
map mp_rust
```

`exec pub_lobby_bots.cfg` is an alias for `exec randomPUB.cfg`. The preset targets 12 total combatants and pulses 11 additions for a one-human lobby. Re-executing that pulse in an existing lobby can request extra bots before the fill loop corrects it. Existing host capacity, teams, and game mode still determine the resulting lobby.

The menu watches `+actionslot 2`. The preset's comment says M, but the cfg does not bind that key. To explicitly use M:

```text
bind M "+actionslot 2"
set bots_main_menu 1
```

This replaces the existing M binding. The menu also checks host access. These commands do not grant host privileges.

## Fill, teams, and difficulty

| Command | Local implementation meaning |
|---|---|
| `set bots_main 1` | Enable Bot Warfare at initialization. |
| `set bots_manage_add 5` | Request five bot additions; the manager resets this pulse. |
| `set bots_manage_fill 12` | Maintain a target fill of 12 under the selected fill mode. |
| `set bots_manage_fill_mode 0` | Count everyone, rather than just bots. |
| `set bots_manage_fill_mode 1` | Count only bots. |
| `set bots_manage_fill_kick 1` | Remove excess bots when fill is exceeded. |
| `set bots_manage_fill_spec 1` | Include spectators in fill counting. |
| `set bots_manage_fill_watchplayers 0` | Disable the player-presence fill rule. |
| `set bots_team autoassign` | Use automatic team assignment. |
| `set bots_team_force 0` | Leave forced team switching disabled. |
| `set bots_skill 0` | Choose random base skill within configured min/max. |
| `set bots_skill_min 3` / `set bots_skill_max 6` | Preset base-skill range. Personality/learning/style can alter behavior further. |
| `set bots_skill 1` through `set bots_skill 7` | Fixed base skill from easiest to hardest. |
| `set bots_loadout_rank 0` | Randomize rank; the preset comment specifies ranks 1-70. |
| `set bots_loadout_prestige -2` | Randomize prestige; the preset comment specifies 0-10. |

To stop automatic refill, use `set bots_manage_fill 0`. It does not promise to remove bots that are already present.

## Local personalities, learning, and Q3 style

```text
set bots_personality 1
set bots_personality_debug 0
set bots_learning 1
set bots_learning_debug 0
set bots_learning_persist 1
set bots_learning_eventlog 1
set bots_learning_save_interval 8
set bots_ai_style q3arena
set bots_q3arena 1
```

Personalities remain stable for a bot's lifetime. Learning updates bounded map/per-bot biases from kills, deaths, damage, stuck events, and objective events. The save interval counts dirty learning changes. Map files live in `scriptdata/learning/<map>_learn.csv`; event samples use `<map>_events.csv`.

The Q3-style function adjusts reaction timing, strafe/jump/sprint/follow/grenade pressure, and camping/crouching biases. It is applied through the personality function, so keep `bots_personality 1` when using these extensions.

To turn off Q3 style, clear both controls:

```text
set bots_ai_style pub
set bots_q3arena 0
```

To stop event/persistent writes while retaining in-memory adaptation:

```text
set bots_learning_eventlog 0
set bots_learning_persist 0
```

`set bots_learning 0` disables learning updates/application. `set bots_personality 0` skips the personality application path, including the learning/style application hooks inside it. These commands leave previously written files in place.

## Chat, replies, and team communications

```text
set bots_main_chat 0
```

This mutes chat through the shared `BotDoChat` gate. `set bots_main_chat 1.5` restores the preset's chat chance multiplier.

| Option | Effect |
|---|---|
| `bots_chat_humanize` | Enable the local pacing and message-selection layer. |
| `bots_chat_reply_always` / `bots_chat_reply_chance` | Force eligible reply consideration or use a percentage chance. |
| `bots_chat_reply_memory` / `bots_chat_reply_followup_chance` | Enable short reply context and follow-up probability. |
| `bots_chat_trash_talk` | Select the local trash-talk reply pool. |
| `bots_chat_team_comms` | Enable tactical communication hooks in team modes. |
| `bots_chat_team_comms_chance` / `bots_chat_team_comms_ack_chance` | Tactical callout and acknowledgement percentages. |
| `bots_chat_team_chance` | Percentage chance to use team chat where eligible. |
| `bots_chat_*_chance` | Percentage chance for the named event type. |
| `bots_chat_*_min` / `bots_chat_*_max` | Timing bounds in seconds, except explicitly `_ms` options. |
| `bots_chat_reply_lock_ms` / `bots_chat_team_comms_lock_ms` | Reply/team-chat locks in milliseconds. |
| `bots_chat_team_comms_debug` | Print local communication debug messages. |

`set bots_chat_team_comms 0` disables tactical team chatter while leaving other chat eligible. `set bots_chat_humanize 0` disables the local humanized branch, allowing upstream chat paths to continue.

The input IWD includes an upstream `bots.txt` name list. The selected GSC contains no verified console command for assigning individual bot names; use the naming mechanism documented by your separately installed IW4x build. No bot-name list is distributed in this release.

## Full supplied preset values

These are the exact dvar/value pairs from `presets/randomPUB.cfg`. Values are preset choices and can differ from the GSC defaults.

| Dvar | Preset value |
|---|---|
| `bots_main` | `1` |
| `bots_personality` | `1` |
| `bots_personality_debug` | `1` |
| `bots_learning` | `1` |
| `bots_learning_debug` | `1` |
| `bots_learning_eventlog` | `1` |
| `bots_learning_persist` | `1` |
| `bots_learning_save_interval` | `8` |
| `bots_ai_style` | `q3arena` |
| `bots_q3arena` | `1` |
| `bots_loadout_rank` | `0` |
| `bots_loadout_prestige` | `-2` |
| `bots_skill` | `0` |
| `bots_skill_min` | `3` |
| `bots_skill_max` | `6` |
| `bots_main_waitForHostTime` | `1` |
| `bots_team` | `autoassign` |
| `bots_team_force` | `0` |
| `bots_manage_fill_mode` | `0` |
| `bots_manage_fill` | `12` |
| `bots_manage_fill_kick` | `1` |
| `bots_manage_fill_spec` | `1` |
| `bots_manage_fill_watchplayers` | `0` |
| `bots_manage_add` | `11` |
| `bots_main_menu` | `1` |
| `bots_main_chat` | `1.5` |
| `bots_chat_humanize` | `1` |
| `bots_chat_idle_min` | `12` |
| `bots_chat_idle_max` | `32` |
| `bots_chat_idle_chance` | `45` |
| `bots_chat_kill_chance` | `22` |
| `bots_chat_death_chance` | `26` |
| `bots_chat_objective_chance` | `30` |
| `bots_chat_reply_chance` | `100` |
| `bots_chat_reply_always` | `1` |
| `bots_chat_trash_talk` | `1` |
| `bots_chat_reply_delay_min` | `0.25` |
| `bots_chat_reply_delay_max` | `1.10` |
| `bots_chat_reply_lock_ms` | `1800` |
| `bots_chat_reply_memory` | `1` |
| `bots_chat_reply_followup_chance` | `45` |
| `bots_chat_team_chance` | `60` |
| `bots_chat_team_comms` | `1` |
| `bots_chat_team_comms_chance` | `68` |
| `bots_chat_team_comms_ack_chance` | `55` |
| `bots_chat_team_comms_lock_ms` | `1600` |
| `bots_chat_team_comms_idle_min` | `9` |
| `bots_chat_team_comms_idle_max` | `22` |
| `bots_chat_team_comms_debug` | `0` |
| `bots_chat_cooldown_min` | `8` |
| `bots_chat_cooldown_max` | `16` |
| `bots_chat_global_cooldown_min` | `2` |
| `bots_chat_global_cooldown_max` | `5` |
| `bots_chat_think_min` | `0.35` |
| `bots_chat_think_max` | `1.6` |

## Source basis

The presets supply the exact command values. The separately acquired upstream `_bot.gsc` supplies fill/team/skill/loadout semantics, `_menu.gsc` listens for `+actionslot 2`, and the customized `_bot_script.gsc` / `_bot_chat.gsc` supply the local personality/learning/style/chat paths. The extension fragments and recipe contain the released original additions. These are source-derived instructions; gameplay remains unverified.
