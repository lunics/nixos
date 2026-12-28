{ self, ... }:{
  flake.aspects = { aspects, ... }:{
    default-home.includes = with aspects; [
      ai
      firefox
      psd
      ladybird
      chromium
      librewolf
      zen
      desktop
      nixvim
      file-explorer
      git
      github
      lazygit
      media
      messaging
      # misc
        home
        ssh
        stylix
      # multiplexer
        tmux
        herdr
        screen
        zellij
      nix
      packages
      pass_manager
      secrets
      shell
      task_manager
      services
      xdg
      bluetooth
    ];
  };
}
