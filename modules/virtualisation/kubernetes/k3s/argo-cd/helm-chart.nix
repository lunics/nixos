{
  flake.aspects.k3s.nixos = { config, lib, ... }:{
    systemd.services.argo-cd-helm-chart = lib.mkIf (config.services.k3s.role == "server") {
      description = "Provision Argo CD Helm Chart";
      wantedBy    = [ "multi-user.target" ];
      after       = [ "k3s.service" ];
      requires    = [ "k3s.service" ];
      serviceConfig = {
        Type            = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        ${config._.k3s.kubectl} apply -f - << EOF
        apiVersion: helm.cattle.io/v1
        kind: HelmChart
        metadata:
          name: argo-cd
          namespace: kube-system
        spec:
          chart: argo-cd
          repo: https://argoproj.github.io/argo-helm
          version: 9.5.20
          targetNamespace: argo-cd
          createNamespace: true
          valuesContent: |
            fullnameOverride: argo-cd
            configs:
              secret:
                createSecret: false     # managed in ./secrets.nix
        EOF
      '';
    };
  };
}
