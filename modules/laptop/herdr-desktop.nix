{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.laptop.herdr-desktop;
in
{
  options.laptop.herdr-desktop = {
    enable = lib.mkEnableOption "Herdr desktop app";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.herdr-desktop ];
  };
}
