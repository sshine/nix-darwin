# nix-darwin

Simon Shine's nix-darwin configuration for the personal MacBook
(`sshine-m1`). The flake uses [flake-parts](https://flake.parts) and
[import-tree](https://github.com/denful/import-tree).

```sh
just switch            # apply the system configuration (sudo)
just fmt               # format the flake
just update            # update flake inputs
```

## Layout

`flake.nix` only declares inputs and calls `mkFlake`. Every Nix file under
`modules/` is imported automatically by `import-tree`, so a new file there is
enough to add a module.

`modules/` contributes system-level nix-darwin modules to the
`darwinSystemModules` option defined in `modules/system.nix`; that option is
what `darwinConfigurations.sshine-m1` is built from. This keeps modules small
and lets them share flake inputs without threading arguments through the
configuration.

The account this configuration belongs to is the flake-parts `primaryUser`
option, set in `modules/you.nix`, with `primaryHome` derived from it and
overridable. Other modules read them from the flake-parts config instead of
hard-coding the user name or home directory.

## Nix

Nix is installed and managed by nix-darwin (`nix.enable`), not by Determinate
Nix. Nix settings, the daemon, and `/etc/nix/nix.conf` all come from this flake.

`modules/determinate-cleanup.nix` performs the one-time migration from the
previous Determinate installation: it unloads and removes the Determinate
launchd jobs and removes its `/etc/nix` files and `/usr/local/bin/determinate-nixd`
before nix-darwin's activation checks run. It is guarded so it does nothing
once the migration is done, and can be deleted after the first successful
switch.

The Nix store and profiles are preserved. The old Determinate store paths stay
referenced by `/nix/var/nix/profiles/default`; `nix-collect-garbage -d` can
reclaim them after that profile is removed.

## User files

Everything is applied by a single system activation, so there is no separate
user layer to switch. [hjem](https://github.com/feel-co/hjem) owns the files in
the home directory: `.zshrc`, `.sqliterc`, `.vimrc`, `.claude/hooks`, the
writable `.gitconfig` copy, and the Podman container configuration. User tools
such as `truck` and the rootless Podman machine agent are installed by the
system configuration as well.

Because `sudo` on this machine does not require 2FA, keeping one activation is
simpler than splitting system and user configuration across two commands.
