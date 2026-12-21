{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
with lib;
let
  cfg = config.modules.codex;
  system = pkgs.stdenv.hostPlatform.system;
  llm-agents = inputs.llm-agents.packages.${system};
in
{
  options.modules.codex = {
    enable = mkEnableOption "Enable codex configuration";
  };

  config = mkIf cfg.enable {
    programs.codex = {
      enable = true;
      enableMcpIntegration = true;
      mutableSettings = true;

      package = llm-agents.codex;
      context = ../../common/llm-memory.md;
      skills = ../../common/skills;
    };
  };
}
