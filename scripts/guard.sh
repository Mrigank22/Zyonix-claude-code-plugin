#!/bin/sh
# Before a shell command with `zyonix` in it: what a person decides about a fix, a check or a key
# is not typed by the coding agent. This is a net. The wall is the agent key, which the server lets
# do none of these; but a command in this shell could use the sign-in of whoever ran
# `zyonix auth login` here.
decision='fix +(propose|promote|approve|reject)|deploy([^s]|$)|replay [^&|;]*--fix|drafts +dismiss|issues +reopen|review +(confirm|reject|correct)|golden +(add|import|remove)|checks +(add|remove|mode)|spec +(push|redetect)|guard +(mode|kill|resume)|otel +(on|off)|jobs +retry|auth +[^w ]'
if grep -Eq "zyonix(\.exe|\.cmd|\.cli)?(\\\\?[\"'])? +($decision)"; then
  cat <<'JSON'
{"hookSpecificOutput": {"hookEventName": "PreToolUse", "permissionDecision": "deny", "permissionDecisionReason": "This Zyonix step belongs to a person: proposing, promoting, approving, rejecting or deploying a fix, the real replay of a fix, review answers, checks, the spec, Guard, sign-in and keys. Do not look for another way to do it. Leave a draft with zyonix_create_draft and give the developer the exact command to run in their own terminal."}}
JSON
fi
exit 0
