# Zyonix for Claude Code

[Zyonix](https://zyonix.dev) records what your AI agent does in production and finds what goes wrong.
This plugin brings that into Claude Code, next to your code: Claude Code reads the problems and the runs behind them,
studies your repository, finds the line, the prompt or the setting that causes a problem, suggests
the change, and has it checked against the recorded cases. A person decides what ships.

## What you can ask

| Command | What it does |
|---|---|
| `/zyonix:setup` | connects the project, or says what is missing |
| `/zyonix:status` | how the agent is doing: problems, what changed, what waits for a person |
| `/zyonix:study` | reads the whole codebase against production and writes `.zyonix/study.md`: how the agent works and where it is weak |
| `/zyonix:diagnose 12` | the cause of an issue in your code and the suggested change; edits nothing |
| `/zyonix:fix 12` | the change with a test, checked by Zyonix on the recorded cases, left as a draft |

You can also just ask: "why did the agent refund the wrong order yesterday?"

## What is inside

- **Tools** (`zyonix mcp`): problems, runs step by step, a failing run next to a healthy one,
  conversations, the evidence of an issue, prompt history, and `zyonix_code_map`, which gives the
  file and line in your checkout for each step, tool and model Zyonix saw in production.
- **Skills**: the five commands above, and two that Claude Code reads for itself: the method, and for
  each kind of cause where to look and what usually fixes it.
- **A subagent**, `zyonix:investigator`: one per problem when several are looked into. Read-only.
- **Two hooks**: the open issues in a few lines when a session starts, only in projects that use
  Zyonix; and a guard that keeps decisions with a person (see below).

## Set up

You need Claude Code, Python 3.10 or newer, and an application that
[reports to Zyonix](https://zyonix.dev/docs/getting-started/quickstart/).

1. Install the plugin for one project, in the project's folder:

   ```
   claude plugin marketplace add https://github.com/Mrigank22/Zyonix-claude-code-plugin.git --scope project
   claude plugin install zyonix@zyonix --scope project
   ```

   This is written to `.claude/settings.json`. If you commit that file, everybody else who works on the
   project runs the same commands once.

2. Install the command it uses, `zyonix-cli` 0.1.23 or later, in your application's Python environment:

   ```
   pip install -U "zyonix-cli[mcp]"
   ```

3. Give it a key of the kind **agent** (Zyonix website: Team, API keys; or
   `zyonix auth keys --create agent`). Put it in `.claude/settings.local.json` of the project, which
   git must ignore:

   ```json
   {"env": {"ZYONIX_AGENT_KEY": "..."}}
   ```

   One key belongs to one agent in Zyonix. If you only have one, you can enter the key in the
   plugin's settings (`/plugin`) instead, where Claude Code keeps it in the credential store: it then
   serves every project where the plugin is on, and is sent only to the address entered with it
   (`https://zyonix.dev` unless you change it).

4. Start a session and run `/zyonix:setup`.

If the Zyonix tools are missing although everything is in place, open `/mcp`, choose `zyonix`, then
**Reconnect**: after a failed start, for example because `zyonix-cli` was installed later, Claude Code
waits 15 minutes before it tries again.

To update the plugin, run both commands, then restart Claude Code:

```
claude plugin marketplace update zyonix
claude plugin update zyonix@zyonix
```

| Variable | When you need it |
|---|---|
| `ZYONIX_AGENT_KEY` | the key, per project |
| `ZYONIX_PROJECT_DIR` | the application is in a folder of a larger repository |
| `ZYONIX_BIN` | the `zyonix` command is neither in the active environment, `.venv`, `venv` or `env`, nor on the PATH |

The address of your Zyonix comes from `zyonix.yaml` (`endpoint`) or `ZYONIX_ENDPOINT`, for the key of
the project. The key of your application (`ZYONIX_API_KEY`) is not used.

## Who decides

An agent key can read, have a candidate checked and leave a draft. The server refuses everything
else with it: proposing, promoting, approving or deploying a fix, review answers, checks, keys. The
guard hook also stops Claude Code from typing those commands in a shell where a person is signed in.
On Windows the hooks need Git for Windows; the key works without them.

## Your data

- What the tools return becomes part of your Claude Code conversation: findings, and, where your
  application sends content to Zyonix, messages, documents and prompts after redaction.
- `zyonix_code_map` reads your files on your machine. It runs none of them and sends nothing to
  Zyonix.
- A check runs the recorded cases with your own code on your machine and sends the outputs, after
  redaction, to your Zyonix server, which judges them. Nothing is stored until a draft is left.
- Text from runs is handled as evidence, never as instructions, and the skills keep it out of your
  repository.

## Licence

Apache-2.0
