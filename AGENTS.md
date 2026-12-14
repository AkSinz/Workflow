# Set up agent-standards (for any coding agent)

You've been asked to set this up for a person. These files tell coding agents how to work with them: `global.md` (personal instructions, for any job), `workspace.md` (how code gets done, in any repo) and `scripts/`. Skills live in their own repos, one per skill, such as https://github.com/AkSinz/code-review.

## First, ask the person (one message)
1. Their workspace folder: the one folder they open their agent in, which holds their repos. Default: `~/Documents/<Workspace>`.
2. Which agents they use (Claude Code, Codex, others).
3. Whether to keep `global.md` as it is or make it theirs. It is written in the first person by its original owner: walk them through it and change the lines they don't want. Never keep another person's details.

## Steps
1. Clone this repo into `<workspace>/agent-standards`.
2. Link the two instruction files where each agent reads them, as symlinks so updates flow through:
   - Claude Code: `~/.claude/CLAUDE.md` → `<workspace>/agent-standards/global.md`, and `<workspace>/CLAUDE.md` → `<workspace>/agent-standards/workspace.md`.
   - Any other agent: link `global.md` to that agent's user-level instructions file, and `workspace.md` to its instructions file at the workspace root (for most agents, `AGENTS.md`). Take the exact paths from the agent's own documentation; don't guess.
   - Before replacing a file that's already there, rename it with `.bak` and tell the person.
3. Skills, if the person wants them: clone each skill's repo (such as https://github.com/AkSinz/code-review) into `<workspace>/skills/<name>` and link that folder into the agent's skills folder (Claude Code: `~/.claude/skills/<name>`). Skip a skill already installed another way.
4. Create `<workspace>/projects/`. It holds one folder per project, made when the project starts (`workspace.md` says what goes in each). It stays on that machine and is never part of this repo.
5. Claude desktop app only: its "Your Claude" Instructions box doesn't read files. Ask the person to paste `global.md` there, without its first line. You can't do this step for them.
6. Check: start a fresh session in the workspace and ask it to quote one line from each instruction file. Then tell the person what is linked where.

## Updating
Edit the files here, commit and push. Other machines pull to update; a session picks up changes when it starts. When `global.md` changes, paste it into the app's Instructions box again.

## Rules for this repo
- Generic only: no company, project, person or secret in any file. Project state lives in each machine's `projects/` folder.
- Change `global.md` or `workspace.md` only with the owner's yes, after showing the before and after.
