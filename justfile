set shell := ["bash", "-euo", "pipefail", "-c"]

host := "Marcos-MacBook-Pro"

# List available updates; changes nothing
outdated: outdated-flake outdated-tags outdated-brew

# Package versions the next `nix flake update` would bring (builds it: slow)
outdated-flake:
    #!/usr/bin/env bash
    set -euo pipefail
    # realpath: macOS temp dirs sit under symlinks (/tmp, /var), which nix refuses for lock paths
    tmp=$(realpath "$(mktemp -d)")
    trap 'rm -rf "$tmp"' EXIT
    # Separate lock file, so the working tree's flake.lock is never rewritten
    nix flake update --output-lock-file "$tmp/flake.lock"
    new=$(nix build --no-link --print-out-paths --reference-lock-file "$tmp/flake.lock" \
      '.#darwinConfigurations.{{ host }}.system')
    nvd diff /run/current-system "$new"

# Inputs pinned to a tag, which `nix flake update` never moves
outdated-tags:
    #!/usr/bin/env bash
    set -euo pipefail
    grep -oE 'github:[^/"]+/[^/"]+/v[0-9][^"]*' flake.nix | sed 's/^github://' |
      while IFS=/ read -r owner repo tag; do
        latest=$(gh release view -R "$owner/$repo" --json tagName -q .tagName 2>/dev/null || echo "?")
        if [[ "$latest" == "$tag" ]]; then
          echo "$owner/$repo $tag (latest)"
        else
          echo "$owner/$repo $tag -> $latest"
        fi
      done

outdated-brew:
    @brew outdated --greedy
