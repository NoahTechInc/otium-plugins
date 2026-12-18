#!/usr/bin/env bash
# The plugin an entry (plugins/<id>.json) names, fetched into <folder>/<id> once the entry is found
# sound: its id its file's name, lowercase words joined by `-`; its version a release; its commit the
# full one the tag `v<version>` names in its repository on GitHub; and its plugin.json naming that
# repository. Links are taken out, as an install leaves them out. Prints the plugin's folder.
#
#   .github/scripts/plugin.sh <entry> <folder>
set -euo pipefail
entry=$1
into=$2
export GIT_TERMINAL_PROMPT=0

fail() {
  echo "::error file=$entry::$1" >&2
  exit 1
}

jq -e 'type == "object" and (keys == ["commit", "id", "repo", "version"]) and all(.[]; type == "string")' \
  "$entry" > /dev/null || fail "an entry is its id, repo, version and commit, each a string, and nothing else"
id=$(jq -r .id "$entry")
repo=$(jq -r .repo "$entry")
version=$(jq -r .version "$entry")
commit=$(jq -r .commit "$entry")
[[ "$(basename "$entry" .json)" == "$id" ]] || fail "the file is named for its id: plugins/$id.json"
[[ "$id" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || fail "the id is lowercase words joined by -, as github-issues"
[[ "$repo" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || fail "repo is the plugin's repository on GitHub, as owner/name"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "version is a release, as 0.2.0"
[[ "$commit" =~ ^[0-9a-f]{40}$ ]] || fail "commit is the full commit, 40 hexadecimal digits"

url="https://github.com/$repo"
tag="v$version"
# An annotated tag's second line, ending ^{}, names its commit; it sorts after the first.
named=$(git ls-remote "$url" "refs/tags/$tag" "refs/tags/$tag^{}" 2> /dev/null | sort -k 2 | tail -n 1 | cut -f 1) ||
  fail "$repo could not be reached: it is not there, or it is private"
[[ -n "$named" ]] || fail "$repo has no tag $tag"
[[ "$named" == "$commit" ]] || fail "$tag names $named in $repo, not the entry's commit"

folder="$into/$id"
rm -rf "$folder"
git init --quiet "$folder"
git -C "$folder" fetch --quiet --depth 1 "$url" "refs/tags/$tag"
git -C "$folder" -c advice.detachedHead=false checkout --quiet FETCH_HEAD
[[ "$(git -C "$folder" rev-parse HEAD)" == "$commit" ]] || fail "$tag moved while it was fetched"
rm -rf "$folder/.git"
find "$folder" -type l -delete
[[ "$(jq -r '.repository // empty' "$folder/plugin.json" 2> /dev/null)" == "$url" ]] ||
  fail "plugin.json's repository is $url, the entry's repo"
echo "$folder"
