{
  flake.aspects.kube.nixos = { ... }:{
    boot.kernelModules = [
      "br_netfilter"      # bridge netfilter, required by kube-proxy/iptables on bridged pod traffic
      "overlay"           # containerd overlayfs snapshotter
      "vxlan"             # flannel default backend
      "nf_conntrack"
      # no iptable_nat, iptable_filter nor ip_tables: legacy iptables, missing from the nixos kernels
      "xt_conntrack"
      "xt_MASQUERADE"
    ];

    boot.kernel.sysctl = {
      "net.ipv4.ip_forward"                 = 1;
      "net.ipv6.conf.all.forwarding"        = 1;
      "net.bridge.bridge-nf-call-iptables"  = 1;
      "net.bridge.bridge-nf-call-ip6tables" = 1;
    };
  };
}
