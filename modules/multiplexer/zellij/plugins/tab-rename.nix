{
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    # visible prompt to rename the current tab, the preset Ctrl t r mode is invisible without a status bar
    tab-rename = pkgs.writeShellApplication {
      name = "zellij-tab-rename";
      runtimeInputs = [pkgs.fzf pkgs.jq];
      text = ''
        trap zellij-hide-floating EXIT    # hide again the floating panes this pane brought up (hide-floating.nix)
        # the floating pane of this script sits in the current tab
        current=$(zellij action list-panes -j -t 2>/dev/null | jq -r --argjson id "''${ZELLIJ_PANE_ID:--1}" \
          '.[] | select(.id == $id and (.is_plugin | not)) | .tab_name' || true)
        # fzf as a boxed input line: the current name is the grey ghost text, typing replaces it
        status=0
        name=$(fzf --print-query --ghost "$current" --prompt "> " --border rounded --info hidden --no-separator \
          --pointer "" --no-scrollbar --color "border:#ffffff,prompt:#00ff41" < /dev/null | sed -n 1p) || status=$?
        [ "$status" -eq 130 ] && exit 0    # Esc, no match (1) still prints the typed line
        [ -n "$name" ] && [ "$name" != "$current" ] && zellij action rename-tab "$name"
        exit 0
      '';
    };
  in {
    home.packages = [tab-rename];    # run by the Alt r bind of binds.nix
  };
}
