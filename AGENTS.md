# Homebrew tap repository instructions

## Formula updaters

- Each `Update …` workflow verifies a source repository's nightly, mirrors it
  to a release here, then updates `Formula/` and pushes to `main`.
- The workflows run only when triggered by hand. Do not restore a schedule
  unless the user explicitly asks.
- Running a workflow publishes content. Never run one as a test.
- The three workflows share most of their steps. Apply a change to a shared
  step to all three.
- Read from GitHub through `.github/scripts/github-get.sh` and push through
  `.github/scripts/push-main.sh`.
- Never retry or skip a verification step to make a run pass.

## Intermittent failures

A workflow can fail with no change in either repository and pass when run again
later. Of 517 runs from July to December 2026, 13 failed:

- 10 failed with `curl` exit code 22. The 4 with surviving logs were all HTTP
  403. API requests carried no token then, so the likely cause is GitHub's
  anonymous rate limit on shared runner IPs, and `curl --retry` does not retry
  a 403.
- 3 failed with exit code 1 within one hour on 2026-07-16, with no code change
  around them. Their logs have expired and the cause is unknown.

Requests now carry a token. Network errors, HTTP 408, 429, 5xx, and rate-limit
403s are retried up to 4 times, after 5, 15, 30, and 60 seconds. Fetching and
pushing `main` is retried up to 3 times.

`gh release create` and `gh release delete` are deliberately not retried,
because a failure does not show how far they got. A new run checks whether the
mirror is complete and rebuilds an incomplete one that no formula references.

## Triage

Start with the last lines of the failed step's log:

- `failed after N attempts`, `GitHub asks to wait`, or
  `Failed to update the tap`: probably transient. Check
  https://www.githubstatus.com and run it again later. Treat two failures in a
  row as a real error.
- `not a rate limit`, HTTP 401, or HTTP 404: a permission, URL, or source
  release problem. Running it again will not help.
- A bare exit from `test` or `[[ … ]]` with no message: verification failed,
  such as a size, SHA-256, or tag mismatch. If the source was publishing a
  nightly at the time, run it again once that finishes. Otherwise inspect the
  source release; do not loosen the check.
- `Refusing to replace an incomplete mirror`: the formula references an
  incomplete mirror. This needs manual repair.
- `Formula update conflicts`: `main` has a conflicting formula change. This
  needs manual resolution.

If a run succeeds but the formula does not change, look for
`two-minute publication quiet window` in the log. The workflow skips a source release less
than two minutes old; wait and run it again.

## Conventions

- Write code, comments, and documentation in English.
- This repository is public. Refer to its owner as "the user", not by name.
