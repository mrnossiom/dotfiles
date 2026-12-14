{ self, ... }:
{
  flake.modules.nixos.weird_row-lidarr = { config, pkgs, ... }: {
    config = {
      local.ports.lidarr = 3024;
      local.ports.radarr = 3025;
      local.ports.prowlarr = 3023;
      local.ports.transmission = 3028;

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

      services.prowlarr = {
        enable = true;
        settings.server = {
          port = config.local.ports.prowlarr.number;
        };
      };

      services.transmission = {
        enable = true;
        package = pkgs.transmission_4;
        group = "media";
        openPeerPorts = true;
        # webHome = pkgs.flood-for-transmission;

        settings = {
          rpc-port = config.local.ports.transmission.number;

          rpc-whitelist-enabled = true;
          rpc-whitelist = "127.0.0.*,192.168.*.*";
          rpc-host-whitelist-enabled = true;
          rpc-host-whitelist = "*.wiro.world,localhost";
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

      local.tailscale.net.binds.prowlarr = {
        enable = true;
        domain = self.globals.domains.prowlarr;
        port = config.local.ports.prowlarr.number;
      };

      local.tailscale.net.binds.transmission = {
        enable = true;
        domain = self.globals.domains.transmission;
        port = config.local.ports.transmission.number;
      };
    };
  };
}
