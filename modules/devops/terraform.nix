{
  flake.aspects.terraform.homeManager = { config, pkgs, ... }:
  let
    token-dir   = "${config._.local_share}/openbao";
    config-path = "${config._.dot_config}/openbao/config.hcl";

    # keeps the token in a persisted directory, the default ~/.vault-token is replaced by rename and can't be bind mounted
    token-helper = pkgs.writeShellScript "bao-token-helper" ''
      case "$1" in
        get)   cat ${token-dir}/token 2>/dev/null || true ;;
        store) umask 077; mkdir -p ${token-dir}; cat > ${token-dir}/token.tmp && mv ${token-dir}/token.tmp ${token-dir}/token ;;
        erase) rm -f ${token-dir}/token ;;
      esac
    '';
  in {
    _.persistent-home.dirs = [
      { directory = ".local/share/terraform"; mode = "0700"; }    # tofu login credentials, through ~/.config/opentofu
      { directory = ".local/share/openbao";   mode = "0700"; }    # bao token, through the token helper
    ];

    systemd.user.sessionVariables.BAO_CONFIG_PATH = config-path;    # bao run by user services sees the token helper too

    xdg.enable = true;    # tofu takes $XDG_CONFIG_HOME/opentofu over ~/.terraform.d only if that variable is set

    xdg.configFile = {
      "openbao/config.hcl".text = ''
        token_helper = "${token-helper}"
      '';

      # tofu has no variable to move its config dir, so it is linked to the persisted one
      "opentofu".source = config.lib.file.mkOutOfStoreSymlink "${config._.local_share}/terraform";
    };

    home = {
      packages = with pkgs; [
        opentofu
        openbao       # free fork of vault, the cli is bao and still reads the VAULT_* variables
        # tofu-ls       # openTofu language server
        # tfmigrate     # terraform/opentofu state migration tool for GitOps
        # tenv          # openTofu, Terraform, Terragrunt and Atmos version manager written in Go
        # terragrunt
        # tgswitch      # cli tool to switch between different versions of terragrunt
        # atmos         # universal Tool for DevOps and Cloud Automation (works with terraform, helm, helmfile, etc)
      ];

      sessionVariables.BAO_CONFIG_PATH = config-path;

      shellAliases = {
        tf    = "tofu";
        vault = "bao";
      };
    };
  };
}
