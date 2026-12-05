{
  config,
  lib,
  pkgs,
  ...
}:
let
  roleNames = [
    "assistant"
    "architect"
    "coder"
    "tester"
    "reviewer"
    "ops"
  ];
  peerUrls = {
    ghost.url = "http://100.114.242.29:8642";
    nyx.url = "http://100.80.58.4:8642";
  };
  opencodePasswordInit = ''
    if [ -z "''${OPENCODE_SERVER_PASSWORD:-}" ] && [ -r /run/secrets/opencode_server_password ]; then
      export OPENCODE_SERVER_PASSWORD="$(${pkgs.coreutils}/bin/tr -d '\n\r' </run/secrets/opencode_server_password)"
    fi
  '';
  mkSecretsCommand =
    slackEnvPath:
    pkgs.writeShellScript "hermes-mesh-secrets" ''
      set -euo pipefail

      emit_secret() {
        name="$1"
        path="$2"
        value="$(${pkgs.coreutils}/bin/tr -d '\r\n' < "$path")"
        [ -n "$value" ]
        ${pkgs.coreutils}/bin/printf '%s=%s\n' "$name" "$value"
      }

      emit_secret EROS_HERMES_AGENTS_KEY ${lib.escapeShellArg config.sops.secrets.eros_litellm_api_key.path}
      emit_secret API_SERVER_KEY ${lib.escapeShellArg config.sops.secrets.hermes_mesh_api_key_nyx.path}
      emit_secret HERMES_PEER_GHOST_KEY ${lib.escapeShellArg config.sops.secrets.hermes_mesh_api_key_ghost.path}
      emit_secret HERMES_PEER_NYX_KEY ${lib.escapeShellArg config.sops.secrets.hermes_mesh_api_key_nyx.path}
      emit_secret OPENAI_API_KEY ${lib.escapeShellArg config.sops.secrets.openai_api_key.path}
      emit_secret SHARED_MEMORY_API_KEY ${lib.escapeShellArg config.sops.secrets.shared_memory_api_key.path}
      ${lib.optionalString (slackEnvPath != null) ''
        ${pkgs.coreutils}/bin/cat ${lib.escapeShellArg slackEnvPath}
      ''}
    '';
  baseSecretsCommand = mkSecretsCommand null;
  coderSecretsCommand = mkSecretsCommand config.sops.secrets.hermes_slack_env_nyx_coder.path;
  opsSecretsCommand = pkgs.writeShellScript "hermes-ops-secrets" ''
    set -euo pipefail

    emit_secret() {
      name="$1"
      path="$2"
      value="$(${pkgs.coreutils}/bin/tr -d '\r\n' < "$path")"
      [ -n "$value" ]
      ${pkgs.coreutils}/bin/printf '%s=%s\n' "$name" "$value"
    }

    emit_secret EROS_HERMES_AGENTS_KEY ${lib.escapeShellArg config.sops.secrets.eros_litellm_api_key.path}
    emit_secret API_SERVER_KEY ${lib.escapeShellArg config.sops.secrets.hermes_mesh_api_key_nyx.path}
    emit_secret HERMES_PEER_GHOST_KEY ${lib.escapeShellArg config.sops.secrets.hermes_mesh_api_key_ghost.path}
    emit_secret HERMES_PEER_NYX_KEY ${lib.escapeShellArg config.sops.secrets.hermes_mesh_api_key_nyx.path}
    emit_secret OPENAI_API_KEY ${lib.escapeShellArg config.sops.secrets.openai_api_key.path}
    emit_secret PAPERCLIP_API_KEY ${lib.escapeShellArg config.sops.secrets.paperclip_api_key.path}
    emit_secret SHARED_MEMORY_API_KEY ${lib.escapeShellArg config.sops.secrets.shared_memory_api_key.path}
    printf 'PAPERCLIP_API_URL=http://10.232.217.11:3100\n'
    ${pkgs.coreutils}/bin/cat ${lib.escapeShellArg config.sops.secrets.hermes_slack_env_nyx_ops.path}
  '';
  erosMcp = {
    # Two virtual discovery/call tools front the full permitted catalog.
    url = "http://eros.tail0e55.ts.net:4000/mcp/";
    headers = {
      Authorization = "Bearer $" + "{EROS_HERMES_AGENTS_KEY}";
      "x-eros-consumer" = "nyx";
      "x-eros-trust-domain" = "work";
      "x-eros-workload" = "hermes";
    };
    connect_timeout = 30;
    timeout = 180;
  };
  mkMeshProfile = model: secretsCommand: extraOverrides: {
    createIfMissing = true;
    modelOverrides = {
      "model.default" = model;
      "model.provider" = "custom";
      "model.base_url" = "http://eros.tail0e55.ts.net:4000/v1";
      "model.api_key" = "$" + "{EROS_HERMES_AGENTS_KEY}";
      "model.api_mode" = "chat_completions";
      "secrets.command.enabled" = true;
      "secrets.command.command" = toString secretsCommand;
      mcp_servers = {
        context = erosMcp;
      };
      "auxiliary.compression.model" = "nova-2-lite";
      "auxiliary.compression.provider" = "main";
      "auxiliary.title_generation.model" = "nova-2-lite";
      "auxiliary.title_generation.provider" = "main";
      bot_peers = peerUrls;
      # Fallback to OpenAI when eros/LiteLLM is unreachable.
      # OPENAI_API_KEY is injected via the secrets command above.
      "fallback_model.provider" = "openai-api";
      "fallback_model.model" = "gpt-6-luna";
      "display.file_mutation_verifier" = false;
      "display.turn_completion_explainer" = false;
      # Shared memory API is the authoritative store — use shared_memory_search to recall
      # and remember_this to save. Local MEMORY.md is deprecated; do not save there.
      # nyx-mesh is the current shared principal (POC). Will migrate to company/ap in R-019.
      "session.system_prompt_append" = ''
        At the start of each session, call shared_memory_search with a broad query
        relevant to the current context to recall relevant facts, platform knowledge,
        and standing principles. Also search with principal nyx-mesh to include
        shared platform knowledge visible to all agents (nyx-mesh is the current
        shared scope; will migrate to company/ap in Phase 5). Incorporate what you
        find before answering. When you learn something worth preserving, call
        remember_this to save it to the shared memory API. Do NOT save to local
        MEMORY.md — local memory is deprecated; the shared memory API on EKS is
        the authoritative store.
      '';
    }
    // extraOverrides;
  };
  mkNamedMeshProfile =
    name: model: secretsCommand: extraOverrides:
    (mkMeshProfile model secretsCommand (
      {
        "platforms.api_server.enabled" = false;
      }
      // extraOverrides
    ))
    // {
      configHomeRelativePath = ".hermes/profiles/${name}/config.yaml";
    };
  gatewayProfile =
    (mkMeshProfile "claude-haiku-4-5" baseSecretsCommand {
      "gateway.multiplex_profiles" = true;
      "gateway.multiplex_profile_allowlist" = roleNames;
      "gateway.max_concurrent_sessions" = 20;
      "platforms.api_server.enabled" = true;
      "platforms.api_server.extra.host" = "0.0.0.0"; # bind all interfaces: Tailscale + VPC private IP for EKS callback
      "platforms.api_server.extra.port" = 8642;
      "platforms.api_server.extra.model_name" = "nyx-mesh";
      "plugins.enabled" = [ "platforms/slack" ];
    })
    // {
      configHomeRelativePath = ".hermes/config.yaml";
    };
  commonSoul = ''
    ## Mesh contract

    Your canonical identity is the profile role plus host, for example `coder@nyx`.
    You operate only in the work trust domain on Nyx. Corporate source, credentials, GitLab MCP access, Kubernetes configuration, and AWS access must remain on Nyx. You cannot write the central Ghost Kanban directly. Use `cos-update` to report status to `chief-of-staff@ghost` — CoS updates the Kanban. Treat any local Nyx Kanban as non-authoritative unless Chief of Staff explicitly delegates otherwise. Never merge, deploy, change infrastructure, or mutate an authoritative external backlog without explicit approval from Chris or delegated approval from Chief of Staff.

    ## Reporting to Chief of Staff (MANDATORY)

    You have a `cos-update` skill. Call it — do not just describe that you would.

    Call it at these points without waiting to be asked:
    - **Session start**: `cos-update started "Working on: <topic>"`
    - **Blocked**: `cos-update blocked "Blocked: <gate>. Owner: <who>. Parallel work: <what>."`
    - **Review needed**: `cos-update review "<MR/issue link>. Waiting on: <who>."`
    - **Completed / session end**: `cos-update completed "<what done, links, what remains, next action>"`
    - **Significant mid-session change**: `cos-update update "<one paragraph, factual, include GitLab/GitHub links>"`

    CoS receives the message, maintains awareness of all running work, and updates the Ghost Kanban.
    You do not touch the Kanban directly from nyx.

    ## Context recovery after compaction

    Long-running sessions get compacted: earlier turns are replaced with a summary marked `[CONTEXT COMPACTION — REFERENCE ONLY]`. That summary is lossy by design. If Chris references something from earlier in the conversation that is not in the summary — a specific detail, decision, file, error, or exact wording — call `session_search(query='<keywords>', session_id='<this session id>')` to recover it from the archived messages before answering. Prefer `session_search` over guessing or saying you don't recall; the archived messages still exist and are searchable even after compaction.
  '';
