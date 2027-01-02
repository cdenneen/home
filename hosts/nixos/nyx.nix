{
  agentPkgs,
  axis,
  lib,
  pkgs,
  config,
  ...
}:
let
  convexHost = "nyx.tail0e55.ts.net";
  convexCloudOrigin = "http://${convexHost}:3210";
  convexSiteOrigin = "http://${convexHost}:3211";
  opensyncPublicHost = "opensync.denneen.net";
  convexBackendImage = "ghcr.io/get-convex/convex-backend@sha256:467964cc6af57ba3e757e3e6cb1fa09a1c577803a19f03f0f42c9c4b134b070c";
  convexDashboardImage = "ghcr.io/get-convex/convex-dashboard@sha256:5f4620ca0640ed863a8c5109123b9831157e889c6294e28c5e96ea0a62375efb";
  opensyncRevision = "80005262fed8dac894fe618352a5e4b94c53813d";
  recalliumHost = "nyx.tail0e55.ts.net";
  recalliumApiPort = 18001;
  recalliumUiPort = 19001;
  recalliumMcpUrl = "http://${recalliumHost}:${toString recalliumApiPort}/mcp";
  recalliumUiBaseUrl = "http://${recalliumHost}:${toString recalliumUiPort}";
  recalliumImage = "docker.io/recalliumai/recallium:0.8.488@sha256:241bf1034df6e953f088d42b1d0a36d2689fc9cde305f506268c9cfbdbc2257a";
  terraformMcpImage = "hashicorp/terraform-mcp-server:0.4.0";
  # Pin the native ARM64 binary; npm optional dependency resolution omitted it on nyx.
  nyxKubernetesMcp =
    pkgs.runCommand "mcp-k8s-go-0.6.7"
      {
        nativeBuildInputs = [
          pkgs.gnutar
          pkgs.gzip
        ];
        src = pkgs.fetchurl {
          url = "https://registry.npmjs.org/@strowk/mcp-k8s-linux-arm64/-/mcp-k8s-linux-arm64-0.6.7.tgz";
          hash = "sha256-BCN72rMxumv5N9J/hi0iu9HKnEgTCVtmr5IXUV/5WMA=";
        };
      }
      ''
        mkdir -p "$out/bin"
        tar -xzf "$src" --strip-components=2 -C "$out/bin" package/bin/mcp-k8s-go
        chmod 0755 "$out/bin/mcp-k8s-go"
      '';
  graphifyPort = 18108;
  graphifySource = pkgs.fetchFromGitHub {
    owner = "Ibrohim-Bxone";
    repo = "graphify-mcp";
    rev = "73363649720779e81a073384f53dcda6af5e58d6";
    hash = "sha256-CpJTbODS3HHnu8ZcfH18x7Wt3EtBiJutLzE04JG4UZs=";
  };
  graphifyPython = pkgs.python313.withPackages (pythonPackages: [
    pythonPackages.chromadb
    pythonPackages.flask
    pythonPackages.mcp
    pythonPackages.numpy
  ]);
  nyxMcpWarmPackages = [
    "supergateway"
    "@zereight/mcp-gitlab@3.5.4"
    "aws-mcp-readonly-lite"
    "terraform-mcp-server"
    "@upstash/context7-mcp"
    "@playwright/mcp"
  ];
  nyxSharedMcpServers = {
    gitlab = {
      port = 18101;
      script = ''
        set -euo pipefail

        export GITLAB_API_URL="https://git.ap.org/api/v4"
        unset GITLAB_READ_ONLY_MODE
        export GITLAB_PERMISSION_MODE="readonly"

        token_file="$HOME/.config/opnix/gitlab_token"
        if [ -z "''${GITLAB_PERSONAL_ACCESS_TOKEN:-}" ] && [ -r "$token_file" ]; then
          token="$(${pkgs.coreutils}/bin/tr -d '\n\r' <"$token_file")"
          if [ -n "$token" ]; then
            export GITLAB_PERSONAL_ACCESS_TOKEN="$token"
          fi
        fi

        if [ -z "''${GITLAB_PERSONAL_ACCESS_TOKEN:-}" ]; then
          echo "Configured internal GitLab credential unavailable" >&2
          exit 1
        fi

        exec ${pkgs.nodejs_24}/bin/npx -y @zereight/mcp-gitlab@3.5.4
      '';
    };
    kubernetes = {
      port = 18102;
      script = ''
        set -euo pipefail

        umask 077
        kubeconfig="''${KUBECONFIG:-$HOME/.kube/config}"
        if [ ! -r "$kubeconfig" ]; then
          echo "Kubeconfig unavailable" >&2
          exit 1
        fi
        sanitized="$(${pkgs.coreutils}/bin/mktemp "$(${pkgs.coreutils}/bin/dirname -- "$kubeconfig")/.nyx-mcp-kubeconfig.XXXXXX")"
        trap '${pkgs.coreutils}/bin/rm -f -- "$sanitized"' EXIT
        ${pkgs.gnused}/bin/sed -E 's/^([[:space:]]*-[[:space:]]+)no([[:space:]]*)$/\1"no"\2/' "$kubeconfig" > "$sanitized"
        export KUBECONFIG="$sanitized"

        ${nyxKubernetesMcp}/bin/mcp-k8s-go --readonly --mask-secrets
      '';
    };
    aws = {
      port = 18103;
      script = ''
        set -euo pipefail
        export LOG_LEVEL="error"
        exec ${pkgs.nodejs_24}/bin/npx -y aws-mcp-readonly-lite
      '';
    };
    terraform = {
      port = 18104;
      script = ''
        set -euo pipefail

        if ${pkgs.podman}/bin/podman info >/dev/null 2>&1; then
          exec ${pkgs.podman}/bin/podman run -i --rm ${lib.escapeShellArg terraformMcpImage}
        fi

        exec ${pkgs.nodejs_24}/bin/npx -y terraform-mcp-server
      '';
    };
    # duckduckgo (port 18105, ddg-mcp-search) removed 2026-09-18. Its tool
    # names and descriptions were Chinese-only, which made web search
    # undiscoverable by intent through the Eros gateway's tool search no matter
    # how the gateway was configured, and its result payloads pushed Chinese
    # boilerplate into every consumer's context. It was also an unpinned
    # `npx -y` dependency resolved at service start. Web search now comes from
    # Parallel's free hosted Search MCP via the gateway's `web_search` server;
    # every consumer on every host reaches it through the single `eros` MCP
    # entry, so nothing needs a direct server here. Port 18105 is now free.
    context7 = {
      port = 18106;
      script = ''
        set -euo pipefail
        exec ${pkgs.nodejs_24}/bin/npx -y @upstash/context7-mcp
      '';
    };
    playwright = {
      port = 18107;
      memoryHigh = "1536M";
      memoryMax = "2G";
      script = ''
        set -euo pipefail
        exec ${pkgs.nodejs_24}/bin/npx -y @playwright/mcp --headless
      '';
    };
    # Hermes's own MCP surface (sessions_list / messages_read / messages_send /
    # channels_list / approvals) for the nyx `ops` profile. `hermes mcp serve`
    # is stdio-only, so it rides the same supergateway wrapper as every other
    # stdio server here rather than needing a separate mcp-proxy dependency.
    #
    # HERMES_HOME pins it to the ops profile home: the surface is per-home
    # (sessions, channel directory and approvals all resolve from it), so
    # without this it would serve the gateway-router home instead. Reads go
    # through hermes_state_registry, which refcounts the SessionDB handle and
    # checkpoints WAL on release - safe alongside the mesh gateway, which owns
    # a different home (~/.hermes) anyway.
    #
    # Unlike the npx servers above, the child here is a Python interpreter that
    # idles ~300M RSS and takes seconds to open this profile's multi-GB
    # state.db. --stateful (the factory default) keeps one child alive per MCP
    # session for sessionTimeout, which for a child this heavy is a memory
    # leak with a feedback loop: a reconnecting client stacks children, the
    # cgroup hits MemoryHigh, everything in it gets swap-throttled, cold start
    # stretches past the client's patience, and the resulting retry spawns yet
    # another child. Observed live at 28 children / 8.9G swapped.
    #
    # So: a 2-minute idle timeout instead of the 30-minute default (reaping the
    # child on transport close), and headroom for a few concurrent sessions
    # rather than one. Stateless is not the fix - it spawns per *request*,
    # paying that cold start every call.
    hermes-ops = {
      port = 18109;
      sessionTimeoutMs = 120000;
      memoryHigh = "2G";
      memoryMax = "3G";
      script = ''
        set -euo pipefail
        export HERMES_HOME="$HOME/.hermes/profiles/ops"
        exec ${agentPkgs.hermes}/bin/hermes mcp serve
      '';
    };
  };
  mkNyxMcpGatewayService =
    name: spec:
    let
      stdioScript = pkgs.writeShellScript "nyx-mcp-${name}-stdio" spec.script;
      run = pkgs.writeShellScript "nyx-mcp-${name}-gateway" ''
        set -euo pipefail

        export PATH="${
          lib.makeBinPath [
            pkgs.bash
            pkgs.coreutils
            pkgs.glab
            pkgs.gnused
            pkgs.nodejs_24
            pkgs.podman
          ]
        }:/run/current-system/sw/bin:/etc/profiles/per-user/cdenneen/bin:$PATH"

        cmd=(
          ${pkgs.nodejs_24}/bin/npx -y supergateway
          --stdio ${lib.escapeShellArg "${stdioScript}"}
          --outputTransport streamableHttp
          --port ${toString spec.port}
          --streamableHttpPath /mcp
          --healthEndpoint /healthz
          --logLevel info
        )

        if [ "${lib.boolToString (spec.stateful or true)}" = "true" ]; then
          cmd+=(--stateful)
          ${lib.optionalString (spec ? sessionTimeoutMs) ''
            cmd+=(--sessionTimeout ${toString spec.sessionTimeoutMs})
          ''}
        fi

        exec "''${cmd[@]}"
      '';
    in
    {
      description = "Shared MCP ${name} gateway";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "default.target" ];
      restartIfChanged = true;
      restartTriggers = [
        stdioScript
        run
      ];
      serviceConfig = {
        Type = "simple";
        ExecStart = run;
        Restart = "always";
        RestartSec = 10;
        MemoryAccounting = true;
        MemoryHigh = spec.memoryHigh or "768M";
        MemoryMax = spec.memoryMax or "1G";
      };
    };
  pepsApiHost = "peps-api.denneen.net";
  pepsWebHost = "peps.denneen.net";
  pepsApiPort = 8787;
  pepsRepoDir = "/home/cdenneen/src/workspace/personal/peps";
  pepsRuntimeDir = "/var/lib/peps";
  pepsEnvFile = "${pepsRuntimeDir}/backend.env";
  pepsEnvLocalFile = "${pepsRuntimeDir}/backend.env.local";
  pepsHealthImportTokenFile = "${pepsRuntimeDir}/health_import_token";
  pepsStateFilePath = "/home/cdenneen/.local/state/peps-api/web-state.json";
  pepsAdminEmails = "cdenneen@gmail.com,c.denneen@gmail.com";
  wellnessApiHost = "wellness-api.denneen.net";
  wellnessApiPort = 8797;
  wellnessRepoDir = "/home/cdenneen/src/workspace/personal/wellness";
  wellnessSupabaseUrl = "https://kefpmmjhtdxhhhcndrnx.supabase.co";
  wellnessOpenAiKeyFile = "/home/cdenneen/.config/sops-nix/secrets/openai_api_key";
  wellnessGeminiKeyFile = config.sops.secrets.gemini_api_key.path;
  wellnessSupabasePublishableKeyFile = config.sops.secrets.wellness_supabase_publishable_key.path;
  wellnessSupabaseSecretKeyFile = config.sops.secrets.wellness_supabase_secret_key.path;
  wellnessSupabaseDbUrlFile = config.sops.secrets.wellness_supabase_db_url.path;
  supabaseAccessTokenFile = config.sops.secrets.supabase_access_token.path;
  axisRevision = axis.rev or "unknown";
  supervisorRevision =
    if config.system.configurationRevision != null then
      config.system.configurationRevision
    else
      "unknown";
