{
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    # fzf over the other tabs of the session, an unknown name typed in the query creates it
    tabs-fzf = pkgs.writeShellApplication {
      name = "zellij-tabs-fzf";
      runtimeInputs = [pkgs.fzf pkgs.jq];
      text = ''
        # the floating pane of this script sits in the current tab
        current=$(zellij action list-panes -j -t 2>/dev/null | jq -r --argjson id "''${ZELLIJ_PANE_ID:--1}" \
          '.[] | select(.id == $id and (.is_plugin | not)) | .tab_name' || true)
        tabs=$(zellij action query-tab-names 2>/dev/null | grep -vxF "$current" || true)
        status=0
        result=$(printf '%s\n' "$tabs" | grep -v '^$' | fzf --print-query --reverse --border rounded --prompt '> ' --color 'bg+:-1,gutter:-1,fg+:#00ff41,hl+:#00ff41,pointer:#00ff41' --gutter ' ') || status=$?
        [ "$status" -eq 130 ] && exit 0
        query=$(printf '%s\n' "$result" | sed -n 1p)
        choice=$(printf '%s\n' "$result" | sed -n 2p)
        target=''${choice:-$query}
        [ -n "$target" ] && zellij action go-to-tab-name --create "$target"
      '';
    };
  in {
    home.packages = [tabs-fzf];    # run by the Alt k bind of binds.nix
  };
}
