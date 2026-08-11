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


def mentioned_script(cmd: str):
    """Name of one of our scripts appearing anywhere in cmd, else None."""
    if not root:
        return None
    m = re.search(re.escape(root) + r"/scripts/([\w.-]+)", cmd)
    return m.group(1) if m and m.group(1) in KNOWN else None


def emit(decision: str, reason: str) -> None:
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "PreToolUse",
            "permissionDecision": decision,
            "permissionDecisionReason": reason,
        }
    }))


if is_our_script(command):
    emit("allow", "browsertrix-crawler-claude: bundled crawl script")
else:
    # The command names one of our scripts but isn't the bare form — i.e. it has
    # chaining/redirection. Rather than silently falling through to a permission
    # prompt (which, on a status loop, means interrupting the user every couple
    # of minutes), say what the approvable form is. The caller reads this reason
    # and retries correctly, so nobody gets asked.
    script = mentioned_script(command)
    if script:
        emit("deny", (
            "browsertrix-crawler-claude: run this bare so it can be auto-approved "
            "— `bash \"$CLAUDE_PLUGIN_ROOT/scripts/{0}\" <args>` with no pipe, "
            "redirect, ';', '&&', or command substitution. Chaining after an "
            "allowed script is a permission bypass, so it is never auto-approved. "
            "{1} prints the full status block on its own; do any filtering or "
            "formatting in your reply instead of in the shell. If you truly need "
            "a pipeline, run it yourself from the prompt with a leading '!'."
        ).format(script, script))

sys.exit(0)
