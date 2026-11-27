{ self, ... }:
{
  flake.modules.nixos.weird_row-authelia = { config, ... }: {
    config = {
      local.ports.authelia = 3008;
      local.ports.authelia-metrics = 9004;

      sops.secrets."authelia/jwt_secret" = {
        restartUnits = [ "authelia-main.service" ];
        owner = config.services.authelia.instances.main.user;
      };
      sops.secrets."authelia/issuer_private_key" = {
        restartUnits = [ "authelia-main.service" ];
        owner = config.services.authelia.instances.main.user;
      };
      sops.secrets."authelia/storage_key" = {
        restartUnits = [ "authelia-main.service" ];
        owner = config.services.authelia.instances.main.user;
      };
      sops.secrets."authelia/ldap_password" = {
        restartUnits = [ "authelia-main.service" ];
        owner = config.services.authelia.instances.main.user;
      };
      sops.secrets."authelia/smtp_password" = {
        restartUnits = [ "authelia-main.service" ];
        owner = config.services.authelia.instances.main.user;
      };

      services.authelia.instances.main = {
        enable = true;

        secrets = {
          jwtSecretFile = config.sops.secrets."authelia/jwt_secret".path;
          oidcIssuerPrivateKeyFile = config.sops.secrets."authelia/issuer_private_key".path;
          storageEncryptionKeyFile = config.sops.secrets."authelia/storage_key".path;
        };
        environmentVariables = {
          AUTHELIA_AUTHENTICATION_BACKEND_LDAP_PASSWORD_FILE =
            config.sops.secrets."authelia/ldap_password".path;
          AUTHELIA_NOTIFIER_SMTP_PASSWORD_FILE = config.sops.secrets."authelia/smtp_password".path;
        };
        settings = {
          server.address = "localhost:${config.local.ports.authelia.string}";
          storage.local.path = "/var/lib/authelia-main/db.sqlite3";
          telemetry.metrics = {
            enabled = true;
            address = "tcp://:${config.local.ports.authelia-metrics.string}/metrics";
          };

          session = {
            cookies = [
              {
                domain = self.globals.domains.wiro-world;
                authelia_url = "https://${self.globals.domains.authelia}";
                default_redirection_url = "https://${self.globals.domains.website}";
              }
            ];
          };

          authentication_backend.ldap = {
            implementation = "lldap";
            address = "ldap://localhost:${config.local.ports.lldap-ldap.string}";
            base_dn = "dc=wiro,dc=world";

            user = "uid=authelia,ou=people,dc=wiro,dc=world";
            # Set in `AUTHELIA_AUTHENTICATION_BACKEND_LDAP_PASSWORD_FILE`.
            # password = "";

            attributes.extra.sshpublickey = {
              name = "ssh_public_key";
              multi_valued = true;
              value_type = "string";
            };
          };

          access_control = {
            default_policy = "deny";
            # Rules are sequential and do not apply to OIDC
            # these are used for e.g. caddy's `forward_auth`
            rules = [
              {
                domain = self.globals.domains.website;
                policy = "one_factor";
              }
              {
                domain = self.globals.domains.static;
                resources = [
                  "^/protected/.*$"
                ];
                subject = [
                  "group:static:protected"
                ];
                policy = "one_factor";
              }
            ];
          };

          identity_providers.oidc = {
            enforce_pkce = "always";

            authorization_policies =
              let
                mkStrictPolicy = policy: subject: {
                  default_policy = "deny";
                  rules = [ { inherit policy subject; } ];
                };
              in
              {
                headscale = mkStrictPolicy "two_factor" [ "group:service:headscale" ];
                tailscale = mkStrictPolicy "two_factor" [ "group:service:headscale" ];
                grafana = mkStrictPolicy "two_factor" [ "group:service:grafana" ];
                miniflux = mkStrictPolicy "two_factor" [ "group:service:miniflux" ];
                rustical = mkStrictPolicy "two_factor" [ "group:service:rustical" ];
                vaultwarden = mkStrictPolicy "two_factor" [ "group:service:vaultwarden" ];
                hedgedoc = mkStrictPolicy "two_factor" [ "group:service:hedgedoc" ];
                forgejo = mkStrictPolicy "two_factor" [ "group:service:forgejo" ];
              };

            claims_policies = {
              headscale.id_token = [
                "email"
                "name"
                "preferred_username"
                "picture"
                "groups"
              ];
              grafana.id_token = [
                "email"
                "name"
                "groups"
                "preferred_username"
              ];
              forgejo = {
                custom_claims.ssh_public_key = { };
              };
            };

            scopes = {
              ssh_keys.claims = [ "ssh_public_key" ];
            };

            clients = [
              {
                client_name = "Headscale";
                client_id = "headscale";
                client_secret = "$pbkdf2-sha256$310000$XY680D9gkSoWhD0UtYHNFg$ptWB3exOYCga6uq1N.oimuV3ILjK3F8lBWBpsBpibos";
                redirect_uris = [ "https://${self.globals.domains.headscale}/oidc/callback" ];
                authorization_policy = "headscale";
                claims_policy = "headscale";
                consent_mode = "implicit";
              }
              {
                client_name = "Tailscale";
                client_id = "tailscale";
                client_secret = "$pbkdf2-sha256$310000$PcUaup9aWKI9ZLeCF6.avw$FpsTxkDaxcoQlBi8aIacegXpjEDiCI6nXcaHyZ2Sxyc";
                redirect_uris = [ "https://login.tailscale.com/a/oauth_response" ];
                authorization_policy = "tailscale";
                consent_mode = "implicit";
              }
              {
                client_name = "Grafana Console";
                client_id = "grafana";
                client_secret = "$pbkdf2-sha256$310000$lw2us3UEMS4l7LzQS.mweg$YqOZjm.4/C2WJFT1Kr.x/SXbppp0KPyRd32/SMnWZyY";
                redirect_uris = [ "https://${self.globals.domains.grafana}/login/generic_oauth" ];
                authorization_policy = "grafana";
                claims_policy = "grafana";
                consent_mode = "implicit";
              }
              {
                client_name = "Miniflux";
                client_id = "miniflux";
                client_secret = "$pbkdf2-sha256$310000$uPqbWfCOBXDY6nV1vsx3uA$HOWG2hL.c/bs9Dwaee3b9DxjH7KFO.SaZMbasXV9Vdw";
                redirect_uris = [ "https://${self.globals.domains.miniflux}/oauth2/oidc/callback" ];
                authorization_policy = "miniflux";
                consent_mode = "implicit";
              }
              {
                client_name = "Rustical";
                client_id = "rustical";
                client_secret = "$pbkdf2-sha256$310000$XKUQi7I8bMJzyFYhLojL7A$2XPHX1bbRoeiuDn1B5BYYUMsVCUO5hC1VtgnLRtZuJk";
                redirect_uris = [ "https://${self.globals.domains.cdav}/frontend/login/oidc/callback" ];
                authorization_policy = "rustical";
                consent_mode = "implicit";
              }
              {
                client_name = "Vaultwarden";
                client_id = "vaultwarden";
                client_secret = "$pbkdf2-sha256$310000$IBOav1QzUHR6cB/bZdP89A$gwq2hsvAEAAR2Ry0/iaZyCfUh8Nkox5TXBDTTn539Bc";
                redirect_uris = [ "https://${self.globals.domains.vaultwarden}/identity/connect/oidc-signin" ];
                authorization_policy = "vaultwarden";
                consent_mode = "implicit";
              }
              {
                client_name = "Hedgedoc";
                client_id = "hedgedoc";
                client_secret = "$pbkdf2-sha256$310000$rN2opyCE0Lp3L2xO26sLMg$Z3Wf3KKODpb7l6FNhAfInyxn49nSXHfXhfxJH31EStc";
                redirect_uris = [ "https://${self.globals.domains.hedgedoc}/auth/oauth2/callback" ];
                authorization_policy = "hedgedoc";
                consent_mode = "implicit";

                token_endpoint_auth_method = "client_secret_post";
              }
              {
                client_name = "Forgejo";
                client_id = "forgejo";
                client_secret = "$pbkdf2-sha256$310000$buACq0dcRpZLPooqMCCycw$i2CKivOZyK/skiPeL.9/ZbbBnlM6jzEzwkz4.1pgt2E";
                redirect_uris = [ "https://${self.globals.domains.git}/user/oauth2/Authelia/callback" ];
                authorization_policy = "forgejo";
                claims_policy = "forgejo";
                scopes = [
                  "openid"
                  "email"
                  "profile"
                  "groups"
                  "ssh_keys"
                ];
                consent_mode = "implicit";
              }
            ];
          };

          notifier.smtp = {
            address = "smtp://smtp.resend.com:2587";
            username = "resend";
            # Set in `AUTHELIA_NOTIFIER_SMTP_PASSWORD_FILE`.
            # password = "";
            sender = "authelia@services.wiro.world";
          };
        };
      };

      systemd.services.authelia.after = [ "lldap.service" ];

      services.prometheus.scrapeConfigs = [
        {
          job_name = "authelia";
          static_configs = [ { targets = [ "localhost:${config.local.ports.authelia-metrics.string}" ]; } ];
        }
      ];

      services.caddy.virtualHosts.${self.globals.domains.authelia}.extraConfig = ''
        reverse_proxy http://localhost:${config.local.ports.authelia.string}
      '';
    };
  };
}
