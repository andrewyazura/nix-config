{ config, lib, ... }:
{
  modules = {
    profiles = {
      ai-tools.enable = true;
      desktop.enable = true;
      development.enable = true;
    };

    ghostty.fontSize = 11;
    ideavim.enable = true;
    tmux.showBattery = true;
  };
  home.stateVersion = "25.05";

  launchd.agents.sops-nix.config.EnvironmentVariables.PATH =
    lib.mkForce "/usr/bin:/bin:/usr/sbin:/sbin";

  sops = {
    age.sshKeyPaths = [ "/Users/andrew/.ssh/id_ed25519_yorhaA2_nixconfig_3011" ];

    secrets = {
      ssh-config = {
        sopsFile = ../../../../secrets/ssh-config;
        format = "binary";
      };
      tofu-env = {
        sopsFile = ../../../../secrets/tofu-env;
        format = "binary";
      };
    };
  };

  home.sessionVariables.TOFU_ENV = config.sops.secrets.tofu-env.path;

  programs = {
    ssh = {
      includes = [ config.sops.secrets.ssh-config.path ];
      settings = {
        "bunker" = {
          identityFile = "~/.ssh/id_ed25519_yorhaA2_bunker_1701";
        };
        "github.com" = {
          identityFile = "~/.ssh/id_ed25519_yorhaA2_github_3011";
        };
      };
    };

    zsh = {
      shellAliases = {
        copy = "pbcopy";
        paste = "pbpaste";
        ls = "ls --color=auto";
      };
      initContent = ''
        export LANGUAGE=en_US.UTF-8

        eval "$(/opt/homebrew/bin/brew shellenv)"
      '';
    };
  };
}
