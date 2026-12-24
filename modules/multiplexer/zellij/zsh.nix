{
  flake.aspects.zellij.homeManager = { pkgs, lib, ... }: {
    # rename a default "Tab #N" to "tab-N" when a zsh shell starts in it, manual names are kept;
    # in the background so that the prompt of a new tab does not wait for zellij and jq
    programs.zsh.initContent = ''
      if [[ -n "$ZELLIJ" && -n "$ZELLIJ_PANE_ID" ]]; then
        () {
          local tab
          tab=$(zellij action list-panes -j -t 2>/dev/null | ${lib.getExe pkgs.jq} -r --argjson id "$ZELLIJ_PANE_ID" \
            '.[] | select(.id == $id and (.is_plugin | not)) | select(.tab_name | test("^Tab #[0-9]+$")) | "\(.tab_id) tab-\(.tab_name | ltrimstr("Tab #"))"')
          [[ -n $tab ]] && zellij action rename-tab-by-id ''${=tab}
        } &!    # detached, no job notice
      fi

      # semantic prompt marks (OSC 133) so that zellij knows where each command and its output are:
      # scroll mode [ ] jumps between prompts, c copies the last output, m selects the one shown (y copies)
      if [[ -n "$ZELLIJ" ]]; then
        _zellij-osc133-precmd() {
          local ret=$?
          print -n "\e]133;D;''${ret}\a\e]133;A\a"    # previous command done, prompt starts
          [[ $PROMPT == *$'\e]133;B\a'* ]] || PROMPT="$PROMPT%{"$'\e]133;B\a'"%}"    # prompt ends, after starship set it
        }
        _zellij-osc133-preexec() { print -n "\e]133;C\a" }    # command output starts
        autoload -Uz add-zsh-hook
        precmd_functions=(_zellij-osc133-precmd $precmd_functions)    # first, to read the exit status
        add-zsh-hook preexec _zellij-osc133-preexec
      fi
    '';
  };
}
