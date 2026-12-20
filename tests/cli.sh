#!/usr/bin/env bash
# Run as an ordinary user, with no system package operations.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export PATH="$tmp:$PATH"
cat >"$tmp/pacman" <<'STUB'
#!/usr/bin/env bash
printf '<%s>\n' "$@"
exit "${MOCK_STATUS:-0}"
STUB
printf '#!/bin/sh\nexit 99\n' >"$tmp/pacman-key"
chmod +x "$tmp/pacman" "$tmp/pacman-key"

check() {
    local cmd=$1
    shift
    printf '<%s>\n' --color auto "$@" 'two words' '*' >"$tmp/expected"
    bash bin/packager "$cmd" 'two words' '*' >"$tmp/actual"
    diff -u "$tmp/expected" "$tmp/actual"
}
check install -S --needed
check remove -R
check upgrade -Syu
check search -Ss
check refresh -Sy
check clean -Sc
check -Qi -Qi
bash bin/packager --help >"$tmp/help"
grep -q 'Usage:' "$tmp/help"
bash bin/packager | cmp - "$tmp/help"
status=0
MOCK_STATUS=42 bash bin/packager -Q || status=$?
test "$status" = 42
echo 'CLI checks passed'
