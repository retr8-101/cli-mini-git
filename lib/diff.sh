#!/bin/bash

cmd_diff() {
    local root dir tmp h1 h2 f old new
    [[ $# -gt 2 ]] && die "Usage: minigit diff [hash1] [hash2]"
    root=$(find_repo_root) || exit 1
    dir="$root/.minigit"

    tmp=$(mktemp -d /tmp/minigit_diff.XXXXXX)
    trap 'rm -rf "$tmp"' EXIT
    mkdir "$tmp/a" "$tmp/b"

    if [[ $# -eq 2 ]]; then
        h1=$(resolve_hash "$root" "$1") || exit 1
        h2=$(resolve_hash "$root" "$2") || exit 1
        tar -xzf "$dir/commits/$h1.tar.gz" -C "$tmp/a"
        tar -xzf "$dir/commits/$h2.tar.gz" -C "$tmp/b"
        (cd "$tmp" && diff -ru a b)
        return 0
    fi

    if [[ $# -eq 1 ]]; then
        h1=$(resolve_hash "$root" "$1") || exit 1
    else
        h1=$(get_head "$root")
        [[ -n "$h1" ]] || die "No commits yet"
    fi
    tar -xzf "$dir/commits/$h1.tar.gz" -C "$tmp/a"

    while read -r f; do
        old="$tmp/a/$f"
        new="$root/$f"
        [[ -e "$old" ]] || old=/dev/null
        [[ -e "$new" ]] || new=/dev/null
        [[ "$old" == /dev/null && "$new" == /dev/null ]] && continue
        diff -u --label "a/$f" --label "b/$f" "$old" "$new"
    done < "$dir/index"
    return 0
}
