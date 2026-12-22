---
description: Studies the whole codebase of this project's AI agent against what Zyonix saw in production, and writes down how it works and where it is weak (.zyonix/study.md). Use it before the first diagnosis or fix in a repository, after large changes, or when the user asks how the agent works, what could go wrong with it, or for a review of the agent as a whole.
argument-hint: "[a part of the agent to look at, or nothing]"
allowed-tools: mcp__plugin_zyonix_zyonix__zyonix_problems, mcp__plugin_zyonix_zyonix__zyonix_find_runs, mcp__plugin_zyonix_zyonix__zyonix_get_run, mcp__plugin_zyonix_zyonix__zyonix_compare_runs, mcp__plugin_zyonix_zyonix__zyonix_conversation, mcp__plugin_zyonix_zyonix__zyonix_code_map, mcp__plugin_zyonix_zyonix__zyonix_list_issues, mcp__plugin_zyonix_zyonix__zyonix_agent_map, mcp__plugin_zyonix_zyonix__zyonix_issue_context, mcp__plugin_zyonix_zyonix__zyonix_prompt_history, mcp__plugin_zyonix_zyonix__zyonix_prompt_diff, mcp__plugin_zyonix_zyonix__zyonix_verification_results, mcp__plugin_zyonix_zyonix__zyonix_list_drafts, mcp__plugin_zyonix_zyonix__zyonix_get_draft, Bash(git log *), Bash(git show *), Bash(git diff *), Bash(git blame *), Bash(git status *), Edit(.zyonix/study.md)
---

# Study the agent: its code and what it does in production

The result is `.zyonix/study.md`: what a developer who joins today needs in order to find the cause
of a problem in this agent. `/zyonix:diagnose` and `/zyonix:fix` read it. Scope: $ARGUMENTS

If the file exists, read it and look at `git diff --stat <its commit>`: study what changed since and
update the rest.

## 1. The map

Call `zyonix_code_map`, `zyonix_agent_map` and `zyonix_problems`. If Zyonix is not connected, go on
with the code alone and say so.

## 2. Follow one request through the code

Begin at the entry point and read every file on the way in full, not only the lines the map names:

- how the input arrives and is checked; how the conversation is loaded, and what cuts it;
- how the instructions are built: every template, every variable and what fills it;
- searches: the query, filters, limits, what happens when nothing is found;
- each model call: settings, timeout, retries, what happens to an error or a cut answer;
- the tool loop and what ends it; each tool: what it checks, what it changes in the world, what it
  returns when it fails and when it finds nothing;
- parsing, checks and conversions after the model; what is delivered and stored;
- which function is replayable, and which of these files run when it runs: only a change there can
  be verified on recorded cases;
- what changed in these files lately (`git log -p`): most defects are younger than the code around
  them.

In a large repository give separate parts to several read-only subagents at the same time, ask each
for facts with `file:line`, and read the files that matter most yourself.

## 3. Hold it against production

Take `zyonix_find_runs` with `result: any`. Read one run per entry point and per tool
(`zyonix_get_run`), and the two or three longest conversations as a whole (`conversation_turns`,
then `zyonix_conversation`). Passed runs too: passed means that no check found anything. Compare:

- Do the steps come in the order the code says? Which step takes the time?
- Is the prompt the runs had the one in this checkout?
- `not_in_this_checkout`: an older release, or another repository?
- `marked_but_no_run_reached_it` and tools with `never_used`: dead, or never offered?
- Which model calls, searches and tools of the code have no step in production? Zyonix cannot see
  what goes wrong there.
- What does no check say? An answer that claims an action no tool made; an answer to something else
  than was asked; a tool that failed while `given` in the next model call does not say so;
  `messages_sent` that stops growing during a conversation.

## 4. Where it is weak

Load the skill `zyonix:causes`, take each row that fits this agent and check the code for it. Then
what any reviewer of an agent would ask: who may see or change what, and does the tool check it or
only the prompt; the model's words in a URL, a query or a command; state that grows without end or
is shared between users or workers.

Write down only what the code shows: `file:line` (for something missing, the line where it
belongs), what goes wrong and when, and whether production shows it: "seen in ISS-12, 8 runs",
"seen in 6 runs, no issue" or "not seen". No issue does not mean that it never happened: for each
serious weakness read a few runs that went through that line.

## 5. Write `.zyonix/study.md`

At most 250 lines, in this shape:

```markdown
# <agent>: how it works and where it is weak
Commit <hash>, <date>. Production: <runs> runs from <first> to <last>, releases <...>.

## A request, step by step        step | file:line | what goes in and out | runs, time | in a replay?
## Instructions                   file:line | who fills the variables | what they demand
## Model calls                    file:line | settings | timeout, retries | what happens on an error
## Tools                          name | file:line | changes the world? | on failure | on nothing found
## State between turns
## Where it is weak               what goes wrong | file:line | seen in production? | change
## What Zyonix does not see
## Open questions
```

No text from runs in the file (customers' words, documents, names, numbers of orders or accounts):
refer to runs by id. The file is the developer's: say that it is there, and leave it to them whether
to commit it.

## 6. Tell the user

In 15 lines at most: what the agent is, its three weakest places with `file:line`, what production
shows that the code does not explain, and the next step.
