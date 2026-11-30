#!/bin/bash

get_hash() {
    sha1sum "$1" | cut -d' ' -f1
}
