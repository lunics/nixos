{
  flake.aspects.zellij.homeManager = { pkgs, ... }:
  let
    last-session = pkgs.writeShellApplication {
      name = "zellij-last-session";    # attach to the last used session, run by the terminal at startup
      runtimeInputs = [ pkgs.zellij ];
      text = ''
        last=$(cat "''${XDG_CACHE_HOME:-$HOME/.cache}/zellij/last-session" 2>/dev/null || true)
        sessions=$(zellij list-sessions -s 2>/dev/null || true)    # live and exited (resurrectable) ones
        if [ -n "$last" ] && printf '%s\n' "$sessions" | grep -qxF "$last"; then
          exec zellij attach "$last"
        fi
        newest=$(printf '%s\n' "$sessions" | grep -v '^$' | tail -n 1 || true)    # ascending creation order
        if [ -n "$newest" ]; then
          exec zellij attach "$newest"
        fi
        exec zellij
      '';
    };
  in {
    home.packages = [ last-session ];

    # zellij has no notion of last used session: record it at every prompt (~/.cache/zellij is persisted)
    programs.zsh.initContent = ''
      if [[ -n "$ZELLIJ_SESSION_NAME" ]]; then
        _zellij-last-session() {
          print -r -- "$ZELLIJ_SESSION_NAME" >| "''${XDG_CACHE_HOME:-$HOME/.cache}/zellij/last-session"
        }
        autoload -Uz add-zsh-hook
        add-zsh-hook precmd _zellij-last-session
      fi
    '';
  };
}
