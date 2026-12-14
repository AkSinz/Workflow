# Workflow

How coding agents work with you, on any job and in any repo.

- `global.md`: personal instructions: how the agent talks to you, decides, asks and reports.
- `workspace.md`: how code gets done in any repo: planning, checks, review, commits, merge requests, safety, and how several sessions work together.
- `scripts/`: shared scripts (a merge queue that lands merge requests one at a time).

Skills that go with it live in their own repos, one per skill, such as [AkSinz/code-review](https://github.com/AkSinz/code-review).

## Set it up
Ask your agent (Claude Code, Codex or another): "Set up https://github.com/AkSinz/Workflow for me by following its AGENTS.md." It goes in a folder named agent-standards inside your workspace. It asks you three questions, links the files, and tells you the one step you do by hand.
