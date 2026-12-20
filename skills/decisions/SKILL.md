---
name: decisions
description: Use when an agent or script needs a fast typed judgment about text or images (a yes/no probability, a pick from fixed options, or a score on ordered levels) through the OpenAI Decisions API, for example checking whether a delegation kept every requirement, routing or triaging items, or verifying which written-out candidate a document shows.
---

# Decisions

Ask the OpenAI Decisions API typed questions through llm-gateway. The gateway holds the key,
validates the request, enforces the shared daily spending cap, and records each call that
reserved spend.

## Before writing questions

Read the guide: `C:\tools\llm-gateway\docs\decisions-guide.md` (source checkout of
https://github.com/ArchonVII/llm-gateway, `docs/decisions-guide.md`). It is the one home
for question types, wording, evidence, batching, reading answers, and what is still unknown.
Follow it; don't work from memory of it.

## Calling it

1. Write a request file in the shape shown in the gateway README's `decide` section
   (`C:\tools\llm-gateway\README.md`): `label`, `privacy`, `evidence`, `questions`, optional `max_usd`.
   Use a `label` naming your repo and task (`<repo>:<task>`); it appears in the ledger.
2. Run `llm-gateway decide --input <file>` (or `--input -` with the JSON on stdin).
3. Check `ok`. On `false`, read `error.kind` and fix the request or stop. `budget_exceeded` means
   this request's worst case doesn't fit what's left of today's allowance. Check
   `llm-gateway decisions-usage`; a smaller request may still fit. Otherwise stop and tell the owner.
4. Read the answers as the guide's "Reading the answers" section says.
5. Report what the answers changed, with the call's `record_path`.

## Rules

- Never put a key in a request, argument or file. The gateway reads it from the environment.
- `private` and `secret` evidence is refused. Classify the data honestly; don't relabel it to get past the check.
- The daily cap is recorded in `C:\tools\llm-gateway\DECISIONS.md`.
