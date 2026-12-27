usage() {
  echo "usage: fa-cc [--new] <owner>/<repo>" >&2
  exit 2
}

die() {
  echo "fa-cc: $1" >&2
  exit 1
}

has_session() {
  local sessions
  sessions=$(zmx list --short) || die "zmx list failed"
  [[ $'\n'$sessions$'\n' == *$'\n'"$1"$'\n'* ]]
}

trust() {
  local config=${CLAUDE_CONFIG_DIR:-$HOME}/.claude.json
  # Claude Code holds this same lock directory while it rewrites the file, so neither side drops the other's change.
  local lock=$config.lock
  local tmp=$config.tmp.fa-cc.$$
  local tries=0
  [[ -s $config ]] || die "$1 is left untrusted because $config is missing or empty"
  until mkdir "$lock" 2>/dev/null; do
    ((++tries < 50)) || die "$1 is left untrusted because $lock is held"
    sleep 0.2
  done
  # shellcheck disable=SC2064
  trap "rm -f '$tmp'; rmdir '$lock'" EXIT
  # The file holds credentials, and a plain redirect would create the replacement readable by others.
  cp -p "$config" "$tmp"
  jq --arg path "$1" '.projects[$path].hasTrustDialogAccepted = true' "$config" >"$tmp"
  mv "$tmp" "$config"
  rmdir "$lock"
  trap - EXIT
}

drop_parent_session_env() {
  local name
  # Claude Code disables the editor in the shells it spawns, which would stay in effect in the fish left behind.
  [[ -z ${CLAUDECODE:-} ]] || unset AI_AGENT COREPACK_ENABLE_AUTO_PIN GIT_EDITOR
  for name in "${!CLAUDE@}"; do
    [[ " $preserved_env " == *" $name "* ]] || unset "$name"
  done
  # zmx switches the current client instead of creating a session while this is set.
  unset ZMX_SESSION
}

new=
if [[ ${1:-} == --new ]]; then
  new=1
  shift
fi
[[ $# -eq 1 && $1 =~ ^[A-Za-z0-9][A-Za-z0-9-]*/[A-Za-z0-9_.-]+$ && $1 != */. && $1 != */.. ]] || usage
repo=$1
name=${repo/\//-}-cc
# The other ghq root holds the plugin manager's clones, where the same repository can exist a second time.
root=$HOME/ghq

if has_session "$name"; then
  echo "exists: $name"
  exit 0
fi

mapfile -t found < <(GHQ_ROOT=$root ghq list --full-path --exact "$repo")
if [[ -n $new ]]; then
  [[ ${#found[@]} -eq 0 && ! -e $root/github.com/$repo ]] || die "$repo already exists"
  GHQ_ROOT=$root ghq create "$repo" >/dev/null
  path=$(git -C "$root/github.com/$repo" rev-parse --show-toplevel)
  log=$(cd "$path" && nix flake init -t "$template" </dev/null 2>&1) || die "$path was created, but expanding the template of $template failed: $log"
  trust "$path"
else
  [[ ${#found[@]} -eq 1 ]] || die "expected exactly one $repo in $root, found ${#found[@]}"
  path=${found[0]}
fi

drop_parent_session_env
cd "$path"
# Running claude directly would end the zmx session together with it.
zmx attach "$name" fish -C "claude --name $name --remote-control $name" </dev/null >/dev/null

for ((i = 0; i < 30; i++)); do
  sleep 1
  screen=$(zmx history "$name" --screen) || die "$name ended before it became ready"
  case $screen in
  *"Quick safety check"* | *"I trust this folder"*)
    echo "untrusted: $name waits for the trust prompt of $path"
    exit 1
    ;;
  *"/remote-control is active"*)
    echo "ready: $name in $path"
    exit 0
    ;;
  esac
done

echo "unknown: $name did not become ready in 30 seconds"
echo "$screen"
exit 1
