path=$1
# felis sessions have no names, so the tag is what finds the session of a repository again.
tag=$(basename "$(dirname "$path")")/$(basename "$path")

# Listing fails while no daemon runs, and spawning starts one.
roster=$(felis sessions list --tag "$tag" --format json 2>/dev/null) || roster='{"sessions":[]}'
id=$(jq --raw-output 'first(.sessions[] | select(.exited | not) | .id)' <<<"$roster")
if [[ -z $id ]]; then
  id=$(felis sessions spawn --cwd "$path" --tag "$tag")
fi
exec felis-open-session "$id"
