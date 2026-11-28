{ inputs, ... }:
let
  packages =
    pkgs: system: with pkgs; [
      # Basic command-line utilities
      bashInteractive
      coreutils
      findutils
      gitFull
      gnugrep
      less
      nano
      openssl
      rsync

      # Shell and terminal tooling
      atuin
      bat
      bottom
      eza
      fd
      fzf
      htop
      jq
      ripgrep
      tree
      zoxide

      # Development
      bun
      cmake
      github-cli
      gnumake
      just
      lefthook
      nixfmt
      nixpkgs-fmt
      nodejs_26
      pkg-config
      poetry
      python3
      shellcheck
      sqlite
      uv

      # Networking and diagnostics
      aria2
      curl
      dnsutils
      doggo
      ipcalc
      ldns
      minicom
      mtr
      nmap
      openssh
      socat
      wget

      # Archives and file utilities
      file
      gnupg
      gnused
      gnutar
      p7zip
      unzip
      which
      xz
      zip
      zstd

      # Miscellaneous
      age
      claude-code
      cloc
      ffmpeg
      hcloud-upload-image
      nix-index
      opencode
      screen
      sops
      typst
      yt-dlp

      # Personal tools
      inputs.walltime-rs.packages.${system}.default
      inputs.hashpinner.packages.${system}.default
      inputs.skillmgr.packages.${system}.default
    ];
in
{
  darwinSystemModules = [
    (
      { pkgs, ... }:
      let
        system = pkgs.stdenv.hostPlatform.system;
      in
      {
        environment.systemPackages = packages pkgs system;
      }
    )
  ];
}
