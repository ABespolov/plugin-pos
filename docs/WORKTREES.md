# Worktrees — one per feature

So several Claude Code sessions can run in parallel without overwriting each
other's edits to shared files.

## What it is

Two sessions in **one** working directory edit the same files and clobber each
other silently, live. A `git worktree` is **not** a copy of the project and
**not** a second repository: same `.git`, same history, just a separate checkout
on its own branch. The harness tool `EnterWorktree` moves the **current** session
into one in place — no need to open a second session elsewhere.

## When

- **A new feature, a refactor, any non-trivial change → worktree.** This is the
  default, not something to be asked for.
- **A one-line fix, a rename, a question, read-only exploration → stay on the
  main checkout.** A worktree there is ceremony.
- A branch exists per *feature*, not per session.

## The flow

1. `EnterWorktree`, named after the task. It branches from the local `HEAD` and
   moves the session into `.claude/worktrees/<name>`.
2. **Nothing to restore — verified, not assumed.** A fresh worktree carries
   `.fvm/fvm_config.json` but not the gitignored SDK symlink beside it; FVM
   recreates that symlink on the first `fvm flutter` call. Flutter then resolves
   the workspace implicitly, so even `fvm flutter analyze` works in a checkout
   that has no `.dart_tool` at all. Generated files are committed, so there is no
   `build_runner` step either.

   Run `fvm flutter pub get` first if you would rather see the resolve on its own
   than inside your first analyze or run. It is a convenience, not a fixup.

   This is where this repo differs from one carrying secrets or `node_modules`,
   which do need copying into a fresh checkout.
3. Build the feature. When it is done: merge into the main branch, then
   `ExitWorktree` — `remove` once merged, `keep` to come back to it.

## Why `baseRef: head`

`.claude/settings.json` sets `"worktree": { "baseRef": "head" }`, so a worktree
branches from the local `HEAD` rather than from `origin`. Commits land locally and
push is rare, so the default (`fresh`) would start a feature on stale remote code.
The setting takes effect from the **next** session — on the first worktree,
confirm your recent commits are visible with `git log --oneline -3`.

## What it does not solve

It removes **mechanical** clobbering — two sessions writing the same file. A
**logical** conflict, where two features change the same module for different
reasons, still surfaces at merge. Git will handle it, but agreeing up front on who
owns which module is cheaper.

## Without the harness tool

```bash
git worktree add -b feat/menu-crud .claude/worktrees/menu-crud HEAD
cd .claude/worktrees/menu-crud
# ... work ...
git worktree remove .claude/worktrees/menu-crud   # when finished
git branch -d feat/menu-crud                      # remove leaves the branch behind
```

Git excludes registered worktrees from the parent checkout's `git status`, so
they need no `.gitignore` entry.
