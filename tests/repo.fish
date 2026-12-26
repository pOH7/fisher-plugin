# Run with fish --no-config tests/repo.fish
set -p fish_function_path (path resolve (status dirname)/../functions)
source (status dirname)/../completions/repo.fish

set -l tmp (mktemp -d); or exit 1
function cleanup --on-event fish_exit --inherit-variable tmp
    rm -rf -- "$tmp"
end
set -gx HOME "$tmp"
cd "$tmp"; or exit 1
set -l base "$HOME/Developer"
set -l org "$base/github.com/org"
mkdir -p "$org"/{check_signature_format,mail-signatures}/.git; or exit 1

# A whole word in one name must not hide a substring in another.
set -l matches (__repo_resolve_repo_paths signature "$base")
if test (count $matches) -ne 2; or not contains -- "$org/mail-signatures" $matches
    echo "Expected both signature repositories, got $matches" >&2
    exit 1
end

set -l completions (complete -C 'repo signature' | string split -f 1 \t)
if test (count $completions) -ne 2; or not contains -- github.com/org/mail-signatures $completions
    echo "Expected both signature completions, got $completions" >&2
    exit 1
end

# Branch completion must not assume a repository before the user selects one.
set -l selected (__repo_complete_resolve_repo_path signature)
if set -q selected[1]
    echo "Ambiguous query resolved to $selected for branch completion" >&2
    exit 1
end

mkdir -p "$org/signature/.git"; or exit 1
set -l exact (__repo_resolve_repo_paths SIGNATURE "$base")
set -l selected (__repo_complete_resolve_repo_path SIGNATURE)
if test "$exact" != "$org/signature"; or test "$selected" != "$org/signature"
    echo "Expected the exact repository name, got $exact" >&2
    exit 1
end

# Ordinary folders in the current directory and search root must not shadow a repository.
mkdir -p "$tmp/homelab" "$base/homelab" "$org/homelab/.git"; or exit 1
set -l selected (__repo_complete_resolve_repo_path homelab)
repo homelab >/dev/null; or exit 1
if test "$PWD" != "$org/homelab"; or test "$selected" != "$org/homelab"
    echo "Expected $org/homelab, got $PWD for navigation and $selected for completion" >&2
    exit 1
end
