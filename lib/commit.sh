#!/bin/bash

cmd_commit() {
    local msg="" root dir tmp list hash f
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -m)
                [[ $# -ge 2 ]] || die "Option -m needs a message"
                msg="$2"
                shift 2
                ;;
            *) die "Usage: minigit commit -m \"message\"" ;;
        esac
    done
    msg="${msg//$'\n'/ }"
    [[ -n "$msg" ]] || die "Commit message required (use -m)"

    root=$(find_repo_root) || exit 1
    dir="$root/.minigit"
    [[ -s "$dir/index" ]] || die "Nothing staged (use minigit add)"

    # files deleted from disk stop being tracked
    list=$(mktemp /tmp/minigit_list.XXXXXX)
    while read -r f; do
        if [[ -e "$root/$f" ]]; then
            echo "$f" >> "$list"
        else
            echo "Removed from tracking: $f"
        fi
    done < "$dir/index"
    mv "$list" "$dir/index"
    [[ -s "$dir/index" ]] || die "Nothing staged (all tracked files are gone)"

    tmp=$(mktemp /tmp/minigit_commit.XXXXXX)
    if ! tar -czf "$tmp" -C "$root" -T "$dir/index"; then
        rm -f "$tmp"
        die "Could not create snapshot"
    fi
    hash=$(get_hash "$tmp")

    if [[ "$hash" == "$(get_head "$root")" ]]; then
        rm -f "$tmp"
        echo "Nothing to commit, files unchanged"
        return 0
    fi

    chmod 644 "$tmp"
    mv "$tmp" "$dir/commits/$hash.tar.gz"
    echo "$hash" > "$dir/HEAD"
    echo "$hash | $(date '+%Y-%m-%d %H:%M:%S') | $msg" >> "$dir/log.txt"
    echo "[${hash:0:7}] $msg"
}
