---
name: t3-handoff
description: Hand the current conversation off to a fresh agent in a new T3 Code thread. Use when running inside T3 Code.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

Hand the current conversation off to a fresh agent: write a handoff summary, then start it in a new T3 Code thread.

## Write the summary

Write a handoff summary of the current conversation so a fresh agent can continue the work.

- The summary becomes the next agent's prompt, so it must stand on its own. Use repository-relative paths, never absolute paths from this machine.
- The next session may run in a different checkout and does not see this session's uncommitted work. Check `git status` first: if there are uncommitted or unpushed changes the next session needs, ask the user whether to commit and push them. Name the branch to continue on.
- Include a "suggested skills" section, naming which skills the next agent should call the Skill tool for.
- Do not duplicate content already captured in other artifacts (specs, plans, ADRs, issues, commits, diffs). Reference them by path or URL instead.
- Redact any sensitive information, such as API keys, passwords, or personally identifiable information.
- If the user passed arguments, treat them as a description of what the next session will focus on and tailor the summary accordingly.
- Keep it under 32000 characters.

## Start the session

Save the summary to a file in the OS temporary directory, then run this skill's `scripts/start-thread.sh` by its absolute path, from the project folder:

```bash
scripts/start-thread.sh "<title>" <summary file>                    # in the project folder
scripts/start-thread.sh "<title>" <summary file> <base> <new branch> # in a new worktree
```

- `<title>`: a short imperative name, under 60 characters (e.g. "Fix login bug"). It becomes the thread title in the sidebar.
- Pass `<base>` and `<new branch>` only when the user's arguments ask for a worktree.

The script starts the thread in the current thread's project (the project of the current directory when `T3CODE_THREAD_ID` is not set), on the current thread's provider and model, and prints its link. Reply with that link, verbatim.

## When the script fails

T3 Code changes often, so its CLI can outgrow this script. Its errors usually name the fix: a missing option, a renamed flag, an id to look up.

- If the session is not running in T3 Code (the script finds no `t3` CLI), show the error and stop.
- Otherwise, read the error and `t3 thread start --help`, then repeat the script's steps by hand with the fix applied: `t3 thread start` with the same title, summary file and project, then `t3 thread show --json <thread id>` for the link. Keep to the `t3` CLI.

Once the thread starts, reply with its link, then report the fix to the user as a proposed change to this skill's script and this file, upstream at https://github.com/flock-community/flock-skills, so the next handoff works without it.
