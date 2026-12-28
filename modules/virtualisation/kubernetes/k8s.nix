{
  flake.aspects = { aspects, ... }:{
    k8s = {
      includes = with aspects; [kube];
      nixos = { config, pkgs, ... }:{
        # commented attributes show the upstream default, an "enable" set here would override the roles
        services.kubernetes = {
          roles            = ["master" "node"];                     # master, node: enable the components below, easyCerts and flannel
          package          = pkgs.kubernetes;
          masterAddress    = config._.hostname;                     # cert SANs and kubeconfigs of easyCerts
          dataDir          = "${config._.kube.btrfs-subvol}/k8s";
          # apiserverAddress = "https://${masterAddress}:6443";      # set by the roles
          # easyCerts        = false;                                # set by the roles
          # clusterCidr      = "10.1.0.0/16";
          # caFile           = null;
          # secretsPath      = "${dataDir}/secrets";
          # featureGates     = {};
          # path             = [];                                   # packages added to the kubelet path

          # kubeconfig = {                                          # default kubeconfig of every component
          #   server   = "";                                         # no default
          #   caFile   = caFile;
          #   certFile = null;
          #   keyFile  = null;
          # };

          apiserver = {
            # enable                       = false;                  # set by the master role
            # bindAddress                  = "0.0.0.0";
            # advertiseAddress             = null;
            # securePort                   = 6443;
            # serviceClusterIpRange        = "10.0.0.0/24";
            # extraSANs                    = [];
            # allowPrivileged              = false;
            # apiAudiences                 = "api,https://kubernetes.default.svc";
            # authorizationMode            = ["RBAC" "Node"];
            # authorizationPolicy          = [];
            # enableAdmissionPlugins       = ["NamespaceLifecycle" "LimitRanger" "ServiceAccount" "ResourceQuota" "DefaultStorageClass" "DefaultTolerationSeconds" "NodeRestriction"];
            # disableAdmissionPlugins      = [];
            # runtimeConfig                = "authentication.k8s.io/v1beta1=true";
            # preferredAddressTypes        = null;
            # storageBackend               = "etcd3";                # etcd2, etcd3
            # serviceAccountIssuer         = "https://kubernetes.default.svc";
            # serviceAccountKeyFile        = null;                   # no default, set by easyCerts
            # serviceAccountSigningKeyFile = null;                   # no default, set by easyCerts
            # clientCaFile                 = caFile;
            # tlsCertFile                  = null;
            # tlsKeyFile                   = null;
            # kubeletClientCaFile          = caFile;
            # kubeletClientCertFile        = null;
            # kubeletClientKeyFile         = null;
            # proxyClientCertFile          = null;
            # proxyClientKeyFile           = null;
            # basicAuthFile                = null;
            # tokenAuthFile                = null;
            # webhookConfig                = null;
            # featureGates                 = featureGates;
            # verbosity                    = null;
            # extraOpts                    = "";
            # etcd = {
            #   servers  = ["http://127.0.0.1:2379"];
            #   caFile   = caFile;
            #   certFile = null;
            #   keyFile  = null;
            # };
          };

          controllerManager = {
            # enable                = false;                         # set by the master role
            # bindAddress           = "127.0.0.1";
            # securePort            = 10252;
            # allocateNodeCIDRs     = true;
            # clusterCidr           = clusterCidr;
            # leaderElect           = true;
            # rootCaFile            = caFile;
            # serviceAccountKeyFile = null;
            # tlsCertFile           = null;
            # tlsKeyFile            = null;
            # featureGates          = featureGates;
            # verbosity             = null;
            # extraOpts             = "";
            # kubeconfig = {
            #   server   = "";                                       # no default
            #   caFile   = caFile;
            #   certFile = null;
            #   keyFile  = null;
            # };
          };

          scheduler = {
            # enable       = false;                                  # set by the master role
            # address      = "127.0.0.1";
            # port         = 10251;
            # leaderElect  = true;
            # featureGates = featureGates;
            # verbosity    = null;
            # extraOpts    = "";
            # kubeconfig = {
            #   server   = "";                                       # no default
            #   caFile   = caFile;
            #   certFile = null;
            #   keyFile  = null;
            # };
          };

          kubelet = {
            # enable                   = false;                      # set by the node role
            # address                  = "0.0.0.0";
            # port                     = 10250;
            # hostname                 = config.networking.fqdnOrHostName;
            # nodeIp                   = null;
            # registerNode             = true;
            # unschedulable            = false;                      # true on a master without the node role
            # clusterDns               = ["10.1.0.1"];
            # clusterDomain            = addons.dns.clusterDomain;
            # containerRuntimeEndpoint = "unix:///run/containerd/containerd.sock";
            # clientCaFile             = caFile;
            # tlsCertFile              = null;
            # tlsKeyFile               = null;
            # manifests                = {};
            # seedDockerImages         = [];
            # taints                   = {};                         # <name> = { key = <name>; value = ""; effect = "NoSchedule"; }
            # featureGates             = featureGates;
            # extraConfig              = {};
            # verbosity                = null;
            # extraOpts                = "";
            # healthz = {
            #   bind = "127.0.0.1";
            #   port = 10248;
            # };
            # cni = {
            #   config    = [];
            #   configDir = null;
            #   packages  = [];
            # };
            # kubeconfig = {
            #   server   = "";                                       # no default
            #   caFile   = caFile;
            #   certFile = null;
            #   keyFile  = null;
            # };
          };

          proxy = {
            # enable       = false;                                  # set by both roles
            # bindAddress  = "0.0.0.0";
            # hostname     = config.networking.hostName;
            # featureGates = featureGates;
            # verbosity    = null;
            # extraOpts    = "";
            # kubeconfig = {
            #   server   = "";                                       # no default
            #   caFile   = caFile;
            #   certFile = null;
            #   keyFile  = null;
            # };
          };

          flannel = {
            # enable            = false;                             # set by the roles
            # openFirewallPorts = true;
          };

          addonManager = {
            # enable          = false;                               # set by the master role
            # addons          = {};
            # bootstrapAddons = {};
          };

          addons.dns = {
            # enable        = false;                                 # set by the master role
            # clusterDomain = "cluster.local";
            # clusterIp     = "10.0.0.254";                          # x.y.z.254 of apiserver.serviceClusterIpRange
            # replicas      = 2;
            # reconcileMode = "Reconcile";                           # Reconcile, EnsureExists
            # corednsImage  = <coredns docker image>;
            # corefile      = "";                                    # see the nixpkgs module
          };

          pki = {
            # enable                    = false;                     # set by easyCerts
            # caCertPathPrefix          = "${config.services.cfssl.dataDir}/ca";
            # caSpec                    = { CN = "kubernetes-cluster-ca"; L = "auto-generated"; O = "NixOS"; OU = "services.kubernetes.pki.caSpec"; };
            # certs                     = {};
            # cfsslAPIExtraSANs         = [];
            # etcClusterAdminKubeconfig = null;
            # genCfsslAPICerts          = true;
            # genCfsslAPIToken          = true;
            # genCfsslCACert            = true;
            # pkiTrustOnBootstrap       = true;
          };
        };

        _.kube.containerd = "/var/lib/containerd";   # containerd root set by the nixpkgs kubernetes module
      };
    };
  };
}
