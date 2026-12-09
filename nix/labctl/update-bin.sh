#!/usr/bin/env bash
# Pin labctl-bin to the labctl release required in go.mod (or the version given as argument).
set -euo pipefail

cd "$(dirname "$0")"

version="${1:-$(awk '$1 == "github.com/iximiuz/labctl" { print $2; exit }' ../../go.mod)}"
version="v${version#v}"

if [[ "$version" =~ -([0-9]+\.)?[0-9]{14}-[0-9a-f]{12}$ ]]; then
    echo "go.mod requires a labctl commit ($version), not a release: no prebuilt binaries to pin" >&2
    exit 1
fi

base="https://github.com/iximiuz/labctl/releases/download/$version"
checksums="$(curl -fsSL "$base/checksums.txt")"

declare -A platforms=(
    [x86_64-linux]=linux_amd64
    [aarch64-linux]=linux_arm64
    [x86_64-darwin]=darwin_amd64
    [aarch64-darwin]=darwin_arm64
)

{
    printf '{\n  "version": "%s",\n  "platforms": {' "${version#v}"
    sep=""
    for system in x86_64-linux aarch64-linux x86_64-darwin aarch64-darwin; do
        file="labctl_${platforms[$system]}.tar.gz"
        hex="$(awk -v f="$file" '$2 == f { print $1 }' <<<"$checksums")"
        [[ -n "$hex" ]] || { echo "no checksum for $file" >&2; exit 1; }
        hash="$(nix hash convert --hash-algo sha256 --to sri "$hex")"
        printf '%s\n    "%s": {\n      "url": "%s",\n      "hash": "%s"\n    }' "$sep" "$system" "$base/$file" "$hash"
        sep=","
    done
    printf '\n  }\n}\n'
} > bin-sources.json.tmp

mv bin-sources.json.tmp bin-sources.json
echo "labctl-bin pinned to $version"
