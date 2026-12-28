#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
here="$PWD/Tests"
mkdir -p .build
tmp="$(mktemp -d "$PWD/.build/mwb-tests.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
swiftc Sources/MWBMacClientCore/FinderFileWatch.swift Sources/MWBMacClientApp/SupportSummary.swift "$here/privacyTests.swift" -o "$tmp/privacyTests"
"$tmp/privacyTests"
swiftc Sources/MWBMacClientApp/LoginItem.swift "$here/loginItemTests.swift" -o "$tmp/loginItemTests"
"$tmp/loginItemTests"
swiftc Sources/MWBMacClientApp/PairingKeychain.swift "$here/pairingTests.swift" -o "$tmp/pairingTests"
"$tmp/pairingTests"
swiftc Sources/MWBMacClientCore/DeviceAddress.swift "$here/addressTests.swift" -o "$tmp/addressTests"
"$tmp/addressTests"
swiftc Sources/MWBMacClientCore/Protocol.swift Sources/MWBMacClientCore/RemoteInputGate.swift "$here/inputTests.swift" -o "$tmp/inputTests"
"$tmp/inputTests"
swift build -c release
rel="$(swift build -c release --show-bin-path)"
cp "$here/peer102.py" "$tmp/"
if [[ -f "$rel/MWBMacClientCore.o" ]]; then
    objects=("$rel/MWBMacClientCore.o" "$rel/CZlibShim.o")
else
    objects=("$rel"/MWBMacClientCore.build/*.o "$rel"/CZlibShim.build/*.o)
fi
swiftc -I "$rel" -I "$rel/Modules" -I Sources/CZlibShim/include "$here/check102.swift" "${objects[@]}" -lz -framework IOKit -o "$tmp/check102"
python3 "$tmp/peer102.py"
swiftc -I "$rel" -I "$rel/Modules" -I Sources/CZlibShim/include "$here/clipboardPrivacy.swift" "${objects[@]}" -lz -framework IOKit -o "$tmp/clipboardPrivacy"
"$tmp/clipboardPrivacy"
if "$rel/mwbmac" localhost 15101 REJECT_ARGV_TEST > "$tmp/cli.log" 2>&1; then exit 1; fi
grep -q -- '--key-stdin' "$tmp/cli.log"
if grep -q 'REJECT_ARGV_TEST' "$tmp/cli.log"; then exit 1; fi
echo "PASS CLI rejects positional keys without echoing"

for test in lang keycap keymap mouse-map clip-bundle clip-origin clip-image conn-reconnect-reset listener-retention reconnect-backoff screen-layout; do
    "$rel/mwbmac" "--$test-selftest"
done

if [[ "${MWB_TEST_DOTNET:-0}" == 1 ]]; then
    swiftc -I "$rel" -I "$rel/Modules" -I Sources/CZlibShim/include "$here/check103.swift" "${objects[@]}" -lz -framework IOKit -o "$tmp/check103"
    cp -R "$here/Peer103" "$tmp/"
    dotnet build "$tmp/Peer103/Peer103.csproj" --configuration Release --nologo
    dotnet "$tmp/Peer103/bin/Release/net10.0/Peer103.dll" "$tmp/check103"
fi
