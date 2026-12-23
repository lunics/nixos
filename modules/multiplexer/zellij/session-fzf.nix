{
  flake.aspects.zellij.homeManager = { pkgs, lib, ... }:
  let
    # fzf over live and resurrectable sessions, an unknown name typed in the query creates it
    session-fzf = pkgs.writeShellApplication {
      name = "zellij-session-fzf";
      runtimeInputs = [pkgs.fzf];
      text = ''
        sessions=$(zellij list-sessions -n 2>/dev/null | grep -v "^''${ZELLIJ_SESSION_NAME:-} " || true)
        status=0
        result=$(printf '%s\n' "$sessions" | grep -v '^$' | fzf --print-query --reverse \
          --prompt 'session> ' --header 'enter: switch, unknown name: new session') || status=$?
        [ "$status" -eq 130 ] && exit 0
        query=$(printf '%s\n' "$result" | sed -n 1p)
        choice=$(printf '%s\n' "$result" | sed -n 2p | cut -d' ' -f1)
        target=''${choice:-$query}
        [ -n "$target" ] && zellij action switch-session "$target"
      '';
    };
  in {
    # appended to the shared_except "locked" binds of main.nix, _args stays there or it is concatenated twice
    programs.zellij.settings.keybinds.shared_except = {
      _children = [
        # fzf session switcher in a floating pane
        { bind = {
            _args = ["Alt s"];
            Run = {
              _args = [(lib.getExe session-fzf)];
              floating = true;
              close_on_exit = true;
            };
          };
        }
      ];
    };
  };
}
