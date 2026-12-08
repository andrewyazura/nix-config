{ lib, ... }:
with lib;
{
  options.remoteControl = mkOption {
    type = types.attrsOf types.str;
    default = { };
  };

  options.remoteControlChrome = mkOption {
    type = types.bool;
    default = true;
  };
}
