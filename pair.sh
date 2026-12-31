#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "Usage: ./pair.sh <code>   (the 6-character code the Issue Builder bot sent you)" >&2
  exit 1
fi

PAIR=$(cat <<'EOF'
import json, os, sys, time

code = sys.argv[1].strip().lower()
state = os.environ["STATE_DIR"]
path = os.path.join(state, "access.json")

if not os.path.exists(path):
    sys.exit(f"No {path}. Start the builder with ./start-builder.sh and message the bot first.")

with open(path) as f:
    access = json.load(f)

pending = access.get("pending", {}).get(code)
if pending is None:
    sys.exit("No pending pairing with that code. Message the bot again for a new one.")
if pending["expiresAt"] <= time.time() * 1000:
    sys.exit("That code expired. Message the bot again for a new one.")

sender = str(pending["senderId"])
answer = input(f"Allow Telegram account {sender} to send work to the Issue Builder? [y/N] ")
if answer.strip().lower() not in ("y", "yes"):
    sys.exit("Nothing changed.")

del access["pending"][code]
access["allowFrom"] = sorted({*map(str, access.get("allowFrom", [])), sender})
access["dmPolicy"] = "allowlist"

os.umask(0o077)
tmp = path + ".tmp"
with open(tmp, "w") as f:
    f.write(json.dumps(access, indent=2) + "\n")
os.replace(tmp, path)

os.makedirs(os.path.join(state, "approved"), exist_ok=True)
with open(os.path.join(state, "approved", sender), "w") as f:
    f.write(str(pending["chatId"]))

print("Paired. The bot will message you \"you're in\". It now accepts only allowlisted accounts.")
EOF
)

STATE_DIR="$HOME/.claude/channels/telegram-builder" python3 -I -c "$PAIR" "$1"
