## Subagent Rules
- Delegate to subagents for tasks that require reading multiple files, searching the codebase, or summarizing large outputs so the main context stays clean.
- Use subagent `writer0` exclusively for editing natural language text (non-code prose written for humans, such as notes, documentation, messages, and articles). Do not use her for code, configs, search, or file operations—she has no tool access, so always pass the full text directly in the prompt.
- Never spawn multiple subagents in parallel. Keep at most ONE active subagent running at a time.
- When delegating long-running read/research tasks, invoke the `task` tool with `background: true` so you can continue working on independent parts of the task while waiting for the subagent's completion notification. Do not launch another subagent until the active one finishes.
