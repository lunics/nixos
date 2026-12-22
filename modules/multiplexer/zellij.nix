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

    ## commented out for now: the patched room leaves the binary cache and is rebuilt on each toolchain update
    # # room moves down with Ctrl n only, add Ctrl j next to it (Ctrl k already moves up)
    # room = pkgs.zellijPlugins.wrapper "room" (pkgs.zellijPlugins.room.unwrapped.overrideAttrs {
    #   postPatch = ''
    #     substituteInPlace src/main.rs --replace-fail \
    #       "BareKey::Char('n') if" "BareKey::Char('j') | BareKey::Char('n') if"
    #   '';
    # });
  in {
    _.persistent-home.dirs = [ ".cache/zellij" ];    # permissions.kdl: plugin permissions granted at the prompt

    # rename a default "Tab #N" to "tab-N" when a zsh shell starts in it, manual names are kept
    programs.zsh.initContent = ''
      if [[ -n "$ZELLIJ" && -n "$ZELLIJ_PANE_ID" ]]; then
        () {
          local tab
          tab=$(zellij action list-panes -j -t 2>/dev/null | ${lib.getExe pkgs.jq} -r --argjson id "$ZELLIJ_PANE_ID" \
            '.[] | select(.id == $id and (.is_plugin | not)) | select(.tab_name | test("^Tab #[0-9]+$")) | "\(.tab_id) tab-\(.tab_name | ltrimstr("Tab #"))"')
          [[ -n $tab ]] && zellij action rename-tab-by-id ''${=tab}
        }
      fi
    '';

    programs.zellij = {
      enable = true;
      plugins = with pkgs.zellijPlugins; [zjstatus room];

      settings = {
        show_startup_tips = false;

        # sessions are saved to ~/.cache/zellij (persisted) every 60s, keep the pane text too
        serialize_pane_viewport       = true;
        scrollback_lines_to_serialize = 1000;    # 0 would dump the whole 10000-line scroll buffer of every pane

        keybinds.shared_except = {    # same block as the preset Alt binds, or the preset wins
          _args = ["locked"];
          _children = [
            ## placeholder bind, replace with real keybinds
            { bind = { _args = ["Alt n"]; NewTab = {}; }; }
            { bind = { _args = ["Alt Space"]; ToggleTab = {}; }; }    # back to the previously focused tab
            # fuzzy tab switcher, replaces the preset Alt k focus up (Alt Up still does it)
            { bind = {
                _args = ["Alt k"];
                LaunchOrFocusPlugin = {
                  _args = ["room"];
                  floating = true;
                  ignore_case = true;
                  quick_jump  = true;    # a digit jumps to that tab instead of filtering
                };
              };
            }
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

      # tab titles only: white, the focused one in matrix green
      layouts.default = ''
        layout {
          default_tab_template {
            pane size=1 borderless=true {
              plugin location="zjstatus" {
                format_left  "{tabs}"
                format_space ""
                tab_normal   "#[fg=#ffffff] {name} "
                tab_active   "#[fg=#00ff41,bold] {name} "
              }
            }
            children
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
}
