{ self, ... }:
{
  flake.modules.nixos.weird_row-lidarr = { config, ... }: {
    config = {
      local.ports.lidarr = 3024;
      local.ports.radarr = 3025;

      services.lidarr = {
        enable = true;
        group = "media";
        settings.server = {
          bind = "127.0.0.1";
          port = config.local.ports.lidarr.number;
        };
      };

      services.radarr = {
        enable = true;
        group = "media";
        settings.server = {
          port = config.local.ports.radarr.number;
        };
      };

      local.tailscale.net.binds.lidarr = {
        enable = true;
        domain = self.globals.domains.lidarr;
        port = config.local.ports.lidarr.number;
      };

      local.tailscale.net.binds.radarr = {
        enable = true;
        domain = self.globals.domains.radarr;
        port = config.local.ports.radarr.number;
      };
    };
  };
}
