#!/usr/bin/env python3
"""PreToolUse hook: stop Claude from pushing or publishing anything to GitHub.

Project rule: the user runs every push themselves. The permissions.deny rules in
.claude/settings.json catch commands that *start* with `git push`; this hook also catches
pushes hidden inside compound commands (`cd x && git push`), behind git options
(`git -C dir push`), inside `bash -c "..."` or `$(...)`, and GitHub CLI commands that push
or publish.

Input: the hook JSON on stdin. Exit 2 (message on stderr) blocks the tool call; exit 0
allows it. Anything that is not a shell command, or input that cannot be parsed, is
allowed, because the deny rules remain in force.
"""

import json
import shlex
import sys

# git global options that take a separate value: `git -C <path> push`
GIT_OPTIONS_WITH_VALUE = {"-C", "-c", "--git-dir", "--work-tree", "--namespace", "--config-env"}
# gh global options that take a separate value: `gh -R owner/repo pr create`
GH_OPTIONS_WITH_VALUE = {"-R", "--repo"}
# gh subcommands that push commits or publish content to GitHub
GH_BLOCKED = {
    ("repo", "sync"),
    ("pr", "create"),
    ("release", "create"),
    ("release", "upload"),
    ("release", "edit"),
    ("release", "delete"),
    ("gist", "create"),
}
# A quoted argument after one of these is itself a command: bash -c "git push", cmd /c "..."
RUNS_NEXT_ARG = {"-c", "-lc", "-ic", "/c", "/k", "-command", "eval"}
MAX_DEPTH = 3


def split_commands(command):
    """Split a command line into simple commands at ; && || | & newlines ( ) $( and
    backticks, ignoring separators inside quotes. Command substitution inside double
    quotes still starts a new command, because the shell runs it."""
    segments, buf = [], []
    quote = None
    i, n = 0, len(command)
    while i < n:
        ch, two = command[i], command[i:i + 2]
        if quote == "'":
            buf.append(ch)
            quote = None if ch == "'" else quote
            i += 1
        elif quote == '"':
            if ch == "\\" and i + 1 < n:
                buf.append(two)
                i += 2
            elif two == "$(" or ch == "`":
                segments.append("".join(buf))
                buf = []
                i += 2 if two == "$(" else 1
            else:
                buf.append(ch)
                quote = None if ch == '"' else quote
                i += 1
        elif ch == "\\" and i + 1 < n:
            buf.append(two)
            i += 2
        elif ch in ("'", '"'):
            quote = ch
            buf.append(ch)
            i += 1
        elif two in ("&&", "||", "$("):
            segments.append("".join(buf))
            buf = []
            i += 2
        elif ch in ";|&\n()`":
            segments.append("".join(buf))
            buf = []
            i += 1
        else:
            buf.append(ch)
            i += 1
    segments.append("".join(buf))
    return [s for s in segments if s.strip()]


def split_tokens(segment):
    try:
        tokens = shlex.split(segment, posix=True)
    except ValueError:
        tokens = segment.split()
    cleaned = (t.strip("\"'()`;") for t in tokens)
    return [t for t in cleaned if t]


def program_name(token):
    name = token.replace("\\", "/").rsplit("/", 1)[-1].lower()
    return name[:-4] if name.endswith(".exe") else name


def first_non_option(tokens, start, options_with_value):
    """Return (index, token) of the first argument after `start` that is not an option."""
    i = start
    while i < len(tokens):
        tok = tokens[i]
        if tok in options_with_value:
            i += 2
        elif tok.startswith("-"):
            i += 1
        else:
            return i, tok
    return None, None


def blocked_reason(command, depth=0):
    if depth > MAX_DEPTH:
        return None
    for segment in split_commands(command):
        tokens = split_tokens(segment)
        for i, tok in enumerate(tokens):
            name = program_name(tok)
            if name == "git":
                _, sub = first_non_option(tokens, i + 1, GIT_OPTIONS_WITH_VALUE)
                if sub == "push":
                    return "git push"
            elif name == "gh":
                j, first = first_non_option(tokens, i + 1, GH_OPTIONS_WITH_VALUE)
                if first is None:
                    continue
                _, second = first_non_option(tokens, j + 1, GH_OPTIONS_WITH_VALUE)
                if (first, second) in GH_BLOCKED:
                    return "gh %s %s" % (first, second)
                if (first, second) == ("repo", "create") and any(
                    t == "--push" or t.startswith("--push=") for t in tokens[i + 1:]
                ):
                    return "gh repo create --push"
            elif i > 0 and tokens[i - 1].lower() in RUNS_NEXT_ARG:
                reason = blocked_reason(tok, depth + 1)
                if reason:
                    return reason
    return None


def main():
    try:
        payload = json.load(sys.stdin)
    except Exception:
        return 0
    tool_input = payload.get("tool_input") or {}
    command = tool_input.get("command") if isinstance(tool_input, dict) else None
    if not isinstance(command, str) or not command.strip():
        return 0
    reason = blocked_reason(command)
    if reason:
        sys.stderr.write(
            "Blocked by Slam Robot project rule: Claude must never push or publish to GitHub "
            "(detected: %s). Leave the changes in the working tree and give the user the exact "
            "commands to run themselves (see CLAUDE.md, 'Git rules').\n" % reason
        )
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
