{
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    # a new floating pane shows every floating pane of its tab, even hidden ones (a ghost command, a shell):
    # the switchers and rename prompts call this when they leave, to hide them again
    hide-floating = pkgs.writeShellApplication {
      name = "zellij-hide-floating";
      runtimeInputs = [pkgs.jq];
      text = ''
        [ -n "''${ZELLIJ_PANE_ID:-}" ] || exit 0
        panes=$(zellij action list-panes -j -t 2>/dev/null) || exit 0
        tab=$(printf '%s' "$panes" | jq -r --argjson id "$ZELLIJ_PANE_ID" \
          '.[] | select(.id == $id and (.is_plugin | not)) | .tab_id')
        [ -n "$tab" ] || exit 0
        # floating panes of that tab other than the one of the caller
        others=$(printf '%s' "$panes" | jq --argjson id "$ZELLIJ_PANE_ID" --argjson tab "$tab" \
          '[.[] | select(.tab_id == $tab and .is_floating and ((.id == $id and (.is_plugin | not)) | not))] | length')
        [ "$others" -gt 0 ] && zellij action hide-floating-panes --tab-id "$tab"
        exit 0
      '';
    };
  in {
    home.packages = [hide-floating];
  };
}
