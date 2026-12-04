#!/usr/bin/env bash
set -euo pipefail

repo="bob-builds-labs/0499"
ref="20.4.0.0"

fetch_dir() {
  local repo_path="$1"
  local local_dir="$2"
  mkdir -p "$local_dir"

  while IFS= read -r item; do
    local type name path url
    type=$(jq -r '.type' <<< "$item")
    name=$(jq -r '.name' <<< "$item")
    path=$(jq -r '.path' <<< "$item")

    if [[ "$type" == "file" ]]; then
      url=$(jq -r '.download_url' <<< "$item")
      curl -fsSL "$url" -o "$local_dir/$name"
      echo "Downloaded $path"
    elif [[ "$type" == "dir" ]]; then
      fetch_dir "$path" "$local_dir/$name"
    fi
  done < <(
    curl -fsSL "https://api.github.com/repos/$repo/contents/$repo_path?ref=$ref" |
      jq -c '.[]'
  )
}

fetch_dir "lab7/cloud-init" "./cloud-init"
