{
  lib,
  config,
  ...
}:
{
  options.primaryUser = lib.mkOption {
    type = lib.types.str;
    description = ''
      The macOS account name of the user this configuration is for. It owns
      the hjem-managed files and is trusted to use the Nix daemon.
    '';
  };

  options.primaryHome = lib.mkOption {
    type = lib.types.str;
    default = "/Users/${config.primaryUser}";
    description = ''
      The home directory of the primary user's account. It defaults to
      `/Users/<primaryUser>` and can be overridden for an account with a
      non-standard home directory.
    '';
  };

  options.fullName = lib.mkOption {
    type = lib.types.str;
    description = "The primary user's full name.";
  };

  options.email = lib.mkOption {
    type = lib.types.str;
    description = "The primary user's email address.";
  };

  config = {
    primaryUser = "sshine";
    fullName = "Simon Shine";
    email = "simon@simonshine.dk";

    darwinSystemModules = [
      (
        { ... }:
        {
          system.primaryUser = config.primaryUser;

          hjem.users.${config.primaryUser} = {
            directory = config.primaryHome;
          };
        }
      )
    ];
  };
}
