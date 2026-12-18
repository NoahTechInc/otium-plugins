#!/usr/bin/env bash
# The files served from <site>, the gh-pages branch: for each entry, its archive built once from its
# commit with the files $PROGRAM lists (`--files`, as an install keeps them) and kept after, so a
# repository deleted later breaks no install; its plugin.json, README.md, icon.png and images beside
# it, for a page to show before an install; and index.json, every entry with its archive's sha256.
#
#   PROGRAM=<otium-plugin-check> .github/scripts/publish.sh <site>
set -euo pipefail
shopt -s nullglob
site=$(cd "$1" && pwd)
scripts=$(dirname "$0")
work=$(mktemp -d)
mkdir -p "$site/archives" "$site/files"
# Served as written: no page here is built by Jekyll.
touch "$site/.nojekyll"

index='[]'
for entry in plugins/*.json; do
  id=$(jq -r .id "$entry")
  version=$(jq -r .version "$entry")
  archive="archives/$id-$version.zip"
  files="files/$id/$version"
  if [[ ! -f "$site/$archive" ]]; then
    folder=$("$scripts/plugin.sh" "$entry" "$work")
    (cd "$folder" && "$PROGRAM" --files . | zip -X -q -@ "$site/$archive")
    { printf '%s\n' plugin.json README.md icon.png; jq -r '(.images // [])[]' "$folder/plugin.json"; } |
      while IFS= read -r path; do
        # Only a file inside the plugin's folder, as the checks' lint asks of an image.
        [[ "$path" == /* || "$path" == *..* || ! -f "$folder/$path" ]] && continue
        mkdir -p "$(dirname "$site/$files/$path")"
        cp "$folder/$path" "$site/$files/$path"
      done
  fi
  index=$(jq \
    --slurpfile entry "$entry" \
    --slurpfile manifest "$site/$files/plugin.json" \
    --arg archive "$archive" \
    --arg sha256 "$(sha256sum "$site/$archive" | cut -d ' ' -f 1)" \
    --argjson size "$(wc -c < "$site/$archive" | tr -d ' ')" \
    --arg files "$files/" \
    '. + [$entry[0] + { archive: $archive, sha256: $sha256, size: $size, files: $files, manifest: $manifest[0] }]' \
    <<< "$index")
done
jq '{ plugins: . }' <<< "$index" > "$site/index.json"
