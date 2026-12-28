#!/bin/bash
# wait-for-result.sh CONTEXT MINUTES: wait for a result from the PC, and fail if it is
# bad or does not come in time.  The PC sends it to a show-...-result workflow, which
# marks the commit with the status CONTEXT.
set -eu
repository="repos/$GITHUB_REPOSITORY"
# An older result does not count: the same commit may have been on another branch.
began=$(gh api "$repository/actions/runs/$GITHUB_RUN_ID" --jq .created_at)
newest="[.[] | select(.context == \"$1\" and .created_at >= \"$began\")][0] // empty
        | [.state, .target_url, .description] | join(\" \")"
shown=
end=$((SECONDS + $2 * 60))
while [ "$SECONDS" -lt "$end" ]; do
    # Without an answer from GitHub: ask again.
    result=$(gh api "$repository/commits/$GITHUB_SHA/statuses?per_page=100" --jq "$newest") || result=
    read -r state page title <<< "$result"
    if [ -n "$result" ] && [ "$result" != "$shown" ]; then
        printf '%s\n  logs: %s\n' "$title" "$page"
        shown=$result
    fi
    if [ "$state" = success ] || [ "$state" = failure ]; then
        echo "[$title]($page)" >> "$GITHUB_STEP_SUMMARY"
        [ "$state" = success ] && exit 0
        exit 1
    fi
    sleep 20
done
echo "::error::No result within $2 minutes.  Once the PC has sent one, re-run this job."
exit 1
