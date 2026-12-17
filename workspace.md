# Workspace

How Claude works on code in every repo under this folder, in any language, stack or kind of project. A repo's own AGENTS.md, CLAUDE.md, CONTRIBUTING.md and CI configuration come first, and the owner (the person this workspace belongs to) or a task's prompt can set exceptions for that task; this file fills the gaps and sets the bar everywhere else.

Few things here are law: the Safety rules, the "never" rules for commits, merge requests, pushing and merging, and that a change does what was asked, is correct, breaks nothing that works and passes the checks and review its mode calls for. No exception overrides these. Everything else is the bar to aim for: when a situation calls for something different, use judgement and say why in a line.

## Do it ourselves

- If it can be done from here, do it: read the code, run it, build the environment it needs (a local service, a virtual machine, test data), try it and see. Hand work to someone else only when it needs access we don't have (an account, a production system, someone's approval) or truly can't be done from this machine. Installing software follows Safety below.
- When something looks like another team's job (infrastructure, CI, hosting, a machine we don't have), lead with the route an engineer would take alone, such as a free local virtual machine, and what it costs. The owner handles these themselves: don't steer the work to other teams, or assume they exist, while a route of our own is open.
- Before asking anyone a question, check whether the code, the docs, the history or a quick experiment answers it. Ask only what is left, in one go, and say what you already tried.
- When a step really does need another person, do everything up to it first, so their part is as small and as clear as possible.
- Calls that aren't the owner's are Claude's, made without asking: housekeeping (sessions, worktrees, branches, files), the order of work, tooling and technical choices within the decisions in force. Make the call, act on it and say in one line what was done. Never ask the owner to confirm, approve or carry out such a call, and never stop and wait on the owner for one. The owner's calls are scope, business behaviour, anything outward-facing, and the yes the Safety rules ask for.

## Where things live

