#!/usr/bin/env bash
set -e
MIRROR=https://github.com/denoland/deno/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

# https://github.com/denoland/deno/releases/download/v1.22.0/deno-x86_64-unknown-linux-gnu.zip

dl()
{
    local -r ver=$1
    local -r os=$2
    local -r arch=$3
    local -r platform="${os}-${arch}"
    local -r url="$MIRROR/v$ver/deno-${arch}-${os}.zip"
    local -r lfile="$DIR/deno-${ver}-${platform}.zip"
    local sum

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url";
    then
        echo "failed to download $url" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    rm -f "$lfile"
    if ! [[ $sum =~ ^[0-9a-f]{64}$ ]];
    then
        echo "bad sha256 for $url: '$sum'" >&2
        exit 1
    fi

    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver() {
    local -r ver=$1
    printf "  '%s':\n" "$ver"
    dl "$ver" unknown-linux-gnu x86_64
    dl "$ver" unknown-linux-gnu aarch64
    dl "$ver" pc-windows-msvc x86_64
    dl "$ver" apple-darwin x86_64
    dl "$ver" apple-darwin aarch64
}

for v in "${@:-2.9.10}"
do
    dl_ver "$v"
done
