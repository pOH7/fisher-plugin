# repo

Navigate to repositories and worktrees from the current Fish session.

## Usage

```fish
repo
repo <repo-url>
repo <repo-path>
repo <repo-query>
repo <repo-path|repo-query> <branch>
```

## Modes

- `repo` with no arguments:
  If the current directory is inside a Git worktree, jump to the repository root. Otherwise print usage.
- `repo <repo-url>`:
  Clone the repository into `~/Developer/<host>/<path>` when it is missing, then `cd` into it.
- `repo <repo-path>`:
  Enter a repository by absolute path or by its path relative to `~/Developer`.
- `repo <repo-query>`:
  Search by repository name or relative path, ignoring case. A single match opens directly. For multiple matches, type to filter the list, use ↑ and ↓ to select a repository, then press Enter to open it or Esc to cancel.
- `repo <repo-path|repo-query> <branch>`:
  Create or reuse a worktree at `<repo-path>_<branch>` with `/` in the branch name replaced by `_`, then `cd` into it.

## Examples

```fish
# Jump to the root of the current repo
repo

# Clone into ~/Developer/github.com/org/project and enter it
repo https://github.com/org/project.git
repo git@github.com:org/project.git

# Enter an existing local repo
repo ~/Developer/github.com/org/project

# Resolve a unique local repo by query
repo fisher

# Create or reuse a worktree
repo ~/Developer/github.com/org/project feature/login
repo fisher feature/login
```

## Behavior Notes

- The clone base directory is hard-coded to `~/Developer`.
- URL inputs are converted to a local path by stripping the protocol or SSH prefix and removing the trailing `.git`.
- Local repo discovery follows symlinked directories under `~/Developer`.
- Repository names are resolved under `~/Developer`. A same-named folder in the current directory has no effect on the search.
- A full repository name or relative path takes priority. Otherwise, the list includes every path containing the query. For example, `repo signature` matches both `check_signature_format` and `mail-signatures`.
- The same selection prompt applies before opening a worktree. In scripts, with redirected input, or without `fzf`, an ambiguous query lists the matches and returns a nonzero status without changing directories.
- Worktree creation delegates to `git worktree add`, so branch handling follows Git's normal rules.
- Because `repo` performs `cd`, it is only useful as a shell function, not as an external script.

## Requirements

- `git` for clone and worktree flows
- `fzf` on `PATH` or at `~/.fzf/bin/fzf` for interactive selection
- Existing local paths when using `repo <repo-path>`