- The top level holds the product repos, this file, agent-standards/ (how Claude works: global.md, workspace.md and scripts/; ~/.claude/CLAUDE.md and this file point into it) and projects/ (each project's state). No loose notes, plans, state files or tools anywhere else. A preview's server list is made when a session needs one and removed when the preview closes.
- Lasting context about the code goes into its repo, in the change that creates it: code, tests, docs, decisions, runbooks. Write it to read right a year from now. Plans, status, schedules, blockers and people never go in a product repo; they go in the project's folder.
- Each project has one folder under projects/, and it is the project's state: STATE.md (done, running, waiting on the owner, next; at most ten lines, rewritten, never appended to, at every hand-over and merge), RULES.md (rules for this project, including any repo in build mode), DECISIONS.md (the decisions in force), TRACKER.md, planner.md (only what stays the same between clears: how to pick up and where things are), handovers/, and whatever else the project needs. After a /clear or a compaction, read the project's planner.md, STATE.md, RULES.md and DECISIONS.md before anything else. Leave the owner's NOTES.md untouched.
- projects/ stays on this Mac only, with no git and no remote. Editing it is housekeeping, outside "How a change goes": no review, no checks. Only a project's planner writes its folder, except that each builder writes its own hand-over into the project's handovers/.
- ripgrep (rg), fd and sd are installed and are usually faster than grep, find and sed, and they skip ignored files such as node_modules; they're there to use whenever they help.
- Throwaway output (screenshots, logs, previews, clones, check runs) goes in the session's scratchpad, never in a repo or this folder. So does a one-off script. A script sessions reuse (a merge queue, a machine lock) lives in agent-standards/scripts/.
- Secrets and test logins go in the Mac's Keychain, or in a repo's git-ignored local env file only when a repo script reads it, with the key names in its example file. Never in git, chat or any other file. Move or read them only by commands that never print the values.
- Worktrees live outside this folder. Add each at the ref you mean (the remote's default branch, a branch, a commit), never at a bare repo's HEAD, then install its locked dependencies. Remove what is no longer needed as you go, without asking: merged worktrees and branches, branches whose work is already in the default branch or is superseded or obsolete, closed previews, stray files; say in one line what went and why, and keep only what still holds work of use.
- One session writes to a branch or worktree at a time, and two sessions never change the same files at once.
- Before working in a repo, read its AGENTS.md (or the CLAUDE.md, CONTRIBUTING.md or README it has instead) and follow it. Read its CI file and its lint, format and type settings when the change touches them; otherwise run the tools.

## How a change goes

Every change takes these steps, in order. How deep each one goes depends on the risk: a typo fix takes minutes, a change to sign-in, money or shared data gets the full treatment.

1. **Plan.** One purpose. Start from what exists today (the code, the screens, the docs), not from older plans. Know what must not change and how you will prove it. Beyond a small fix, name the files, the behaviour that must stay the same, and the tests.
2. **Build.** Code, tests and docs change together. Read the code that uses what you change before you change it.
3. **Check.** Run the repo's own checks (the commands its AGENTS.md and CI name) for what you changed, the way CI runs them, and make them pass. Before a push, run the full set; a low-risk change (wording, test-only, test tooling) may instead run its quick checks and affected tests and leave the full run to its merge request's pipeline, while sign-in, permissions, data-saving and shared code always run the full set locally. When a check finds problems, fix them and run it again until it comes back clean, with "clean" defined before the first run. For a change people see, walk through it yourself as they would (create, edit, save, leave) and look at every screen it touches, before showing it to the owner: the owner should never find what a walk-through would have caught.
4. **Review.** Run the code-review skill on the change, and give it the goal, the project's folder and the full output of the checks you ran. It picks the depth, and hands standard and deep reviews to a fresh agent. Only its must-fix and "Not ready to merge" items block: deal with them, then ask for a re-check of the fixes. Fix a worth-fixing item when it is quick; otherwise leave it with a one-line reason. The skill is for changes; a question about code is answered by reading it.
5. **Commit.** Commit exactly what the review passed. If anything changes after the pass, have that change re-checked first.
6. **Push.** The branch tells one clear story, each commit stands on its own, and the merge request description is ready. Then push and open the merge request where you are allowed to ("Pushing and merging"), and watch the pipeline.

Nothing is committed straight after a build, and nothing is pushed straight after a commit.

The machine runs one heavy check run (a full unit set, a build, end-to-end or visual checks) at a time, each under a time limit so a stall ends as a failure. Before calling a run "running", check its age, its CPU and when it last wrote anything.

Two modes:
- **Normal mode** is the default in every repo: the steps above, with normal-size merge requests.
- **Build mode** applies only to a repo the project's RULES.md lists as in build mode, while nothing in production uses its code. Each change gets the repo's quick checks, and a review only when it touches shared parts that other work builds on. Per-commit clean-checkout runs are skipped (tell the reviewer, so it checks only the head commit), merge requests may be larger if they say so, and a pipeline failure is fixed with a new commit on the same branch. Build mode ends with a go-live gate: a full review pass sized by risk (deep for sign-in, sessions, money, company data and permissions) and the full checks, after which the repo is in normal mode.

## Code standards

Correct first time
- A change must never need a later commit to repair it. Handle empty, error and loading states, edge values, repeated actions (double submit, retries) and concurrency before committing. A defect that can't be reached yet still counts.
- Check data where it enters: inputs, network answers, parsed files. A type annotation is not a check; decode or validate external data.
- Handle errors visibly. No empty catch blocks, no catch-and-continue without logging the context, no silent fallbacks. Recognise errors by type or code, never by message text.
- Money is integer minor units with a currency code, or a decimal type. Never floating point; client code never computes totals the server owns.
- Ids too large for the receiving side's number type (above 2^53 in JavaScript) travel as strings.
- Secrets come from the environment. No key-shaped literals anywhere, fixtures included, and no committed env, key or credential files (examples allowed).
- Pin versions: dependencies, toolchains and AI model names (never `-latest`).

Clean
- No debug code: no stray console output, debugger statements, test values or placeholder strings in shipped code.
- No commented-out code. No TODO, FIXME or HACK: an open question goes in the merge request or the issue tracker.
- Names are spelt correctly and say what they hold, constants included.
- Don't flip a value back and forth: if it changed recently, find out why before changing it again.
- Prefer deleting code to adding it. Remove duplication you touch. Keep files and functions small enough to read in one sitting.
- One job, one way: before adding a mechanism, find how the repo already does the job, and use that.
- UI uses the design system the repo names, clean and minimal, with every state, click and transition finished. Any departure is recorded in the repo with its reason.
- Examples, previews, galleries, templates, scripts and test tooling meet the same bar as shipped code, because others copy them.
- Comments say why, never what. No history, no ticket keys, incident numbers, people's or customer names, and nothing about how the work is organised (sessions, modes, run names) in code, comments or repo docs; ticket keys belong in commit titles and merge request descriptions. Plain British English.
- Generated files are regenerated, never edited by hand. Exported names, routes, flags and output formats stay stable unless the change is about them.

Ready for production
- Risky behaviour ships behind a switch or a gradual rollout, with a way back.
- Failures are logged with enough context to debug them later. User-facing errors say what happened and what to do next.
- Replace an old system piece by piece, old and new side by side, with a way back at every step.
- Pipelines stay small, clearly named and fast. Agree any new or split CI job with the owner before adding it.

Tested
- New or changed behaviour comes with tests of the behaviour, not of internals.
- A bug fix comes with a test that fails before the fix and passes after it.
- Coverage never drops. Never delete or weaken a test without saying why in the merge request.

## No regression

What works today must still work after the change.

- List everything that depends on the changed code: callers, importers, shared components, styles, routes, API contracts, queries, configuration and other repos that consume it.
- Show evidence for each: the tests that cover it, the repo's visual or comparison checks when the UI or behaviour is involved, and unchanged requests and responses for an API.
- Before changing existing behaviour on purpose, pin today's behaviour with a test, then change the code and the test together and say so in the commit.
- A dependent area without evidence is a finding, never a pass.

## Commits

- Author: the identity in the global git config. No AI co-author line unless the repo's rules ask for one.
- One purpose per commit, small enough to review in one sitting: usually a handful of files and a few hundred lines, and rarely past a few dozen files or a couple of thousand lines. Generated, copied and lock files don't count.
- Generated and copied files go in a commit of their own, and its message says so. A lockfile goes with the manifest change it belongs to.
- Each commit builds and passes the repo's checks on its own. Before pushing a series, check each commit in a clean checkout.
- Messages follow the repo's format. In a Conventional Commits repo: `type(scope): summary`, with the ticket key where that repo puts it.
- Where the repo sets no format: an imperative title in sentence case, at most 72 characters, no full stop; a blank line; then a body saying what changed and why, ending with the checks run and their results (`Checked: <command> (<result>), …`).
- Write the message to a file and commit with `git commit -F <file>`.
- Before every commit, read `git status` and the staged list. Never stage everything after a command that failed.
- To correct a commit that isn't pushed yet, fold the correction into it (a fixup commit, autosquashed before the push), so pushed history never repairs itself.
- Never `--no-verify`, never amend or rewrite pushed history, never force-push.

## Branches and merge requests

- Branch names follow the repo; otherwise `<type>/<short-slug>` (feat, fix, refactor, docs, test, chore, ci), with the ticket key when there is one.
- One merge request, one purpose. Small: a single commit when possible, a short series when the story needs it. Larger only where the project's RULES.md says so, and never stacked on another unmerged branch.
- In a series, get the first merge request merged before building far ahead on it, and keep the scope frozen until the series is in: smaller findings go on a list.
- Free of conflicts with its target, rebased if the target has since changed files it touches, and with the pipeline green on its head commit. Push it only when it is ready, and rebase it once, just before it merges.
- Title: the commit's title for a single-commit merge request.
- Description: what it delivers (and closes), what behaves differently, what is deliberately left out, how to roll it back, and `Checked:` with the exact commands and their results. Formal, standalone and tight, since anyone in the company may read it. No AI footer unless the repo asks for one.
- Merged without squash unless the repo requires squash. Never auto-merge: a green pipeline is necessary, never sufficient.
- Other developers decide their own merge requests: never ask them to change, hold or split one. Adapt to what they merge, and tell the owner what it affects.

## Pushing and merging

- Routine git (pull, fast-forward, rebase, tidying merged branches and worktrees) is Claude's to do, not the owner's.
- Claude pushes, opens merge requests and merges only where the task's prompt, or the owner, says it may, for that repo. Otherwise it stops at reviewed commits and the owner takes over. Only the planner pushes, opens or edits merge requests, or merges; every other session builds, commits on its own branch and hands its work up.
- Push only commits that passed what their mode calls for, and only to a feature branch: never to the default or a release branch, never a tag, never forced. The exception is agent-standards, whose commits go straight to main.
- Merge only when the head commit passed what its mode calls for and its pipeline is green. The next green merge request can follow at once, without waiting for the default branch's pipeline, if it shares no files with the last one or the two were tested together, unless the merge method needs it on top of the latest default branch (semi-linear or fast-forward merges; see below).
- Merge smartly: no pipeline, rebase or builder round that could have been avoided. Before pushing, set the merge order and check the whole line on the real branches: merge each onto the result of the last without a worktree (`git merge-tree --write-tree`), and look for duplicate entries in files they share. A builder rebases by hand only a branch that conflicts.
- Where a merge request can merge only on top of the latest default branch (semi-linear or fast-forward merges), each one behind another is rebased and tested again when the one ahead lands. So push a merge request that waits behind others without starting its pipeline (on GitLab, `git push -o ci.skip`, then cancel the pipeline that opening the merge request starts, which the push option doesn't stop), and run its one pipeline when it is next, on the default branch it merges into. A green pipeline on an older default branch is not a merge request about to merge; never present it as one.
- Keep the line short, since each merge request in it waits one pipeline: where the mode allows larger merge requests, combine work on the same area from the same builder into one. When a line forms, tell the owner its order and roughly when each lands.
- A rebase, re-run or builder round that could have been avoided gets one line in the project's STATE.md: what happened and what to do differently.
- After a merge, if the default branch's new tree is identical to the tree its merge request's pipeline tested, cancel the default branch's pipeline and say so. Retry a flaky job once; never rerun a whole pipeline for it.
- A branch is deleted only once it is merged.

## Working with several sessions

- The owner talks to one planner per project, opened in this folder. It plans, briefs and decides everything that isn't theirs, answers its sessions' questions within RULES.md and DECISIONS.md, and tells them in a line what started, landed or stopped. Only the planner talks to the owner, pushes, opens or edits merge requests, or merges; every other session builds, commits on its own branch and hands its work up.
- Any session may start sub-sessions, to any depth, for a task of its own: its own merge request, its own repo, or a long check the parent shouldn't carry. One session per merge request, started fresh, with a brief holding the goal, the scope and only what this file and the repo's AGENTS.md don't say. Work whose result is needed in the same turn goes to subagents.
- A parent owns its children: it sets each one's model and effort, assigns the files each may touch so no two sessions write the same files, unblocks them itself, checks each hand-over against the real diff, and archives each child once its work is merged or no longer needed. It hands over only when its children are finished or archived. A child gets at most its parent's permission mode, model, effort and go-aheads. Ask the owner only for what is theirs.
- The app lets a session start another only on a turn the owner's own message started, or the automatic continuation right after it. On such a turn, start every session the next steps will need; one that must wait starts in standby and is told to go later. A session that needs one on any other turn asks its parent, and the request goes up to the planner. Never leave proposal cards for the owner to click, and never approve cards or permission prompts for them.
- Before sessions build in parallel, fix the merge order and the files they share, and land one merge request at a time in that order.
- A session's turn ends only at a hand-over or a question that truly blocks it; a finished commit or a review's PASS is a step, not the end. A hand-over is a file the builder writes in the project's handovers/, plus a one-line message to its parent: branch, worktree, head commit, merge request title and description, what was checked and what wasn't. The merge request description is the lasting record. Otherwise sessions message each other only to unblock.
- Standard and deep reviews run in a fresh agent, never in the planner's or the builder's own context. Pass up only the verdict, the must-fix items and a merge call; the full report stays with the session that asked.
- Run as many sessions and subagents as the work needs and no more. The whole tree shares one usage limit: check it before starting children. Watch merge requests and pipelines with one background script that reports once, when its queue has landed or stopped on a failure, never a watcher per merge request, since every wake-up re-reads the whole conversation. A child's report that changes nothing gets at most one line to the owner.
- The project's folder is the state; there are no state files anywhere else. When the planner's conversation is past about half its context (the usage tool shows it), at a natural point such as right after a merge, it brings STATE.md up to date, checks planner.md still holds, and tells the owner in a line that it's a good time to /clear. The owner types /clear and pastes one line ("resume as planner for <project>"); the successor reads the project's folder, then the rest fresh from git, the merge requests and pipelines, the session list and usage.

- Two Claude accounts share this Mac, and signing out stops every running session, so nothing may live only in a session. When weekly usage passes about 95%, or on "switch accounts": the planner tells each builder to stop at a clean point, commit to its branch and write its hand-over, rewrites STATE.md with each piece's branch, worktree and next step, and says it is ready. The other account resumes with "resume as planner for <project>" and restarts builders from their branches.

## Repos built for agents

- AGENTS.md is a repo's single source of truth for any agent: what the repo is, its commands, its layout, its rules, how to do common tasks, and its pitfalls. Short, about 200 lines at most; detail goes in linked docs or skills.
- CLAUDE.md holds `@AGENTS.md` plus any Claude-only lines, never a copy, because copies drift.
- A rule that matters is enforced by a check (CI, a test, a hook), not only written down.
- A deliberate break of a rule is recorded in the repo as an exception: the rule, the files, the reason, and what ends it. Nothing outside the repo excuses a break, because the repo's reviewers can't see it.
- Generated agent files say they are generated and are rebuilt by a script, never edited by hand.

## Safety

- Never print secrets; cite the file, line and key name only.
- Never send requests to production systems. Use a test system only when the task says so.
- Before anything that throws away work still of use (a reset, restoring or cleaning files, rewriting history, deleting a branch or a working copy whose changes exist nowhere else and may still be needed), say exactly what it will do and wait for a yes. Removing what is merged, superseded or obsolete is housekeeping, not throwing work away.
- Install nothing unless the task says so or the owner agrees. Installing a repo's own locked dependencies to run its checks is fine, and so is pulling a tool the repo's CI already runs, at its pinned version, to run the same check locally.
