{
  ## disabled (_ prefix): Alt n uses the new-tab-next plugin, faster; drop this file once the plugin is tested
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    # new tab right after the current one, zellij always appends it at the end and has no option for it
    tab-new = pkgs.writeShellApplication {
      name = "zellij-tab-new";
      runtimeInputs = [pkgs.jq];
      text = ''
        # the floating pane of this script sits in the current tab, its folder is the one of the focused pane
        pos=$(zellij action list-panes -j -t 2>/dev/null | jq -r --argjson id "''${ZELLIJ_PANE_ID:--1}" \
          '.[] | select(.id == $id and (.is_plugin | not)) | .tab_position' || true)
        zellij action new-tab --cwd "$PWD"    # appended at the end and focused
        [ -n "$pos" ] || exit 0
        total=$(zellij action list-tabs -j | jq length)
        for ((i = total - 1; i > pos + 1; i--)); do
          zellij action move-tab left    # the focused tab, the new one
        done
      '';
    };
  in {
    home.packages = [ tab-new ];
  };
}
