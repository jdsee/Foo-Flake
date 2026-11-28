{ pkgs, lib, ... }: {
  imports = [
    ./atuin.nix
    ./claude-code
    ./git
    ./gpg.nix
    ./herdr.nix
    ./mux
    ./nushell.nix
    ./opencode.nix
    ./pi.nix
    ./tinker
    ./tmux
    ./vim.nix
    ./zsh
  ];

  programs = {
    eza.enable = true;
    lazygit.enable = false;

    bat = {
      enable = true;
      config.theme = "base16";
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    yazi = {
      enable = false;
      enableZshIntegration = true;
      settings = {
        showHidden = true;
      };
    };
  };

  home = {
    sessionVariables = {
      EDITOR = "nvim";
      PATH = "$PATH:$HOME/bin:$HOME/.local/bin:$HOME/.config/rofi/scripts:$HOME/.cargo/bin";
      GPG_TTY = "$(tty)";
      SSH_AUTH_SOCK = "$(gpgconf --list-dirs agent-ssh-socket)";
      MANPAGER = "nvim +Man!";
      DIRENV_LOG_FORMAT = ""; # Silence direnv's loading/unloading lines (they spam during tab-completion)
    };

    packages = with pkgs; [
      file
      lsof
      inetutils

      fd # Better find
      httpie # Better curl
      hyperfine # Micro benchmark
      wget # File download
      jq # JSON pretty printer and manipulator
      yq-go # jq for yaml
      ncdu # TUI disk usage
      ripgrep # Better grep
      ripgrep-all # Better grep for everything
      colordiff # Colored diff
      restic # Backup tool
      bottom # Monitoring like htop
      lazydocker # Docker TUI
      openconnect # VPN
      pdftk # PDF utils
      tldr # Abbreviated man pages
      dust # More intuitive alternative to du
      rlwrap # Add history and easier navigation in line-reading programs
      nh # TODO: needed? -> Reimplementation of common nix-commands
      just # command runner
      git-crypt
      timr-tui

      # compression
      p7zip
      unzip
      zip
    ] ++ lib.optionals stdenv.hostPlatform.isLinux [
      steam-run # Emulate FHS file system
      libimobiledevice
      ifuse
    ];
  };
}
