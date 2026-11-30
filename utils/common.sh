#!/bin/bash

die() {
    echo -e "\033[31mError: $1\033[0m" >&2
    exit 1
}

find_repo_root() {
    local dir="$PWD"
    while [[ "$dir" != "/" ]]; do
        if [[ -d "$dir/.minigit" ]]; then
            echo "$dir"
            return 0
        fi
        dir=$(dirname "$dir")
    done
    die "Not a minigit repository (run 'minigit init' first)"
}

get_head() {
    local head_file="$1/.minigit/HEAD"
    [[ -s "$head_file" ]] && cat "$head_file"
    return 0
}

# turns a full hash or a short prefix into the full hash of a stored commit
resolve_hash() {
    local root="$1" prefix="$2" file found="" count=0
    [[ -n "$prefix" ]] || die "Commit hash required"
    for file in "$root/.minigit/commits/$prefix"*.tar.gz; do
        [[ -e "$file" ]] || continue
        found=$(basename "$file" .tar.gz)
        count=$((count + 1))
    done
    [[ $count -eq 0 ]] && die "Commit $prefix does not exist"
    [[ $count -gt 1 ]] && die "Commit prefix $prefix is ambiguous"
    echo "$found"
}
