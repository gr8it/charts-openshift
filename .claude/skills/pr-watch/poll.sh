#!/usr/bin/env bash
# Poll GitHub for open, non-draft PRs that request review from the current gh user.
# Prints one line per PR head commit not reported before (state kept in $STATE),
# so a PR is reported again only after new commits are pushed.
# Meant to run under Claude Code's Monitor tool: every stdout line is an event.
set -u

REPOS=(gr8it/charts-openshift gr8it/conf-socpoist)
INTERVAL=${PR_WATCH_INTERVAL:-1800}
STATE=${PR_WATCH_STATE:-$(dirname "$(readlink -f "$0")")/seen}
touch "$STATE"

while true; do
	for repo in "${REPOS[@]}"; do
		if ! out=$(gh pr list -R "$repo" --state open --search "review-requested:@me draft:false" \
			--json number,headRefOid,additions,deletions,title,url \
			--jq '.[] | "\(.number)\t\(.headRefOid)\t\(.additions + .deletions)\t\(.url)\t\(.title)"' 2>&1); then
			echo "PR_WATCH_ERROR repo=$repo: ${out//$'\n'/ }"
			continue
		fi
		while IFS=$'\t' read -r num sha lines url title; do
			[ -n "$num" ] || continue
			key="$repo#$num@$sha"
			grep -qxF "$key" "$STATE" && continue
			echo "$key" >>"$STATE"
			echo "PR_REVIEW_NEEDED repo=$repo pr=$num sha=$sha lines=$lines url=$url title=$title"
		done <<<"$out"
	done
	sleep "$INTERVAL"
done