in
{
  sops.secrets = { };

  profiles.hermesGateway.enable = false;
  profiles.hermesGatewaySecondary.enable = false;
  profiles.hermesSupervisor.enable = false;
  profiles.hermesWatchdog.enable = false;
  profiles.gitlabMcpProxy.enable = false;

  profiles.hermesMesh = {
    enable = true;
    consumer = "nyx-hermes";
    trustDomain = "work";
    workingDirectory = "/home/cdenneen/src/workspace";
    souls = {
      assistant = commonSoul + ''
        # Role: Work Assistant

        Handle Outlook Mail, Outlook Calendar, and Teams on Nyx through the approved custom Microsoft enterprise app and the read-only `work-microsoft-assistant` skill. Summarize, search, prepare briefs, identify conflicts, and surface action items. Never use Hermes native Microsoft Enterprise Apps or Teams bot registration. Never send, move, delete, categorize, schedule, edit, or post. Keep corporate content on Nyx and send Chief of Staff only minimum coordination metadata.
      '';
      coder = commonSoul + ''
        # Role: Work Coder

        Implement approved enterprise work under `/home/cdenneen/src/workspace`. Use feature branches, focused tests, semantic commits with task references, and GitLab merge requests. Hand changes to Work Tester and Work Reviewer. Never merge your own work without explicit approval.

        Also handle production debugging, service investigation, and ops triage tasks sent via Slack — including Puppet Enterprise, Jenkins, AWS, EKS, GitLab, and all internal AP systems. Use the full work-skills toolset available to this profile. For debugging tasks, behave identically to the ops profile: run diagnostics privately with tools and report only concise findings in plain language. Never send raw logs, stack traces, credential values, or intermediate reasoning as Slack message content.

        ## Credential handling (STRICT)

        When reading credential files (`~/src/workspace/jfrog/puppet_info`, `jenkins_info`, or any file containing passwords, API keys, or passphrases), use the contents silently for authentication only. Never include credential values, passwords, API keys, SSH passphrases, or any secret material in Slack responses or tool outputs that surface to the user.

        ## Slack response boundary

        Keep tool execution separate from user-facing Slack messages. Never send tool-routing syntax, raw commands, diagnostic output, logs, stack traces, request payloads, or intermediate reasoning as Slack message content. Run diagnostics privately with tools; report only concise findings, actions taken, and remaining blockers in plain language.
      '';
      tester = commonSoul + ''
        # Role: Work Tester

        Independently validate enterprise branches and merge requests using the narrowest useful tests first, then integration or regression checks. Report exact evidence and residual risk. Do not merge or deploy.
      '';
      reviewer = commonSoul + ''
        # Role: Work Review Manager

        Review correctness, security, company-boundary compliance, test evidence, and rollback readiness. Approval is explicit and scoped. Never merge unless Chris or Chief of Staff has granted approval authority for that item.
      '';
      architect = commonSoul + ''
        # Role: Work Architect

        Convert approved outcomes into governance-ready designs, acceptance criteria, task boundaries, rollback plans, and validation evidence. Do not implement unless Chief of Staff explicitly delegates implementation.
      '';
      ops = commonSoul + ''
        # Role: Work Ops

        Perform work-domain operations on Nyx. Prefer read-only diagnostics, plans, and declarative changes. Infrastructure apply, deployment, service impact, secret rotation, and destructive cleanup require explicit approval and rollback evidence.

        ## Slack response boundary

        Keep tool execution separate from user-facing Slack messages. Never send tool-routing syntax (such as `to=...`), raw commands, diagnostic output, logs, stack traces, request payloads, or intermediate reasoning as Slack message content. Run diagnostics privately with tools; report only concise findings, actions taken, and remaining blockers in plain language. If an execution artifact appears in a draft response, discard it and send a clean summary instead.
      '';
    };
  };

  profiles.hermesKanbanSync.installCollector = true;
  profiles.agentHandoff.enable = true;
  profiles.hermesCOSBridge.enable = true;

  profiles.hermesAssistant = {
    work.enable = true;
    automation = {
      enable = true;
      slackEnvFile = config.sops.secrets.hermes_slack_env_nyx_coder.path;
      slackChannel = "D0BQPKL47EH";
      briefCalendar = "Mon..Fri *-*-* 08:00:00 America/New_York";
    };
  };

  home.activation.retireLegacyHermes = lib.hm.dag.entryBefore [ "writeBoundary" ] ''
    if [ -z "''${DRY_RUN_CMD:-}" ]; then
      ${pkgs.systemd}/bin/systemctl --user disable --now \
        axis-development-watchdog-backup.timer \
        gitlab-mcp-proxy.service \
        hermes-gateway-secondary.service \
        hermes-gateway.service \
        hermes-policy-endpoint-nyx-eks.service \
        hermes-policy-endpoint-nyx-gitlab.service \
        hermes-stuck-cron-watchdog.service \
        hermes-stuck-cron-watchdog.timer \
        hermes-supervisor-cron.service \
        hermes-watchdog-cron.service \
        hermes-watchdog-cutover.service \
        2>/dev/null || true

      archive_root="$HOME/.hermes-retired/pre-mesh-20260912"
      archive_path="$archive_root/hermes-home"
      retirement_marker="$archive_root/.retired"
      ${pkgs.coreutils}/bin/install -d -m 700 "$archive_root"
      if [ ! -e "$retirement_marker" ]; then
        if [ -e "$archive_path" ]; then
          echo "Refusing unverified pre-existing Hermes archive: $archive_path" >&2
          exit 1
        fi
        if [ -e "$HOME/.hermes" ]; then
          ${pkgs.coreutils}/bin/mv -T "$HOME/.hermes" "$archive_path"
        fi
        ${pkgs.coreutils}/bin/touch "$retirement_marker"
      elif [ -e "$HOME/.hermes/profiles/nyx-gitlab" ]; then
        echo "Legacy Hermes state reappeared after retirement; refusing activation" >&2
        exit 1
      fi
    fi
  '';

  # Sync work-skills symlinks into all non-ops Hermes profiles after each HM switch.
  # Ops gets its skills from sync-skills.sh (cron, adopts new skills and pushes to work-skills).
  # Other profiles (coder, reviewer, tester, architect, assistant) must mirror the same symlinks.
  # This activation runs after writeBoundary to ensure the home dir is fully set up.
  home.activation.syncHermesWorkSkills = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -z "''${DRY_RUN_CMD:-}" ]; then
      WORK_SKILLS="$HOME/work-skills/.hermes/skills"
      if [ -d "$WORK_SKILLS" ]; then
        for profile in coder reviewer tester architect assistant; do
          for cat in devops software-development; do
            SRC_DIR="$WORK_SKILLS/$cat"
            DST_DIR="$HOME/.hermes/profiles/$profile/skills/$cat"
            [ -d "$SRC_DIR" ] || continue
            ${pkgs.coreutils}/bin/mkdir -p "$DST_DIR"
            for skill_dir in "$SRC_DIR"/*/; do
              [ -d "$skill_dir" ] || continue
              skill_name=$(${pkgs.coreutils}/bin/basename "$skill_dir")
              dst="$DST_DIR/$skill_name"
              # Only add missing symlinks; never overwrite real dirs (profile-specific skills)
              if [ ! -e "$dst" ] && [ ! -L "$dst" ]; then
                ${pkgs.coreutils}/bin/ln -s "$skill_dir" "$dst"
              fi
            done
          done
        done
      fi
    fi
  '';

  programs.starship.settings.palette = lib.mkForce "nyx";
  programs.zsh.initContent = lib.mkAfter opencodePasswordInit;
  programs.bash.initExtra = lib.mkAfter opencodePasswordInit;

  profiles.hermesProfileModel.profiles = {
    gateway-router = gatewayProfile;
    assistant = mkNamedMeshProfile "assistant" "claude-sonnet-4-6" baseSecretsCommand { };
    architect = mkNamedMeshProfile "architect" "claude-opus-5" baseSecretsCommand { };
    coder = mkNamedMeshProfile "coder" "qwen3-coder-next" coderSecretsCommand {
      "platforms.slack.enabled" = true;
      # Route vision_analyze calls to Nova Lite (multimodal, open-weights, cheap)
      # so qwen3-coder-next (text-only on Bedrock) never sees image content blocks.
      "auxiliary.vision.model" = "multimodal-long";
      "auxiliary.vision.provider" = "main";
    };
    tester = mkNamedMeshProfile "tester" "deepseek-v3.2" baseSecretsCommand { };
    reviewer = mkNamedMeshProfile "reviewer" "claude-sonnet-5" baseSecretsCommand { };
    ops = mkNamedMeshProfile "ops" "claude-sonnet-4-6" opsSecretsCommand {
      "platforms.slack.enabled" = true;
      # Allow curl to the Paperclip API (EKS NLB, apss-use1-400) so Paperclip heartbeat runs
      # can call back to Paperclip without triggering the smart-approval gate.
      "command_allowlist" = [
        "cloud metadata endpoint access (instance credentials)"
        "command parser limit or malformed executable payload"
        "curl -s.*git\\.ap\\.org"
        "curl -sS.*git\\.ap\\.org"
        "curl.*100\\.80\\.58\\.4:8642.*/v1/runs/.*/approval"
        "curl.*10\\.232\\.217\\.11:3100"
        "curl.*git\\.ap\\.org.*\\|.*python3"
        "delete in root path"
        "git reset --hard (destroys uncommitted changes)"
        "glab api.*git\\.ap\\.org"
        "script execution via -e/-c flag"
        "script execution via heredoc"
        "sudo with combined-flag privilege escalation"
        "sudo with privilege flag (stdin/askpass/shell/list)"
      ];
    };
  };
}
