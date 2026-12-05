{ self, ... }:
{
  flake.modules.nixos.weird_row-lidarr = { config, ... }: {
    config = {
      local.ports.lidarr = 3024;

      services.lidarr = {
        enable = true;
        group = "media";
        settings.server = {
          bind = "127.0.0.1";
          port = config.local.ports.lidarr.number;
        };
      };

      local.tailscale.net.binds.lidarr = {
        enable = true;
        domain = self.globals.domains.lidarr;
        port = config.local.ports.lidarr.number;
      };
    };
  };
}
