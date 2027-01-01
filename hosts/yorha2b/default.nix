{ inputs, pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./restic-copy.nix
    ../../users/andrew/system
    ../../users/andrew/system/yorha2b

    inputs.private-config.nixosModules.default
  ];

  modules = {
    profiles = {
      desktop.enable = true;
      development.enable = true;
      gaming.enable = true;
    };

    attic-push = {
      enable = true;
      packages = [ inputs.ghostty.packages.x86_64-linux.default ];
    };

    gnome.enable = false;
    hyprland.enable = true;
    logitech-g920.enable = true;

    media-server = {
      enable = true;
      dataDir = "/disk_alpha";
    };

    oo7.enable = true;
    rex.enable = true;
    sunshine.enable = true;
    tailscale.enable = true;
    uxplay.enable = true;

    wivrn.enable = true;
    wooting.enable = true;
  };

  home-manager.users.andrew = {
    imports = [
      ../../home
      ../../users/andrew/home
      ../../users/andrew/home/yorha2b

      inputs.private-config.homeManagerModules.default
    ];

    modules = {
      gnome.enable = false;
      mako.enable = true;
      quickshell = {
        enable = true;
        networkInterface = "wlp4s0";
        wallpaper = "candle-circle-bonfire";
      };

      hyprland = {
        enable = true;
        output = [
          {
            output = "DP-1";
            mode = "2560x1440@500";
            position = "3840x360";
            bitdepth = 8;
            workspace = "10";
          }
          {
            output = "DP-2";
            mode = "3840x2160@144";
            position = "0x0";
            bitdepth = 8;
            workspace = "1";
            orientation = "right";
          }
          {
            output = "HEADLESS-1";
            mode = "preferred";
            position = "auto";
          }
        ];
      };
    };
  };

  sops = {
    age.sshKeyPaths = [ "/home/andrew/.ssh/id_ed25519_yorha2b_nixconfig_1510" ];
    secrets.netrc = {
      sopsFile = ../../secrets/netrc-yorha2b;
      format = "binary";
    };
  };

  boot = {
    kernelPatches = [
      {
        name = "amdgpu-ignore-ctx-privileges";
        patch = pkgs.fetchpatch {
          name = "cap_sys_nice_begone.patch";
          url = "https://github.com/Frogging-Family/community-patches/raw/master/linux61-tkg/cap_sys_nice_begone.mypatch";
          hash = "sha256-Y3a0+x2xvHsfLax/uwycdJf3xLxvVfkfDVqjkxNaYEo=";
        };
      }
    ];

    kernelParams = [ "zfs.zfs_arc_max=8589934592" ];

    kernel.sysctl = {
      "vm.swappiness" = 10;
      "kernel.split_lock_mitigate" = 0;
    };

    supportedFilesystems = [ "zfs" ];
    zfs = {
      forceImportRoot = false;
      extraPools = [
        "disk_alpha"
      ];
    };

    loader = {
      grub = {
        enable = true;
        device = "nodev";
        efiSupport = true;
        configurationLimit = 10;
        gfxmodeEfi = "2560x1440";
      };

      efi.canTouchEfiVariables = true;
    };
  };

  networking.hostId = "a0489983";
  powerManagement.cpuFreqGovernor = "performance";

  services = {
    zfs.autoScrub.enable = true;
    jellyfin.hardwareAcceleration.device = "/dev/dri/by-path/pci-0000:11:00.0-render";
  };

  systemd.services.jellyfin = {
    environment.ROCR_VISIBLE_DEVICES = "1";
    serviceConfig.DeviceAllow = [
      "/dev/kfd rw"
      "/dev/dri/by-path/pci-0000:03:00.0-render rw"
    ];
  };

  programs.gamemode.settings.gpu = {
    apply_gpu_optimisations = "accept-responsibility";
    gpu_device = 1;
    amd_performance_level = "high";
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.amdgpu.opencl.enable = true;

  time.timeZone = "Europe/Warsaw";

  system.extraDependencies = [ inputs.private-config ];

  system.stateVersion = "24.11";
}
