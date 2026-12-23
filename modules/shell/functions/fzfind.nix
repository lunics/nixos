{
  flake.aspects.functions.homeManager = {
    # fzf search/open directories
    _.posix-functions.fzfind = ''
      fzfind () {
        local dir=
        dir=$(find ~/ -path '*/\.*' -prune -o \( -type d -o -type l \) -print 2> /dev/null | fzf +m) && \
        yazi ''${dir}
      }
    '';
  };
}
