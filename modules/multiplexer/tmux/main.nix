{
  flake.aspects = { aspects, ... }:{
    tmux = {
      includes = with aspects; [ fzf ];    # look of the fzf session and tab switchers

      homeManager = { config, ... }:{
        # tmux config can't be reloaded without exiting the current session, because pointing the older home-manager symlink
        programs.tmux = {
          enable       = true;
          prefix       = "C-a";             # Ctrl + a as prefix key
          terminal     = "tmux-256color";   # $TERM, tmux-256color, screen-256color, xterm-256color
          historyLimit = 100000;
          clock24      = true;
          baseIndex    = 1;
          keyMode      = "vi";
          mouse        = true;

          # ghostty starts the server without a shell, so the binds run by run-shell (sessionx, tmux-fzf)
          # miss home.sessionVariables: hand fzf its look back, with the white border of the zellij switchers
          extraConfig = ''
            set-environment -g FZF_DEFAULT_OPTS "${config.home.sessionVariables.FZF_DEFAULT_OPTS} --color border:#ffffff"
          '';
        };
      };
    };
  };
}
