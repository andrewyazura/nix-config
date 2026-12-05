{ config, ... }:
let
  nixEnv = "^/nix/store/[0-9a-z]{32}-nix-[^/]+/bin/nix-env$";
  system = "/nix/store/[0-9a-z]{32}-nixos-system-${config.system.name}-[^ /]+";
in
{
  security.sudo.extraRules = [
    {
      users = [ "andrew" ];
      commands = [
        {
          command = "${nixEnv} ^-p /nix/var/nix/profiles/system --set ${system}$";
          options = [ "NOPASSWD" ];
        }
        {
          command = "${nixEnv} ^--rollback -p /nix/var/nix/profiles/system$";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/env ^-i PATH\\=[^ ]*( LOCALE_ARCHIVE\\=[^ ]*)?( NIXOS_NO_CHECK\\=[^ ]*)? NIXOS_INSTALL_BOOTLOADER\\=[01] systemd-run -E LOCALE_ARCHIVE -E NIXOS_INSTALL_BOOTLOADER -E NIXOS_NO_CHECK --collect --no-ask-password --quiet --service-type\\=exec --unit\\=nixos-rebuild-switch-to-configuration( --wait --verbose --output\\=cat| --pipe) ${system}/bin/switch-to-configuration (switch|boot|test|dry-activate)$";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
