{
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    # visible prompt to rename the current tab, the preset Ctrl t r mode is invisible without a status bar
    tab-rename = pkgs.writeShellApplication {
      name = "zellij-tab-rename";
      runtimeInputs = [pkgs.fzf pkgs.jq];
      text = ''
        # the floating pane of this script sits in the current tab
        current=$(zellij action list-panes -j -t 2>/dev/null | jq -r --argjson id "''${ZELLIJ_PANE_ID:--1}" \
          '.[] | select(.id == $id and (.is_plugin | not)) | .tab_name' || true)
        status=0
        # no list, only the query prefilled with the current name: Enter prints it
        name=$(fzf --print-query --query "$current" < /dev/null | sed -n 1p) || status=$?
        [ "$status" -eq 130 ] && exit 0
        [ -n "$name" ] && [ "$name" != "$current" ] && zellij action rename-tab "$name"
        exit 0
      '';
    };
  in {
    home.packages = [tab-rename];    # run by the Alt r bind of binds.nix
  };
}
