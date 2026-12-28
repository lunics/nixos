{ self, ... }:{
  flake.aspects = { aspects, ... }:{
    all-home.includes = with aspects; [
      ai
      firefox
      psd
      ladybird
      chromium
      librewolf
      zen
      # client_mail
      desktop
      devops
      # editor
      nixvim
      file-explorer
      gaming
      steam
      git
      github
      lazygit
      media
      messaging
      # misc
        # gpg
        home
        ssh
        stylix
      # multiplexer
        tmux
        herdr
        screen
        zellij
      music
      nix
      packages
      pass_manager
      secrets
      shell
      task_manager
      torrent
      services
      xdg
      bluetooth
    ];
  };
}
