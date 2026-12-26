{
  flake.aspects.hyprland.homeManager = { config, ... }:
  let
    _hypr = config._.hyprland;
  in {
    wayland.windowManager.hyprland.extraConfig = ''
      hl.config({
        binds = {
          allow_workspace_cycles = true,
        },
      })

      -- keys: SHIFT CAPS CTRL/CONTROL ALT MOD2 MOD3 SUPER/WIN/LOGO/MOD4 MOD5
      local SUPER  = "SUPER"
      local SSHIFT = "SUPER + SHIFT"
      local SCTRL  = "SUPER + CTRL"

      hl.bind("${_hypr.toggle_bt}",  hl.dsp.exec_cmd("toggle_bt_device 90:5F:7A:BC:93:87"))
      hl.bind("${_hypr.toggle_bar}", hl.dsp.exec_cmd("hyprpanel toggleWindow bar-0"))
        -- bindr = $SUPER, SUPER_L, exec, ulauncher-toggle
      hl.bind(SUPER  .. " + F",     hl.dsp.window.float({ action = "toggle" }))
      hl.bind(SSHIFT .. " + L",     hl.dsp.exec_cmd("loginctl lock-session"))
      hl.bind(SUPER  .. " + M",     hl.dsp.exec_cmd("hyprctl dispatch dpms toggle eDP-1"))
      hl.bind(SUPER  .. " + P",     hl.dsp.exec_cmd("toggle_pomodoro"))
      hl.bind(SUPER  .. " + Q",     hl.dsp.window.close())
        -- remove after task 69 done: bind  = $SUPER,     R, exec, pkill wofi || (export PATH="$HOME/.local/share/devbox/global/default/.devbox/nix/profile/default/bin:$PATH" && echo $PATH > $HOME/test.log && wofi)
      hl.bind(SUPER  .. " + ${_hypr.suspend}", hl.dsp.exec_cmd("save_env && systemctl suspend"))
      hl.bind(SUPER  .. " + R",     hl.dsp.exec_cmd("${config._.launcher-cmd}"))
        -- hl.bind(SUPER  .. " + S",     hl.dsp.exec_cmd("grimblast --notify copysave area $XDG_SCREENSHOTS_DIR/$(date +"%d-%m-%Y%H-%M-%S").png"))
      hl.bind(SUPER  .. " + T",     hl.dsp.exec_cmd("alacritty"))
      hl.bind(SSHIFT .. " + T",     hl.dsp.exec_cmd("alacritty --title terminal_floats"))
      hl.bind(SUPER  .. " + V",     hl.dsp.exec_cmd("toggle_vpn"))
      hl.bind(SSHIFT .. " + W",     hl.dsp.exec_cmd("toggle-video-wallpaper"))

        -- WINDOWS --
      hl.bind(SUPER  .. " + H",     hl.dsp.focus({ direction = "left"  }))
      hl.bind(SUPER  .. " + L",     hl.dsp.focus({ direction = "right" }))
      hl.bind(SUPER  .. " + left",  hl.dsp.focus({ direction = "left"  }))
      hl.bind(SUPER  .. " + right", hl.dsp.focus({ direction = "right" }))
      hl.bind(SUPER  .. " + up",    hl.dsp.focus({ direction = "up"    }))
      hl.bind(SUPER  .. " + down",  hl.dsp.focus({ direction = "down"  }))
        -- move the focused window with vim keys
      hl.bind(SCTRL  .. " + h", hl.dsp.window.move({ direction = "left"  }))
      hl.bind(SCTRL  .. " + j", hl.dsp.window.move({ direction = "down"  }))
      hl.bind(SCTRL  .. " + k", hl.dsp.window.move({ direction = "up"    }))
      hl.bind(SCTRL  .. " + l", hl.dsp.window.move({ direction = "right" }))
        -- fills the screen without the fullscreen state, so windows below stay rendered
      hl.bind("CTRL + return", function()
        local window  = hl.get_active_window()
        local monitor = hl.get_active_monitor()
        if not window or not monitor then return end

        if window.floating then
          hl.dispatch(hl.dsp.window.float({ action = "off" }))
        else
          hl.dispatch(hl.dsp.window.float({ action = "on" }))
          hl.dispatch(hl.dsp.window.resize({ x = monitor.width / monitor.scale, y = monitor.height / monitor.scale }))
          hl.dispatch(hl.dsp.window.move({ x = monitor.x, y = monitor.y }))
        end
      end)
      hl.bind(SUPER  .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true }) -- super + left click  = move window
      hl.bind(SUPER  .. " + mouse:273", hl.dsp.window.resize(), { mouse = true }) -- super + right click = resize window

        -- WORKSPACES --
        
      hl.bind("${_hypr.prev_workspace}", hl.dsp.focus({ workspace = "previous" }))
      hl.bind(SUPER  .. " + space", hl.dsp.focus({ workspace = "previous" }))
        -- bind = , ${_hypr.prev_workspace}, workspace, previous
        -- bind = SUPER, space, workspace, previous
        -- bindr = SUPER, SUPER_L, workspace, previous

        -- special workspace (scratchpad)
      hl.bind(SSHIFT .. " + S",        hl.dsp.workspace.toggle_special("magic"))
      hl.bind(SSHIFT .. " + CTRL + S", hl.dsp.window.move({ workspace = "special:magic" }))
        -- scroll through workspaces with SUPER + scroll
      hl.bind(SUPER  .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
      hl.bind(SUPER  .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

        -- focus workspace [0-9]
      hl.bind(SUPER  .. " + ${_hypr.workspace."1"}", hl.dsp.focus({ workspace = 1 }))
      hl.bind(SUPER  .. " + ${_hypr.workspace."2"}", hl.dsp.focus({ workspace = 2 }))
      hl.bind(SUPER  .. " + ${_hypr.workspace."3"}", hl.dsp.focus({ workspace = 3 }))
      hl.bind(SUPER  .. " + ${_hypr.workspace."4"}", hl.dsp.focus({ workspace = 4 }))
      hl.bind(SUPER  .. " + ${_hypr.workspace."5"}", hl.dsp.focus({ workspace = 5 }))
      hl.bind(SUPER  .. " + ${_hypr.workspace."6"}", hl.dsp.focus({ workspace = 6 }))
      hl.bind(SUPER  .. " + ${_hypr.workspace."7"}", hl.dsp.focus({ workspace = 7 }))
      hl.bind(SUPER  .. " + ${_hypr.workspace."8"}", hl.dsp.focus({ workspace = 8 }))
      hl.bind(SUPER  .. " + ${_hypr.workspace."9"}", hl.dsp.focus({ workspace = 9 }))
      hl.bind(SUPER  .. " + agrave",                 hl.dsp.focus({ workspace = 10 }))

        -- move active window to workspace [0-9]
      hl.bind(SSHIFT .. " + ${_hypr.workspace."1"}", hl.dsp.window.move({ workspace = 1 }))
      hl.bind(SSHIFT .. " + ${_hypr.workspace."2"}", hl.dsp.window.move({ workspace = 2 }))
      hl.bind(SSHIFT .. " + ${_hypr.workspace."3"}", hl.dsp.window.move({ workspace = 3 }))
      hl.bind(SSHIFT .. " + ${_hypr.workspace."4"}", hl.dsp.window.move({ workspace = 4 }))
      hl.bind(SSHIFT .. " + ${_hypr.workspace."5"}", hl.dsp.window.move({ workspace = 5 }))
      hl.bind(SSHIFT .. " + ${_hypr.workspace."6"}", hl.dsp.window.move({ workspace = 6 }))
      hl.bind(SSHIFT .. " + ${_hypr.workspace."7"}", hl.dsp.window.move({ workspace = 7 }))
      hl.bind(SSHIFT .. " + ${_hypr.workspace."8"}", hl.dsp.window.move({ workspace = 8 }))
      hl.bind(SSHIFT .. " + ${_hypr.workspace."9"}", hl.dsp.window.move({ workspace = 9 }))
      hl.bind(SSHIFT .. " + agrave",                 hl.dsp.window.move({ workspace = 10 }))

        -- audio
        -- no repeating: at repeat_rate 70 a held key spans the whole range in 300ms
      hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 2 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true }) -- -l 2 = 200% max
      hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true })
      hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
      hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
      hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"),       { locked = true })
      hl.bind("XF86AudioPause",       hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
      hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
      hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

        -- brightness
      hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
      hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

        -- lid: logind ignores it, so only the internal panel is switched off
      hl.bind("switch:on:Lid Switch",  hl.dsp.exec_cmd("hyprctl dispatch dpms off eDP-1"), { locked = true })
      hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("hyprctl dispatch dpms on eDP-1"),  { locked = true })

      -- bind = $SUPER,    P,      pseudo,            # dwindle  KO
      -- bind = $SUPER,    P,      pin, active        # pin the current window across all workspaces
      -- bind = $SSHIFT,     BACKSPACE, movetoworkspace, special       # move active window to the special workspace
      -- bind = $SUPER,      BACKSPACE, togglespecialworkspace         # toggle pin the special workspace on top of the current workspace
      -- # bind = $SUPER,    Z, togglesplit,             # KO togglesplit doesn't exist anymore
      -- # bind = $SUPER,    P, exec, hyprctl --batch "dispatch togglefloating active; dispatch pin active; ";

      -- #________ WINDOWS ________#
      -- # to switch between windows in a floating workspace
      -- bind = ALT, Tab, cyclenext,               # focuses the next window respecting the layout
      -- bind = ALT, Tab, bringactivetotop,        # bring it to the top
      -- bind = ALT SHIFT, Tab, cyclenext, prev
      -- bind = ALT SHIFT, Tab, bringactivetotop,

      -- ## TODO
      -- bind = SHIFT, F1, exec, ~/.config/hypr/config.d/bind
      -- vim keybind
      --   config_file=~/.config/hypr/confi
      --   keybinds=$(grep -oP '(?<=bind = ).*' $config_file)
      --   keybinds=$(echo "$keybinds" | sed 's/,\([^,]*\)$/ = \1/' | sed 's/, exec//g' | sed 's/^,//g')
      --   rofi -dmenu -p "Keybinds" -theme ~/.config/rofi/themes/catppuccin-mocha.rasi <<< "$keybinds"
    '';
  };
}
