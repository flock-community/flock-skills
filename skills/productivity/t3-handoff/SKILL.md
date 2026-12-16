---
name: t3-handoff
description: Hand the current conversation off to a fresh agent in a new T3 Code thread. Use when running inside T3 Code.
argument-hint: "What will the next session be used for?"
disable-model-invocation: true
---

Write a handoff summary of the current conversation so a fresh agent can continue the work, then start it in a new T3 Code thread.

## Summary

- Include a "suggested skills" section, naming which skills the next agent should call the Skill tool for.
- Do not duplicate content already captured in other artifacts (specs, plans, ADRs, issues, commits, diffs). Reference them by path or URL instead.
- Redact any sensitive information, such as API keys, passwords, or personally identifiable information, since the summary becomes the agent's prompt.
- If the user passed arguments, treat them as a description of what the next session will focus on and tailor the summary accordingly.

## Launch

1. Load the tool: ToolSearch `select:mcp__t3-code__t3_thread_launch`.
2. Call `t3_thread_launch` with:
   - `title`: short descriptive name (becomes the thread title in the sidebar).
   - `message`: the full handoff summary, inline. Do not point at a temp file — the new
     thread may run in a different checkout or environment where that path does not exist.
   - Omit `projectId`, model, `runtimeMode` and `interactionMode` so they inherit from
     this thread.
   - `workspaceStrategy`: omit (project root) unless the user's arguments ask for a
     worktree; then `{type: "worktree", branch: "<name>"}`. Uncommitted edits are not
     copied — if the handoff depends on them, say so in the summary and to the user.
3. Reply with the returned thread `link`, verbatim.

Invoking this skill is the explicit request for a new top-level thread. Do not use
`delegate_task`, `create_threads`, the `Agent` tool, or `claude --bg` instead.

If `t3_thread_launch` is not available (not running in T3), say so and stop. Do not
fall back silently to another way of starting a session.
