# Removes what ai-beacon and herdr's ai-beacon workaround left in the mutable
# ~/.claude/settings.json: hooks and the status line tagged
# `# ai-beacon-managed`, and the herdr-core-claude-status hooks. They call
# /nix/store paths that a GC deletes, which breaks every Claude session.
# Drop this module once every machine and user has activated it.
{
  config,
  lib,
  pkgs,
  ...
}: let
  jq = lib.getExe pkgs.jq;
  settings = "${config.home.homeDirectory}/.claude/settings.json";
in {
  home.activation.aiBeaconCleanup = lib.hm.dag.entryAfter ["writeBoundary"] ''
    settings=${lib.escapeShellArg settings}
    if [ -f "$settings" ]; then
      ${jq} '
        def stale: (.command? // "") | (contains("# ai-beacon-managed") or contains("-herdr-core-claude-status"));
        (if (.statusLine | stale) then del(.statusLine) else . end)
        | if .hooks then
            .hooks |= (with_entries(.value |= (map(.hooks |= map(select(stale | not))) | map(select(.hooks | length > 0))))
              | with_entries(select(.value | length > 0)))
          else . end
      ' "$settings" > "$settings.ai-beacon.tmp"
      if ${lib.getExe' pkgs.diffutils "cmp"} -s "$settings.ai-beacon.tmp" "$settings"; then
        rm "$settings.ai-beacon.tmp"
      else
        run mv "$settings.ai-beacon.tmp" "$settings"
      fi
    fi
  '';
}
