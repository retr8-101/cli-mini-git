#!/bin/bash

cmd_log() {
    local root log line hash rest date msg
    root=$(find_repo_root) || exit 1
    log="$root/.minigit/log.txt"

    if [[ ! -s "$log" ]]; then
        echo "No commits yet"
        return 0
    fi

    tac "$log" | while read -r line; do
        hash="${line%% | *}"
        rest="${line#* | }"
        date="${rest%% | *}"
        msg="${rest#* | }"
        echo "commit $hash"
        echo "Date:   $date"
        echo "    $msg"
        echo
    done
}
