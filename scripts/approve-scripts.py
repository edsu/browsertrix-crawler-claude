#!/usr/bin/env python3
"""PreToolUse hook for browsertrix-crawler-claude.

Auto-approves ONLY this plugin's own bundled scripts, so its slash commands
(/crawl, /crawl-status, ...) don't trigger a permission prompt on every run.
Every other Bash command falls through to Claude Code's normal permission flow
untouched (this hook never denies anything).

Safety: the command must *begin* with `[bash ] <plugin_root>/scripts/<script>`
for one of our known scripts, and must contain no shell chaining, redirection,
backgrounding, or command substitution — so a command that merely mentions the
path, or chains something after it (`run.sh; rm -rf ~`), is NOT auto-approved.
"""
import json
import os
import re
import sys

try:
    data = json.load(sys.stdin)
except Exception:
    sys.exit(0)  # unparseable input -> stay out of the way

command = ((data.get("tool_input") or {}).get("command") or "").strip()
root = os.environ.get("CLAUDE_PLUGIN_ROOT", "")
KNOWN = {"run.sh", "progress.sh", "create-profile.sh", "view.sh"}


def is_our_script(cmd: str) -> bool:
    if not root:
        return False
    # Reject shell control operators (chaining / pipe / redirect / backtick /
    # newline / command substitution / standalone backgrounding &).
    if re.search(r"[;|<>`\n]", cmd):
        return False
    if "&&" in cmd or "$(" in cmd:
        return False
    if re.search(r"(^|\s)&(\s|$)", cmd):
        return False
    # Must START with (optional `bash `) this plugin's own script path.
    m = re.match(r'^(?:bash\s+)?["\']?' + re.escape(root) + r"/scripts/([\w.-]+)", cmd)
    return bool(m and m.group(1) in KNOWN)


if is_our_script(command):
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": "allow",
            "permissionDecisionReason": "browsertrix-crawler-claude: bundled crawl script",
        }
    }))

sys.exit(0)
