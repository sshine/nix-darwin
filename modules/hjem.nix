{ config, ... }:
{
  darwinSystemModules = [
    (
      { ... }:
      {
        hjem.users.${config.primaryUser}.files = {
          ".sqliterc".source = ../dotfiles/dot.sqliterc;
          ".vimrc".source = ../dotfiles/dot.vimrc;
          ".claude/hooks".source = ../claude/hooks;

          # The old Determinate installer added a line sourcing its Nix
          # profile here. nix-darwin provides Nix through the system path, so
          # the file only needs the user's own PATH entries.
          ".zshrc" = {
            clobber = true;
            text = ''
              export PATH="$HOME/.cargo/bin:$PATH"
              export PATH="$HOME/.local/bin:$PATH"
            '';
          };
        };
      }
    )
  ];
}
