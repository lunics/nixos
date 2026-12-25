{
  flake.aspects.zellij.homeManager = {
    programs.zellij.settings.keybinds.unbind = [
      "Ctrl q"    # preset Quit, clashes with Ctrl q in neovim
      "Ctrl g"    # preset lock mode toggle (in and out), clashes with lazygit launched from zsh
      "Ctrl n"    # preset resize mode toggle (in and out), clashes with navi launched from zsh
      "Ctrl p"    # preset pane mode toggle (in and out), clashes with insert completion in neovim
      # the other preset Ctrl keys, all to the programs (passage/gopass Ctrl p, shells...); the Alt binds replace them
      "Ctrl s"    # scroll mode toggle
      "Ctrl o"    # session mode toggle
      "Ctrl t"    # tab mode toggle
      "Ctrl h"    # move mode toggle
      "Ctrl b"    # tmux mode toggle, and page up in scroll mode
      "Ctrl f"    # page down in scroll mode
      "Ctrl c"    # leaves the scroll, search and rename modes
    ];

    programs.zellij.settings.keybinds.shared_except = {    # same block as the preset Alt binds, or the preset wins
      _args = ["locked"];
      _children = [
        ## placeholder bind, replace with real keybinds
        { bind = {    # new tab right after the current one (plugins/new-tab-next.nix), not at the end
            _args = ["Alt n"];
            MessagePlugin = { _args = ["new-tab-next-to-current"]; name = "new-tab-right"; launch_new = false; };
          };
        }
        { bind = { _args = ["Alt Space"]; ToggleTab = {}; }; }    # back to the previously focused tab
        { bind = { _args = ["Alt q"]; CloseTab = {}; }; }         # close the current tab, like the preset Ctrl t x
        { bind = { _args = ["Alt e"]; EditScrollback = {}; }; }   # pane scrollback in $EDITOR (neovim), like the preset Ctrl s e
        { bind = {    # ghost: fuzzy command launcher, the command runs in a floating pane (plugins/ghost.nix)
            _args = ["Alt f"];    # instead of the preset ToggleFloatingPanes
            LaunchOrFocusPlugin = {
              _args      = ["file:~/.config/zellij/plugins/ghost.wasm"];
              floating   = true;
              shell      = "zsh";
              shell_flag = "-ic";    # interactive, so the aliases and functions of zsh are known
            };
          };
        }
        { bind = { _args = ["Ctrl Alt h"]; MoveTab = "Left"; }; }     # move the focused tab one place left
        { bind = { _args = ["Ctrl Alt l"]; MoveTab = "Right"; }; }    # and right, like the preset Alt i / Alt o
        # split 80/20: a new pane below, then 6 resize steps of 5% of the screen shrink it to ~20%
        { bind = {
            _args = ["Alt z"];
            _children = [{ NewPane = "Down"; }]
              ++ builtins.genList (_: { Resize = "Decrease Up"; }) 6
              ++ [{ MoveFocus = "Up"; }];    # back to the top pane
          };
        }
        # move the border between stacked panes, whichever of the two is focused
        { bind = { _args = ["Ctrl Alt j"]; Resize = "Increase Down"; }; }    # border down
        { bind = { _args = ["Ctrl Alt k"]; Resize = "Increase Up"; }; }      # border up
        # swap the top and bottom panes, sizes stay in place, replaces the preset Alt j focus down (Alt Down still does it)
        { bind = {
            _args = ["Alt j"];
            _children = [
              { MoveFocus = "Up"; }      # start from the top pane, whichever was focused
              { MovePane = "Down"; }     # swaps it with the one below, the focus follows it
              { MoveFocus = "Up"; }      # back to the top pane
            ];
          };
        }
        # fzf tab switcher (plugins/tabs-fzf.nix), replaces the preset Alt k focus up (Alt Up still does it)
        { bind = {
            _args = ["Alt k"];
            Run = {
              _args = ["zellij-tabs-fzf"];    # installed by plugins/tabs-fzf.nix, found on PATH
              floating = true;
              borderless = true;    # no zellij frame nor title, fzf draws its own border
              close_on_exit = true;
            };
          };
        }
        ## room is disabled (plugins/_room.nix), restore this bind in place of the one above to use it again
        # { bind = {
        #     _args = ["Alt k"];
        #     LaunchOrFocusPlugin = {
        #       _args = ["room"];
        #       floating = true;
        #       ignore_case = true;
        #       quick_jump  = true;    # a digit jumps to that tab instead of filtering
        #     };
        #   };
        # }
        # rename the current tab in a visible prompt (plugins/tab-rename.nix)
        { bind = {
            _args = ["Alt r"];
            Run = {
              _args = ["zellij-tab-rename"];    # installed by plugins/tab-rename.nix, found on PATH
              floating = true;
              borderless = true;        # no zellij frame, title nor PIN
              width  = "40%";
              height = "3";             # fzf border around one input line, a bare number is ignored
              x      = "30%";
              y      = "40%";
              close_on_exit = true;
            };
          };
        }
        # rename the current session in a visible prompt (plugins/session-rename.nix)
        { bind = {
            _args = ["Alt R" "Alt Shift r"];    # legacy and kitty keyboard protocol spellings of Alt Shift r
            Run = {
              _args = ["zellij-session-rename"];    # installed by plugins/session-rename.nix, found on PATH
              floating = true;
              borderless = true;            # no zellij frame, title nor PIN
              width  = "40%";
              height = "3";                 # fzf border around one input line, a bare number is ignored
              x      = "30%";
              y      = "40%";
              close_on_exit = true;
            };
          };
        }
        # fzf session switcher (plugins/sessions-fzf.nix) in a floating pane, both protocol spellings
        { bind = {
            _args = ["Alt K" "Alt Shift k"];
            Run = {
              _args = ["zellij-sessions-fzf"];    # installed by plugins/sessions-fzf.nix, found on PATH
              floating = true;
              borderless = true;    # no zellij frame nor title, fzf draws its own border
              close_on_exit = true;
            };
          };
        }
        { bind = { _args = ["Alt s"]; SwitchToMode = "Scroll"; }; }    # scroll mode, replaces the preset Ctrl s
      ];
    };

    # in the scroll mode and its search: Alt s again leaves, like the preset Ctrl s;
    # y copies the selection, eg. the command output picked with m (copy_on_select only acts on mouse selections)
    programs.zellij.settings.keybinds.scroll._children = [
      { bind = { _args = ["Alt s"]; SwitchToMode = "Normal"; }; }
      { bind = { _args = ["y"]; Copy = {}; SwitchToMode = "Normal"; }; }
    ];
    programs.zellij.settings.keybinds.search._children = [
      { bind = { _args = ["Alt s"]; SwitchToMode = "Normal"; }; }
      { bind = { _args = ["y"]; Copy = {}; SwitchToMode = "Normal"; }; }
    ];
  };
}
