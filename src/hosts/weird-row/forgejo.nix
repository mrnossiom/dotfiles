{ self, ... }:
{
  flake.modules.nixos.weird_row-forgejo =
    { config, lib, ... }:
    {
      config = {
        local.ports.forgejo = 3026;
        local.ports.forgejo-ssh = {
          number = 2200;
          public = true;
        };

        sops.secrets."forgejo/oidc_secret" = {
          owner = "forgejo";
        };
        sops.secrets."forgejo/smtp_password" = {
          owner = "forgejo";
        };

        services.forgejo = {
          enable = true;
          database.type = "sqlite3";

          lfs.enable = true;
          settings = {
            server = {
              DOMAIN = self.globals.domains.git;
              ROOT_URL = "https://${self.globals.domains.git}/";
              HTTP_PORT = config.local.ports.forgejo.number;

              START_SSH_SERVER = true;
              SSH_LISTEN_HOST = "0.0.0.0";
              SSH_LISTEN_PORT = config.local.ports.forgejo-ssh.number;
              SSH_PORT = config.local.ports.forgejo-ssh.number;
              SSH_DOMAIN = "git.wiro.world";
              BUILTIN_SSH_SERVER_USER = "git";
            };

            openid = {
              ENABLE_OPENID_SIGNIN = false;
              ENABLE_OPENID_SIGNUP = true;
              WHITELISTED_URIS = self.globals.domains.authelia;
            };

            service = {
              DISABLE_REGISTRATION = false;
              ALLOW_ONLY_EXTERNAL_REGISTRATION = true;
              SHOW_REGISTRATION_BUTTON = false;
            };

            mailer = {
              ENABLED = true;
              USER = "resend";
              # PASSWD = ...
              SMTP_ADDR = "smtp.resend.com";
              SMTP_PORT = 2587;
              FROM = "git@services.wiro.world";
            };
          };
          secrets = {
            mailer.PASSWD = config.sops.secrets."forgejo/smtp_password".path;
          };
        };

        sops.secrets."forgejo/admin_password" = {
          owner = "forgejo";
        };
        systemd.services.forgejo.preStart =
          let
            forgejo = lib.getExe config.services.forgejo.package;
            user = "notadmin"; # admin is not allowed
          in
          ''
            set -euo pipefail

            if ! ${forgejo} admin user list | grep -Eq "^[[:space:]]*[0-9]+[[:space:]]+${user}([[:space:]]|$)"; then
              ${forgejo} admin user create \
                --admin \
                --email "root@localhost" \
                --username ${user} \
                --password "$(tr -d '\n' < ${config.sops.secrets."forgejo/admin_password".path})"
            fi

            if ! ${forgejo} admin auth list | grep -Fq "Authelia"; then
              ${forgejo} admin auth add-oauth \
                --name "Authelia" \
                --provider "openidConnect" \
                --key "forgejo" \
                --secret "$(tr -d '\n' < ${config.sops.secrets."forgejo/oidc_secret".path})" \
                --auto-discover-url "https://${self.globals.domains.authelia}/.well-known/openid-configuration" \
                --scopes "openid,email,profile,groups,ssh_keys" \
                --attribute-ssh-public-key "ssh_public_key" \
                --group-claim-name "groups"
            fi
          '';

        services.caddy.virtualHosts.${self.globals.domains.git}.extraConfig = ''
          reverse_proxy http://localhost:${config.local.ports.forgejo.string}
        '';
      };
    };
}
