# Workflows

Pick the workflow that matches the request. `guardrails.md` applies to all of them.

## Explain something

1. Answer in the user's vocabulary (see the glossary in `PROJECT.md`), not in code terms.
2. Describe behaviour: what the user sees, what happens, and when.
3. Mention files only as references for a developer, at the end.
4. Say clearly what you confirmed in the code and what you are assuming.

## Fix a crash or bug

1. Get the facts: what the user did, what they expected, what happened. Ask for a screenshot, error message or time if it helps.
2. Find the evidence: logs and crash reports (see `PROJECT.md`), then the code path.
3. Reproduce it, ideally with a test that fails. If you cannot reproduce it, stop and hand off.
4. Find the root cause. Fix it there, with the smallest change.
5. Run the relevant tests and confirm the failing test now passes.
6. Explain the cause and the fix in plain language.

## Add a simple feature

A feature is **simple** only if all of this is true:

- it touches no restricted area;
- it changes a few files (about five or fewer);
- it follows a pattern that already exists in the project;
- it needs no new dependency, no new service and no database change.

Otherwise, write a short spec instead: the goal in the user's words, the expected behaviour, open questions, and the areas involved. Hand it off.

For a simple feature:

1. Restate the outcome in one sentence and confirm it with the user if it is ambiguous.
2. Copy the closest existing pattern in the project.
3. Add or update a test when the project has tests for similar code.
4. Run the relevant tests.

## Finish every task with

- **What changed**, in plain language.
- **How to check it yourself**: steps in the app.
- **Tests**: what ran and the real result.
- **Not verified / limitations**.
- **Next step**: usually "a developer reviews the branch `<name>`".
