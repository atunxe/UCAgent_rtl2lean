#!/usr/bin/env bash
set -euo pipefail
src=$(cd -- "$(dirname -- "$0")" && pwd -P)
base="$HOME/.local/share/rtl2lean-workflow"
bin="$HOME/.local/bin"
case "${1:-}" in
    "") command_name=rtl2lean-workflow ;;
    --side-by-side) command_name=rtl2lean-workflow-1.5.1 ;;
    *) printf 'Usage: %s [--side-by-side]\n' "$0" >&2; exit 2 ;;
esac
link="$bin/$command_name"
dest="$base/1.5.1"
files=(rtl2lean-locked locked_verify.py register_bridge.py workflow_audit.py open_diagnostics.py cone_probe.py spec_audit.py report_html.py mmu_checks.py regress-l2.py WORKFLOW_ZH.md)
mkdir -p -- "$bin" "$base"
if [[ -e "$link" && ! -L "$link" ]]; then
    printf 'Existing executable preserved at %s\n' "$link" >&2
    exit 2
fi
if [[ -L "$link" && $(readlink -- "$link") != "$dest/rtl2lean-locked" &&
      $(readlink -- "$link") != "$base/1.5.0/rtl2lean-locked" &&
      $(readlink -- "$link") != "$base/1.4.0/rtl2lean-locked" &&
      $(readlink -- "$link") != "$base/1.3.0/rtl2lean-locked" &&
      $(readlink -- "$link") != "$base/1.2.0/rtl2lean-locked" ]]; then
    printf 'Existing link preserved at %s\n' "$link" >&2
    exit 2
fi
stage=$(mktemp -d -- "$base/.install-1.5.1.XXXXXXXX")
cleanup() {
    for file in "${files[@]}" link; do rm -f -- "$stage/$file"; done
    rmdir -- "$stage" 2>/dev/null || true
}
trap cleanup EXIT
install -m 755 -- "$src/rtl2lean-locked" "$stage/"
for file in "${files[@]:1}"; do install -m 644 -- "$src/$file" "$stage/"; done
PYTHONDONTWRITEBYTECODE=1 "$stage/rtl2lean-locked" --version
if [[ -d "$dest" ]]; then
    for file in "${files[@]}"; do
        cmp -- "$stage/$file" "$dest/$file"
    done
else
    mv -T -- "$stage" "$dest"
    stage=$(mktemp -d -- "$base/.link-1.5.1.XXXXXXXX")
fi
ln -s -- "$dest/rtl2lean-locked" "$stage/link"
mv -Tf -- "$stage/link" "$link"
printf 'Installed at %s\n' "$link"
