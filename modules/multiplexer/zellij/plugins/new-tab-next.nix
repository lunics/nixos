{
  flake.aspects.zellij.homeManager = { pkgs, lib, ... }:
  let
    # wasm build of a plugin, like nixpkgs zellijPlugins: no prebuilt release upstream, compiled on the switch
    wasm = pkgs.pkgsCross.wasm32-wasip1;

    # new tab right after the current one, moved there by actions run inside the zellij server
    new-tab-next = pkgs.zellijPlugins.wrapper "new-tab-next-to-current" (wasm.rustPlatform.buildRustPackage (finalAttrs: {
      pname   = "zellij-new-tab-next-to-current";    # alias "new-tab-next-to-current" in the HM config
      version = "0.1.0-unstable-2026-12-10";

      src = pkgs.fetchFromGitHub {
        owner = "vimkim";
        repo  = "zellij-new-tab-next-to-current";
        rev   = "ef274e73bcf3b8fead05aa116483c8abd7bd91cd";
        hash  = "sha256-mjtxtKQDUiemNzP0dQ1h2S40MvZGM6Jw/dSiRRtFdjA=";
      };

      cargoLock.lockFile = "${finalAttrs.src}/Cargo.lock";    # crates.io only, no hash to keep in step with the rev

      # same hacks as nixpkgs zellijPlugins until NixOS/nixpkgs#463720 is resolved
      nativeBuildInputs = [wasm.lld];
      env.RUSTFLAGS     = "-C linker=wasm-ld";

      meta = {
        description = "Zellij plugin that creates new tabs next to the current tab";
        homepage    = "https://github.com/vimkim/zellij-new-tab-next-to-current";
        license     = lib.licenses.mit;
      };
    }));
  in {
    programs.zellij.plugins = [ new-tab-next ];    # loaded at start (load_plugins), asks its permissions once
  };
}
