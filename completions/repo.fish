# Autoload repo.fish so completions use the same discovery and matching rules.
functions -q repo; or return

function __repo_complete_repos
    set -l base_dir ~/Developer
    set -l cache_file ~/.cache/fish/repo_paths_v2
    set -l cache_age 300
    
    if not test -d (dirname $cache_file)
        mkdir -p (dirname $cache_file)
    end
    
    if test -f $cache_file; and test (math (date +%s) - (stat -c %Y $cache_file 2>/dev/null || stat -f %m $cache_file)) -lt $cache_age
        cat $cache_file
        return
    end
    
    __repo_list_repos "$base_dir" | string replace -- "$base_dir/" '' > $cache_file

    cat $cache_file
end

function __repo_complete_matching_repos
    set -l query (commandline -t)

    if test -z "$query"
        __repo_complete_repos
        return
    end

    set -l query_regex (string escape --style=regex -- "$query")

    __repo_complete_repos | string match -ire -- "$query_regex"
end

function __repo_complete_resolve_repo_path
    set -l matches (__repo_resolve_repo_paths "$argv[1]" ~/Developer 2>/dev/null)
    if test (count $matches) -eq 1
        echo "$matches[1]"
    end
end

function __repo_complete_branches
    set -l repo_path (__repo_complete_resolve_repo_path $argv[1])
    set -q repo_path[1]; or return

    if test -d "$repo_path/.git"
        git -C $repo_path branch -a --format='%(refname:short)' 2>/dev/null | string replace 'origin/' ''
    end
end

complete -c repo -f

complete -c repo -n '__fish_is_first_token' -a '(__repo_complete_matching_repos)' -d 'Repository'

complete -c repo -n 'test (count (commandline -opc)) -eq 2' -a '(__repo_complete_branches (commandline -opc)[2])' -d 'Branch'
