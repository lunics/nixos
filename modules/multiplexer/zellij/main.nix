{
  flake.aspects = { aspects, ... }:{
    zellij = {
      includes = with aspects; [ fzf ];    # look of the fzf session and tab switchers

      homeManager = { pkgs, ... }: {
        _.persistent-home.dirs = [ ".cache/zellij" ];    # permissions.kdl: plugin permissions granted at the prompt

        programs.zellij = {
          enable = true;
          plugins = with pkgs.zellijPlugins; [zjstatus];

          settings = {
            show_startup_tips = false;
            pane_frames       = false;    # no frame nor title over the panes, a line still splits two panes

            # that line drawn heavy (━ ┃) in matrix green: with frames off it takes border_style, and the
            # frame colors of the theme, selected next to the focused pane; a theme part needs all its colors
            ui.pane_frames.border_style = "heavy";
            theme = "matrix";
            themes.matrix = let
              green = {
                base       = { _args = [0 255 65]; };
                background = { _args = [0 0 0]; };
                emphasis_0 = { _args = [0 255 65]; };
                emphasis_1 = { _args = [0 255 65]; };
                emphasis_2 = { _args = [0 255 65]; };
                emphasis_3 = { _args = [0 255 65]; };
              };
            in {
              frame_selected   = green;
              frame_unselected = green;
            };

            # sessions are saved to ~/.cache/zellij (persisted) every 60s, keep the pane text too
            serialize_pane_viewport       = true;
            scrollback_lines_to_serialize = 1000;    # 0 would dump the whole 10000-line scroll buffer of every pane
          };

          # tab titles only: white, the focused one in matrix green
          layouts.default = ''
            layout {
              default_tab_template {
                pane size=1 borderless=true {
                  plugin location="zjstatus" {
                    format_left  "{tabs}"
                    format_right "{mode}"
                    format_space ""
                    tab_normal   "#[fg=#ffffff] {name} "
                    tab_active   "#[fg=#00ff41,bold] {name} "

                    // the mode shows only while scrolling (Alt s) or searching, the others fall back to normal
                    mode_normal          ""
                    mode_scroll          "#[fg=#00ff41,bold] SCROLL "
                    mode_enter_search    "#[fg=#00ff41,bold] SEARCH "
                    mode_search          "#[fg=#00ff41,bold] SEARCH "
                    mode_default_to_mode "normal"
                  }
                }
                children
              }
              // floating panes without their own size take 70% x 70%, twice the default area: ghost (Alt f)
              // alone, then ghost and the command it runs (2 panes); the size options of LaunchOrFocusPlugin
              // are not applied, they only reach the plugin as its configuration
              swap_floating_layout "enlarged" {
                floating_panes max_panes=1 {
                  pane x="15%" y="15%" width="70%" height="70%"
                }
                floating_panes max_panes=2 {
                  pane x="15%" y="15%" width="70%" height="70%"
                  pane x="15%" y="15%" width="70%" height="70%"
                }
              }
            }
          '';
          attachExistingSession = true;
            # attach to the default session after being autostarted if a Zellij session already exists
            # requires shell integration to be enabled to have effect.
          exitShellOnExit = false;    # leaving zellij falls back to the parent shell

          enableZshIntegration = false;

          # settings = {
          #   on_force_close "quit"
          #   theme = "custom";
          #   themes.custom.fg = "#ffffff";
          # };
          # themes = {
          #   dracula {
          #     ribbon_unselected {
          #       base 0 0 0
          #       background 255 153 0
          #       emphasis_0 255 53 94
          #       emphasis_1 255 255 255
          #       emphasis_2 0 217 227
          #       emphasis_3 255 0 255
          #     };
          #   };
          # };
        };
      };
    };
  };
}
