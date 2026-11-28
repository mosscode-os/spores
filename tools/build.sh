#!/usr/bin/env bash
# Builds every app of the catalog from its pinned source and writes a signed
# catalog: OUTDIR/index.json, index.json.sig and the .spore packages.
#
#   tools/build.sh [--check] [OUTDIR]     (default OUTDIR: dist/)
#
#   --check   build and check only, no signing (for pull requests)
#
# Needs git, python3, clang with the wasm32 target, and the spore tool of
# the OS: SPORE=/path/to/spore (default ../mosscode/build-host/spore).
# The SDK version used for building is pinned in sdk.txt.
# Signing key: MC_CATALOG_KEY (default ~/.config/mosscode/keys/catalog-official.key);
# it never goes into this repository.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
CHECK=0
if [ "${1:-}" = "--check" ]; then
    CHECK=1
    shift
fi
OUT=$(mkdir -p "${1:-$ROOT/dist}" && cd "${1:-$ROOT/dist}" && pwd)
SPORE=${SPORE:-$ROOT/../mosscode/build-host/spore}
KEY=${MC_CATALOG_KEY:-$HOME/.config/mosscode/keys/catalog-official.key}
URL_BASE=${MC_CATALOG_URL:-https://github.com/mosscode-os/spores/releases/latest/download}
SDK_URL=https://github.com/mosscode-os/sdk.git

if [ ! -x "$SPORE" ]; then
    echo "spore tool not found at $SPORE (build mosscode: cmake -S host -B build-host)" >&2
    exit 1
fi
if [ "$CHECK" = 0 ] && [ ! -f "$KEY" ]; then
    echo "signing key not found at $KEY (set MC_CATALOG_KEY, or use --check)" >&2
    exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
rm -f "$OUT"/*.spore "$OUT"/index.json "$OUT"/index.json.sig

sdk_ref=$(tr -d ' \n' < "$ROOT/sdk.txt")
git -c advice.detachedHead=false clone -q --depth 1 --branch "$sdk_ref" "$SDK_URL" "$work/sdk"

for meta in "$ROOT"/apps/*/spore.json; do
    id=$(basename "$(dirname "$meta")")
    read -r url commit path < <(python3 -c '
import json, sys
d = json.load(open(sys.argv[1]))
print(d["source"], d["commit"], d["path"])' "$meta")
    src="$work/src-$id"
    git clone -q "$url" "$src"
    git -C "$src" -c advice.detachedHead=false checkout -q "$commit"
    pkg=$(SPORE="$SPORE" "$work/sdk/tools/pack-app.sh" "$src/$path" "$OUT" | tail -1 | cut -d' ' -f1)
    got=$("$SPORE" info "$OUT/$pkg" | awk '/^id:/ {print $2}')
    if [ "$got" != "$id" ]; then
        echo "$meta: package says id $got, directory is $id" >&2
        exit 1
    fi
    echo "built $pkg"
done

if [ "$CHECK" = 1 ]; then
    echo "check ok (not signed)"
    exit 0
fi
"$SPORE" index --name mosscode --key "$KEY" --url-base "$URL_BASE" --out "$OUT" "$OUT"/*.spore
