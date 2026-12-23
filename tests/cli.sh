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

# Steam brings the Vulkan drivers of the graphics cards it finds.
mkdir -p "$tmp/pci"/{amd,intel,sound}
echo 0x030000 | tee "$tmp/pci"/{amd,intel}/class >/dev/null
echo 0x040300 >"$tmp/pci/sound/class"
echo 0x1002 | tee "$tmp/pci"/{amd,sound}/vendor >/dev/null
echo 0x8086 >"$tmp/pci/intel/vendor"
printf '<%s>\n' --color auto -Syu --needed --ask 4 --ignore linux --needed steam \
    lib32-vulkan-intel lib32-vulkan-radeon vulkan-intel vulkan-radeon >"$tmp/expected"
PACKAGER_PCI="$tmp/pci" bash bin/packager install steam | diff -u "$tmp/expected" -
printf '<%s>\n' --color auto -Ss steam | diff -u - <(bash bin/packager search steam)

bash bin/packager --help >"$tmp/help"
grep -q 'Usage:' "$tmp/help"
bash bin/packager | cmp - "$tmp/help"
status=0
MOCK_STATUS=42 bash bin/packager -Q || status=$?
test "$status" = 42
echo 'CLI checks passed'
