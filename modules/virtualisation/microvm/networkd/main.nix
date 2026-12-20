{
  flake.aspects.networkd.nixos = {
    # networkd owns the microvm bridge and its TAPs, NetworkManager must not touch them
    networking.networkmanager.unmanaged = ["interface-name:microvm" "interface-name:mvm-*"];

    # TAPs come and go with the VMs, wait-online must not wait for them
    systemd.network.wait-online.ignoredInterfaces = ["mvm-*"];
  };
}
