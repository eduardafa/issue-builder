# Issue Builder

Send `build EDU-123` to a Telegram bot from your phone, and a Claude Code session on your laptop implements that Linear issue and opens a pull request. It's the second half of [phone-issue-drafting](https://github.com/eduardafa/phone-issue-drafting): that bot turns a note into an issue, and this one builds it.

It runs as a [Claude Code Channels](https://code.claude.com/docs/en/channels) session on a regular Claude subscription.

## How it works

1. You send `build EDU-123`. The Issue Drafts bot shows that command, ready to copy, after it creates an issue.
2. The session starts a fresh subagent for that issue (`.claude/agents/issue-builder.md`), so each build has its own context:
   - it reads the issue and picks the repo
   - it reads that repo's rules, and makes a worktree on the issue's branch
   - it implements, runs the same checks as CI, and opens a PR
   - it moves the issue to In Review
3. It reports in the chat at each step, replying under your `build` message, and asks when something is unclear.
4. Your answers and later changes go to the same issue's subagent: name the issue (`EDU-123: make it shorter`), or just reply when only one build is going. `status` lists the builds and `stop EDU-123` stops one.

The main session only passes messages along (`.claude/skills/build-issue/SKILL.md`), so it stays small however many issues it builds.

It never merges. You review the PR and merge it yourself.

## Safety

- Only your Telegram account can reach it (the plugin's allowlist).
- `.claude/settings.json` allows everyday development work: reading code, editing in the repos, git, `gh pr create`, and the repos' test and lint commands. It denies force-pushes, pushes to `main`, merging, deleting branches and worktrees, `sudo`, `curl`, reading `.env` files, Telegram tokens and access lists, and editing its own settings. In its Telegram folder it may read only `inbox/`, where the photos you send land.
- Anything else goes through Claude Code's auto mode: a safety check lets routine commands run and blocks risky ones. Builds run in background subagents without a terminal, so a command that would need your approval is refused rather than asked. When that happens, or the check blocks something, the builder asks you in the chat instead of working around it.
- It works in a separate worktree per issue, so it never touches the folder you or another session are using.

## What's here

| Path | What it is |
|---|---|
| `CLAUDE.md` | What the session is for, and the rules it applies in every repo |
| `.claude/skills/build-issue/SKILL.md` | How the main session passes messages to each issue's subagent |
| `.claude/agents/issue-builder.md` | The subagent that builds one issue: the steps and chat formats |
| `.claude/settings.json` | What it may do without asking, and what it never may |
| `start-builder.sh` | Starts the session with its own Telegram bot and state folder |
| `pair.sh` | Pairs your Telegram account with the bot, run by you in another terminal |
| `SETUP.md` | Step-by-step setup |

## License

MIT. See [LICENSE](LICENSE).
