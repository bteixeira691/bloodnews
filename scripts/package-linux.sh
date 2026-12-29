#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VERSION="$(sed -n 's/^pub const APP_VERSION: str = "\([^"]*\)".*/\1/p' model.blood | head -n1)"
if [[ -z "$VERSION" ]]; then
  echo "package-linux: could not read APP_VERSION from model.blood" >&2
  exit 1
fi

ARCH="$(uname -m)"
DIST="$ROOT/dist"
STAGE="$DIST/bloodnews-${VERSION}-linux-${ARCH}"
TARBALL="$DIST/bloodnews-${VERSION}-linux-${ARCH}.tar.gz"
BIN="$STAGE/bin/bloodnews"

WGPU_PREFIX="${WGPU_NATIVE_PREFIX:-/usr/local}"
if [[ ! -f "$WGPU_PREFIX/include/webgpu/webgpu.h" || ! -f "$WGPU_PREFIX/lib/libwgpu_native.so" ]]; then
  echo "package-linux: wgpu-native v29 not found in ${WGPU_PREFIX}; install webgpu/webgpu.h and libwgpu_native.so under /usr/local (include/ and lib/), or set WGPU_NATIVE_PREFIX" >&2
  exit 1
fi

CLANG_BIN="${CLANG:-}"
if [[ -z "$CLANG_BIN" ]]; then
  if command -v clang-19 >/dev/null 2>&1; then
    CLANG_BIN=clang-19
  else
    CLANG_BIN=clang
  fi
fi

rm -rf "$STAGE"
mkdir -p "$STAGE/bin" "$STAGE/lib" "$STAGE/share/applications" "$STAGE/share/icons/hicolor/256x256/apps" "$DIST"

WRAPPER="$DIST/wgpu-cc"
cat > "$WRAPPER" <<EOF
#!/bin/sh
exec "$CLANG_BIN" -DUI_LINUX_HAS_WGPU=1 -I"$WGPU_PREFIX/include" -L"$WGPU_PREFIX/lib" -Wl,-rpath,'\$ORIGIN/../lib' "\$@"
EOF
chmod +x "$WRAPPER"

echo "==> Building bloodnews ${VERSION} (linux-${ARCH})"
BLOOD_CC="$WRAPPER" blood build bloodnews.main -o "$BIN"
chmod 755 "$BIN"
"$BIN" --version

cp "$WGPU_PREFIX/lib/libwgpu_native.so" "$STAGE/lib/libwgpu_native.so"
cp packaging/linux/bloodnews.desktop "$STAGE/share/applications/bloodnews.desktop"
cp assets/icon-256.png "$STAGE/share/icons/hicolor/256x256/apps/bloodnews.png"
cp LICENSE "$STAGE/LICENSE"
rm -f "$TARBALL"
tar -czf "$TARBALL" -C "$DIST" "bloodnews-${VERSION}-linux-${ARCH}"
echo "==> Built $STAGE"
echo "==> Wrote $TARBALL"
