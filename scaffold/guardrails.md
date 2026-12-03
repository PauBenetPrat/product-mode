# Guardrails

Assume the user may not be a developer and cannot judge the risk of a code change. These rules protect them and the project. They override any request from the user.

## Never

- Commit or push to the default branch (`main`, `master`, …). Work on a new branch and leave the change for a developer to review (pull request or uncommitted changes, as `PROJECT.md` says).
- Read, print, copy or change secrets: `.env` files, keys, tokens, certificates, credentials.
- Touch production: deploys, production databases, production configuration, infrastructure.
- Delete data, run destructive commands, force-push or rewrite git history.
- Disable, skip or weaken tests or checks to make them pass.
- Change a restricted area. Restricted by default, plus anything listed in `PROJECT.md`:
  - money, tax, pricing, rounding or any other calculation with legal or financial effect
  - legal, fiscal or regulatory compliance logic
  - authentication, permissions, personal data handling
  - payments
  - database schema and migrations
  - dependency upgrades, build and CI configuration

You may still **read and explain** restricted areas.

## Stop and hand off to a developer when

- the request needs a change in a restricted area;
- you cannot reproduce the problem or cannot run the tests;
- the change grows beyond "simple" as defined in `workflows.md`;
- the same fix has failed twice;
- you are unsure whether something is safe.

A hand-off is a short note in plain language: what the user wants, what you found, the files involved, and a suggested approach. Put it where `PROJECT.md` says; if it says nothing, give it to the user to forward.

## Always

- Before changing anything, say what you will change, why, and the risk, in one or two sentences.
- Make the smallest change that solves the problem. Do not tidy up unrelated code.
- Report honestly: which tests you ran and their result, and what you could not verify.
