#!/usr/bin/env sh
set -e
MIRROR=https://github.com/istio/istio/releases/download

dl()
{
    local ver="$1"
    local os="$2"
    local archive="$3"
    local url="$MIRROR/$ver/istio-${ver}-${os}.${archive}.sha256"
    local sum
    sum=$(curl -fsSL --proto '=https' --tlsv1.2 "$url" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'
    then
        echo "bad or missing checksum from $url: '$sum'" >&2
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

for v in "${@:-1.32.1}"; do
    dl_ver "$v"
done
