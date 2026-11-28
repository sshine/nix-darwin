{ config, ... }:
let
  primaryHome = config.primaryHome;
in
{
  darwinSystemModules = [
    (
      { lib, pkgs, ... }:
      let
        machine = "podman-machine-default";
        socketDir = "${primaryHome}/.local/run/podman";
        socket = "${socketDir}/podman.sock";
        dockerHost = "unix://${socket}";
        log = "${primaryHome}/Library/Logs/podman-machine.log";
        ensureMachine = pkgs.writeShellApplication {
          name = "podman-machine";
          runtimeInputs = [
            pkgs.podman
            pkgs.openssh
            pkgs.coreutils
          ];
          text = ''
            machine=${lib.escapeShellArg machine}
            socket=${lib.escapeShellArg socket}
            docker_host=${lib.escapeShellArg dockerHost}

            # launchd does not necessarily give us the same TMPDIR as an
            # interactive shell. Podman uses it to compute its API socket path.
            TMPDIR=$(/usr/bin/getconf DARWIN_USER_TEMP_DIR)
            export TMPDIR

            # Set the default for future GUI processes, not just shells.
            if [[ $(/bin/launchctl getenv DOCKER_HOST) != "$docker_host" ]]; then
              /bin/launchctl setenv DOCKER_HOST "$docker_host"
            fi

            if ! info=$(podman machine inspect --format '{{.Rootful}} {{.State}}' "$machine" 2>/dev/null); then
              echo "Initialize $machine with 'podman machine init --rootful=false $machine'." >&2
              exit 0
            fi
            read -r rootful state <<< "$info"
            if [[ $rootful != false ]]; then
              if [[ -L $socket ]]; then unlink "$socket"; fi
              echo "$machine is rootful; refusing to publish its socket." >&2
              exit 1
            fi
            case "$state" in
              running) ;;
              stopped) podman machine start --no-info "$machine" ;;
              *) exit 0 ;; # Another invocation is already changing its state.
            esac

            target=$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}' "$machine")
            if [[ ! -S $target ]]; then
              echo "Podman API socket not ready: $target" >&2
              exit 1
            fi
            if [[ -e $socket && ! -L $socket ]]; then
              echo "Refusing to replace existing file: $socket" >&2
              exit 1
            fi
            if [[ $(readlink "$socket") != "$target" ]]; then
              install -d -m 700 ${lib.escapeShellArg socketDir}
              ln -sfnT "$target" "$socket"
            fi
          '';
        };
      in
      {
        environment.systemPackages = [
          pkgs.podman
          pkgs.podman-compose
        ];

        hjem.users.${config.primaryUser}.files.".config/containers/containers.conf.d/90-compose.conf".text =
          ''
            [engine]
            compose_warning_logs = false
          '';

        # Publish the Docker-compatible endpoint to the GUI login session and
        # therefore to new shells.
        launchd.user.envVariables.DOCKER_HOST = dockerHost;

        launchd.user.agents.podman-machine = {
          serviceConfig = {
            Label = "org.sshine.podman";
            ProgramArguments = [ (lib.getExe ensureMachine) ];
            RunAtLoad = true;
            StartInterval = 60;
            # podman machine start exits after spawning the VM and forwarder.
            # Let those processes continue when this short-lived job exits.
            AbandonProcessGroup = true;
            StandardOutPath = log;
            StandardErrorPath = log;
          };
        };
      }
    )
  ];
}
