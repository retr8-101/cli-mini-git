#!/bin/bash

cmd_revert() {
    [[ $# -eq 1 ]] || die "Usage: minigit revert <hash>"
    local root dir hash
    root=$(find_repo_root) || exit 1
    dir="$root/.minigit"
    hash=$(resolve_hash "$root" "$1") || exit 1

    tar -xzf "$dir/commits/$hash.tar.gz" -C "$root" || die "Could not extract commit $hash"
    echo "$hash" > "$dir/HEAD"
    echo "Reverted working tree to commit ${hash:0:7}"
}
