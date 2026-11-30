#!/bin/bash

cmd_add() {
    [[ $# -eq 0 ]] && die "Usage: minigit add <file|dir> [more...]"
    local root index f abs rel
    root=$(find_repo_root) || exit 1
    index="$root/.minigit/index"

    for f in "$@"; do
        [[ -e "$f" ]] || die "'$f' does not exist"
        abs=$(realpath "$f")
        if [[ "$abs" == "$root" ]]; then
            rel="."
        else
            rel="${abs#$root/}"
            [[ "$rel" == "$abs" ]] && die "'$f' is outside the repository"
        fi
        if [[ "$rel" == ".minigit" || "$rel" == .minigit/* ]]; then
            die "cannot add files inside .minigit"
        fi

        if [[ -d "$abs" ]]; then
            (cd "$root" && find "$rel" -type f -not -path './.minigit/*' -not -path './.git/*' \
                -not -path '.minigit/*' -not -path '.git/*' | sed 's|^\./||') >> "$index"
        else
            echo "$rel" >> "$index"
        fi
        sort -u "$index" -o "$index"
        echo "Added: $rel"
    done
}
