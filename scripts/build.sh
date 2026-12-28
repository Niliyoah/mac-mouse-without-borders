#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

# A configured build must never silently fall back to ad hoc signing.
pinned="$(git config --local --get mwb.signingIdentity 2>/dev/null || true)"
if [[ -n "$pinned" ]]; then
    if [[ ! "$pinned" =~ ^[0-9A-F]{40}$ ]] || [[ -n "${SIGN_IDENTITY:-}" && "$SIGN_IDENTITY" != "$pinned" ]]; then
        echo "签名配置无效或与本地固定身份冲突。请检查 SIGN_IDENTITY 和本地 Git 配置。" >&2
        exit 1
    fi
    if ! /usr/bin/security find-identity -v -p codesigning |
        awk -v id="$pinned" '/"Apple Development:/ && toupper($2) == id { found=1 } END { exit !found }'; then
        echo "固定的 Apple Development 证书不可用。请检查钥匙串或重新配置签名。" >&2
        exit 1
    fi
fi
identity="${pinned:-${SIGN_IDENTITY:-}}"
if [[ -z "$identity" ]]; then
    echo "请先运行 ./scripts/configure-signing.sh。仅临时试用可显式指定 SIGN_IDENTITY=-。" >&2
    exit 1
fi

swift build -c release --product MWBMacClientApp
rel="$(swift build -c release --show-bin-path)"
mkdir -p dist
stage="$(mktemp -d "$PWD/dist/.build.XXXXXXXX")"
trap 'rm -rf "$stage"' EXIT
app="$stage/无界鼠标.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$rel/MWBMacClientApp" "$app/Contents/MacOS/"
cp App/Info.plist "$app/Contents/"
cp App/AppIcon.icns LICENSE LICENSES/PowerToys.txt "$app/Contents/Resources/"
plutil -lint "$app/Contents/Info.plist"
/usr/bin/codesign --force --sign "$identity" "$app"
if [[ -n "$pinned" ]]; then
    requirement="identifier \"org.mwbmac.client\" and anchor apple generic and certificate leaf = H\"$pinned\""
    /usr/bin/codesign --verify --strict -R="$requirement" "$app"
fi
/usr/bin/codesign --verify --strict --verbose=2 "$app"
dest="dist/无界鼠标.app"
if [[ -e "$dest" ]]; then
    mv "$dest" "$stage/previous.app"
fi
if ! mv "$app" "$dest"; then
    if [[ -e "$stage/previous.app" ]]; then mv "$stage/previous.app" "$dest"; fi
    exit 1
fi
echo "$PWD/$dest"
