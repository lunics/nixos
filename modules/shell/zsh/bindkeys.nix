{
  flake.aspects.zsh.homeManager = { lib, ... }: {
    programs.zsh.initContent = lib.mkOrder 1180 ''
      zle -N _expand_aliases
      bindkey '^E' _expand_aliases        # ctrl e = expand alias

      zle -N _open_all
      bindkey "^F" _open_all              # ctrl f = fd + yazi

      eval "$(navi widget zsh)"           # defines _navi_widget, and grabs ctrl g on its own
      bindkey "^N" _navi_widget           # ctrl n = navi

      zle -N _run_lazygit
      bindkey "^G" _run_lazygit           # ctrl g = lazygit

      # atuin binds ctrl r per keymap, so follow it instead of the bare bindkey above
      bindkey -M viins "^K" atuin-search-viins    # ctrl k = atuin, same as ctrl r

      bindkey -s "^L"        "clear\n"    # ctrl shift l = clear, legacy encoding: keyd turns ctrl l into right
      bindkey -s "^[[108;6u" "clear\n"    # ctrl shift l = clear, kitty keyboard protocol encoding

      zle -N _run_yazi
      bindkey '^I' _run_yazi              # tab when prompt is empty to run yazi

      zle -N _run_pass
      bindkey '^P' _run_pass              # ctrl p = passage + fzf

      bindkey -s "^O" "lfcd\n"            # ctrl o = file explorer with lf

      stty -ixon                          # frees ctrl s from the terminal flow control
      zle -N _run_switch
      bindkey '^S' _run_switch            # ctrl s = switch + fzf

      zle -N _run_taskfile
      bindkey '^T' _run_taskfile          # ctrl t = taskfile + fzf

      ## ctrl w freed for backward-kill-word, rebind exit elsewhere if needed
      # bindkey -s "^W" "exit\n"

      zle -N _copy_buffer
      bindkey "^Y" _copy_buffer           # ctrl y = copy the line to the clipboard

      zle -N _run_zoxide
      bindkey "^Z" _run_zoxide            # ctrl z = zoxide + fzf

      bindkey "^[[1;5D" backward-word
      bindkey "^[[1;5C" forward-word

      bindkey "^H"   backward-kill-word     # ctrl backspace = delete word before (respecting WORDCHARS)
      bindkey "^[^?" backward-kill-word     # alt  backspace
      bindkey "^W"   backward-kill-word     # ctrl w

      # zle -N _bypass_wordchars
      # bindkey "" _bypass_wordchars      # ctrl shift backspace = delete word before (ignoring WORDCHARS)

      # ^[[Z  # shit tab
    '';
  };
}
