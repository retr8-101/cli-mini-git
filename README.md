# cli-mini-git

A lightweight, local, snapshot-based CLI version control tool built in Bash using `diff`, `tar`, and `sha1sum` for the Scripting Workshop final project.

## Team & Module Allocations

| Contributor | Student ID | Assigned Files |
| :--- | :--- | :--- |
| **Nagarjuna Reddy Bemidigi** | SE25UARI046 | `bin/minigit`, `lib/init.sh`, `utils/common.sh` |
| **Sree Vibhav Budaty** | SE25UARI010 | `lib/diff.sh` |
| **Siddharth Kothpalli** | SE25UARI025 | `lib/add.sh`, `lib/commit.sh`, `utils/hash.sh` |
| **Aryan Rungta** | SE25UARI002 | `lib/status.sh` |
| **Sujith Ambadi** | SE25UARI032 | `lib/revert.sh`, `lib/log.sh` |

## Usage

minigit is not installed system-wide. Clone the repo and call `bin/minigit` by its path from inside the project you want to track:

```bash
git clone git@github.com:retr8-101/cli-mini-git.git
cd your-project
/path/to/cli-mini-git/bin/minigit init
/path/to/cli-mini-git/bin/minigit add file.txt
```

To type `minigit <command>` instead, symlink it onto your `PATH`:

```bash
ln -s /path/to/cli-mini-git/bin/minigit ~/.local/bin/minigit
```

In the table below, `minigit` stands for either form.

| Command | Description |
| :--- | :--- |
| `minigit init` | Create a repository in the current directory |
| `minigit add <file\|dir>...` | Track files or whole directories |
| `minigit commit -m "message"` | Save a snapshot of the tracked files |
| `minigit status` | Show `modified`, `deleted`, `new file` and `untracked` files |
| `minigit log` | Show commit history, newest first |
| `minigit diff` | Compare tracked files against the last commit |
| `minigit diff <hash>` | Compare tracked files against a commit |
| `minigit diff <hash1> <hash2>` | Compare two commits |
| `minigit revert <hash>` | Restore files from a commit (short hashes work) |

### Example

```bash
minigit init
minigit add notes.txt
minigit commit -m "first version"
minigit diff
minigit log
minigit revert <hash>
```

## How It Works

Each commit is a `tar.gz` of the tracked files, named by its `sha1sum`, and stored in `.minigit/commits/`. `.minigit/index` lists tracked files, `.minigit/HEAD` holds the latest hash, and `.minigit/log.txt` holds the history.

## Testing

```bash
bash tests/test_workflow.sh
```
