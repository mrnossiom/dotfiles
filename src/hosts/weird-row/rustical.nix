{ self, ... }:
{
  flake.modules.nixos.weird_row-rustical =
    {
      config,
      lib,
      ...
    }:
    {
      config = {
        local.ports.rustical = 3019;

        sops.secrets."rustical/oidc_secret" = { };
        sops.templates."rustical.env".content = ''
          RUSTICAL_OIDC__CLIENT_SECRET=${config.sops.placeholder."rustical/oidc_secret"}
        '';

        services.rustical = {
          enable = true;

          environmentFiles = [
            config.sops.templates."rustical.env".path
          ];

          settings = {
            http.bind = "[::]:${config.local.ports.rustical.string}";

            oidc = {
              name = "Authelia";
              issuer = "https://${self.globals.domains.authelia}";
              client_id = "rustical";
              # client_secret = <defined in env>;
              claim_userid = "preferred_username";
              scopes = [
                "openid"
                "profile"
                "groups"
              ];
              require_group = "service:rustical";
              allow_sign_up = true;
            };

            frontend.allow_password_login = false;

            dav_push.enabled = true;
          };
        };

        services.caddy.virtualHosts.${self.globals.domains.cdav}.extraConfig = ''
          reverse_proxy http://localhost:${config.local.ports.rustical.string}
        '';
      };
    };
}
