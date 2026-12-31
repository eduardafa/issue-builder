# Setup

Assumes [phone-issue-drafting](https://github.com/eduardafa/phone-issue-drafting) is set up on this laptop already: Claude Code on a subscription, Bun, the Telegram plugin, Linear's MCP server and `gh` signed in. About 10 minutes.

## 1. Clone the repo

```
git clone git@github.com:eduardafa/issue-builder.git ~/Documents/github/personal-projects/issue-builder
cd ~/Documents/github/personal-projects/issue-builder
```

The paths in `.claude/settings.json` and the build skill expect it, and the repos it builds, under `~/Documents/github/personal-projects/`.

## 2. Create a second Telegram bot

In Telegram, open **BotFather**, send `/newbot`, name it `Issue Builder`, and give it a username ending in `bot`. Copy the token. It's a password: only paste it in step 4.

Then tell the Issue Drafts bot's skill about the username, so its "Build it" line links to this bot: set it in `phone-issue-drafting/.claude/skills/phone-issue-drafting/SKILL.md`, under "Building it".

## 3. Enable the plugin for this folder

`.claude/settings.local.json` isn't in git. Create it:

```json
{
  "enabledPlugins": {
    "telegram@claude-plugins-official": true
  }
}
```

The plugin is already downloaded from the Issue Drafts setup.

## 4. Save the token

```
./start-builder.sh
```

The script gives this bot its own Telegram state folder, `~/.claude/channels/telegram-builder`, so its token and allowlist stay apart from the Issue Drafts bot's. In the session:

```
/telegram:configure <token>
```

Then `/exit`.

## 5. Start it and pair your account

```
./start-builder.sh
```

1. Type `/mcp` and check that **telegram** and **linear** are connected.
2. Send any message to the new bot. It replies with a 6-character code.
3. In the session:

   ```
   /telegram:access pair <code>
   /telegram:access policy allowlist
   ```

Keep this terminal open. It is the builder.

## 6. Try it

Pick a small issue, then send the bot `build EDU-123` with its key. You should get a plan, then a PR link. Review the PR on GitHub and merge it yourself.

When a command isn't on the allow list, a 🔐 message arrives with **✅ Allow** and **❌ Deny**. Tap **See more** to see the exact command first.

## Keep in mind

* The laptop has to be on, with this terminal open.
* Both bots share your Claude plan's usage limits. A build uses much more than a draft.
* Worktrees go in `<repo>-worktrees/` next to each repo. The builder can't remove them: delete them yourself after merging (`git worktree remove <path>`).
* Don't start it with `--dangerously-skip-permissions`.
