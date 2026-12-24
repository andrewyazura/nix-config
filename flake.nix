{
  description = "nix configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    anki-mcp = {
      url = "github:ankimcp/anki-mcp-server-addon";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland = {
      url = "github:hyprwm/Hyprland";
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sidra = {
      url = "github:wimpysworld/sidra/6dca7c5ed711754f7aac2dd8d3dfe84021eb61e6";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    terranix = {
      url = "github:terranix/terranix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    attic.url = "github:zhaofengli/attic/7a19204df10d606c5070e6bb72615c3461900c05";
    beast-music-app.url = "git+ssh://git@github.com/yaroslavpashynskyi/BeastMusic.git";
    bingo-app.url = "git+ssh://git@github.com/andrewyazura/bingo.git";
    birthday-api-app.url = "github:orehzzz/birthday-api";
    birthday-bot-app.url = "github:orehzzz/birthday-telegram-bot";
    ghostty.url = "github:ghostty-org/ghostty";
    llm-agents.url = "github:numtide/llm-agents.nix";
    nix-minecraft.url = "github:Infinidoge/nix-minecraft";
    private-config.url = "git+ssh://git@github.com/andrewyazura/private-nix-config.git";
    stresses-bot-app.url = "git+ssh://git@github.com/yaroslavpashynskyi/stresses-bot-nix.git";
    vpn-confinement.url = "github:Maroka-chan/VPN-Confinement";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nix-darwin,
      deploy-rs,
      terranix,
      ...
    }:
    let
      mkHost =
        {
          hostname,
          system ? "x86_64-linux",
          specialArgs ? { },
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit inputs hostname;
          }
          // specialArgs;
          modules = [
            ./system
            ./hosts/${hostname}

            inputs.home-manager.nixosModules.home-manager
            inputs.sops-nix.nixosModules.sops
          ];
        };

      mkDarwinHost =
        {
          hostname,
          system ? "aarch64-darwin",
          specialArgs ? { },
        }:
        nix-darwin.lib.darwinSystem {
          inherit system;
          specialArgs = {
            inherit inputs hostname;
          }
          // specialArgs;
          modules = [
            ./hosts/${hostname}

            inputs.home-manager.darwinModules.home-manager
            inputs.sops-nix.darwinModules.sops
          ];
        };

      tofuAppFor =
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          tofu = pkgs.opentofu.withPlugins (p: [
            p.tailscale_tailscale
          ]);
          terraformConfiguration = terranix.lib.terranixConfiguration {
            inherit system;
            modules = [ ./infra ];
          };
          script = pkgs.writeShellApplication {
            name = "tofu";
            runtimeInputs = [
              pkgs.coreutils
              pkgs.git
              tofu
            ];
            text = ''
              root=$(git rev-parse --show-toplevel)
              dir="$root/infra"
              tofu_env="''${TOFU_ENV:-''${XDG_CONFIG_HOME:-$HOME/.config}/sops-nix/secrets/tofu-env}"
              if [ -r "$tofu_env" ]; then
                set -a
                # shellcheck disable=SC1090
                source "$tofu_env"
                set +a
              fi
              install -m 644 ${terraformConfiguration} "$dir/config.tf.json"
              marker="$dir/.terraform/.nix-tofu-path"
              if [ "''${1:-}" = "init" ]; then
                rm -f "$dir/.terraform.lock.hcl"
                tofu -chdir="$dir" "$@"
                printf '%s\n' "${tofu}" > "$marker"
                exit 0
              fi
              if [ ! -d "$dir/.terraform" ] || [ "$(cat "$marker" 2>/dev/null || true)" != "${tofu}" ]; then
                rm -f "$dir/.terraform.lock.hcl"
                tofu -chdir="$dir" init -input=false
                printf '%s\n' "${tofu}" > "$marker"
              fi
              exec tofu -chdir="$dir" "$@"
            '';
          };
        in
        {
          type = "app";
          program = "${script}/bin/tofu";
        };
    in
    {
      nixosConfigurations = {
        yorha2b = mkHost { hostname = "yorha2b"; };
        yorha9s = mkHost { hostname = "yorha9s"; };

        bunker = mkHost { hostname = "bunker"; };
      };

      darwinConfigurations = {
        yorhaA2 = mkDarwinHost { hostname = "yorhaA2"; };
      };

      deploy.nodes.bunker = {
        hostname = "bunker";

        profiles.system = {
          user = "root";
          path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.bunker;
        };
      };

      formatter = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ] (
        system: nixpkgs.legacyPackages.${system}.nixfmt-tree
      );

      apps = {
        x86_64-linux = {
          deploy-rs = {
            type = "app";
            program = "${nixpkgs.legacyPackages.x86_64-linux.deploy-rs}/bin/deploy";
          };
          tofu = tofuAppFor "x86_64-linux";
        };
        aarch64-darwin = {
          tofu = tofuAppFor "aarch64-darwin";
        };
      };

      checks = {
        x86_64-linux = {
          yorha2b = self.nixosConfigurations.yorha2b.config.system.build.toplevel;
          yorha9s = self.nixosConfigurations.yorha9s.config.system.build.toplevel;
          bunker = self.nixosConfigurations.bunker.config.system.build.toplevel;
        };

        aarch64-darwin = {
          yorhaA2 = self.darwinConfigurations.yorhaA2.config.system.build.toplevel;
        };
      };
    };
}
