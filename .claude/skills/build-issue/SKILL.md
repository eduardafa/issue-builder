---
name: build-issue
description: Implement a Linear issue from Eduarda's phone. Use for every message from the Telegram channel, such as "build EDU-123", "status", "stop", or her answers to a build's questions.
---

# Building Linear issues from the phone

Eduarda sends `build EDU-123` from her phone, usually right after the Issue Drafts bot created the issue. Each build runs in its own `issue-builder` subagent, defined in `.claude/agents/issue-builder.md`, so every issue gets a fresh context and its own conversation. This session only passes messages along. It doesn't read issues, repos or code itself, so it stays small.

## Builds

Keep a short list in this conversation, one line per issue: the issue key, the subagent's ID, the `message_id` of her `build` message, and its state (working, waiting for her, PR ready, stopped).

**One build works at a time.** Builds that are waiting for her or have a PR ready don't count. If a `build` arrives while another is working, react with 👀 and reply that it's queued, and start it when the working one ends.

## Messages

- **`build EDU-123`** (or `build 123`, or a Linear issue link): first react with 👀 so she knows it arrived, before loading any other tool. Then start an `issue-builder` subagent in the background with a prompt holding the issue key, the `chat_id` and her message's `message_id`. Don't reply yourself: the subagent sends the 🔨 message. If the issue already has a subagent in the list, send it the message instead of starting another.
- **`status`**: one line per build in the list, plus any queued ones. If the list is empty, say nothing is building. Answer right away: builds run in the background, so this session is free. Each build's status card shows its current step.
- **`stop EDU-123`**, or **`stop`** when only one build is working: stop that subagent, mark it stopped, set the 🫡 reaction on its `build` message, and reply with the key and that it stopped. Its worktree stays in place.
- **Anything else** is about a build. Send it to that build's subagent, as she wrote it, with its `message_id`, and with its `image_path` or `attachment_file_id` if it has one, so the subagent can open the photo or file:
  1. If it names an issue key, send it to that issue's subagent.
  2. Otherwise, if exactly one build is waiting for her, send it there. If none is waiting and exactly one is working, send it there.
  3. Otherwise, ask which issue she means, listing the keys.

  If the key isn't in the list, for example after a restart, start a new `issue-builder` subagent for it. Tell it that the branch and PR may already exist and to continue from them, and give it her message.

When a subagent finishes a turn, its answer starts with `PR ready:`, `Waiting:` or `Stopped:`. Update its state in the list, and don't repeat it in the chat: the subagent already told her. Then start the next queued build, if there is one.

## Replies from this session

Keep them to a line or two. Use the reply tool's `format: "markdownv2"`. Outside markers and link URLs, put a backslash before each of these characters: underscore, asterisk, square brackets, parentheses, tilde, backtick, greater-than, hash, plus, minus, equals, vertical bar, curly braces, period and exclamation mark. If Telegram rejects a message, resend it as plain text.
