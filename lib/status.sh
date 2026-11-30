#!/bin/bash

cmd_status() {
    local root dir head tmp f
    root=$(find_repo_root) || exit 1
    dir="$root/.minigit"
    head=$(get_head "$root")

    tmp=$(mktemp -d /tmp/minigit_status.XXXXXX)
    trap 'rm -rf "$tmp"' EXIT

    if [[ -n "$head" ]]; then
        echo "On commit ${head:0:7}"
        tar -xzf "$dir/commits/$head.tar.gz" -C "$tmp"
    else
        echo "No commits yet"
    fi

    while read -r f; do
        if [[ ! -e "$root/$f" ]]; then
            echo "deleted: $f"
        elif [[ ! -e "$tmp/$f" ]]; then
            echo "new file: $f"
        elif ! cmp -s "$tmp/$f" "$root/$f"; then
            echo "modified: $f"
        fi
    done < "$dir/index"

    (cd "$root" && find . -type f -not -path './.minigit/*' -not -path './.git/*' \
        | sed 's|^\./||' | sort) | grep -vxFf "$dir/index" | sed 's/^/untracked: /'
    return 0
}
