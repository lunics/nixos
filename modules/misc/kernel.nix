{
  flake.aspects.kernel.nixos = { lib, pkgs, ... }:{
    boot = {
      kernelPackages = pkgs.linuxPackages_zen;

      kernel.sysctl."net.ipv4.ip_forward" = lib.mkDefault 1;  # the kube aspect sets it too

      kernelParams = [
        "mem_sleep_default=deep"
      ];

      # kernelParams = [
      #   "quiet"
      #   "fbcon=nodefer"
      #   "vt.global_cursor_default=0"
      #   "kernel.modules_disabled=1"
      #   "lsm=landlock,lockdown,yama,integrity,apparmor,bpf,tomoyo,selinux"
      #   "usbcore.autosuspend=-1"
      #   "video4linux"
      #   "acpi_rev_override=5"
      #   "security=selinux"
      # ];
      # kernelPatches = [ {
      #   name = "selinux-config";
      #   patch = null;
      #   extraConfig = ''
      #           SECURITY_SELINUX y
      #           SECURITY_SELINUX_BOOTPARAM n
      #           SECURITY_SELINUX_DEVELOP y
      #           SECURITY_SELINUX_AVC_STATS y
      #           DEFAULT_SECURITY_SELINUX n
      #         '';
      #   } ];
    };

    # systemd.package = pkgs.systemd.override { withSelinux = true; };

    # environment.systemPackages = with pkgs; [
    #   policycoreutils
    # ];
  };
}
