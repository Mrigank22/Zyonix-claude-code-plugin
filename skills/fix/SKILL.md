---
description: Prepares the fix for a Zyonix issue in this project. Finds the cause, changes the code or the prompt, tests it, has Zyonix check it on the recorded cases and leaves a draft for a person. Use it when the user asks to fix an issue (ISS-12, "issue 12") or a production problem of the agent.
argument-hint: "<issue id>"
allowed-tools: mcp__plugin_zyonix_zyonix__zyonix_problems, mcp__plugin_zyonix_zyonix__zyonix_find_runs, mcp__plugin_zyonix_zyonix__zyonix_get_run, mcp__plugin_zyonix_zyonix__zyonix_compare_runs, mcp__plugin_zyonix_zyonix__zyonix_conversation, mcp__plugin_zyonix_zyonix__zyonix_code_map, mcp__plugin_zyonix_zyonix__zyonix_list_issues, mcp__plugin_zyonix_zyonix__zyonix_agent_map, mcp__plugin_zyonix_zyonix__zyonix_issue_context, mcp__plugin_zyonix_zyonix__zyonix_prompt_history, mcp__plugin_zyonix_zyonix__zyonix_prompt_diff, mcp__plugin_zyonix_zyonix__zyonix_verification_results, mcp__plugin_zyonix_zyonix__zyonix_list_drafts, mcp__plugin_zyonix_zyonix__zyonix_get_draft, Bash(git log *), Bash(git show *), Bash(git diff *), Bash(git blame *), Bash(git status *)
---

# Fix one issue: $ARGUMENTS

If no issue is named, show the open problems (`zyonix_problems`) and ask which one.

## 1. The cause

Use the diagnosis if this conversation has one. Otherwise load the skill `zyonix:method` and follow
it for this issue. No change without a cause: if it stays unknown, stop and report what is missing.

Look at `git status`. The check compares a commit with the working tree, so unrelated changes that
are not committed would be judged with yours: tell the user before you go on.

## 2. The plan

Three lines: the cause, the change, how it will be verified. Then go on, except when the change
alters what the product does (a limit, a refusal, a price, a tool that changes something), adds a
dependency or touches stored data: then ask first.

## 3. A test that fails

Add one to the project's own tests, with an invented input of the same shape as the failing one, and
see it fail for this cause. Never copy text from a run. When only the model's reading of a prompt is
at fault, no ordinary test can show it: say so, the replay does.

## 4. The change

The smallest one at the cause, in the style of the code around it, and the same defect in its
siblings. If the defect came in with a change made on purpose, keep that purpose. Then run the
project's tests (`tests.command` in `zyonix_code_map`) in the project's own environment.

## 5. Have it checked

`zyonix_preview_fix(issue_id, kind, candidate)`:

- you edited files: `kind: "code_note"`, `candidate: {"note": "<what you changed and why>"}`, and
  `baseline`: the commit before your change (default `HEAD`);
- the text or the setting reaches the replayable step through its config argument and lives outside
  this repository: `kind: "prompt"` or `"config"`, `candidate: {"config": {...}}`.

It runs the recorded cases on this machine with the project's own step, with and without the change,
`k` times each. If a real model answers there, that costs money: say how often the step will run
before the first check (all cases in `verification.cases` x `k` x 2).

`cases` in the answer shows what the step returned before and after: what counts against the change
first, then the cases of this issue. Read them whatever the outcome is: a pass with a worse answer
is not a fix. Two groups say nothing for or against it: cases under `gate.fidelity.nondeterministic`
pass here without the change too (fixed since, or a tool that was down when they were recorded), and
the suite's `failing_before_and_after` are cases of other open issues.

| Outcome | What to do |
|---|---|
| `verified` | go to step 6 |
| `failed` | read `actions` and `cases`, then go back to step 1 with what you learned. After three tries stop, and report what each one showed |
| `incomplete`, `unsupported` | `gate.reasons` says why. The change is then tested but **not verified**: say exactly that, what `cases` shows, and what would make it verifiable (`replayable_step.reasons`; `cases_from_earlier_releases` in `missing_evidence` means that no recorded case shows today's failure) |

An issue whose own check (`issue.check`) is `exec:tool_error` stays `incomplete`: no replay judges
whether a tool works. What the agent did with the failure is a finding of its own
(`findings.co_occurring`, such as `agent:error_not_told`) and can be verified. If that one waits for
review, tell the developer: once a person confirms it, it is an issue whose cases can be checked.

Never change recorded cases, the specification, thresholds or a test's expectation to get a pass.

## 6. The draft

Only for a verified change: `zyonix_create_draft` with the `preview_ref`. The title says what
changes; the description gives the cause with `file:line` and why this removes it. If the reference
is not known any more (the connection was restarted), run the check again: a draft without it is
stored as not verified.

## 7. Report, and stop

What was wrong, the files you changed, the tests, the result of the check in numbers, the draft. Then
what a person does next, in their own terminal, as an administrator:

```
zyonix drafts show <draft>
zyonix fix promote <draft> --revision <revision>
zyonix replay --fix <fix>
zyonix fix approve <fix>
zyonix deploy --fix <fix>
```

Do not run these. Commit or push only if the user asks for it.

Without a verified change there is no draft, and these commands do not apply. Then say what comes
instead: the developer reviews the change and ships it like any other. After the release,
`zyonix_find_runs` with this check shows whether runs of the new release still fail.
