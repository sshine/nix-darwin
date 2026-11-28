{ config, ... }:
{
  darwinSystemModules = [
    (
      { lib, pkgs, ... }:
      let
        # Reference the gh derivation from the flake rather than copying the
        # store path, so upgrades re-seed the file with the gh version this
        # configuration was built with.
        gh = lib.getExe pkgs.gh;
      in
      {
        # Git rewrites ~/.gitconfig when it stores credentials or when
        # `git config --global` runs, so deploy a real, writable copy instead
        # of a store symlink. The store stays the source of truth and changes
        # are re-seeded on the next switch.
        hjem.users.${config.primaryUser}.files.".gitconfig" = {
          type = "copy";
          clobber = true;
          permissions = "600";
          text = ''
            [user]
            	email = ${config.email}
            	name = ${config.fullName}
            [init]
            	defaultBranch = main
            [push]
            	autoSetupRemote = true
            [credential "https://github.com"]
            	helper =
            	helper = !${gh} auth git-credential
            [credential "https://gist.github.com"]
            	helper =
            	helper = !${gh} auth git-credential
          '';
        };
      }
    )
  ];
}
