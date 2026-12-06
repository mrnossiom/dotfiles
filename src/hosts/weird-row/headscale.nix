{ self, ... }:
{
  flake.modules.nixos.weird_row-headscale =
    {
      config,
      pkgs,
      ...
    }:
    let
      json-format = pkgs.formats.json { };
    in
    {
      config = {
        local.ports.headscale = 3006;
        local.ports.headscale-metrics = 9003;
        local.ports.headscale-derp = {
          number = 3478;
          public = true;
          tcp = false;
          udp = true;
        };

        sops.secrets."headscale/oidc_secret" = {
          owner = config.services.headscale.user;
        };

        services.headscale = {
          enable = true;

          port = config.local.ports.headscale.number;
          settings = {
            server_url = "https://${self.globals.domains.headscale}";
            metrics_listen_addr = "127.0.0.1:${config.local.ports.headscale-metrics.string}";

            policy.path = json-format.generate "policy.json" {
              tagOwners = {
                "tag:exit-node" = [ ];
              };
              autoApprovers = {
                exitNode = [ "tag:exit-node" ];
              };
              acls = [
                {
                  action = "accept";
                  src = [ "autogroup:member" ];
                  dst = [ "autogroup:self:*" ];
                }
              ];
              ssh = [
                {
                  action = "accept";
                  src = [ "autogroup:member" ];
                  dst = [ "autogroup:self" ];
                  # Adding root here is privilege escalation as a feature :)
                  users = [ "autogroup:nonroot" ];
                }
              ];
            };

            # disable TLS
            tls_cert_path = null;
            tls_key_path = null;

            dns = {
              magic_dns = true;
              base_domain = "net.wiro.world";

              # I would rather not mess with the clients's own DNS config but
              # overring is needed on some platforms (e.g. iOS) for proper
              # resolution of magic DNS.
              nameservers.global = [
                # hard.dnsforge.de
                "49.12.222.213"
                "88.198.122.154"
                "2a01:4f8:c17:2c61::213"
                "2a01:4f8:c013:5ec0::154"
              ];
              override_local_dns = true;
            };

            oidc = {
              only_start_if_oidc_is_available = true;
              issuer = "https://auth.wiro.world";
              client_id = "headscale";
              client_secret_path = config.sops.secrets."headscale/oidc_secret".path;
              scope = [
                "openid"
                "profile"
                "email"
                "groups"
              ];
              pkce.enabled = true;
              allowed_groups = [ "service:headscale" ];
            };

            derp.server = {
              enable = true;
              stun_listen_addr = "0.0.0.0:${config.local.ports.headscale-derp.string}";
            };
          };
        };

        # headscale only starts if oidc is available
        systemd.services.headscale.after = [ "authelia-main.service" ];

        services.prometheus.scrapeConfigs = [
          {
            job_name = "headscale";
            static_configs = [ { targets = [ "localhost:${config.local.ports.headscale-metrics.string}" ]; } ];
          }
        ];

        services.caddy.virtualHosts.${self.globals.domains.headscale}.extraConfig = ''
          reverse_proxy http://localhost:${config.local.ports.headscale.string}
        '';
      };
    };
}
