{ ... }: {
  hjem.users.sshine = {
    directory = "/Users/sshine";
    files = {
      ".sqliterc".source = ./dotfiles/dot.sqliterc;
      ".claude/hooks".source = ./claude/hooks;
    };
  };
}
