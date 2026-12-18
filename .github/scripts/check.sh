#!/usr/bin/env bash
# Each entry added or changed since <base>: its plugin fetched and checked by $PROGRAM as Otium's
# Check Plugin… checks it, and the page written to the job's summary with what the plugin asks for,
# what an update asks for that its listed release did not, and its size. Fails when one fails.
#
#   PROGRAM=<otium-plugin-check> .github/scripts/check.sh <base>
set -euo pipefail
base=$1
scripts=$(dirname "$0")
summary=${GITHUB_STEP_SUMMARY:-/dev/stdout}
work=$(mktemp -d)
failed=0

# A plugin's hosts and programs, a line each.
asks() {
  jq -r '((.hosts // [])[] | "host \(.)"), ((.programs // [])[] | "program \(.)")' "$1/plugin.json"
}

# Lines as one, joined by commas.
joined() {
  paste -s -d ',' - | sed 's/,/, /g'
}

checked=0
while IFS= read -r entry; do
  checked=$((checked + 1))
  name=$(basename "$entry")
  echo "## $name" >> "$summary"
  if ! folder=$("$scripts/plugin.sh" "$entry" "$work/new"); then
    echo "The entry is not sound: see the check's errors." >> "$summary"
    failed=1
    continue
  fi
  now=$(asks "$folder")
  {
    echo
    echo "Asks for: $(echo "$now" | grep . | joined || echo "nothing outside")."
    if git cat-file -e "$base:$entry" 2> /dev/null; then
      mkdir -p "$work/listed"
      git show "$base:$entry" > "$work/listed/$name"
      if before=$("$scripts/plugin.sh" "$work/listed/$name" "$work/old" 2> /dev/null); then
        added=$(comm -13 <(asks "$before" | sort) <(echo "$now" | sort) | grep . | joined || true)
        echo
        echo "An update. New since its listed release: ${added:-nothing, so it merges on green checks}."
      else
        echo
        echo "An update whose listed release could not be fetched again: read it as a new one."
      fi
    else
      echo
      echo "A new plugin: someone at Otium reads its first release."
    fi
    size=$(cd "$folder" && "$PROGRAM" --files . | while IFS= read -r path; do cat "$path"; done | wc -c | tr -d ' ')
    echo
    echo "Size: $size bytes, as installed."
    echo
  } >> "$summary"
  if ! "$PROGRAM" "$folder" >> "$summary"; then
    failed=1
  fi
done < <(git diff --name-only --diff-filter=AM "$base"...HEAD -- 'plugins/*.json')

if [[ $checked -eq 0 ]]; then
  echo "No entry is added or changed." >> "$summary"
fi
exit $failed