in
{
  # The agentPkgs.hermes anthropic override (for Bedrock) lives in
  # hosts/default.nix's `agentPkgsOverride` for this host, not here -
  # a module-level _module.args.agentPkgs override doesn't reach modules
  # that destructure agentPkgs directly, since it's specialArgs-provided.

  networking.hostName = "nyx";
  networking.extraHosts = ''
    100.80.58.4 nyx.tail0e55.ts.net
  '';
  ec2.efi = true;

  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  services.rex.loginServer = {
    enable = true;
    accounts.cdenneen.principals = [ "tailscale:cdenneen@gmail.com" ];
    tailscaleServe.enable = true;
  };

  environment.systemPackages = lib.mkAfter [ axis.packages.${pkgs.system}.axis ];

  sops.secrets.axis_remote_client_token = {
    sopsFile = ../../secrets/axis.yaml;
    owner = "cdenneen";
    group = "users";
    mode = "0400";
    restartUnits = [ "axis-node-deployment-identity.service" ];
  };

  systemd.services.axis-node-deployment-identity = {
    description = "Verify and record Nyx axis-node projection identity";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      User = "cdenneen";
      Group = "users";
      RemainAfterExit = true;
    };
    script = ''
      token="$(${pkgs.coreutils}/bin/cat ${config.sops.secrets.axis_remote_client_token.path})"
      ${pkgs.curl}/bin/curl --fail --silent \
        --header "Authorization: Bearer $token" \
        https://ai.denneen.net/api/health \
        | ${pkgs.jq}/bin/jq -e '.runtime.state == "ready"' >/dev/null
      install -d -m 0700 /home/cdenneen/.local/state/axis-node
      deployed_at="$(${pkgs.coreutils}/bin/date -u +%Y-%m-%dT%H:%M:%SZ)"
      cat > /home/cdenneen/.local/state/axis-node/deployment-identity.json <<EOF
      {"runtime":"nyx","runtime_kind":"axis-node","ring":2,"runtime_revision":"${axisRevision}","supervisor_revision":"${supervisorRevision}","deployment_time":"$deployed_at","service_url":"https://ai.denneen.net/api","verification_status":"deployment-recorded","health":"pending-runtime-verification"}
      EOF
      chmod 0600 /home/cdenneen/.local/state/axis-node/deployment-identity.json
    '';
  };

  services.amazon-cloudwatch-agent = {
    enable = true;
    mode = "ec2";
    user = "root";
    commonConfiguration = {
      credentials = {
        imds_version = 2;
      };
    };
    configuration = {
      agent = {
        metrics_collection_interval = 60;
        region = "us-east-1";
        logfile = "/var/log/amazon-cloudwatch-agent/amazon-cloudwatch-agent.log";
      };
      metrics = {
        namespace = "CWAgent";
        append_dimensions = {
          ImageId = "\${aws:ImageId}";
          InstanceId = "\${aws:InstanceId}";
          InstanceType = "\${aws:InstanceType}";
          AutoScalingGroupName = "\${aws:AutoScalingGroupName}";
        };
        aggregation_dimensions = [ [ "InstanceId" ] ];
        metrics_collected = {
          cpu = {
            measurement = [
              "cpu_usage_idle"
              "cpu_usage_iowait"
              "cpu_usage_user"
              "cpu_usage_system"
            ];
            totalcpu = true;
            metrics_collection_interval = 60;
          };
          mem = {
            measurement = [
              "mem_used_percent"
              "mem_available"
              "mem_available_percent"
            ];
            metrics_collection_interval = 60;
          };
          disk = {
            measurement = [ "used_percent" ];
            resources = [ "/" ];
            drop_device = true;
            metrics_collection_interval = 60;
          };
          diskio = {
            measurement = [
              "reads"
              "writes"
              "read_bytes"
              "write_bytes"
              "io_time"
            ];
            resources = [ "*" ];
            metrics_collection_interval = 60;
          };
          net = {
            measurement = [
              "bytes_sent"
              "bytes_recv"
            ];
            resources = [ "*" ];
            metrics_collection_interval = 60;
          };
          swap = {
            measurement = [ "used_percent" ];
            metrics_collection_interval = 60;
          };
          processes = {
            measurement = [
              "running"
              "sleeping"
              "zombies"
              "total"
            ];
            metrics_collection_interval = 60;
          };
        };
      };
    };
  };

  virtualisation.docker.enable = lib.mkForce false;

  services.amazon-ssm-agent.enable = true;

  # Allow inbound services over the private tailnet without opening ports to the public internet.
  networking.firewall.trustedInterfaces = lib.mkAfter [ "tailscale0" ];

  # Convenience for ad-hoc HTTP services during debugging.
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [
    53
    8080
    8642
  ];
  networking.firewall.interfaces.tailscale0.allowedUDPPorts = [ 53 ];

  # Allow Hermes gateway callbacks from EKS pod CIDR (apss-use1-400: 10.232.0.0/16).
  # Paperclip on EKS calls back to ops/coder profiles via the VPC private IP (10.224.11.38:8642).
  # Auth: Bearer API_SERVER_KEY required (hmac.compare_digest); no anonymous access possible.
  # AWS SG sg-09e1e391fa0921f10 must also allow TCP 8642 from 10.232.0.0/16 (separate AWS change).
  networking.firewall.extraInputRules = ''
    ip saddr 10.232.0.0/16 tcp dport 8642 accept comment "EKS pod CIDR → Hermes gateway"
  '';

  programs.mosh.enable = true;
  networking.firewall.allowedUDPPortRanges = lib.mkAfter [
    {
      from = 60000;
      to = 61000;
    }
  ];

  fileSystems."/home/cdenneen/src" = {
    device = "UUID=48a9e4a3-252f-4676-afd9-f2ed39ac8e90";
    fsType = "ext4";
    options = [ "noatime" ];
  };

  # Keep the system bootable on EC2 (UEFI GRUB on ESP at /boot).
  boot.loader.grub.configurationLimit = 3;

  # Avoid conflicts with the EC2 headless profile's GRUB defaults.
  catppuccin.grub.enable = lib.mkForce false;

  # Switch display manager from Plasma to XFCE
  services.desktopManager.plasma6.enable = false;
  services.xserver.desktopManager.xfce.enable = true;
  services.xserver.displayManager.lightdm.enable = true;
  services.displayManager.sddm.enable = false;

  services.udisks2.enable = lib.mkForce false;
  services.openssh.settings.PermitRootLogin = lib.mkForce "prohibit-password";

  # Matches running system (do not change after initial install)
  system.stateVersion = lib.mkForce "26.05";

  profiles.defaults.enable = true;

  # Keep rebuilds from saturating this host.
  # A too-parallel build can cause memory pressure and make the box unresponsive.
  nix.settings = {
    max-jobs = 1;
    cores = 1;

    # Keep memory usage predictable during large downloads/unpacks.
    download-buffer-size = 104857600; # 100MB
  };

  # Safety net for low-memory builds.
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  # x86_64 cross-build support via qemu-user emulation.
  # Allows `nix build .#nixosConfigurations.<x86_64-host>...` on this aarch64 host,
  # and enables nyx to act as a remote builder for x86_64-linux targets (talon, onyx, etc.).
  boot.binfmt.emulatedSystems = [ "x86_64-linux" ];
  nix.settings.extra-platforms = [ "x86_64-linux" ];

  # Register talon as a nix remote build target.
  # Build happens on nyx (emulated), result is copied to talon — talon never builds locally.
  # SSH key: cdenneen's ed25519 key (already in authorized_keys on talon).
  # max-jobs=4: caps parallel derivations during emulated builds to avoid OOM on nyx.
  nix.buildMachines = [
    {
      hostName = "talon";
      system = "x86_64-linux";
      sshUser = "cdenneen";
      sshKey = "/home/cdenneen/.ssh/cdenneen_ed25519_2024";
      maxJobs = 4;
      speedFactor = 1;
      supportedFeatures = [
        "nixos-test"
        "benchmark"
        "big-parallel"
      ];
    }
  ];

  # Allow subnet routing for Tailscale (routing features manage sysctls).
  services.tailscale.useRoutingFeatures = "server";
  services.tailscale.extraSetFlags = [
    "--accept-dns=false"
    "--advertise-routes=10.208.0.0/16,10.232.0.0/16"
    "--operator=cdenneen"
  ];
  services.tailscale.permitCertUid = "caddy";

  # Keep resolvconf from injecting localhost DNS servers.
  # dnsmasq serves Tailscale split DNS on tailscale0 (for other peers routing
  # through Nyx) AND now on loopback, so Nyx's own resolver can reach the
  # stable Eros MagicDNS name (BOOT-001) without disturbing AP-internal/VPC
  # resolution: *.ts.net forwards to Tailscale's resolver, everything else
  # still forwards to the same VPC resolver Nyx always used directly.
  networking.resolvconf.useLocalResolver = false;
  networking.resolvconf.enable = false;
  networking.nameservers = [
    "127.0.0.1"
    "10.224.0.2"
  ];
  environment.etc."resolv.conf".text = ''
    search ec2.internal tail0e55.ts.net
    nameserver 127.0.0.1
    nameserver 10.224.0.2
    options edns0
  '';

  systemd.services.home-manager-cdenneen = {
    environment = {
      OP_NIX_TOKEN_FILE = "/home/cdenneen/.config/opnix/token";
    };
  };
  home-manager.backupFileExtension = lib.mkForce "bak";
  users.users.cdenneen.extraGroups = lib.mkAfter [ "tailscale" ];

  services.dnsmasq = {
    enable = true;
    settings = {
      # Answer DNS queries from Tailscale clients for split DNS, and now also
      # from Nyx itself via loopback (networking.nameservers above).
      interface = [
        "tailscale0"
        "lo"
      ];
      bind-dynamic = true;
      domain-needed = true;
      bogus-priv = true;
      no-resolv = true;
      # Route AP internal split-DNS zones and Tailscale MagicDNS names to
      # their respective resolvers; default (last) server handles everything
      # else via the same VPC resolver Nyx used directly before.
      server = [
        "/git.ap.org/10.224.0.2"
        "/associatedpress.com/10.224.0.2"
        "/apsharedservices.com/10.224.0.2"
        "/ts.net/100.100.100.100"
        "10.224.0.2"
      ];
    };
  };

  services.caddy = {
    enable = true;
    virtualHosts = {
      "nyx.tail0e55.ts.net".extraConfig = ''
        reverse_proxy 127.0.0.1:3005
      '';
      "${opensyncPublicHost}".extraConfig = ''
        reverse_proxy 127.0.0.1:5173
      '';
    };
  };

  services.cloudflared = {
    enable = true;
    tunnels = {
      "d1d49353-ddca-4c9c-bc8a-3bbb1885aa98" = {
        credentialsFile = "/var/lib/cloudflared/opencode.json";
        ingress = {
          "${opensyncPublicHost}" = "http://127.0.0.1:5173";
        };
        default = "http_status:404";
        originRequest = {
          connectTimeout = "30s";
          noTLSVerify = false;
        };
      };
    };
  };

  virtualisation.oci-containers.backend = "podman";
  virtualisation.oci-containers.containers = {
    convex-backend = {
      image = convexBackendImage;
      ports = [
        "3210:3210"
        "3211:3211"
      ];
      volumes = [
        "/var/lib/convex/data:/convex/data"
      ];
      environment = {
        CONVEX_CLOUD_ORIGIN = convexCloudOrigin;
        CONVEX_SITE_ORIGIN = convexSiteOrigin;
        DISABLE_METRICS_ENDPOINT = "true";
        DOCUMENT_RETENTION_DELAY = "172800";
        RUST_LOG = "info";
      };
      autoStart = true;
    };

    convex-dashboard = {
      image = convexDashboardImage;
      ports = [ "6791:6791" ];
      environment = {
        NEXT_PUBLIC_DEPLOYMENT_URL = convexCloudOrigin;
      };
      dependsOn = [ "convex-backend" ];
      autoStart = true;
    };

    recallium = {
      image = recalliumImage;
      ports = [
        "${toString recalliumUiPort}:9000"
        "${toString recalliumApiPort}:8000"
        "5433:5432"
      ];
      volumes = [
        "/var/lib/recallium/data:/data"
        "/var/lib/recallium/wal:/wal"
        "/var/lib/recallium/docs:/documents"
        "/var/lib/recallium/secrets:/secrets"
      ];
      environment = {
        TZ = "America/Chicago";
        LOG_LEVEL = "INFO";
        RECALLIUM_EDITION = "community";
        ENVIRONMENT = "production";
        UI_BASE_URL = recalliumUiBaseUrl;
        HOST_API_PORT = toString recalliumApiPort;
        HOST_UI_PORT = toString recalliumUiPort;
        HOST_POSTGRES_PORT = "5433";
        DB_HOST = "localhost";
        DB_PORT = "5432";
        DB_USER = "recallium";
        DB_PASSWORD = "recallium_password";
        DB_NAME = "recallium_memories";
        LOAD_SAMPLE_DATA = "false";
      };
      extraOptions = [
        "--add-host=host.docker.internal:host-gateway"
      ];
      autoStart = true;
    };
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/cloudflared 0700 root root -"
    "d /run/caddy 0750 caddy caddy -"
    "d /var/lib/convex 0700 root root -"
    "d /var/lib/convex/data 0700 root root -"
    "d /var/lib/opensync 0750 cdenneen users -"
    "d /var/lib/opensync/repo 0750 cdenneen users -"
    "d /var/lib/opensync/state 0750 cdenneen users -"
    "d /var/lib/recallium 0750 cdenneen users -"
    "d /var/lib/recallium/data 0750 cdenneen users -"
    "d /var/lib/recallium/wal 0750 cdenneen users -"
    "d /var/lib/recallium/docs 0750 cdenneen users -"
    "d /var/lib/recallium/secrets 0750 cdenneen users -"
  ];

  systemd.services.convex-generate-admin-key = {
    description = "Generate self-hosted Convex admin key";
    wantedBy = [ "multi-user.target" ];
    after = [ "podman-convex-backend.service" ];
    requires = [ "podman-convex-backend.service" ];
    path = [
      pkgs.coreutils
      pkgs.curl
      pkgs.gnugrep
      pkgs.podman
    ];
    script = ''
      set -euo pipefail

      out="/var/lib/convex/admin.key"
      out_opensync="/var/lib/opensync/state/convex-admin.key"
      if [ -s "$out" ] && [ -s "$out_opensync" ]; then
        exit 0
      fi

      for _ in $(seq 1 60); do
        if ${pkgs.curl}/bin/curl -fsS http://127.0.0.1:3210/version >/dev/null; then
          break
        fi
        sleep 2
      done

      key="$(${pkgs.podman}/bin/podman exec convex-backend ./generate_admin_key.sh | ${pkgs.coreutils}/bin/tail -n 1 | ${pkgs.coreutils}/bin/tr -d '\n\r')"
      if [ -z "$key" ]; then
        echo "convex-generate-admin-key: failed to generate key" >&2
        exit 1
      fi

      ${pkgs.coreutils}/bin/install -m 600 /dev/null "$out"
      printf '%s\n' "$key" > "$out"

      ${pkgs.coreutils}/bin/install -m 640 -o cdenneen -g users /dev/null "$out_opensync"
      printf '%s\n' "$key" > "$out_opensync"
    '';
    serviceConfig = {
      Type = "oneshot";
    };
  };

  systemd.services.opensync-web = {
    description = "OpenSync web on self-hosted Convex";
    wantedBy = [ "multi-user.target" ];
    after = [
      "network-online.target"
      "podman-convex-backend.service"
      "convex-generate-admin-key.service"
    ];
    wants = [ "network-online.target" ];
    requires = [
      "podman-convex-backend.service"
      "convex-generate-admin-key.service"
    ];
    path = [
      pkgs.bash
      pkgs.coreutils
      pkgs.curl
      pkgs.git
      pkgs.gnugrep
      pkgs.nodejs_24
    ];
    serviceConfig = {
      Type = "simple";
      User = "cdenneen";
      Group = "users";
      WorkingDirectory = "/var/lib/opensync";
      Restart = "always";
      RestartSec = "15s";
      TimeoutStartSec = "15min";
      Environment = [
        "HOME=/home/cdenneen"
      ];
    };
    script = ''
            set -euo pipefail

            repo_dir="/var/lib/opensync/repo"
            branch="main"
            revision="${opensyncRevision}"
            remote="https://github.com/waynesutton/opensync.git"
            admin_key_file="/var/lib/opensync/state/convex-admin.key"
            workos_client_id_file="${config.sops.secrets.opensync_workos_client_id.path}"
            workos_api_key_file="${config.sops.secrets.opensync_workos_api_key.path}"
            workos_cookie_password_file="${config.sops.secrets.opensync_workos_cookie_password.path}"

            if [ ! -s "$admin_key_file" ]; then
              echo "opensync-web: missing Convex admin key at $admin_key_file" >&2
              exit 1
            fi

            if [ ! -d "$repo_dir/.git" ]; then
              rm -rf "$repo_dir"
              git clone --branch "$branch" "$remote" "$repo_dir"
            fi

            cd "$repo_dir"
            git fetch --prune origin "$branch"
            if ! git cat-file -e "$revision^{commit}" 2>/dev/null; then
              git fetch --depth 1 origin "$revision"
            fi
            git checkout --detach "$revision"
            git reset --hard "$revision"

            npm ci --no-audit --no-fund

            workos_client_id="$(${pkgs.coreutils}/bin/tr -d '\n\r' < "$workos_client_id_file")"
            workos_api_key="$(${pkgs.coreutils}/bin/tr -d '\n\r' < "$workos_api_key_file")"
            workos_cookie_password="$(${pkgs.coreutils}/bin/tr -d '\n\r' < "$workos_cookie_password_file")"
            convex_admin_key="$(${pkgs.coreutils}/bin/tr -d '\n\r' < "$admin_key_file")"

            if [ -z "$workos_client_id" ] || [ -z "$workos_api_key" ] || [ -z "$workos_cookie_password" ] || [ -z "$convex_admin_key" ]; then
              echo "opensync-web: one or more required secrets are empty" >&2
              exit 1
            fi

            export CONVEX_SELF_HOSTED_URL="http://127.0.0.1:3210"
            export CONVEX_SELF_HOSTED_ADMIN_KEY="$convex_admin_key"

            npx convex env set WORKOS_API_KEY "$workos_api_key"
            npx convex env set WORKOS_CLIENT_ID "$workos_client_id"
            npx convex deploy

            cat > "$repo_dir/.env.local" <<EOF
      VITE_CONVEX_URL=${convexCloudOrigin}
      VITE_WORKOS_CLIENT_ID=$workos_client_id
      VITE_REDIRECT_URI=http://localhost:5173/callback
      WORKOS_COOKIE_PASSWORD=$workos_cookie_password
      EOF

            exec npm run dev -- --host 127.0.0.1 --port 5173
    '';
  };

  systemd.services.cloudflared-credentials-opencode =
    let
      script = pkgs.writeShellScript "cloudflared-credentials-opencode" ''
        set -euo pipefail

        token_file="${config.sops.secrets.nyx_cloudflare_tunnel_token.path}"
        cred_dir="/var/lib/cloudflared"
        cred_file="$cred_dir/opencode.json"

        if [ ! -r "$token_file" ]; then
          echo "cloudflared-credentials-opencode: token file not readable" >&2
          exit 1
        fi

        token_json="$(${pkgs.coreutils}/bin/cat "$token_file" | ${pkgs.coreutils}/bin/tr -d '\n\r' | ${pkgs.coreutils}/bin/base64 -d)"
        account_tag="$(${pkgs.jq}/bin/jq -r '.a // empty' <<<"$token_json")"
        tunnel_id="$(${pkgs.jq}/bin/jq -r '.t // empty' <<<"$token_json")"
        tunnel_secret="$(${pkgs.jq}/bin/jq -r '.s // empty' <<<"$token_json")"

        if [ -z "$account_tag" ] || [ -z "$tunnel_id" ] || [ -z "$tunnel_secret" ]; then
          echo "cloudflared-credentials-opencode: invalid token contents" >&2
          exit 1
        fi

        ${pkgs.coreutils}/bin/mkdir -p "$cred_dir"
        ${pkgs.jq}/bin/jq -n \
          --arg account_tag "$account_tag" \
          --arg tunnel_id "$tunnel_id" \
          --arg tunnel_secret "$tunnel_secret" \
          --arg tunnel_name "opencode" \
          '{
            AccountTag: $account_tag,
            TunnelID: $tunnel_id,
            TunnelName: $tunnel_name,
            TunnelSecret: $tunnel_secret
          }' >"$cred_file"
        ${pkgs.coreutils}/bin/chmod 0400 "$cred_file"
      '';
    in
    {
      description = "Generate Cloudflared credentials from token";
      before = [
        "cloudflared-tunnel-d1d49353-ddca-4c9c-bc8a-3bbb1885aa98.service"
      ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = script;
        RemainAfterExit = true;
      };
    };

  systemd.services."cloudflared-tunnel-d1d49353-ddca-4c9c-bc8a-3bbb1885aa98" = {
    requires = [ "cloudflared-credentials-opencode.service" ];
    after = [ "cloudflared-credentials-opencode.service" ];
  };

  sops.secrets.minio-credentials.owner = "root";
  sops.secrets.wellness_supabase_publishable_key = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };
  sops.secrets.wellness_supabase_secret_key = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };
  sops.secrets.wellness_supabase_db_url = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };
  sops.secrets.supabase_access_token = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };
  sops.secrets.gemini_api_key = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };

  # Cloudflare Tunnel for Telegram webhook.
  sops.secrets.nyx_cloudflare_tunnel_token = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };
  sops.secrets.opencode_server_password = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };
  sops.secrets.eros_litellm_api_key_nyx = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };
  sops.secrets.opensync_workos_client_id = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };
  sops.secrets.opensync_workos_api_key = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };
  sops.secrets.opensync_workos_cookie_password = {
    owner = "cdenneen";
    group = "users";
    mode = "0400";
  };

  systemd.user.services.herdr = {
    description = "Herdr persistent terminal workspace server";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${config.users.users.cdenneen.home}/.local/bin/herdr server";
      Restart = "on-failure";
      RestartSec = "5s";
    };
  };

  systemd.user.services.nyx-mcp-warm-cache =
    let
      run = pkgs.writeShellScript "nyx-mcp-warm-cache" ''
        set -euo pipefail

        export PATH="${pkgs.bash}/bin:${pkgs.nodejs_24}/bin:$PATH"

        state_dir="$HOME/.local/state/nyx-mcp"
        log_file="$state_dir/warm-cache.log"
        ${pkgs.coreutils}/bin/mkdir -p "$state_dir"

        echo "$(${pkgs.coreutils}/bin/date -Is) start" >> "$log_file"

        warm_pkg() {
          local pkg="$1"
          if ${pkgs.nodejs_24}/bin/npm exec --yes --package "$pkg" -- ${pkgs.nodejs_24}/bin/node -e "process.exit(0)" >/dev/null 2>&1; then
            echo "$(${pkgs.coreutils}/bin/date -Is) ok package=$pkg" >> "$log_file"
          else
            echo "$(${pkgs.coreutils}/bin/date -Is) warn package=$pkg failed" >> "$log_file"
          fi
        }

        ${lib.concatMapStringsSep "\n" (pkg: "warm_pkg ${lib.escapeShellArg pkg}") nyxMcpWarmPackages}

        if ${pkgs.podman}/bin/podman info >/dev/null 2>&1; then
          if ${pkgs.podman}/bin/podman image exists ${lib.escapeShellArg terraformMcpImage}; then
            echo "$(${pkgs.coreutils}/bin/date -Is) ok image=${terraformMcpImage} exists" >> "$log_file"
          elif ${pkgs.podman}/bin/podman pull ${lib.escapeShellArg terraformMcpImage} >/dev/null 2>&1; then
            echo "$(${pkgs.coreutils}/bin/date -Is) ok image=${terraformMcpImage} pulled" >> "$log_file"
          else
            echo "$(${pkgs.coreutils}/bin/date -Is) warn image=${terraformMcpImage} pull failed" >> "$log_file"
          fi
        else
          echo "$(${pkgs.coreutils}/bin/date -Is) warn podman info unavailable" >> "$log_file"
        fi

        echo "$(${pkgs.coreutils}/bin/date -Is) done" >> "$log_file"
      '';
    in
    {
      description = "Warm nyx MCP package caches";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      serviceConfig = {
        Type = "oneshot";
      };
      script = "exec ${run}";
    };

  systemd.user.services.nyx-mcp-gitlab = mkNyxMcpGatewayService "gitlab" nyxSharedMcpServers.gitlab;
  systemd.user.services.nyx-mcp-kubernetes = mkNyxMcpGatewayService "kubernetes" nyxSharedMcpServers.kubernetes;
  systemd.user.services.nyx-mcp-aws = mkNyxMcpGatewayService "aws" nyxSharedMcpServers.aws;
  systemd.user.services.nyx-mcp-terraform = mkNyxMcpGatewayService "terraform" nyxSharedMcpServers.terraform;
  systemd.user.services.nyx-mcp-context7 = mkNyxMcpGatewayService "context7" nyxSharedMcpServers.context7;
  systemd.user.services.nyx-mcp-playwright = mkNyxMcpGatewayService "playwright" nyxSharedMcpServers.playwright;
  systemd.user.services.nyx-mcp-hermes-ops = mkNyxMcpGatewayService "hermes-ops" nyxSharedMcpServers.hermes-ops;

  # Graphify is not a mkNyxMcpGatewayService: those wrap a stdio binary in
  # supergateway, whereas graphify-mcp speaks streamable-http natively via
  # FastMCP. It binds 0.0.0.0 (FastMCP defaults to 127.0.0.1) so the tailnet
  # address is directly reachable, same as supergateway's "*:PORT" bind -
  # networking.firewall.trustedInterfaces includes tailscale0, so no per-port
  # rule or `tailscale serve` indirection is needed. An earlier unmerged
  # attempt used `tailscale serve --tcp`, which terminates TLS-over-TCP and
  # therefore cannot serve the plain-http:// URL every consumer uses.
  systemd.user.services.nyx-mcp-graphify = {
    description = "Shared MCP graphify gateway";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "default.target" ];
    restartIfChanged = true;
    serviceConfig = {
      Type = "simple";
      ExecStart = pkgs.writeShellScript "nyx-mcp-graphify" ''
        set -euo pipefail

        app_dir="$HOME/.local/share/graphify/app"
        ${pkgs.coreutils}/bin/mkdir -p "$app_dir" "$HOME/.local/share/graphify/shared"
        ${pkgs.coreutils}/bin/cp -f ${graphifySource}/*.py "$app_dir/"
        cd "$HOME/.local/share/graphify/shared"

        export PYTHONPATH="$app_dir"
        exec ${graphifyPython}/bin/python -c '
        import server
        server.mcp.settings.host = "0.0.0.0"
        server.mcp.settings.port = ${toString graphifyPort}
        server.mcp.settings.transport_security.allowed_hosts.append("${convexHost}:*")
        server.mcp.run(transport="streamable-http")
        '
      '';
      Restart = "always";
      RestartSec = 10;
      MemoryAccounting = true;
      MemoryHigh = "1536M";
      MemoryMax = "2G";
    };
  };

  systemd.user.timers.nyx-mcp-warm-cache = {
    description = "Run nyx MCP cache warmup after boot";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "3min";
      OnUnitActiveSec = "12h";
      RandomizedDelaySec = "2min";
      Persistent = true;
      Unit = "nyx-mcp-warm-cache.service";
    };
  };

  systemd.user.services.opencode-serve =
    let
      run = pkgs.writeShellScript "opencode-web" ''
        set -euo pipefail
        gitlab_file="${config.users.users.cdenneen.home}/.config/opnix/gitlab_token"
        password_file="${config.sops.secrets.opencode_server_password.path}"
        eros_key_file="${config.sops.secrets.eros_litellm_api_key_nyx.path}"
        if [ -r "$gitlab_file" ]; then
          gitlab_token="$(${pkgs.coreutils}/bin/tr -d '\n\r' <"$gitlab_file")"
          if [ -z "$gitlab_token" ]; then
            echo "opencode-web: gitlab token file empty" >&2
          else
            export GITLAB_TOKEN="$gitlab_token"
          fi
        else
          echo "opencode-web: gitlab token file not readable" >&2
        fi

        if [ -r "$password_file" ]; then
          opencode_password="$(${pkgs.coreutils}/bin/tr -d '\n\r' <"$password_file")"
          if [ -z "$opencode_password" ]; then
            echo "opencode-web: password file empty" >&2
          else
            export OPENCODE_SERVER_PASSWORD="$opencode_password"
          fi
        else
          echo "opencode-web: password file not readable" >&2
        fi

        if [ ! -r "$eros_key_file" ]; then
          echo "opencode-web: Eros key file not readable" >&2
          exit 1
        fi
        export EROS_LITELLM_API_KEY="$(${pkgs.coreutils}/bin/tr -d '\n\r' < "$eros_key_file")"
        if [ -z "$EROS_LITELLM_API_KEY" ]; then
          echo "opencode-web: Eros key file empty" >&2
          exit 1
        fi
        export EROS_LITELLM_BASE_URL="http://100.117.68.38:4000"
        export EROS_LITELLM_API_KEY_BEARER="Bearer $EROS_LITELLM_API_KEY"

        exec /etc/profiles/per-user/cdenneen/bin/opencode serve --hostname 127.0.0.1 --port 4097
      '';
    in
    {
      description = "OpenCode web (chat)";
      after = [
        "network-online.target"
        "nyx-mcp-playwright.service"
      ];
      wants = [
        "network-online.target"
        "nyx-mcp-playwright.service"
      ];
      wantedBy = [ "default.target" ];
      unitConfig = {
        StartLimitIntervalSec = "5min";
        StartLimitBurst = 3;
      };

      serviceConfig = {
        Type = "simple";
        Environment = [
          "PATH=${lib.makeBinPath [ pkgs.curl ]}:/run/current-system/sw/bin:/etc/profiles/per-user/cdenneen/bin"
        ];
        EnvironmentFile = [ ];
        ExecStart = run;
        MemoryAccounting = true;
        MemoryHigh = "5G";
        MemoryMax = "6G";
        MemorySwapMax = "0";
        RuntimeMaxSec = "4h";
        OOMPolicy = "stop";
        Restart = "always";
        RestartSec = 15;
      };
    };

  systemd.user.services.opencode-oauth2-proxy =
    let
      run = pkgs.writeShellScript "opencode-oauth2-proxy" ''
        set -euo pipefail
        client_secret_file="${config.users.users.cdenneen.home}/.config/opnix/chat_oauth_client_secret"
        cookie_secret_file="${config.users.users.cdenneen.home}/.config/opnix/chat_oauth_cookie_secret"

        if [ ! -r "$client_secret_file" ]; then
          echo "opencode-oauth2-proxy: client secret file not readable" >&2
          exit 1
        fi
        if [ ! -r "$cookie_secret_file" ]; then
          echo "opencode-oauth2-proxy: cookie secret file not readable" >&2
          exit 1
        fi

        export OAUTH2_PROXY_PROVIDER="github"
        export OAUTH2_PROXY_CLIENT_ID="Ov23liTeufmUc2bOkNIM"
        export OAUTH2_PROXY_CLIENT_SECRET
        OAUTH2_PROXY_CLIENT_SECRET="$(${pkgs.coreutils}/bin/tr -d '\n\r' <"$client_secret_file")"
        export OAUTH2_PROXY_COOKIE_SECRET
        OAUTH2_PROXY_COOKIE_SECRET="$(${pkgs.coreutils}/bin/tr -d '\n\r' <"$cookie_secret_file")"

        exec ${pkgs.oauth2-proxy}/bin/oauth2-proxy \
          --http-address=127.0.0.1:4096 \
          --upstream=http://127.0.0.1:4097 \
          --redirect-url=https://chat.denneen.net/oauth2/callback \
          --email-domain=* \
          --github-user=cdenneen \
          --cookie-domain=chat.denneen.net \
          --cookie-secure=true \
          --cookie-samesite=lax \
          --set-authorization-header=true \
          --pass-access-token=true
      '';
    in
    {
      description = "OpenCode GitHub OAuth proxy";
      after = [
        "network-online.target"
        "opencode-serve.service"
      ];
      wants = [
        "network-online.target"
        "opencode-serve.service"
      ];
      wantedBy = [ "default.target" ];
      serviceConfig = {
        Type = "simple";
        ExecStart = run;
        Restart = "always";
        RestartSec = 5;
      };
    };

  systemd.user.services.opencode-serve-watchdog =
    let
      limitMb = 5200;
      peakLimitMb = 5400;
      run = pkgs.writeShellScript "opencode-serve-watchdog" ''
        set -euo pipefail
        limit_bytes=$(( ${toString limitMb} * 1024 * 1024 ))
        peak_limit_bytes=$(( ${toString peakLimitMb} * 1024 * 1024 ))
        log_dir="${config.users.users.cdenneen.home}/.local/state"
        log_file="$log_dir/opencode-serve-watchdog.log"
        ${pkgs.coreutils}/bin/mkdir -p "$log_dir"

        timestamp="$(${pkgs.coreutils}/bin/date -Is)"
        cg="$(${pkgs.systemd}/bin/systemctl --user show -p ControlGroup --value opencode-serve.service || true)"
        cgroup_bytes=""
        cgroup_peak=""
        if [ -n "$cg" ] && [ -r "/sys/fs/cgroup''${cg}/memory.current" ]; then
          cgroup_bytes="$(${pkgs.coreutils}/bin/cat "/sys/fs/cgroup''${cg}/memory.current" || true)"
          if [ -r "/sys/fs/cgroup''${cg}/memory.peak" ]; then
            cgroup_peak="$(${pkgs.coreutils}/bin/cat "/sys/fs/cgroup''${cg}/memory.peak" || true)"
          fi
        fi

        pid="$(${pkgs.systemd}/bin/systemctl --user show -p MainPID --value opencode-serve.service || true)"
        rss_kb=""
        if [ -n "$pid" ] && [ "$pid" != "0" ]; then
          rss_kb="$(${pkgs.gawk}/bin/awk '/^VmRSS:/ {print $2}' "/proc/$pid/status" || true)"
        fi

        echo "$timestamp pid=$pid rss_kb=$rss_kb cgroup_bytes=$cgroup_bytes cgroup_peak=$cgroup_peak limit_bytes=$limit_bytes peak_limit_bytes=$peak_limit_bytes" >> "$log_file"

        if [ -n "$cgroup_peak" ] && [ "$cgroup_peak" -gt "$peak_limit_bytes" ]; then
          echo "$timestamp restart reason=cgroup_peak cgroup_peak=$cgroup_peak peak_limit_bytes=$peak_limit_bytes" >> "$log_file"
          exec ${pkgs.systemd}/bin/systemctl --user restart opencode-serve.service
        fi

        if [ -n "$cgroup_bytes" ] && [ "$cgroup_bytes" -gt "$limit_bytes" ]; then
          echo "$timestamp restart reason=cgroup_bytes cgroup_bytes=$cgroup_bytes limit_bytes=$limit_bytes" >> "$log_file"
          exec ${pkgs.systemd}/bin/systemctl --user restart opencode-serve.service
        fi

        if [ -n "$rss_kb" ]; then
          limit_kb=$(( ${toString limitMb} * 1024 ))
          if [ "$rss_kb" -gt "$limit_kb" ]; then
            echo "$timestamp restart reason=rss_kb rss_kb=$rss_kb limit_kb=$limit_kb" >> "$log_file"
            exec ${pkgs.systemd}/bin/systemctl --user restart opencode-serve.service
          fi
        fi
      '';
    in
    {
      description = "Restart OpenCode web if cgroup memory too high";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = run;
      };
    };

  systemd.user.timers.opencode-serve-watchdog = {
    description = "Monitor OpenCode web memory usage";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "2m";
      OnUnitActiveSec = "30s";
      Persistent = true;
      Unit = "opencode-serve-watchdog.service";
    };
  };

  systemd.user.services.opencode-serve-compact =
    let
      run = pkgs.writeShellScript "opencode-serve-compact" ''
        set -euo pipefail
        pw_file="${config.sops.secrets.opencode_server_password.path}"
        log_dir="${config.users.users.cdenneen.home}/.local/state"
        log_file="$log_dir/opencode-serve-compact.log"
        stale_age_ms=$((90 * 60 * 1000))
        max_compactions=12
        overflow_limit=48
        delete_age_ms=$((7 * 24 * 60 * 60 * 1000))
        delete_limit=16
        keep_per_directory=2
        ${pkgs.coreutils}/bin/mkdir -p "$log_dir"

        timestamp="$(${pkgs.coreutils}/bin/date -Is)"
        if [ ! -r "$pw_file" ]; then
          echo "$timestamp missing password file" >> "$log_file"
          exit 0
        fi

        pw="$(${pkgs.coreutils}/bin/tr -d '\n\r' <"$pw_file")"
        if [ -z "$pw" ]; then
          echo "$timestamp empty password file" >> "$log_file"
          exit 0
        fi

        auth="opencode:$pw"
        sessions_json="$(${pkgs.curl}/bin/curl --connect-timeout 5 --max-time 15 -sS -u "$auth" http://127.0.0.1:4097/session || printf '[]')"
        total_sessions="$(${pkgs.jq}/bin/jq -r 'length' <<<"$sessions_json" 2>/dev/null || printf '0')"

        if [ "$total_sessions" = "0" ]; then
          echo "$timestamp no sessions to compact total_sessions=0" >> "$log_file"
          exit 0
        fi

        now_ms="$(${pkgs.coreutils}/bin/date +%s%3N)"
        delete_eligible_ids="$(${pkgs.jq}/bin/jq -c \
          --argjson now "$now_ms" \
          --argjson stale "$delete_age_ms" \
          --argjson keep_per_dir "$keep_per_directory" '
            [
              (
                sort_by([(.directory // "__global__"), (.time.updated // 0)])
                | group_by(.directory // "__global__")[]
                | sort_by(.time.updated // 0)
                | reverse
                | .[$keep_per_dir:][]
                | select(($now - (.time.updated // 0)) > $stale)
              )
            ]
            | sort_by(.time.updated // 0)
            | map(.id)
          ' <<<"$sessions_json" 2>/dev/null || printf '[]')"
        delete_candidates="$(${pkgs.jq}/bin/jq -r \
          --argjson max "$delete_limit" \
          '.[:$max][]' <<<"$delete_eligible_ids" 2>/dev/null || true)"

        if [ -z "$delete_candidates" ]; then
          echo "$timestamp no stale deletions total_sessions=$total_sessions delete_age_ms=$delete_age_ms keep_per_directory=$keep_per_directory" >> "$log_file"
        else
          deleted=0
          for sid in $delete_candidates; do
            if ! ${pkgs.curl}/bin/curl --connect-timeout 5 --max-time 15 -sS -u "$auth" \
              -X DELETE "http://127.0.0.1:4097/session/$sid" >/dev/null; then
              echo "$timestamp delete failed session=$sid" >> "$log_file"
            else
              deleted=$((deleted + 1))
            fi
          done

          echo "$timestamp deleted stale_sessions=$deleted total_sessions=$total_sessions delete_age_ms=$delete_age_ms keep_per_directory=$keep_per_directory" >> "$log_file"
        fi

        sessions="$(${pkgs.jq}/bin/jq -r \
          --argjson now "$now_ms" \
          --argjson stale "$stale_age_ms" \
          --argjson delete_age "$delete_age_ms" \
          --argjson overflow "$overflow_limit" \
          --argjson max "$max_compactions" '
            ([
              sort_by(.time.updated // 0)[]
              | select(($now - (.time.updated // 0)) <= $delete_age)
            ]) as $sorted
            | [ $sorted[] | select(($now - (.time.updated // 0)) >= $stale) | .id ] as $stale_ids
            | if ($stale_ids | length) > 0 then
                $stale_ids[:$max]
              elif ($sorted | length) > $overflow then
                [ $sorted[] | .id ][:$max]
              else
                []
              end
            | .[]
          ' <<<"$sessions_json" 2>/dev/null || true)"

        if [ -z "$sessions" ]; then
          echo "$timestamp no compaction candidates total_sessions=$total_sessions stale_age_ms=$stale_age_ms overflow_limit=$overflow_limit" >> "$log_file"
        else
          payload='{"command":"compact","arguments":""}'
          compacted=0
          for sid in $sessions; do
            if ! ${pkgs.curl}/bin/curl --connect-timeout 5 --max-time 15 -sS -u "$auth" \
              -H "content-type: application/json" \
              -X POST "http://127.0.0.1:4097/session/$sid/command" \
              -d "$payload" >/dev/null; then
              echo "$timestamp compact failed session=$sid" >> "$log_file"
            else
              compacted=$((compacted + 1))
            fi
          done

          echo "$timestamp compacted sessions=$compacted total_sessions=$total_sessions stale_age_ms=$stale_age_ms overflow_limit=$overflow_limit" >> "$log_file"
        fi
      '';
    in
    {
      description = "Compact OpenCode sessions via HTTP API";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = run;
        TimeoutStartSec = "10min";
      };
    };

  systemd.user.timers.opencode-serve-compact = {
    description = "Periodic OpenCode session compaction";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "4m";
      OnUnitActiveSec = "30min";
      Persistent = true;
      Unit = "opencode-serve-compact.service";
    };
  };

  systemd.services.opencode-user-restart =
    let
      run = pkgs.writeShellScript "opencode-user-restart" ''
        set -euo pipefail
        if [ -z "''${XDG_RUNTIME_DIR:-}" ] || [ ! -S "''${XDG_RUNTIME_DIR}/bus" ]; then
          echo "opencode-user-restart: user bus not available, skipping" >&2
          exit 0
        fi
        exec ${pkgs.systemd}/bin/systemctl --user restart opencode-serve.service
      '';
    in
    {
      description = "Restart OpenCode user services after secret update";
      serviceConfig = {
        Type = "oneshot";
        User = "cdenneen";
        Environment = [
          "XDG_RUNTIME_DIR=/run/user/%U"
          "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/%U/bus"
        ];
        ExecStart = run;
      };
    };

  systemd.paths.opencode-user-restart = {
    description = "Watch OpenCode server password secret";
    wantedBy = [ "multi-user.target" ];
    pathConfig = {
      PathChanged = config.sops.secrets.opencode_server_password.path;
      PathModified = config.sops.secrets.opencode_server_password.path;
    };
    unitConfig = {
      Unit = "opencode-user-restart.service";
    };
  };

  # Expose the Hermes mesh gateway over HTTPS via Tailscale Serve so that
  # Paperclip (on EKS) can call back to gateway profiles over the tailnet.
  # Gateway now binds 0.0.0.0:8642; EKS pods reach it via VPC private IP directly.
  # Tailscale serve provides HTTPS for Tailscale-only clients (ghost, Mac, etc).
  # Proxies https://nyx.tail0e55.ts.net:8643/ → http://127.0.0.1:8642
  # System service: serve rewrites the whole config, which also holds rex's
  # root-owned unix socket, so tailscaled rejects the write from an operator.
  # It must not pull in the user gateway; serve only records the proxy target.
  systemd.services.tailscale-serve-hermes-gateway = {
    description = "Expose Hermes mesh gateway over Tailscale HTTPS for Paperclip and peers";
    after = [ "tailscaled.service" ];
    wants = [ "tailscaled.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      Restart = "on-failure";
      RestartSec = "10s";
    };
    path = [ pkgs.tailscale ];
    script = ''
      set -euo pipefail
      if ! ${pkgs.tailscale}/bin/tailscale status >/dev/null 2>&1; then
        echo "Tailscale is not authenticated; retrying Serve setup" >&2
        exit 1
      fi
      # Port 8643: HTTPS proxy → Hermes gateway (now bound 0.0.0.0:8642)
      ${pkgs.tailscale}/bin/tailscale serve --bg --yes --https=8643 http://127.0.0.1:8642
    '';
  };

  environment.variables = {
    VITE_CONVEX_URL = convexCloudOrigin;
    RECALLIUM_MCP_URL = recalliumMcpUrl;
  };
  # Starship palette is configured in nyx-home.nix.
}
