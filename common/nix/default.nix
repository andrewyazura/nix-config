{ lib, ... }:
{
  imports = [ ../binary-cache ];

  modules.binary-cache.enable = lib.mkDefault true;

  nixpkgs.config.allowUnfree = true;

  programs.zsh.enable = true;

  nix = {
    gc = {
      automatic = true;
      options = "--delete-older-than 7d";
    };

    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];

      substituters = [
        "https://cache.nixos.org?priority=40"
        "https://nix-community.cachix.org?priority=50"
        "https://ghostty.cachix.org?priority=60"
        "https://staging.attic.rs/attic-ci?priority=55"
        "https://cache.numtide.com?priority=70"
      ];

      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
        "attic-ci:U5Sey4mUxwBXM3iFapmP0/ogODXywKLRNgRPQpEXxbo="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];

      connect-timeout = 5;
      fallback = true;
      http2 = true;
      warn-dirty = false;
    };
  };
}
