# codebase-memory-mcp: a code knowledge graph that coding agents query over MCP.
# Only the MCP server is registered with Claude Code; the tool's own `install`
# is skipped on purpose (it copies a second binary to ~/.local/bin, edits
# ~/.zshrc and adds hooks that inject text into every session).
{ lib, pkgs, inputs, ... }:
let
  pkg = inputs.codebase-memory-mcp.packages.${pkgs.stdenv.hostPlatform.system}.default;
  bin = "${pkg}/bin/codebase-memory-mcp";
  # store path, not the bare name, so it works from apps launched without
  # the shell's PATH
  server = builtins.toJSON { type = "stdio"; command = bin; args = [ ]; };
in
{
  home.packages = [ pkg ];

  # ~/.claude.json is Claude Code's own state file (writable, rewritten by
  # Claude), so it can't be a store link: set only our key and keep the rest.
  # Written via a temp file in the same folder + mv (atomic replace), so a
  # crash mid-write can't leave Claude a truncated file.
  home.activation.claudeCodebaseMemoryMcp = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    f="$HOME/.claude.json"
    jq=${pkgs.jq}/bin/jq
    cur=$( [ -f "$f" ] && "$jq" . "$f" || echo '{}' )
    new=$(printf '%s' "$cur" | "$jq" --argjson s '${server}' '.mcpServers["codebase-memory"] = $s') || new=
    if [ -z "$new" ]; then
      warnEcho "codebase-memory: could not merge MCP server into $f"
    elif [ "$new" != "$cur" ]; then
      tmp=$(mktemp "$f.XXXXXX")
      printf '%s\n' "$new" > "$tmp"
      run mv "$tmp" "$f"
      rm -f "$tmp" # only left over on a dry run, where `run` skips the mv
    fi

    # index a repo on the first MCP session in it; auto_watch keeps it fresh
    if [ "$(${bin} config get auto_index 2>/dev/null)" != true ]; then
      run ${bin} config set auto_index true >/dev/null \
        || warnEcho "codebase-memory: could not enable auto_index"
    fi
  '';
}
