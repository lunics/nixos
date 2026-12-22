{
  flake.aspects.zellij.homeManager = { config, pkgs, ... }:
  let
    last-session = pkgs.writeShellApplication {
      name = "zellij-last-session";    # attach to the last used session, run by the terminal at startup
      runtimeInputs = [ pkgs.zellij ];
      text = ''
        # the terminal runs this without a shell: load home.sessionVariables (FZF_DEFAULT_OPTS...)
        # so the zellij server, and the scripts its binds run, get them too
        unset __HM_SESS_VARS_SOURCED    # the file returns early when this guard is set
        set +u
        # shellcheck source=/dev/null
        . ${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh
        set -u

        last=$(cat "''${XDG_CACHE_HOME:-$HOME/.cache}/zellij/last-session" 2>/dev/null || true)
        sessions=$(zellij list-sessions -s 2>/dev/null || true)    # live and exited (resurrectable) ones
        if [ -n "$last" ] && printf '%s\n' "$sessions" | grep -qxF "$last"; then
          exec zellij attach --force-run-commands "$last"    # a resurrected session runs its apps at once
        fi
        newest=$(printf '%s\n' "$sessions" | grep -v '^$' | tail -n 1 || true)    # ascending creation order
        if [ -n "$newest" ]; then
          exec zellij attach --force-run-commands "$newest"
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
