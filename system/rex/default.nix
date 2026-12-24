{
  lib,
  config,
  inputs,
  ...
}:
with lib;
let
  cfg = config.modules.rex;
in
{
  imports = [ inputs.rex.nixosModules.default ];

  options.modules.rex = {
    enable = mkEnableOption "Enable Rex login server with Tailscale Serve";
  };

  config = mkIf cfg.enable {
    services.rex.loginServer = {
      enable = true;
      tailscaleServe.enable = true;
      accounts.andrew.principals = [ "tailscale:andrewyazura203@gmail.com" ];
      defaults."tailscale:andrewyazura203@gmail.com" = "andrew";
    };
  };
}
