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
    '';
  };
}
