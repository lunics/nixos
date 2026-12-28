{
  flake.aspects.kube.nixos = { lib, ... }:{
    boot.kernelModules = [
      "br_netfilter"      # bridge netfilter, required by kube-proxy/iptables on bridged pod traffic
      "overlay"           # containerd overlayfs snapshotter
      "vxlan"             # flannel default backend
      "nf_conntrack"
      # no iptable_nat, iptable_filter nor ip_tables: legacy iptables, missing from the nixos kernels
      "xt_conntrack"
      "xt_MASQUERADE"
    ];

    # forced: the kubelet module of nixpkgs and the kernel aspect define some of them too
    boot.kernel.sysctl = {
      "net.ipv4.ip_forward"                 = lib.mkForce 1;
      "net.ipv6.conf.all.forwarding"        = 1;
      "net.bridge.bridge-nf-call-iptables"  = lib.mkForce 1;
      "net.bridge.bridge-nf-call-ip6tables" = lib.mkForce 1;
    };
  };
}
