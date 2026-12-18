#!/usr/bin/env bash
# The program the checks run, as .github/checker.env pins it: downloaded from this repository's
# release, and its sha256 checked before anything runs it. Prints where it is.
set -euo pipefail
source "$(dirname "$0")/../checker.env"
if [[ -z "$CHECKER_SHA256" ]]; then
  echo "::error file=.github/checker.env::no sha256 is pinned: the checks' program is not published yet" >&2
  exit 1
fi
program="${RUNNER_TEMP:-$(mktemp -d)}/otium-plugin-check"
curl --fail --silent --show-error --location --output "$program" \
  "https://github.com/$PLUGINS/releases/download/checker-$CHECKER/otium-plugin-check-x86_64-linux"
echo "$CHECKER_SHA256  $program" | sha256sum --check --quiet
chmod +x "$program"
echo "$program"
