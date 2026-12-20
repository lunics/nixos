{
  flake.aspects.systemd-hardening.nixos = {
    # per-service network filter in the kernel (cgroup bpf), contains a compromised userspace daemon
    # useless for in-kernel servers like nfsd, their threads live outside any service cgroup
    ## replace my-service, the allowed networks and eth0 with the real service, lan and uplink
    systemd.services.my-service.serviceConfig = {
      IPAddressDeny             = "any";                            # drop every address not allowed below, in and out
      IPAddressAllow            = ["localhost" "192.168.1.0/24"];
      RestrictNetworkInterfaces = "lo eth0";                        # no socket traffic on any other interface
    };
  };
}
