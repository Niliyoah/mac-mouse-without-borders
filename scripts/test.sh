#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
here="$PWD/Tests"
mkdir -p .build
tmp="$(mktemp -d "$PWD/.build/mwb102.XXXXXXXX")"
trap 'rm -rf "$tmp"' EXIT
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
"$rel/mwbmac" --lang-selftest
