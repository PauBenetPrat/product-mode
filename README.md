# product-mode

Instructions that let people who are not developers use an AI agent (Claude Code, Codex, Cursor…) on a project, to understand it, fix crashes and add simple features without breaking anything important.

It installs four files into `.agents/product/` and adds a short block to `AGENTS.md` and `CLAUDE.md`:

- `collaboration.md`: how the agent works with a non-developer
- `guardrails.md`: what the agent must never do, and when it hands off to a developer
- `workflows.md`: explain, fix a crash, add a simple feature
- `PROJECT.md`: facts about this project, filled in once per project

## Install

Tell your agent, from the project you want to set up:

> Install product-mode from https://github.com/PauBenetPrat/product-mode

### Steps for the agent

1. Clone this repository into a temporary directory outside the project:
   `git clone --depth 1 https://github.com/PauBenetPrat/product-mode "$(mktemp -d)/product-mode"`
2. Run `bash <clone>/install.sh <project root>`. It is safe to re-run: it updates the installed files, replaces only its own marked block in `AGENTS.md`/`CLAUDE.md`, and never overwrites an existing `PROJECT.md`.
3. Fill `.agents/product/PROJECT.md` from what you find in the project (README, manifests, CI config, tests). Write `TODO: ask a developer` for anything you cannot confirm. Do not invent.
4. Show the user what changed. Do not commit unless they ask. Recommend that a developer reviews `PROJECT.md`, especially the restricted areas.

## Uninstall

Tell your agent "Uninstall product-mode", or run `bash <clone>/install.sh --uninstall <project root>`. It deletes `.agents/product/` (including your filled `PROJECT.md`; git keeps it if you committed it) and removes only the marked block from `AGENTS.md`/`CLAUDE.md`, deleting a file only if nothing else is left in it.

## Develop

Files under `scaffold/` are what gets installed. Run `./test.sh` after changing `install.sh`.
