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

Start the thread with T3 Code's `t3_thread_launch` tool (`mcp__t3-code__t3_thread_launch`; load it with ToolSearch if only its name is listed), with the summary as its message.

- Title: a short imperative name, under 60 characters (e.g. "Fix login bug").
- Project: the current thread's, unless the user's arguments point to work in another project.
- Worktree: only when the user's arguments ask for one.

Reply with the new thread's link, verbatim.

If the tool is not available, tell the user this skill needs a session running in T3 Code, and stop.
