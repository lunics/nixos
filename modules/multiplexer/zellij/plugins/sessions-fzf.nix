{
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    # fzf over live and resurrectable sessions, an unknown name typed in the query creates it
    sessions-fzf = pkgs.writeShellApplication {
      name = "zellij-sessions-fzf";
      runtimeInputs = [pkgs.fzf];
      text = ''
        trap zellij-hide-floating EXIT    # hide again the floating panes this pane brought up (hide-floating.nix)
        sessions=$(zellij list-sessions -s 2>/dev/null | grep -vxF "''${ZELLIJ_SESSION_NAME:-}" || true)
        status=0
        result=$(printf '%s\n' "$sessions" | grep -v '^$' | fzf --print-query --color 'border:#ffffff') || status=$?    # white border over the global fzf look
        [ "$status" -eq 130 ] && exit 0
        query=$(printf '%s\n' "$result" | sed -n 1p)
        choice=$(printf '%s\n' "$result" | sed -n 2p)
        target=''${choice:-$query}
        [ -n "$target" ] && zellij action switch-session "$target"
      '';
    };
  in {
    home.packages = [sessions-fzf];    # run by the Alt s bind of binds.nix
  };
}
