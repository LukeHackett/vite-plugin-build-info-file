#!/usr/bin/env bash
# Posts one sticky pull request comment per Node version, found again on later runs through a hidden
# marker on its first line. Pull requests from forks and from Dependabot get a read-only token, so
# this script may fail there without affecting the result of the build.
#
# Expects GH_TOKEN, REPOSITORY, RUN_ID, RUN_ATTEMPT, PR_NUMBER and HEAD_SHA in the environment, and the
# downloaded results-<node version> artifacts in ./results.
set -euo pipefail
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
api="repos/$REPOSITORY"

# A cancelled run still reaches this job, so skip it when a newer commit has superseded it.
current_sha=$(gh api "$api/pulls/$PR_NUMBER" --jq '.head.sha')
if [[ "$current_sha" != "$HEAD_SHA" ]]; then
  echo "A newer commit has been pushed, leaving the comments to its run."
  exit 0
fi

jobs=$(gh api "$api/actions/runs/$RUN_ID/jobs" --paginate --jq '.jobs[]' | jq -s '.')
# The reports are produced by the test jobs, so only numbers are read from them. A report that
# does not have the expected shape is left out, and its comment says so.
tests='{}'
coverage='{}'
for directory in results/results-*/; do
  [[ -d "$directory" ]] || continue
  version="${directory#results/results-}"
  version="${version%/}"
  if summary=$(jq -c --arg version "$version" '
    {
      ($version): {
        passed: (.numPassedTests | tonumber),
        failed: (.numFailedTests | tonumber),
        skipped: ((.numPendingTests | tonumber) + (.numTodoTests | tonumber))
      }
    }
  ' "${directory}test-results.json" 2> /dev/null); then
    tests=$(jq -c --argjson summary "$summary" '. + $summary' <<< "$tests")
  fi
  if summary=$(jq -c --arg version "$version" '
    {
      ($version): (
        .total
        | with_entries(select(.key | IN("statements", "branches", "functions", "lines")))
        | map_values({covered: (.covered | tonumber), total: (.total | tonumber), pct: (.pct | tonumber)})
      )
    }
  ' "${directory}coverage/coverage-summary.json" 2> /dev/null); then
    coverage=$(jq -c --argjson summary "$summary" '. + $summary' <<< "$coverage")
  fi
done
comments=$(jq -c -f "$script_dir/comment.jq" --argjson tests "$tests" --argjson coverage "$coverage" --arg sha "${HEAD_SHA:0:7}" --arg attempt "$RUN_ATTEMPT" <<< "$jobs")
if [[ -z "$comments" ]]; then
  echo "No Node version jobs found."
  exit 0
fi

existing=$(gh api "$api/issues/$PR_NUMBER/comments" --paginate --jq '
  .[]
  | select(.user.login == "github-actions[bot]" and (.body | startswith("<!-- build-status:")))
  | {id, marker: (.body | split("\n")[0])}
' | jq -s '.')

while IFS= read -r comment; do
  marker=$(jq -r '.marker' <<< "$comment")
  body=$(jq -r '.body' <<< "$comment")
  id=$(jq -r --arg marker "$marker" 'map(select(.marker == $marker)) | first | .id // empty' <<< "$existing")
  if [[ -n "$id" ]]; then
    gh api --method PATCH "$api/issues/comments/$id" -f body="$body" > /dev/null
  else
    gh api --method POST "$api/issues/$PR_NUMBER/comments" -f body="$body" > /dev/null
  fi
done <<< "$comments"

# Remove the comments of Node versions that are no longer in the matrix.
current_markers=$(jq -r '.marker' <<< "$comments")
while IFS=$'\t' read -r id marker; do
  if ! grep -qxF "$marker" <<< "$current_markers"; then
    gh api --method DELETE "$api/issues/comments/$id" > /dev/null
  fi
done < <(jq -r '.[] | [.id, .marker] | @tsv' <<< "$existing")
