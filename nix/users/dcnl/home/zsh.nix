{
  config,
  lib,
  pkgs,
  ...
}: {
  home.sessionVariables = {
    LESS = "-R -F -X -i -M";
    MANPAGER = "sh -c 'col -bx | bat -l man -p --color=always'";
    MANROFFOPT = "-c";
  };

  # Binaries installed outside Nix: rex, pkgit, uv (~/.local/bin), rustup + `cargo install`, `go install`.
  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/.cargo/bin"
    "${config.home.homeDirectory}/go/bin"
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.zsh = {
    enable = true;
    syntaxHighlighting.enable = true;
    autocd = true;

    history = {
      size = 50000;
      save = 50000;
      path = "${config.home.homeDirectory}/.local/state/zsh/history";
      share = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      extended = true;
    };

    shellAliases = {
      ls = "ls --color=auto -p"; # -p: trailing / on directories
      ll = "ls -lah";
      grep = "grep --color=auto";
      nano = "micro";
      k = "kubectl";
      ff = "fastfetch";
      ndev = "nix develop -c $SHELL";
    };

    initContent = ''
      if command -v rex >/dev/null 2>&1; then
        source <(rex completion zsh)
      fi
    '';
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$nix_shell$sudo$character";

      directory = {
        format = "[$path]($style) ";
        style = "cyan";
        truncation_length = 1;
        truncate_to_repo = false;
      };

      git_branch = {
        format = "on [$branch]($style) ";
        style = "bold cyan";
      };

      nix_shell = {
        format = "[(nix)]($style) ";
        style = "bold yellow";
      };

      character = {
        success_symbol = "[λ](bold magenta) ";
        error_symbol = "[λ](bold red) ";
      };

      sudo = {
        disabled = false;
        symbol = "# ";
        style = "bold red";
        format = "[$symbol]($style)";
      };
    };
  };
}
