---
description: For every cause Zyonix names (INFRA_TOOL, POSTPROCESS_BUG, CONTEXT_LOST, MODEL_EXTRACTION, MODEL_AGENT and the others) where to look in the code, what usually fixes it, and which kind of change that is.
user-invocable: false
---

# Causes: where to look in the code, and what usually fixes it

The names are the ones Zyonix gives in `root_cause` (category, or category/subtype). `runs` below
means `zyonix_get_run` and `zyonix_compare_runs`.

## The surroundings

| Cause | Where to look | What usually fixes it |
|---|---|---|
| `INFRA_PROVIDER` | the model call and the client it uses: timeout, retries, limits, what happens to the exception | retries with growing waits for timeouts, 429 and 5xx, a timeout, a fallback model; never an empty answer passed on as if it were one |
| `INFRA_TOOL` | the tool's function and its HTTP or database client; what the model is told when it fails (`given`) | retries for errors that pass, with a limit; an error message the model can act on instead of an empty result. The service itself is for whoever runs it, and no replay can show it working |
| `CODE_EXCEPTION` | the line in `error.at`; the input of the failing run against a healthy one | the wrong assumption (a missing key, `None`, another type or encoding), not a wide `try/except` around it |
| `CONFIG_LIMITS` | `settings` of the model call and where the value comes from; `finish_reason` | a higher output limit, a shorter output, two calls instead of one; with a reasoning model the thinking counts too |
| `POSTPROCESS_BUG` | the code after the model call, in the same step or a later one: parsing, rounding, dates, mapping. `failing_fields.transformed_by` names the step, `model_wrote` against `value` the change | the conversion itself, with a test for the value that was changed |

## What the model was given

| Cause | Where to look | What usually fixes it |
|---|---|---|
| `UPSTREAM_INPUT/OCR_QUALITY` | the step that turns the file into text: engine, language, resolution, page order, encoding | that step, or refusing unreadable input early; not the prompt |
| `UPSTREAM_INPUT/RETRIEVAL_MISS` | how the search query is built, `top_k`, filters, score threshold, how texts were split, when the index was last built; `retrieved` in runs shows what came back | query and filters first, then splitting; tell the model what to say when nothing was found |
| `UPSTREAM_INPUT/INPUT_UNSUPPORTED` | input checks and routing | a decision of the product: support it, or refuse it early and say so. Ask |
| `UPSTREAM_INPUT/NOT_IN_SOURCE` | whether text was cut before the model saw it (first pages only, a length limit, an attachment not read) | the cut; if the value is really absent, make the field optional in the schema and the prompt |
| `CONTEXT_LOST` | how the conversation is loaded and cut (`messages_sent` per turn): window, summary, storage key, several workers without shared storage, tool messages dropped | keep the system prompt and tool results together with their calls; cut by whole turns; one storage for all workers |

## What the model made of it: values from a document or a text

First look for `model_wrote` in `failing_fields`: it is there when the model wrote another value than
the one that was delivered. If the model's was right, the code after its call spoiled it: go to
`POSTPROCESS_BUG`, whatever the category says.

| Cause | Where to look | What usually fixes it |
|---|---|---|
| `MODEL_EXTRACTION/OMISSION` | the prompt and the schema: is the field asked for, is it described; `versions.prompt.diff` | one sentence on the field and where it is printed |
| `MODEL_EXTRACTION/HALLUCINATION` | whether the prompt allows an empty value; whether the text was complete | "only what is printed, else null", and a nullable field |
| `MODEL_EXTRACTION/FORMAT` | the schema's types and formats, structured output on or off, the parser | the format in the schema instead of in prose; a tolerant parser for harmless variants |
| `MODEL_EXTRACTION/RULE_VIOLATION` | the rule, and whether code checks it before the result is used | the rule in the prompt, and a check in code that asks again with the error |
| `MODEL_EXTRACTION/MISREAD` | the text the model saw (`0`/`O`, `1`/`l`) | a format check in code; the text step if the text is damaged |
| `MODEL_EXTRACTION/WRONG_LABEL` | the field's description | name the labels it is printed under, and the ones it is not |
| `MODEL_EXTRACTION/PLACEHOLDER` | required fields that cannot be filled | allow null and say when to use it |
| `MODEL_EXTRACTION/UNSTABLE` | temperature; two instructions that contradict each other | temperature 0, one rule for which value to take |
| `SCHEMA_GAP` | the output model, the rule over its fields, and who reads the record | the missing field, everywhere it has to appear |
| `DOCUMENT_INCONSISTENT` | nothing in the agent: the source contradicts itself | mark such documents for a person; do not bend the agent to fit them |

## What the agent did

| Cause | Where to look | What usually fixes it |
|---|---|---|
| `MODEL_AGENT/TOOL_USE` | the tool's definition against its function: names, required arguments, types, allowed values; what an invalid call answers | a definition generated from the function, or one that matches it; an error that says what was wrong |
| `MODEL_AGENT/TOOL_MISSING` | the list of tools given to the call; whether the prompt speaks of a tool that is not in it | add the tool or stop promising it |
| `MODEL_AGENT/TOOL_DEFINITION` | tools with similar names or empty argument descriptions | a clear name; per argument the meaning, unit and format, and when to use the tool |
| `MODEL_AGENT/LOOP` | the loop's limit; what the tool answers when it finds nothing | an answer that says "nothing found, do not try again"; a limit with a decent ending |
| `MODEL_AGENT/UNSUPPORTED_CLAIM` | what the tools returned against the answer; whether results are cut before the model sees them; sums the model does itself | give the model the number (calculate in code); "only numbers a tool returned" |
| `MODEL_AGENT/ERROR_HIDDEN` | how a tool's exception reaches the model (`given`): swallowed, or turned into "ok" or an empty list | pass the failure on as a failure; say in the prompt what to tell the user then |
| `MODEL_AGENT/INSTRUCTION_IGNORED` | conditions that exist only in the prompt; instructions that contradict each other or are lost in later turns | check the condition in code before a tool that changes something runs (limits, a confirmation) |
| `MODEL_AGENT/UNFINISHED` | what ends the loop: turn limit, `finish_reason`, a stream that breaks off | the limit or the ending; "finish, or say what stops you" |
| `VOICE/LATENCY` | what runs one after the other between the caller's last word and the first sound | streaming, work in parallel, a shorter prompt, a faster model or voice |
| `VOICE/TURN_TAKING` | end-of-speech and voice-detection settings | more silence before the agent answers; stop speaking when the caller starts |

## Not known

| Cause | What to do |
|---|---|
| `UNDETERMINED` | nothing names a cause yet: start at step 2 of the skill `zyonix:method`, and say what is missing if the runs do not show it |

`RECENT_CHANGE` in `modifiers` means the failures began with a change: look at that change first.
`NOVEL_INPUT` means the failing inputs do not look like earlier ones: look at what is new in them.

## Which kind of change it is

| Kind | When |
|---|---|
| `code_note` | you edited files of this repository (code, a prompt, a setting). Zyonix compares a commit with the working tree |
| `prompt`, `config` | the text or the setting reaches the replayable step through its config argument and lives outside this repository |
| for a person | rules, the output specification, runtime protection: say what you would change and why |
