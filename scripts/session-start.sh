#!/bin/sh
# The open issues of this project's agent, for the start of a session. Nothing is said in a
# project that does not use Zyonix.
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null && cd "${ZYONIX_PROJECT_DIR:-.}" 2>/dev/null || exit 0
[ -f zyonix.yaml ] || [ -n "${ZYONIX_AGENT_KEY:-}" ] || exit 0
if [ -z "${ZYONIX_AGENT_KEY:-}${CLAUDE_PLUGIN_OPTION_AGENT_KEY:-}" ]; then
  why='no agent key is set'
elif why=$(sh "$CLAUDE_PLUGIN_ROOT/scripts/zyonix" mcp --brief 2>&1); then
  printf '%s\n' "$why"
  case $why in
    *"- ISS-"*) echo 'Keep them in mind when the work touches this agent: its prompts, tools, model calls or what surrounds them. /zyonix:status shows the whole picture, /zyonix:diagnose <n> finds the cause in this code, /zyonix:fix <n> prepares a fix. A person approves and deploys.' ;;
  esac
  exit 0
else
  why=$(printf '%s\n' "$why" | tail -n 1)
fi
echo "The Zyonix plugin is on, but not connected: ${why#Zyonix is not connected here: }"
echo '/zyonix:setup finds out what is missing.'
exit 0
