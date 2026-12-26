# Renders one comment per Node version of the Build workflow, as {marker, body}.
# Input: the jobs of the workflow run. Variables: $tests and $coverage (reports by Node version),
# $sha and $attempt.
def icon: ({success: "✅", failure: "❌", cancelled: "🚫", skipped: "⏭️", timed_out: "⏱️", in_progress: "⏳"}[.conclusion // "in_progress"] // "❔");
.[]
| select(.name | test("^Test \\(Node .+\\)$"))
| (.name | capture("^Test \\(Node (?<version>.+)\\)$") | .version) as $version
| ((.completed_at | fromdate) - (.started_at | fromdate)) as $seconds
| {
    marker: "<!-- build-status:\($version) -->",
    body: (
      [
        "<!-- build-status:\($version) -->",
        "## \(icon) Node \($version)",
        "",
        "| Status | Step |",
        "| --- | --- |"
      ]
      + [.steps[] | select(.name | test("^(Set up job|Post |Complete job)") | not) | "| \(icon) | \(.name) |"]
      + (
        $tests[$version] as $summary
        | if $summary then
          ["", "**Tests:** \($summary.passed) passed · \($summary.failed) failed · \($summary.skipped) skipped"]
        else
          ["", "_No test report was produced._"]
        end
      )
      + (
        $coverage[$version] as $summary
        | if $summary then
          ["", "**Coverage**", "", "| Metric | Covered | % |", "| --- | --- | --- |"]
          + [
            [["Statements", "statements"], ["Branches", "branches"], ["Functions", "functions"], ["Lines", "lines"]][] as [$label, $key]
            | ($summary[$key] // empty)
            | "| \($label) | \(.covered)/\(.total) | \(.pct)% |"
          ]
        else
          ["", "_No coverage report was produced._"]
        end
      )
      + ["", "commit `\($sha)` · attempt \($attempt) · \($seconds)s · [View job](\(.html_url))"]
      | join("\n")
    )
  }
