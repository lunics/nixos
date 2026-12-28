{ self, ... }:{
  flake.aspects = { aspects, ... }:{
    all.includes = with aspects; [
      # generic
      options

      # nixos
      disk
      swap
      boot
      systemd-boot
      grub
      lanzaboot
      nix
      hardware
      facter
      kernel
      etc
      network
      audio
      steam
      graphic
      location
      ntp
      programs
      wsl
      security
      services
      virtualisation
      build-vm
      kvm
      nixvirt
      vagrant
      secrets
      tailscale
      mullvad

      # home manager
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
      git
      github
      lazygit
      media
      messaging
      # misc
      # gpg
      home
      stylix
      tmux
      herdr
      screen
      zellij
      music
      packages
      pass_manager
      shell
      task_manager
      torrent
      # services
      xdg
      bluetooth
      librepods
      ableton
      pomodoro
      regular-sleep-svc
      lutris
      zmk
      claude-code
      opencode

      # security
      polkit
      ssh
      sshd
      sudo
      yubikey
    ];
  };
}
