#!/usr/bin/env sh
set -e
MIRROR=https://github.com/istio/istio/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver="$1"
    local os="$2"
    local archive="$3"
    local file="istio-${ver}-${os}.${archive}"
    local url="$MIRROR/$ver/${file}.sha256"
    local lsum="$DIR/${file}.sha256"
    local sum
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lsum" "$url"
    sum=$(awk -v f="$file" '$2 == f || $2 == "*" f {print $1}' "$lsum")
    if ! printf '%s' "$sum" | grep -Eqx '[0-9a-f]{64}'
    then
        echo "bad or missing checksum for $file in $url: '$sum'" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$os" "$sum"
}

dl_ver() {
    local ver="$1"
    printf "  '%s':\n" "$ver"
    dl "$ver" linux-amd64 tar.gz
    dl "$ver" linux-arm64 tar.gz
    dl "$ver" linux-armv7 tar.gz
    dl "$ver" osx tar.gz
    dl "$ver" osx-arm64 tar.gz
    dl "$ver" win zip
}

for v in "${@:-1.32.2}"; do
    dl_ver "$v"
done
