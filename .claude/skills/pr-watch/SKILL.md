---
name: pr-watch
description: Start (or stop) watching gr8it/charts-openshift and gr8it/conf-socpoist for PRs that request the user's review, and review each new PR head locally with the pr-reviewer subagent. Use only when the user types /pr-watch or asks to start/stop the PR watcher.
---

# PR watch

Runs only while this Claude Code session is open. Polling is a shell script (no model usage while idle); only new PR heads wake Claude.

## Start

Call Monitor with:

- command: `bash /home/psedlak/github/gr8it/charts-openshift/.claude/pr-watch/poll.sh`
- description: `PRs awaiting my review (charts-openshift, conf-socpoist)`
- timeout_ms: `1800000`

When the monitor expires, re-arm it with the same arguments (the script re-polls on start; already reported PR heads are skipped via its `seen` file). Tell the user once that the watcher is running; don't announce re-arms.

## On events

- `PR_REVIEW_NEEDED ... lines=<n>`:
  - `n` > 1000: don't review automatically. Tell the user in one line (repo#pr, title, size, url) and ask whether to review it.
  - otherwise: launch the Agent tool with `subagent_type: pr-reviewer`, prompt `repo=<repo> pr=<pr> sha=<sha>`. Several events at once → one agent per PR, launched in parallel.
- When a pr-reviewer finishes: relay its report to the user as-is (verdict first). Do not post anything to GitHub.
- `PR_WATCH_ERROR`: tell the user in one line (usually `gh auth` or network). Don't repeat the same error on every poll.

## Stop

`/pr-watch stop` or "stop watching PRs": TaskStop the monitor.

## Re-review a PR

`/pr-watch review <repo> <pr>`: launch pr-reviewer for that PR's current head directly (ignores the size limit).
