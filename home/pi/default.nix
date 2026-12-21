{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
with lib;
let
  cfg = config.modules.pi;
  system = pkgs.stdenv.hostPlatform.system;
  llm-agents = inputs.llm-agents.packages.${system};
in
{
  options.modules.pi = {
    enable = mkEnableOption "Enable pi configuration";
  };

  config = mkIf cfg.enable {
    home.file.".pi/agent/skills" = {
      source = ../../common/skills;
      recursive = true;
    };

    programs.pi-coding-agent = {
      enable = true;

      package = llm-agents.pi;
      context = ../../common/llm-memory.md;
    };
  };
}
