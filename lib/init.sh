#!/bin/bash

cmd_init() {
    [[ -d ".minigit" ]] && die "Repository already initialized"
    mkdir -p .minigit/commits
    touch .minigit/index .minigit/log.txt
    echo "Initialized empty minigit repository in $(pwd)/.minigit/"
}
