{
  flake.aspects.tmux.homeManager = { config, pkgs, ... }:
  let
    sessionx = "${pkgs.tmuxPlugins.tmux-sessionx}/share/tmux-plugins/sessionx/scripts/sessionx.sh";
  in {
    programs.tmux.plugins = with pkgs.tmuxPlugins; [ {
      plugin = tmux-sessionx;
      extraConfig = ''
        set -g @sessionx-prefix on               #  bind '<mykey>' with the tmux '<prefix>'
        # set -g @sessionx-bind 's'               
        # session switcher on alt + shift + k, under its three possible tmux names: M-K is the
        # legacy ESC K, M-S-k the extended key reporting the unshifted code, M-S-K the shifted one
        bind -n M-K   run-shell -b "${sessionx}";
        bind -n M-S-k run-shell -b "${sessionx}";
        bind -n M-S-K run-shell -b "${sessionx}";
        set -g @sessionx-x-path "${config._.tmux.sessions-dir}"
        set -g @sessionx-fzf-builtin-tmux 'true'    # Uses fzf --tmux instead of fzf-tmux
        set -g @sessionx-filter-current 'true'      # the current session will not be shown on first view
        set -g @sessionx-window-mode 'true'         # all the windows listed rather than sessions only
        ## tree-mode only shaped the preview, now off, and sessionx reads 'on' not 'true'
        set -g @sessionx-tree-mode 'true'
        set -g @sessionx-preview-enabled 'false'    # no preview, like the zellij switchers
        set -g @sessionx-zoxide-mode 'on'           # a non-result will be sent to zoxide for path matching
        # set -g @sessionx-window-height '80%'
        # set -g @sessionx-window-width '80%'
        # the look of the zellij switchers, FZF_DEFAULT_OPTS gives the rest (main.nix): sessionx
        # passes these after it, on the fzf command line, so they win over the environment
        set -g @sessionx-layout "reverse"
        set -g @sessionx-prompt "> "
        set -g @sessionx-pointer " "                                    # an empty value falls back to the sessionx arrow
        set -g @sessionx-additional-options "--color border:#ffffff"    # replaces its pointer, spinner and marker colors
      '';
    } ];
  };
}
