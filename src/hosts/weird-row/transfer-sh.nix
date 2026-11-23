{ self, ... }:
{
  flake.modules.nixos.weird_row-transfer-sh = { config, ... }: {
    config = {
      local.ports.transfer-sh = 3024;

      sops.secrets."storage_boxes/transfer" = { };
      sops.templates."storage_box_transfer.creds".content = ''
        username=u701292-sub5
        password=${config.sops.placeholder."storage_boxes/transfer"}
      '';

      services.hetzner.storageBoxes.transfer-sh = {
        enable = true;
        username = "u701292-sub5";
        credentialsFile = config.sops.templates."storage_box_transfer.creds".path;
        owner = "transfer-sh";
      };

      services.transfer-sh = {
        enable = true;
        settings = {
          LISTENER = ":${config.local.ports.transfer-sh.string}";

          BASEDIR = config.services.hetzner.storageBoxes.transfer-sh.mountPoint;
        };
      };

      services.caddy.virtualHosts.${self.globals.domains.transfer}.extraConfig = ''
        reverse_proxy http://localhost:${config.local.ports.transfer-sh.string}
      '';
    };
  };
}
