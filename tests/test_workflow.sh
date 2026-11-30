#!/bin/bash

here=$(dirname "$(readlink -f "$0")")
mg="$here/../bin/minigit"
sandbox=/tmp/minigit_test
pass=0
fail=0

check() {
    if [[ "$2" == "ok" ]]; then
        echo "PASS: $1"
        pass=$((pass + 1))
    else
        echo "FAIL: $1"
        fail=$((fail + 1))
    fi
}

rm -rf "$sandbox"
mkdir -p "$sandbox"
cd "$sandbox" || exit 1

"$mg" init > /dev/null
[[ -d .minigit/commits && -f .minigit/index && -f .minigit/log.txt ]] && check "init creates .minigit" ok || check "init creates .minigit" bad

"$mg" init > /dev/null 2>&1 && check "second init is rejected" bad || check "second init is rejected" ok

echo "hello" > a.txt
echo "world" > b.txt
mkdir sub
echo "nested" > sub/c.txt

"$mg" add a.txt b.txt sub > /dev/null
[[ "$(cat .minigit/index)" == $'a.txt\nb.txt\nsub/c.txt' ]] && check "add writes sorted relative paths" ok || check "add writes sorted relative paths" bad

"$mg" add missing.txt > /dev/null 2>&1 && check "add rejects missing file" bad || check "add rejects missing file" ok

"$mg" commit > /dev/null 2>&1 && check "commit without -m fails" bad || check "commit without -m fails" ok

out=$("$mg" commit -m "first commit")
first=$(cat .minigit/HEAD)
[[ ${#first} -eq 40 && -f ".minigit/commits/$first.tar.gz" ]] && check "commit stores archive and HEAD" ok || check "commit stores archive and HEAD" bad
[[ "$out" == "[${first:0:7}] first commit" ]] && check "commit prints short hash and message" ok || check "commit prints short hash and message" bad

out=$("$mg" commit -m "again")
[[ "$out" == Nothing\ to\ commit* ]] && check "unchanged commit is skipped" ok || check "unchanged commit is skipped" bad

echo "changed" >> a.txt
echo "extra" > d.txt
out=$("$mg" status)
[[ "$out" == *"modified: a.txt"* ]] && check "status shows modified" ok || check "status shows modified" bad
[[ "$out" == *"untracked: d.txt"* ]] && check "status shows untracked" ok || check "status shows untracked" bad

out=$("$mg" diff)
[[ "$out" == *"+changed"* ]] && check "diff shows the edit" ok || check "diff shows the edit" bad
[[ "$out" != *d.txt* ]] && check "diff ignores untracked files" ok || check "diff ignores untracked files" bad

"$mg" commit -m "second commit" > /dev/null
second=$(cat .minigit/HEAD)
[[ "$second" != "$first" ]] && check "second commit has a new hash" ok || check "second commit has a new hash" bad

out=$("$mg" log)
[[ "$(echo "$out" | grep -c '^commit ')" -eq 2 ]] && check "log lists both commits" ok || check "log lists both commits" bad
[[ "$(echo "$out" | head -1)" == "commit $second" ]] && check "log shows newest first" ok || check "log shows newest first" bad

out=$("$mg" diff "${first:0:7}" "${second:0:7}")
[[ "$out" == *"+changed"* ]] && check "diff between two commits" ok || check "diff between two commits" bad

rm b.txt
out=$("$mg" status)
[[ "$out" == *"deleted: b.txt"* ]] && check "status shows deleted" ok || check "status shows deleted" bad

"$mg" revert "${first:0:7}" > /dev/null
[[ "$(cat a.txt)" == "hello" ]] && check "revert restores edited file" ok || check "revert restores edited file" bad
[[ "$(cat b.txt)" == "world" ]] && check "revert restores deleted file" ok || check "revert restores deleted file" bad
[[ "$(cat .minigit/HEAD)" == "$first" ]] && check "revert moves HEAD" ok || check "revert moves HEAD" bad

"$mg" revert deadbeef > /dev/null 2>&1 && check "revert rejects unknown hash" bad || check "revert rejects unknown hash" ok

echo
echo "Passed: $pass  Failed: $fail"
rm -rf "$sandbox"
[[ $fail -eq 0 ]]
