---
description: Connects this project to Zyonix, or finds out why it is not connected (the zyonix command, the agent key, zyonix.yaml, the server) and what is missing before a fix can be verified. Use it when a Zyonix tool is missing or fails, when the session note says Zyonix is not connected, or when the user wants to start using Zyonix with an application.
argument-hint: "[nothing]"
---

# Connect this project to Zyonix

Find what is missing, put right what you may, and tell the developer exactly what only they can do.

## 1. Where it stands

Call `zyonix_list_issues`. If it answers, the connection works: go to step 3.

If the tool is missing or fails, run what the plugin runs, from the project folder:

- macOS, Linux, Git Bash: `sh "${CLAUDE_PLUGIN_ROOT}/scripts/zyonix" mcp --check`
- PowerShell: `& "${CLAUDE_PLUGIN_ROOT}\scripts\zyonix.cmd" mcp --check`

It prints one JSON document with `ready` and `problems`, or one line that says what is wrong. It does
not see a key that was entered in the plugin's own settings: "no API key" means nothing if the
developer entered one there.

## 2. Put it right

| It says | Do this |
|---|---|
| the command is not installed; the `mcp` package is missing; an unknown option or tool | The plugin needs `zyonix-cli[mcp]` 0.1.23 or later (`zyonix --version`) in the Python environment the application runs in: `pip install -U "zyonix-cli[mcp]"`, `uv add --dev "zyonix-cli[mcp]"`, or the project's own way. It changes the project's dependencies: ask first. The plugin looks in the active environment, `.venv`, `venv`, `env` and the PATH; for any other place set `ZYONIX_BIN` |
| no API key | An administrator creates a key of the kind **agent**: on the Zyonix website under Team, API keys, or with `zyonix auth keys --create agent` in their own terminal. The developer puts it in `.claude/settings.local.json` of this project as `{"env": {"ZYONIX_AGENT_KEY": "..."}}`; first check that git ignores that file (`git check-ignore .claude/settings.local.json`). With one agent only they can enter it in the plugin's settings (`/plugin`) instead: that key serves every project where the plugin is on, and goes only to the address entered with it. Never ask for the key in this conversation and never print one |
| started with an `sdk` or `admin` key; the key is a `cli` key | It is a key of another kind: create one of the kind **agent**, as above. The application keeps its own (`ZYONIX_API_KEY`), which this plugin does not use |
| the problems of another application | The key belongs to another agent in Zyonix: set `ZYONIX_AGENT_KEY` for this project, as above |
| the host is not allowed; cannot reach it; a certificate is not trusted | `endpoint`, `egress_allow` and `ca_file` in `zyonix.yaml` (`https://zyonix.dev/docs/sdk/configuration/`). For an account on zyonix.dev: `endpoint: https://zyonix.dev` |
| this Zyonix server does not have this yet | The server is older than this plugin: whoever runs it updates it. Until then problems, runs step by step and comparisons are missing; issues, their evidence, the map, previews and drafts work |
| nothing is wrong (`ready` is `true`), but the tools are missing | Claude Code tried before everything was in place, and it tries a server that failed to start again only after 15 minutes: the developer opens `/mcp`, chooses `zyonix`, then **Reconnect** |
| no `zyonix.yaml`, although the application has one | The application is in a folder of a larger repository: set `ZYONIX_PROJECT_DIR` next to the key, relative to the project folder |

After a change to settings or keys the developer restarts the session. After an installation a
restart is not enough: `/mcp`, `zyonix`, **Reconnect**. Then call `zyonix_list_issues` again.

## 3. Does the application report?

Call `zyonix_agent_map` and `zyonix_code_map`.

- **No runs, and no `zyonix` marks in the code**: the application is not connected with the Zyonix
  SDK yet. Offer to do it. `https://zyonix.dev/docs/coding-agent/` holds the complete instructions for
  a coding agent: read them and follow them, including its rules on keys and on what may be sent.
- **Marks, but no runs**: `zyonix doctor` in the application's environment says what is wrong.
- **Runs, but `capture` is `hash_only`**: you will see what happened but not what was said. Whether
  content may be sent is the developer's decision about their customers' data: explain it, do not
  change it.
- **`not_in_this_checkout` is long**: this is another repository or another release than production.

## 4. Can a fix be verified?

A fix is checked by running recorded cases again. That needs, in the application: one function that
makes the model call from its arguments, marked `@zyonix.step("<name>", replayable=True)`; in
`zyonix.yaml`: `capture: full`, and under `replay:` a `config_provider` that returns the current
settings (`https://zyonix.dev/docs/sdk/configuration/`). Say which of these is missing and what it
would take. Without them you can still find causes and suggest changes.

## 5. Report

One line per point: works, or what is missing and who does what, with the exact command or place.
