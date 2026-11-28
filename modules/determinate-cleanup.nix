{ lib, ... }:
{
  darwinSystemModules = [
    (
      { ... }:
      {
        # One-time migration from Determinate Nix to the Nix installation that
        # nix-darwin manages. It runs before the activation checks, which would
        # otherwise refuse to overwrite the Determinate /etc/nix files and would
        # find no room for nix-darwin's daemon on the shared daemon socket.
        #
        # The guard makes this a no-op once the Determinate leftovers are gone,
        # so the module can be deleted after the first successful switch.
        system.activationScripts.preActivation.text = lib.mkBefore ''
          if [ -e /Library/LaunchDaemons/systems.determinate.nix-daemon.plist ] \
            || [ -e /usr/local/bin/determinate-nixd ] \
            || /usr/bin/grep -q 'DETERMINATE NIX CONFIG' /etc/nix/nix.conf 2>/dev/null; then
            echo "migrating away from Determinate Nix..." >&2

            for label in \
              systems.determinate.nix-daemon \
              systems.determinate.nix-store \
              systems.determinate.nix-installer.nix-hook
            do
              /bin/launchctl bootout "system/$label" >/dev/null 2>&1 || true
              /bin/rm -f "/Library/LaunchDaemons/$label.plist"
            done

            /bin/rm -f \
              /var/run/nix-daemon.socket \
              /var/run/determinate-nixd.socket \
              /etc/nix/nix.conf \
              /etc/nix/nix.custom.conf \
              /etc/nix/macos-keychain.crt \
              /usr/local/bin/determinate-nixd \
              /nix/nix-installer
            /bin/rm -rf /nix/var/determinate
          fi
        '';
      }
    )
  ];
}
