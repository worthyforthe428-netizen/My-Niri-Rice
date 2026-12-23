#!/usr/bin/env bash
# Refresh home/ from the live configs. Run it after changing your setup.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SECRET_PATTERN='(api_?key|secret|token|password)["'\'' ]*[:= ] *["'\'']?[A-Za-z0-9_./+-]{16,}|gh[pousr]_[A-Za-z0-9]{20}|hf_[A-Za-z0-9]{20}|sk-[A-Za-z0-9_-]{20}|AIza[A-Za-z0-9_-]{30}|PRIVATE KEY'

staging="$(mktemp -d "$REPO_DIR/.staging.XXXXXX")"
trap 'rm -rf "$staging"' EXIT

mapfile -t paths < <(grep -vE '^[[:space:]]*(#|$)' "$REPO_DIR/files.txt")
((${#paths[@]})) || { echo "files.txt lists nothing to collect." >&2; exit 1; }
for path in "${paths[@]}"; do
    if [[ ! -e "$HOME/$path" ]]; then
        echo "Missing: ~/$path (remove it from files.txt if you no longer use it)" >&2
        exit 1
    fi
done

(cd "$HOME" && rsync -aR --exclude-from="$REPO_DIR/exclude.txt" "${paths[@]}" "$staging/")

if grep -rnIiE "$SECRET_PATTERN" "$staging"; then
    echo "Possible secret found above; home/ was left unchanged." >&2
    exit 1
fi

mkdir -p "$REPO_DIR/home"
rsync -a --delete "$staging/" "$REPO_DIR/home/"
# The path of the original home, so install.sh can rewrite it for another user.
printf '%s\n' "$HOME" > "$REPO_DIR/source-home.txt"
echo "Updated $REPO_DIR/home ($(find "$REPO_DIR/home" -type f | wc -l) files)"
