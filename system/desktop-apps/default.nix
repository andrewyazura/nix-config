{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
with lib;
let
  cfg = config.modules.desktop-apps;
in
{
  options.modules.desktop-apps = {
    enable = mkEnableOption "Enable desktop GUI applications";
  };

  config = mkIf cfg.enable {
    environment.systemPackages =
      with pkgs;
      [
        google-chrome
        proton-vpn-cli
        qbittorrent
        signal-desktop
        spotify
        telegram-desktop
      ]
      ++ (with inputs; [
        ghostty.packages.x86_64-linux.default
        sidra.packages.x86_64-linux.default
        spotifast.packages.x86_64-linux.spotifast
      ])
      ++ (with inputs.llm-agents.packages.x86_64-linux; [
        antigravity-hub
        claude-desktop
        chatgpt
      ]);
  };
}
