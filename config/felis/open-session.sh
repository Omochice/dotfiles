# Nesting felis-tui inside a felis window would draw one session within another.
if [[ -n ${FELIS_SESSION_ID:-} ]]; then
  felis sessions switch "$1"
else
  exec felis-tui "$1"
fi
