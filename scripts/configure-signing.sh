#!/bin/bash
# Pin the public certificate fingerprint in this checkout. No key material is copied.
set -euo pipefail
cd "$(dirname "$0")/.."
if (( $# > 1 )); then
    echo "用法: $0 [Apple Development 证书的 SHA-1 指纹]" >&2
    exit 2
fi
wanted="$(printf '%s' "${1:-}" | tr '[:lower:]' '[:upper:]')"
if (( $# == 1 )) && [[ ! "$wanted" =~ ^[0-9A-F]{40}$ ]]; then
    echo "请指定完整的 40 位证书指纹。" >&2
    exit 2
fi
identity="$(/usr/bin/security find-identity -v -p codesigning |
    awk -v wanted="$wanted" '/"Apple Development:/ && length($2) == 40 {
        id = toupper($2)
        if (!wanted || wanted == id) print id
    }' | sort -u)"
if [[ ! "$identity" =~ ^[0-9A-F]{40}$ ]]; then
    echo "未匹配到唯一有效的 Apple Development 身份。请用 security find-identity -v -p codesigning 查看并指定指纹。" >&2
    exit 1
fi
git config --local mwb.signingIdentity "$identity"
echo "已为当前仓库固定 Apple Development 签名身份。"
