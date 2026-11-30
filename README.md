# cli-mini-git

A lightweight, snapshot-based CLI version control tool built in Bash using `diff`, `tar`, and `sha1sum` for the Scripting Workshop final project.

## Team & Module Allocations

| Contributor | Student ID | Assigned Files |
| :--- | :--- | :--- |
| **Nagarjuna Reddy Bemidigi** | SE25UARI046 | `bin/minigit`, `lib/init.sh`, `utils/common.sh` |
| **Sree Vibhav Budaty** | SE25UARI010 | `lib/diff.sh` |
| **Siddharth Kothpalli** | SE25UARI025 | `lib/add.sh`, `lib/commit.sh`, `utils/hash.sh` |
| **Aryan Rungta** | SE25UARI002 | `lib/status.sh` |
| **Sujith Ambadi** | SE25UARI032 | `lib/revert.sh`, `lib/log.sh` |

## Usage

Put `bin` on your PATH or call `bin/minigit` directly.

```bash
minigit init
minigit add file.txt notes/
minigit commit -m "first version"
minigit status
minigit diff                  # working tree vs last commit
minigit diff <hash1> <hash2>  # between two commits
minigit log
minigit revert <hash>         # short hashes work
```

Snapshots are stored in `.minigit/commits/<sha1>.tar.gz`. Run `bash tests/test_workflow.sh` to check everything end to end.
