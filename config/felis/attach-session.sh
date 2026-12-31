sessions=$(
  felis sessions list --format json |
    jq --raw-output --library-path "$SESSION_JQ_LIB" \
      --arg self "${FELIS_SESSION_ID:-}" \
      --arg home "$HOME" \
      'include "session";
      live($self)
      | [.id, (.cwd // .spawn_cwd // "" | shorten($home)), (.title // "")]
      | @tsv'
)
if [[ -z $sessions ]]; then
  echo "no felis session" >&2
  exit 1
fi

picked=$(
  fzf --delimiter '\t' --with-nth 2.. \
    --preview 'felis sessions capture {1} | perl -0777 -pe "s/^~[ \t]*\n//mg; s/\s+\z/\n/"' \
    --preview-window follow \
    --with-shell "$BASH -c" \
    --bind 'start,resize:transform:if (( FZF_COLUMNS < FZF_LINES * 2 )); then echo "change-preview-window(down)"; else echo "change-preview-window(right)"; fi' \
    <<<"$sessions"
) || exit 0

IFS=$'\t' read -r id _ <<<"$picked"
# Nesting felis-tui inside a felis window would draw one session within another.
if [[ -n ${FELIS_SESSION_ID:-} ]]; then
  felis sessions switch "$id"
else
  exec felis-tui "$id"
fi
