---
description: Finds the cause of a production problem of this project's AI agent in the code, from Zyonix's evidence and the codebase together, and suggests what to change. Changes nothing. Use it when the user asks why the agent did something wrong, or to look into an issue (ISS-12, "issue 12"), a failed run, a conversation, or all open problems.
argument-hint: "[issue ids, a run id, or nothing for the most harmful problems]"
allowed-tools: mcp__plugin_zyonix_zyonix__zyonix_problems, mcp__plugin_zyonix_zyonix__zyonix_find_runs, mcp__plugin_zyonix_zyonix__zyonix_get_run, mcp__plugin_zyonix_zyonix__zyonix_compare_runs, mcp__plugin_zyonix_zyonix__zyonix_conversation, mcp__plugin_zyonix_zyonix__zyonix_code_map, mcp__plugin_zyonix_zyonix__zyonix_list_issues, mcp__plugin_zyonix_zyonix__zyonix_agent_map, mcp__plugin_zyonix_zyonix__zyonix_issue_context, mcp__plugin_zyonix_zyonix__zyonix_prompt_history, mcp__plugin_zyonix_zyonix__zyonix_prompt_diff, mcp__plugin_zyonix_zyonix__zyonix_verification_results, mcp__plugin_zyonix_zyonix__zyonix_list_drafts, mcp__plugin_zyonix_zyonix__zyonix_get_draft, Bash(git log *), Bash(git show *), Bash(git diff *), Bash(git blame *), Bash(git status *)
---

# Find the cause, suggest the change

What to look into: $ARGUMENTS

- **Nothing named**: call `zyonix_problems` and take the three most harmful problems.
- **A run or a conversation**: `zyonix_get_run`; if it belongs to an issue, go on with that issue.
- **A question in words**: find the runs with `zyonix_find_runs` or the issue with `zyonix_problems`.

If `.zyonix/study.md` exists, read it first. If it does not and the agent is new to you, call
`zyonix_code_map` and read the way of one request through the code before you judge a part of it.

**One problem**: load the skill `zyonix:method` and follow it yourself.

**Several problems**: first put together those that share their runs (`co_occurring` names the check
of the other): one failure often makes two issues. In a small application go through the groups
yourself. Otherwise start one `zyonix:investigator` subagent per group, all at the same time, with
its issue ids and nothing of your own suspicion. Check what comes back: open the lines they name, and
join what has one cause.

Edit nothing. Report per problem:

> **ISS-12: what goes wrong, in one sentence** (runs, since when)
> - **Cause**: `file:line`, what stands there, how it leads to what was seen
> - **Evidence**: the step where the run went wrong, the run ids, what a healthy run did instead
> - **How sure**: shown, likely or unknown, and what is still open
> - **Suggested change**: a short diff or the exact new text; what else has the same defect; what it
>   could break
> - **How to verify**: a replay of the recorded cases, a test, or what is missing for either

If the cause is not in this code, write whose it is and what they need to know in place of the
suggested change, and what this code could do better when it happens.

Then, only if there is something:

> **Already done**: wrong records that are stored or wrong messages that went out, since when. A fix
> does not repair them
>
> **Seen on the way**: a defect no issue covers, with `file:line` and the run that shows it

End with the order in which to fix them, and the command for the first that this code can fix:
`/zyonix:fix 12`.
