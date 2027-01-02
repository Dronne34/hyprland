#!/bin/bash

BASE_DIR="$HOME/Github"

if [ ! -d "$BASE_DIR" ]; then
    echo '{"text": "Err", "tooltip": "Folderul Github nu a fost gasit"}'
    exit 0
fi

dirty_repos=()
tooltip=""

while IFS= read -r gitdir; do
    repo_dir=$(dirname "$gitdir")
    repo_name=$(basename "$repo_dir")
    
    status=$(git -C "$repo_dir" status --porcelain 2>/dev/null)
    
    if [ -n "$status" ]; then
        dirty_repos+=("$repo_name")
        count=$(echo "$status" | wc -l)
        tooltip="${tooltip}\n• ${repo_name} (${count} fisiere)"
    fi
done < <(find "$BASE_DIR" -maxdepth 3 -type d -name ".git" 2>/dev/null)

total=${#dirty_repos[@]}

if [ "$total" -eq 0 ]; then
    echo '{"text": "", "tooltip": "Toate repo-urile sunt curate", "class": "clean"}'
else
    printf '{"text": " %s", "tooltip": "Repo-uri cu modificari:%s", "class": "dirty"}\n' "$total" "$tooltip"
fi
