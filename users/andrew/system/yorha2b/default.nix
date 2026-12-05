{
  imports = [ ../nixos-rebuild-sudo.nix ];

  users.users.andrew.extraGroups = [
    "gamemode"
    "media"
  ];

  security.sudo.extraRules = [
    {
      users = [ "andrew" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/systemctl restart recyclarr.service";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
