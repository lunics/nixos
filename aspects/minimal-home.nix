{ self, ... }:{
  flake.aspects = { aspects, ... }:{
    minimal-home.includes = with aspects; [
      desktop
      file-explorer
      git
      github
      lazygit
      home
      ssh
      nix
      packages
      shell
      task_manager
      services
      xdg
    ];
  };
}
