{
  lib,
  pkgs,
  ...
}: {
  programs.zsh = {
    enable = true;
    plugins = [
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
      {
        name = "zsh-vi-mode";
        src = pkgs.zsh-vi-mode;
        file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
      }
    ];
    initContent = ''
      zstyle ':completion:*' completer _expand _complete _ignored
      zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'm:{[:lower:]}={[:upper:]}'
      zstyle ":completion:*:commands" rehash 1
      [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
      alias ls='eza --icons'
      export EDITOR=nvim
    '';
  };
  programs = {
    nushell = {
      enable = true;
      loadSessionVariables = false;
      extraConfig = ''
        $env.config.edit_mode = 'vi'
        $env.config.show_banner = false
        $env.config.completions.case_sensitive = false
        $env.config.completions.quick = true
        $env.config.completions.partial = true
        $env.config.completions.algorithm = "fuzzy"
      '';
      shellAliases = {
        vi = "nvim";
        vim = "nvim";
        nano = "nvim";
      };
    };
    carapace.environment.CARAPACE_BRIDGES = "zsh,fish,bash,inshellisense";
    carapace.enable = true;
    carapace.enableNushellIntegration = true;

    starship = {
      enable = true;
      settings = {
        aws.style = "bold #ffb86c";
        cmd_duration.style = "bold #f1fa8c";
        directory = {
          style = "bold #50fa7b";
          truncation_length = 0;
          truncate_to_repo = false;
        };
        hostname.style = "bold #ff5555";
        git_branch.style = "bold #ff79c6";
        git_status.style = "bold #ff5555";
        username = {
          format = "[$user]($style) on ";
          style_user = "bold #bd93f9";
        };
        character = {
          success_symbol = "[ ](bold #f8f8f2)";
          error_symbol = "[ ](bold #ff5555)";
        };
      };
    };

    zoxide = {
      enable = true;
      enableNushellIntegration = true;
    };

    direnv = {
      enable = true;
      enableNushellIntegration = true;
      nix-direnv = {
        enable = true;
      };
    };
  };
}
