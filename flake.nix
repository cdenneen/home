{
  description = "Collin Diekvoss Nix Configurations";

  nixConfig = {
    trusted-users = [
      "root"
      "cdenneen"
    ];
    extra-substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
      "https://cdenneen.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "cdenneen.cachix.org-1:EUognwSf1y0FAzDOPmUuYtz6aOxCWyNbcMi8PjHV8gU="
    ];
  };

  inputs = {
    # Canonical nixpkgs input required by flake-parts (stable for system builds)
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    arion = {
      url = "github:hercules-ci/arion";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    catppuccin.url = "github:catppuccin/nix";
    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex.url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
    home-manager-mbair = {
      url = "github:nix-community/home-manager/release-25.05";
      inputs.nixpkgs.follows = "nixpkgs-mbair";
    };
    apple-silicon-support.url = "github:nix-community/nixos-apple-silicon";
    axis = {
      url = "git+https://gitlab.com/ghostspace/axis.git?rev=8871788ae66efba85ccb70c298a35d0e7442b81a";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    axis-control = {
      url = "github:ghostspace-com/axis-control/main";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    axis-mbair = {
      url = "git+https://gitlab.com/ghostspace/axis.git?rev=caab5254bbd8a9d01705f53c4e88e416139b05e7";
      inputs.nixpkgs.follows = "nixpkgs-mbair";
    };
    nixos-crostini.url = "github:aldur/nixos-crostini";
    mac-app-util.url = "github:hraban/mac-app-util";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin-mbair = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-25.05";
      inputs.nixpkgs.follows = "nixpkgs-mbair";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opnix.url = "github:brizzbuzz/opnix";
    nixos-hardware.url = "github:nixos/nixos-hardware";
    nixos-wsl.url = "github:nix-community/nixos-wsl";
    nixpkgs-stable.follows = "nixpkgs";
    nixpkgs-mbair.url = "github:nixos/nixpkgs/nixos-25.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    # glab only: a full nixpkgs-unstable bump still breaks other packages (PR 696).
    nixpkgs-glab.url = "github:nixos/nixpkgs/08188e72276848880a783b2a36619fe3766f3173";
    opencode-src = {
      url = "github:sst/opencode";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    codex-src = {
      url = "github:sadjow/codex-cli-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    claude-src = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    ponytail-src = {
      url = "github:DietrichGebert/ponytail/16f29800fd2681bdf24f3eb4ccffe38be3baec6b";
      flake = false;
    };
    hermes-src = {
      url = "github:NousResearch/hermes-agent/345cd2b057a452236de401d3534b8502a7465e8d";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    alpha0 = {
      url = "github:ghostspace-com/alpha0/c6dc926e8e3622ca5f9e9ac6f3dbc78cf43c9254";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
      inputs.hermes-src.follows = "hermes-src";
    };
    fluxcdAgentSkills = {
      url = "github:cdenneen/fluxcd-agent-skills";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    greptileSkills = {
      url = "github:greptileai/skills";
      flake = false;
    };
    nur.url = "github:nix-community/nur";
    vimnix = {
      url = "github:cdenneen/vimnix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nix-homebrew-mbair.url = "github:zhaofengli/nix-homebrew/0406ffd7d3a4e285b618a226a837f4fe9b1a36b7";
    homebrew-taps-mbair = {
      url = "github:cdenneen/homebrew-taps/e70bd4ea4ead556d801227946b9e33131d273466";
      flake = false;
    };
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix-mbair = {
      url = "github:Mic92/sops-nix/17eea6f3816ba6568b8c81db8a4e6ca438b30b7c";
      inputs.nixpkgs.follows = "nixpkgs-mbair";
    };
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  outputs =
    inputs@{
      apple-silicon-support,
      devshell,
      flake-parts,
      nixos-crostini,
      nur,
      self,
      treefmt-nix,
      ...
    }:
    let
      configurations = import ./systems (inputs // { inherit self; });
      import_nixpkgs_with =
        system: nixpkgs:
        {
          darwinMinVersion ? null,
          includeNur ? true,
        }:
        import nixpkgs {
          localSystem = {
            inherit system;
          }
          // nixpkgs.lib.optionalAttrs (darwinMinVersion != null) {
            inherit darwinMinVersion;
          };
          overlays = [
            (final: prev: {
              # nixpkgs kept nixfmt-rfc-style as an alias for a while and emits a warning
              # when it is evaluated. Some tooling (eg treefmt-nix defaults) still refers
              # to that name. Override it to the canonical package to avoid the warning.
              "nixfmt-rfc-style" = prev.nixfmt;

              # Avoid deprecation warning from xorg.lndir alias.
              xorg = prev.xorg // prev.lib.optionalAttrs (prev ? lndir) { lndir = prev.lndir; };

              # unstable dropped lemonade as unmaintained; the SSH clipboard
              # services still use it, so take it from the stable input.
              lemonade = inputs.nixpkgs.legacyPackages.${system}.lemonade;

              glab = inputs.nixpkgs-glab.legacyPackages.${system}.glab;

              # patchelf-fix-executable-header-load-overlap.patch fails to apply against
              # patchelf 0.15.2 source (4 of 6 hunks fail), breaking hermes-agent build chain.
              # Remove the broken patch until nixpkgs-unstable is updated past the revert (2026-10-30).
              patchelf = prev.patchelf.overrideAttrs (old: {
                patches = builtins.filter (
                  p:
                  !(builtins.isString p && builtins.match ".*executable-header.*" p != null)
                  && !(prev.lib.isDerivation p && builtins.match ".*executable-header.*" (p.name or "") != null)
                ) (old.patches or [ ]);
              });

              # inetutils fails on darwin with -Werror=format-security.
              inetutils = prev.inetutils.overrideAttrs (old: {
                NIX_CFLAGS_COMPILE =
                  (old.NIX_CFLAGS_COMPILE or [ ])
                  ++ prev.lib.optionals prev.stdenv.hostPlatform.isDarwin [
                    "-Wno-error=format-security"
                    "-Wno-format-security"
                  ];
              });

              # vimnix expects rust-analyzer-nightly; fall back to rust-analyzer.
              rust-analyzer-nightly =
                if prev ? rust-analyzer-nightly then prev.rust-analyzer-nightly else prev.rust-analyzer;

              # direnv 2.37.x on darwin builds with `-linkmode=external`,
              # which requires cgo. Force cgo for this package until nixpkgs
              # ships a fixed expression.
              direnv = prev.direnv.overrideAttrs (
                old:
                prev.lib.optionalAttrs prev.stdenv.hostPlatform.isDarwin {
                  env = (old.env or { }) // {
                    CGO_ENABLED = "1";
                  };
                }
              );

              # oauth2-proxy 7.15.3 requires Go 1.26, but nixpkgs still uses
              # the default Go 1.25 builder for this package.
              oauth2-proxy =
                if prev.oauth2-proxy.version == "7.15.3" && prev.lib.versionOlder prev.go.version "1.26" then
                  prev.oauth2-proxy.override {
                    buildGoModule = prev.buildGo126Module;
                  }
                else
                  prev.oauth2-proxy;

            })
          ]
          ++ nixpkgs.lib.optional includeNur nur.overlays.default;
          config = {
            allowBroken = true;
            allowUnfree = true;
          };
        };
      import_nixpkgs = system: nixpkgs: import_nixpkgs_with system nixpkgs { };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      flake = {
        lib = {
          inherit import_nixpkgs import_nixpkgs_with;
        }
        // configurations.lib;
        nixosModules.default = ./modules/system/nixos;
        darwinModules.default = ./modules/system/darwin;
        homeModules.default = ./modules/hm;
        nixosConfigurations = configurations.nixosConfigurations;
        darwinConfigurations = configurations.darwinConfigurations;
        homeConfigurations = configurations.homeConfigurations;
      };
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      imports = [
        devshell.flakeModule
        flake-parts.flakeModules.easyOverlay
        treefmt-nix.flakeModule
      ];
      perSystem =
        {
          config,
          pkgs,
          lib,
          system,
          self',
          ...
        }:
        let
          direnvForShell =
            if pkgs.stdenv.hostPlatform.isDarwin then
              pkgs.direnv.overrideAttrs (old: {
                env = (old.env or { }) // {
                  CGO_ENABLED = "1";
                };
              })
            else
              pkgs.direnv;
        in
        {
          # Let flake-parts provide pkgs; do not override to avoid recursion
          # Let flake-parts manage pkgs; do not override with a manual nixpkgs import

          treefmt = {
            programs = {
              nixfmt = {
                enable = true;
                # Avoid nixpkgs warning about nixfmt-rfc-style aliasing.
                package = pkgs.nixfmt;
              };
              prettier = {
                enable = true;
                package = pkgs.prettier;
              };
            };

            # Do not let formatters rewrite encrypted SOPS files.
            settings.global.excludes = [
              "secrets/secrets.yaml"
              "secrets/ghost.yaml"
              "secrets/axis.yaml"
              "secrets/jarvis.yaml"
            ];

            settings.formatter.prettier.excludes = [
              "secrets/secrets.yaml"
              "secrets/ghost.yaml"
              "secrets/axis.yaml"
              "secrets/jarvis.yaml"
            ];
          };

          # Make `nix fmt` work and provide a `treefmt` wrapper.
          formatter = config.treefmt.build.wrapper;

          packages = {
            treefmt = config.treefmt.build.wrapper;
            setup-sops = pkgs.callPackage ./pkgs/setup-sops.nix { };
            setup-git-sops = pkgs.callPackage ./pkgs/setup-git-sops.nix { };
            git-sops = pkgs.callPackage ./pkgs/git-sops.nix { };
            pre-commit = pkgs.callPackage ./pkgs/pre-commit.nix { };
            sops-edit = pkgs.callPackage ./pkgs/sops-edit.nix { };
            sops-update-keys = pkgs.callPackage ./pkgs/sops-update-keys.nix { };
            sops-check = pkgs.callPackage ./pkgs/sops-check.nix { };
            sops-diff-keys = pkgs.callPackage ./pkgs/sops-diff-keys.nix { };
            sops-verify-keys = pkgs.callPackage ./pkgs/sops-verify-keys.nix { };
            sops-bootstrap-host = pkgs.callPackage ./pkgs/sops-bootstrap-host.nix { };
            update-workspace-agents = pkgs.callPackage ./pkgs/update-workspace-agents.nix { };
            workspace-init = pkgs.callPackage ./pkgs/workspace-init.nix { };
            setup-repo = pkgs.callPackage ./pkgs/setup-repo.nix { };
            update-workspace = pkgs.callPackage ./pkgs/update-workspace.nix { };
            tokensave = pkgs.callPackage ./pkgs/tokensave.nix { };
            pi-agent = pkgs.callPackage ./pkgs/pi-agent.nix { };
            pi-plugins = pkgs.callPackage ./pkgs/pi-plugins.nix { };
          }
          // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
            phase-b-tooling = pkgs.callPackage ./pkgs/phase-b-tooling.nix { };
          };

          devshells.default = {
            # Align devshell tooling with system/Home Manager pkgs
            packages = [
              pkgs.git
              pkgs.ripgrep
              direnvForShell
              pkgs.fzf
              pkgs.eza
              self'.packages.treefmt
            ];
            commands = [
              {
                package = self'.packages.setup-sops;
              }
              {
                package = self'.packages.setup-git-sops;
              }
              {
                package = self'.packages.sops-edit;
              }
              {
                package = self'.packages.sops-update-keys;
              }
              {
                package = self'.packages.sops-check;
              }
              {
                package = self'.packages.sops-diff-keys;
              }
              {
                package = self'.packages.sops-verify-keys;
              }
              {
                package = self'.packages.sops-bootstrap-host;
              }
            ];
            imports = [ "${devshell}/extra/git/hooks.nix" ];
            git.hooks = {
              enable = true;
              pre-commit.text = self'.packages.pre-commit.text;
            };
          };

          # Keep flake checks fast and pure. Full host eval/build targets are
          # executed explicitly in CI workflow jobs.
          checks =
            with pkgs.lib;
            let
              isCacheable = v: isDerivation v;
            in
            mapAttrs' (n: nameValuePair "devShells-${n}") (filterAttrs (n: v: isCacheable v) self'.devShells)
            // {
              hermes-slack-platform =
                pkgs.runCommand "hermes-slack-platform-check"
                  {
                    nativeBuildInputs = [
                      (pkgs.python3.withPackages (pythonPackages: [ pythonPackages.pytest ]))
                      pkgs.ruff
                    ];
                  }
                  ''
                    cp -R ${./modules/hm/users/cdenneen/hermes-slack-platform} source
                    chmod -R u+w source
                    ruff check source/plugin source/tests
                    pytest -q source/tests
                    touch "$out"
                  '';
              hermes-kanban-sync =
                pkgs.runCommand "hermes-kanban-sync-check"
                  {
                    nativeBuildInputs = [
                      pkgs.python3
                      pkgs.ruff
                    ];
                  }
                  ''
                    cp -R ${./modules/hm/users/cdenneen/hermes-kanban-sync} source
                    chmod -R u+w source
                    ruff check source
                    python -m unittest source/test_backlog_sync.py
                    touch "$out"
                  '';
              hermes-workload-metadata =
                if system == "aarch64-linux" then
                  let
                    service =
                      configurations.homeConfigurations."cdenneen@ghost".config.systemd.user.services.hermes-mesh-gateway.Service;
                    pythonPath = removePrefix "PYTHONPATH=" (
                      findFirst (hasPrefix "PYTHONPATH=") (throw "Hermes gateway has no PYTHONPATH") service.Environment
                    );
                    selftest = elemAt service.ExecStartPre 1;
                  in
                  pkgs.runCommand "hermes-workload-metadata-check" { } ''
                    mkdir -p "$TMPDIR/home"
                    HOME="$TMPDIR/home" PYTHONPATH=${escapeShellArg pythonPath} ${selftest}
                    touch "$out"
                  ''
                else
                  pkgs.runCommand "hermes-workload-metadata-check" { } "touch $out";
              eros-consumer-mcp =
                let
                  consumerHosts = {
                    ghost = configurations.homeConfigurations."cdenneen@ghost".config;
                    nyx = configurations.homeConfigurations."cdenneen@nyx".config;
                  }
                  // optionalAttrs (system == "aarch64-darwin") {
                    VNJTECMBCD = configurations.homeConfigurations."cdenneen@VNJTECMBCD".config;
                    mbair = configurations.homeConfigurations."cdenneen@mbair".config;
                  }
                  // optionalAttrs (system != "aarch64-linux") {
                    ghost = null;
                    nyx = null;
                  };
                  activeConsumerHosts = filterAttrs (_: home: home != null) consumerHosts;
                  erosLocalClaude =
                    if system == "aarch64-linux" then
                      configurations.homeConfigurations."cdenneen@eros".config.home.file.".claude/mcp-settings.source".text
                    else
                      "";
                  consumerFiles =
                    concatLists (
                      mapAttrsToList (
                        host: home:
                        [
                          {
                            name = "${host}-codex.toml";
                            path = home.home.file.".codex/config.toml.source".source;
                          }
                          {
                            name = "${host}-codex-eros.toml";
                            path = home.home.file.".codex/eros.config.toml".source;
                          }
                          {
                            name = "${host}-claude.json";
                            path = pkgs.writeText "${host}-claude.json" home.home.file.".claude/mcp-settings.source".text;
                          }
                          {
                            name = "${host}-pi-activation.sh";
                            path = pkgs.writeText "${host}-pi-activation.sh" home.home.activation.piMcpConfigWrite.data;
                          }
                          {
                            name = "${host}-pi-models-activation.sh";
                            path = pkgs.writeText "${host}-pi-models-activation.sh" home.home.activation.piModelsWrite.data;
                          }
                        ]
                        ++ optionals (home.programs ? opencode) [
                          {
                            name = "${host}-opencode.json";
                            path = pkgs.writeText "${host}-opencode.json" (builtins.toJSON home.programs.opencode.settings);
                          }
                        ]
                      ) activeConsumerHosts
                    )
                    ++ optionals (system == "aarch64-darwin") [
                      {
                        name = "VNJTECMBCD-claude-desktop.json";
                        path =
                          pkgs.writeText "VNJTECMBCD-claude-desktop.json"
                            activeConsumerHosts.VNJTECMBCD.home.file.".claude-desktop-mcp-settings.source".text;
                      }
                    ];
                  fixtures = pkgs.linkFarm "eros-consumer-mcp-fixtures" consumerFiles;
                in
                assert
                  system != "aarch64-linux" || !(hasInfix "__EROS_CLAUDE_CLIENTS_KEY_PLACEHOLDER__" erosLocalClaude);
                pkgs.runCommand "eros-consumer-mcp-check" { nativeBuildInputs = [ pkgs.python3 ]; } ''
                  cp -R ${fixtures} fixtures
                  chmod -R u+w fixtures
                  python ${./pkgs/eros-context-broker/check_consumer_configs.py} fixtures
                  touch "$out"
                '';
              hermes-supervisor =
                pkgs.runCommand "hermes-supervisor-check"
                  {
                    nativeBuildInputs = [
                      pkgs.check-jsonschema
                      pkgs.git
                      pkgs.pyright
                      (pkgs.python3.withPackages (pythonPackages: [
                        pythonPackages.jsonschema
                        pythonPackages.pytest
                      ]))
                      pkgs.ruff
                    ];
                  }
                  ''
                    cp -R ${./modules/hm/users/cdenneen/hermes-supervisor} source
                    chmod -R u+w source
                    ruff check source/scripts source/tests
                    pytest -q source/tests
                    pyright --project source/pyrightconfig.json
                    check-jsonschema --check-metaschema source/schemas/*.schema.json
                    check-jsonschema --schemafile source/schemas/control.schema.json source/control.defaults.json
                    touch "$out"
                  '';
              phase-b-tooling-static =
                pkgs.runCommand "phase-b-tooling-static-check"
                  {
                    nativeBuildInputs = [
                      pkgs.check-jsonschema
                      pkgs.pyright
                      pkgs.ruff
                    ];
                  }
                  ''
                    cp -R ${./pkgs/phase-b-tooling} source
                    chmod -R u+w source
                    ruff check --ignore E402 source
                    pyright source
                    check-jsonschema --check-metaschema source/phase_b/schemas/*.schema.json
                    cat > consumption-refresh.json <<'EOF'
                    {"attempt_id":"attempt","authorization_grant_digest":"sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","consumer_identity":"consumer","consumer_nonce":"nonce","continued_at":"2026-08-20T00:00:00Z","expected_counter":1,"grant_expires_at":"2026-08-20T00:15:00Z","previous_receipt_digest":"sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb","receipt_digest":"sha256:cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc","receiver_head":"sha256:dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd","requested_transition":"PHASE_B_FENCING_QUALIFICATION","schema":"phase-b.consumption.v1"}
                    EOF
                    check-jsonschema --schemafile source/phase_b/schemas/consumption.schema.json consumption-refresh.json
                    touch "$out"
                  '';
              hermes-watchdog =
                pkgs.runCommand "hermes-watchdog-check"
                  {
                    nativeBuildInputs = [
                      pkgs.check-jsonschema
                      pkgs.pyright
                      (pkgs.python3.withPackages (pythonPackages: [
                        pythonPackages.jsonschema
                        pythonPackages.pytest
                      ]))
                      pkgs.ruff
                    ];
                  }
                  ''
                    cp -R ${./modules/hm/users/cdenneen/hermes-watchdog} source
                    cp -R ${./modules/hm/users/cdenneen/hermes-supervisor} hermes-supervisor
                    chmod -R u+w source hermes-supervisor
                    export PYTHONPATH="$PWD/source/scripts"
                    ruff check source/scripts source/tests
                    pytest -q source/tests
                    pyright --project source/pyrightconfig.json
                    check-jsonschema --check-metaschema source/schemas/*.schema.json
                    check-jsonschema --schemafile source/schemas/control.schema.json source/control.defaults.json
                    touch "$out"
                  '';
            }
            // optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
              phase-b-tooling-unit = self'.packages.phase-b-tooling;
              phase-b-tooling-module = pkgs.callPackage ./pkgs/phase-b-tooling/module-eval-check.nix {
                module = ./modules/system/nixos/phase-b-tooling.nix;
                nixosSystem = inputs.nixpkgs.lib.nixosSystem;
                phaseB = self'.packages.phase-b-tooling;
              };
              phase-b-tooling-vm = pkgs.callPackage ./pkgs/phase-b-tooling/vm-test.nix {
                module = ./modules/system/nixos/phase-b-tooling.nix;
                phaseB = self'.packages.phase-b-tooling;
              };
              axis-control-package = inputs.axis-control.checks.${system}.package;
              axis-control-home-module = inputs.axis-control.checks.${system}.home-module;
              axis-slack-ingress =
                let
                  ghost = configurations.nixosConfigurations.ghost.config;
                  proxyCommand = ghost.systemd.services.axis-api-auth-proxy.serviceConfig.ExecStart;
                  proxy = builtins.elemAt (splitString " " proxyCommand) 1;
                  axisPreStart = ghost.systemd.services.axis.preStart;
                  axisCapabilitySetups = splitString " && " axisPreStart;
                  axisSlackCapabilitySetup = builtins.readFile (builtins.head axisCapabilitySetups);
                  axisErosCapabilitySetup = builtins.readFile (
                    builtins.head (splitString "\n" (builtins.elemAt axisCapabilitySetups 1))
                  );
                  axisGitlabCapabilitySetup = builtins.readFile (
                    builtins.head (splitString "\n" (builtins.elemAt axisCapabilitySetups 2))
                  );
                in
                assert inputs.axis.rev == "8871788ae66efba85ccb70c298a35d0e7442b81a";
                assert builtins.length axisCapabilitySetups == 3;
                assert hasPrefix "/nix/store/" proxy;
                assert hasInfix "--secret-name provider.slack.identity.454f27f29c5964c6be1bf84bec9176ef"
                  axisSlackCapabilitySetup;
                assert !(hasInfix "provider.slack.identity.U0B7ZGP6M43" axisSlackCapabilitySetup);
                assert hasInfix "canonical profile database is not readable" axisSlackCapabilitySetup;
                assert hasInfix "active principal is not the deployment owner" axisSlackCapabilitySetup;
                assert hasInfix "provider.openai-compatible.eros.api-key" axisErosCapabilitySetup;
                assert hasInfix "provider.openai-compatible.eros.base-url" axisErosCapabilitySetup;
                assert hasInfix "provider.openai-compatible.eros.api_key" axisErosCapabilitySetup;
                assert hasInfix "provider.openai-compatible.eros.base_url" axisErosCapabilitySetup;
                assert hasInfix "--scope axis_vault" axisErosCapabilitySetup;
                assert hasInfix "provider.gitlab.axis.read-api-token" axisGitlabCapabilitySetup;
                assert hasInfix "provider.gitlab.axis.read_api_token" axisGitlabCapabilitySetup;
                assert hasInfix "--scope axis_vault" axisGitlabCapabilitySetup;
                pkgs.runCommand "axis-slack-ingress-check"
                  {
                    nativeBuildInputs = [
                      pkgs.jq
                      pkgs.python3
                    ];
                  }
                  ''
                    if ${pkgs.jq}/bin/jq -e --arg principal_id principal.not-owner '
                      .principals
                      | select(type == "array")
                      | any(
                          .[];
                          type == "object"
                          and .principal_id == $principal_id
                          and .relationship == "owner"
                          and (.role_ids | if type == "array" then index("deployment-owner") != null else false end)
                        )
                    ' > /dev/null <<'JSON'
                    {"principals":[{"principal_id":"principal.not-owner","relationship":"collaborator","role_ids":["deployment-owner"]}]}
                    JSON
                    then
                      echo "non-owner AXIS context passed Slack identity authorization" >&2
                      exit 1
                    fi
                    ${pkgs.gnused}/bin/sed \
                      -e 's/"127.0.0.1", 8780/"127.0.0.1", 18780/' \
                      -e 's/("127.0.0.1", 8001)/("127.0.0.1", 18001)/' \
                      -e 's|TOKEN_FILE = ".*"|TOKEN_FILE = "axis-api-auth-proxy-token"|' \
                      ${proxy} > axis-api-auth-proxy.py
                    ${pkgs.coreutils}/bin/printf 'test-token' > axis-api-auth-proxy-token
                    ${pkgs.python3}/bin/python axis-api-auth-proxy.py &
                    proxy_pid=$!
                    trap '${pkgs.coreutils}/bin/kill "$proxy_pid"' EXIT
                    ${pkgs.python3}/bin/python - <<'PY'
                    import http.client
                    import threading
                    import time
                    from http.server import BaseHTTPRequestHandler, HTTPServer

                    received = {}

                    class Upstream(BaseHTTPRequestHandler):
                        def do_POST(self):
                            received["body"] = self.rfile.read(int(self.headers["Content-Length"]))
                            received["signature"] = self.headers["X-Slack-Signature"]
                            received["timestamp"] = self.headers["X-Slack-Request-Timestamp"]
                            received["content_type"] = self.headers["Content-Type"]
                            self.send_response(200)
                            self.end_headers()

                        def log_message(self, format, *args):
                            return

                    upstream = HTTPServer(("127.0.0.1", 18780), Upstream)
                    threading.Thread(target=upstream.serve_forever, daemon=True).start()

                    def request(method, path, body=None, **headers):
                        for _ in range(20):
                            try:
                                connection = http.client.HTTPConnection("127.0.0.1", 18001, timeout=1)
                                connection.request(method, path, body=body, headers={"Host": "slack.denneen.net", **headers})
                                status = connection.getresponse().status
                                connection.close()
                                return status
                            except ConnectionRefusedError:
                                time.sleep(0.1)
                        raise AssertionError("AXIS API proxy did not start")

                    assert request("POST", "/") == 404
                    assert request("GET", "/callbacks/slack") == 405
                    assert request("POST", "/callbacks/slack?unexpected=query") == 404
                    assert request("OPTIONS", "/callbacks/slack") == 405
                    assert request("POST", "/api/health", Host="axis.denneen.net") == 401
                    assert request("POST", "/callbacks/slack", **{"Content-Length": "1048577"}) == 413
                    assert request(
                        "POST",
                        "/callbacks/slack",
                        body=b"{}",
                        **{
                            "Content-Type": "application/json",
                            "X-Slack-Request-Timestamp": "1",
                            "X-Slack-Signature": "v0=test",
                        },
                    ) == 200
                    assert received == {
                        "body": b"{}",
                        "content_type": "application/json",
                        "signature": "v0=test",
                        "timestamp": "1",
                    }
                    upstream.shutdown()
                    PY
                    ${pkgs.coreutils}/bin/kill "$proxy_pid"
                    wait "$proxy_pid" || true
                    trap - EXIT
                    touch "$out"
                  '';
              hermes-gateway-roles =
                let
                  ghost = configurations.homeConfigurations."cdenneen@ghost".config;
                  nyx = configurations.homeConfigurations."cdenneen@nyx".config;
                  ghostProfiles = ghost.profiles.hermesProfileModel.profiles;
                  nyxProfiles = nyx.profiles.hermesProfileModel.profiles;
                  ghostRoleProfiles = removeAttrs ghostProfiles [ "gateway-router" ];
                  nyxRoleProfiles = removeAttrs nyxProfiles [ "gateway-router" ];
                  ghostRouter = ghostProfiles.gateway-router.modelOverrides;
                  nyxRouter = nyxProfiles.gateway-router.modelOverrides;
                  ghostRetirement = ghost.home.activation.retireLegacyHermes.data;
                  nyxRetirement = nyx.home.activation.retireLegacyHermes.data;
                  ghostAssistantOauth = ghost.home.activation.hermesAssistantOauth.data;
                  nyxAssistantOauth = nyx.home.activation.hermesAssistantOauth.data;
                  ghostAssistantHealth = ghost.systemd.user.services.hermes-assistant-health.Service;
                  nyxAssistantHealth = nyx.systemd.user.services.hermes-assistant-health.Service;
                  ghostAssistantBrief = ghost.systemd.user.timers.hermes-assistant-brief.Timer;
                  nyxAssistantBrief = nyx.systemd.user.timers.hermes-assistant-brief.Timer;
                  expectedGhostModels = {
                    assistant = "claude-sonnet-4-6";
                    architect = "claude-opus-5";
                    chief-of-staff = "claude-sonnet-5";
                    coder = "qwen3-coder-next";
                    ops = "claude-sonnet-4-6";
                    researcher = "kimi-k2.5";
                    reviewer = "claude-sonnet-5";
                    tester = "deepseek-v3.2";
                  };
                  expectedNyxModels = {
                    architect = "claude-opus-5";
                    assistant = "claude-sonnet-4-6";
                    coder = "qwen3-coder-next";
                    ops = "claude-sonnet-4-6";
                    reviewer = "claude-sonnet-5";
                    tester = "deepseek-v3.2";
                  };
                  profileModels = profiles: mapAttrs (_: profile: profile.modelOverrides."model.default") profiles;
                  legacyUnits = [
                    "alpha0-gitlab-nyx-relay"
                    "axis-control-observe"
                    "axis-control-watchdog"
                    "axis-development-watchdog-backup"
                    "axis-development-watchdog-monitor"
                    "gitlab-mcp-proxy"
                    "hermes-alpha0-gateway"
                    "hermes-axis-control-scheduler-watchdog"
                    "hermes-axis-control-gateway"
                    "hermes-gateway"
                    "hermes-gateway-secondary"
                    "hermes-policy-endpoint-ghost-alpha0"
                    "hermes-policy-endpoint-ghost-axis-control"
                    "hermes-policy-endpoint-ghost-default"
                    "hermes-policy-endpoint-nyx-eks"
                    "hermes-policy-endpoint-nyx-gitlab"
                    "hermes-stuck-cron-watchdog"
                    "hermes-supervisor-cron"
                    "hermes-watchdog-cron"
                    "hermes-watchdog-cutover"
                  ];
                  legacyServicesAbsent =
                    host: all (name: !(builtins.hasAttr name host.systemd.user.services)) legacyUnits;
                  legacyTimersAbsent =
                    host: all (name: !(builtins.hasAttr name host.systemd.user.timers)) legacyUnits;
                  legacyFeaturesDisabled =
                    host:
                    all (enabled: !enabled) [
                      host.profiles.hermesGateway.enable
                      host.profiles.hermesGatewaySecondary.enable
                      host.profiles.hermesSupervisor.enable
                      host.profiles.hermesWatchdog.enable
                      host.profiles.gitlabMcpProxy.enable
                    ];
                  validProfile =
                    profile:
                    all (valid: valid) [
                      profile.createIfMissing
                      (profile.modelOverrides."model.provider" == "custom")
                      (profile.modelOverrides."model.base_url" == "http://eros.tail0e55.ts.net:4000/v1")
                      (profile.modelOverrides."model.api_key" == "$" + "{EROS_HERMES_AGENTS_KEY}")
                      (profile.modelOverrides."model.api_mode" == "chat_completions")
                      profile.modelOverrides."secrets.command.enabled"
                      (profile.modelOverrides."auxiliary.compression.model" == "nova-2-lite")
                      (profile.modelOverrides."auxiliary.compression.provider" == "main")
                      (profile.modelOverrides."auxiliary.title_generation.model" == "nova-2-lite")
                      (profile.modelOverrides."auxiliary.title_generation.provider" == "main")
                      (builtins.hasAttr "mcp_servers" profile.modelOverrides)
                      (profile.modelOverrides.mcp_servers.context.url == "http://eros.tail0e55.ts.net:4000/mcp/")
                    ];
                  mcpOverrideNames =
                    profile:
                    filter (name: hasPrefix "mcp_servers." name || name == "mcp_servers") (
                      builtins.attrNames profile.modelOverrides
                    );
                  onlyAggregateMcp = profile: mcpOverrideNames profile == [ "mcp_servers" ];
                in
                assert profileModels ghostRoleProfiles == expectedGhostModels;
                assert profileModels nyxRoleProfiles == expectedNyxModels;
                assert all validProfile (builtins.attrValues ghostProfiles);
                assert all validProfile (builtins.attrValues nyxProfiles);
                assert all onlyAggregateMcp (builtins.attrValues (removeAttrs ghostProfiles [ "chief-of-staff" ]));
                assert all onlyAggregateMcp (builtins.attrValues nyxProfiles);
                assert
                  mcpOverrideNames ghostProfiles.chief-of-staff == [
                    "mcp_servers"
                    "mcp_servers.gitlab_com"
                  ];
                assert ghost.profiles.hermesMesh.enable;
                assert nyx.profiles.hermesMesh.enable;
                assert ghost.profiles.hermesAssistant.personal.enable;
                assert !ghost.profiles.hermesAssistant.work.enable;
                assert !nyx.profiles.hermesAssistant.personal.enable;
                assert nyx.profiles.hermesAssistant.work.enable;
                assert ghost.profiles.hermesAssistant.automation.enable;
                assert nyx.profiles.hermesAssistant.automation.enable;
                assert builtins.hasAttr "hermes-assistant-health" ghost.systemd.user.services;
                assert builtins.hasAttr "hermes-assistant-health" nyx.systemd.user.services;
                assert builtins.hasAttr "hermes-assistant-brief" ghost.systemd.user.services;
                assert builtins.hasAttr "hermes-assistant-brief" nyx.systemd.user.services;
                assert builtins.hasAttr "hermes-assistant-health" ghost.systemd.user.timers;
                assert builtins.hasAttr "hermes-assistant-health" nyx.systemd.user.timers;
                assert builtins.hasAttr "hermes-assistant-brief" ghost.systemd.user.timers;
                assert builtins.hasAttr "hermes-assistant-brief" nyx.systemd.user.timers;
                assert ghostAssistantBrief.OnCalendar == "*-*-* 07:30:00 America/New_York";
                assert nyxAssistantBrief.OnCalendar == "Mon..Fri *-*-* 08:00:00 America/New_York";
                assert ghostAssistantBrief.Persistent;
                assert nyxAssistantBrief.Persistent;
                assert ghostAssistantHealth.EnvironmentFile == ghost.sops.secrets.hermes_slack_env_ghost_chief.path;
                assert nyxAssistantHealth.EnvironmentFile == nyx.sops.secrets.hermes_slack_env_nyx_coder.path;
                assert builtins.elem "HERMES_ASSISTANT_KIND=personal" ghostAssistantHealth.Environment;
                assert builtins.elem "HERMES_ASSISTANT_KIND=work" nyxAssistantHealth.Environment;
                assert ghost.profiles.hermesKanbanSync.enable;
                assert ghost.profiles.hermesKanbanSync.outboundEnabled;
                assert !nyx.profiles.hermesKanbanSync.enable;
                assert nyx.profiles.hermesKanbanSync.installCollector;
                assert builtins.hasAttr "hermes-mesh-gateway" ghost.systemd.user.services;
                assert builtins.hasAttr "hermes-mesh-gateway" nyx.systemd.user.services;
                assert builtins.hasAttr "hermes-kanban-sync" ghost.systemd.user.services;
                assert builtins.hasAttr "hermes-kanban-sync" ghost.systemd.user.timers;
                assert ghost.profiles.hermesPeerDispatch.enable;
                assert !nyx.profiles.hermesPeerDispatch.enable;
                assert builtins.hasAttr "hermes-peer-dispatch" ghost.systemd.user.services;
                assert builtins.hasAttr "hermes-peer-dispatch" ghost.systemd.user.timers;
                assert !(builtins.hasAttr "hermes-peer-dispatch" nyx.systemd.user.services);
                assert !(builtins.hasAttr "hermes-peer-dispatch" nyx.systemd.user.timers);
                assert !(builtins.hasAttr "hermes-kanban-sync" nyx.systemd.user.services);
                assert !(builtins.hasAttr "hermes-kanban-sync" nyx.systemd.user.timers);
                assert ghost.systemd.user.timers.hermes-kanban-sync.Timer.Persistent;
                assert ghost.systemd.user.timers.hermes-kanban-sync.Timer.OnUnitActiveSec == "1h";
                assert ghostRouter."gateway.multiplex_profiles";
                assert nyxRouter."gateway.multiplex_profiles";
                assert ghostRouter."kanban.default_assignee" == "";
                assert
                  ghostRouter."gateway.multiplex_profile_allowlist" == [
                    "chief-of-staff"
                    "assistant"
                    "researcher"
                    "architect"
                    "coder"
                    "tester"
                    "reviewer"
                    "ops"
                  ];
                assert
                  nyxRouter."gateway.multiplex_profile_allowlist" == [
                    "assistant"
                    "architect"
                    "coder"
                    "tester"
                    "reviewer"
                    "ops"
                  ];
                assert ghostRouter."platforms.api_server.extra.host" == "100.114.242.29";
                assert nyxRouter."platforms.api_server.extra.host" == "0.0.0.0";
                assert ghostRouter."platforms.api_server.extra.port" == 8642;
                assert nyxRouter."platforms.api_server.extra.port" == 8642;
                assert ghostRouter."plugins.enabled" == [ "platforms/slack" ];
                assert nyxRouter."plugins.enabled" == [ "platforms/slack" ];
                assert ghostProfiles.chief-of-staff.modelOverrides."platforms.slack.enabled";
                assert builtins.hasAttr "mcp_servers.gitlab_com" ghostProfiles.chief-of-staff.modelOverrides;
                assert nyxProfiles.coder.modelOverrides."platforms.slack.enabled";
                assert nyxProfiles.ops.modelOverrides."platforms.slack.enabled";
                assert builtins.attrNames ghost.profiles.hermesMesh.souls == builtins.attrNames expectedGhostModels;
                assert builtins.attrNames nyx.profiles.hermesMesh.souls == builtins.attrNames expectedNyxModels;
                assert hasInfix "up to five next actionable items per project"
                  ghost.profiles.hermesMesh.souls.chief-of-staff;
                assert hasInfix "never invent work to fill the shortlist"
                  ghost.profiles.hermesMesh.souls.chief-of-staff;
                assert hasInfix "production-change authority" ghost.profiles.hermesMesh.souls.chief-of-staff;
                assert hasInfix "hermes-peer-dispatch start" ghost.profiles.hermesMesh.souls.chief-of-staff;
                assert hasInfix "Do not auto-approve" ghost.profiles.hermesMesh.souls.chief-of-staff;
                assert hasInfix "Do not use `hermes peer dm`" ghost.profiles.hermesMesh.souls.chief-of-staff;
                assert legacyFeaturesDisabled ghost;
                assert legacyFeaturesDisabled nyx;
                assert !ghost.services.axis-control-observer.enable;
                assert legacyServicesAbsent ghost;
                assert legacyServicesAbsent nyx;
                assert legacyTimersAbsent ghost;
                assert legacyTimersAbsent nyx;
                assert all (name: hasInfix name ghostRetirement) [
                  "alpha0"
                  "axis-control"
                  "hermes-axis-control-scheduler-watchdog.timer"
                ];
                assert all (name: hasInfix name nyxRetirement) [
                  "nyx-gitlab"
                  "gitlab-mcp-proxy.service"
                ];
                assert hasInfix ".hermes-retired/pre-mesh-20260912" ghostRetirement;
                assert hasInfix ".hermes-retired/pre-mesh-20260912" nyxRetirement;
                assert hasInfix "hermes-home" ghostRetirement;
                assert hasInfix "hermes-home" nyxRetirement;
                assert builtins.elem "retireLegacyHermes" ghost.home.activation.hermesProfileModelConfig.after;
                assert builtins.elem "retireLegacyHermes" nyx.home.activation.hermesProfileModelConfig.after;
                assert builtins.elem "writeBoundary" ghost.home.activation.hermesProfileModelConfig.after;
                assert builtins.elem "writeBoundary" nyx.home.activation.hermesProfileModelConfig.after;
                assert ghost.profiles.hermesPolicyEndpoint.instances == { };
                assert nyx.profiles.hermesPolicyEndpoint.instances == { };
                assert !(ghost.sops.secrets ? eros_litellm_key_hermes_agents);
                assert !(nyx.sops.secrets ? eros_litellm_key_hermes_agents);
                assert ghost.sops.secrets.hermes_mesh_api_key_ghost.mode == "0400";
                assert ghost.sops.secrets.hermes_mesh_api_key_nyx.mode == "0400";
                assert nyx.sops.secrets.hermes_mesh_api_key_ghost.mode == "0400";
                assert nyx.sops.secrets.hermes_mesh_api_key_nyx.mode == "0400";
                assert ghost.sops.secrets.hermes_slack_env_ghost_chief.mode == "0400";
                assert ghost.sops.secrets.hermes_assistant_google_oauth_ghost.mode == "0400";
                assert nyx.sops.secrets.hermes_assistant_msgraph_oauth_nyx.mode == "0400";
                assert nyx.sops.secrets.hermes_slack_env_nyx_coder.mode == "0400";
                assert nyx.sops.secrets.hermes_slack_env_nyx_ops.mode == "0400";
                assert hasInfix "if [ ! -e \"$target_path\" ]" ghostAssistantOauth;
                assert hasInfix "sops-nix-user" ghostAssistantOauth;
                assert hasInfix "sops-nix-user" nyxAssistantOauth;
                assert hasInfix ".hermes/profiles/assistant/google_token.json" ghostAssistantOauth;
                assert hasInfix ".hermes/profiles/assistant/msgraph_token_cache.json" nyxAssistantOauth;
                pkgs.runCommand "hermes-gateway-roles-check" { } ''
                  touch "$out"
                '';
            };
        };
    };
}
