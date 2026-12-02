{ self, ... }:
let
  clear-nix-env = false;
in
{
  flake.modules.nixos.nix =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      config = {
        nix = {
          package = pkgs.lixPackageSets.stable.lix;

          # Make system registry consistent with flake inputs
          # Add `self` registry input that refers to flake
          registry = lib.mapAttrs (_: value: { flake = value; }) (self.inputs // { inherit self; });

          nixPath =
            if
              clear-nix-env
            # Actually make it empty to disable nix-* legacy commands
            then
              [ ]
            # Make NixOS system's legacy channels consistent with registry and flake inputs
            else
              lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;

          gc = {
            automatic = true;
            # absolute disk space saver, if you forget to run GC
            # once had it over 170gb and brought it back to 50gb
            options = "--delete-older-than 30d";
          }
          # Same option to say that GC is ran weekly at 3h15
          // (
            if pkgs.stdenv.isDarwin then
              {
                interval = {
                  Weekday = 0;
                  Hour = 5;
                  Minute = 0;
                };
              }
            else
              {
                dates = "Mon *-*-* 05:00:00";
              }
          );

          settings = {
            experimental-features = [
              "nix-command"
              "flakes"
              "flake-self-attrs"
            ];
            auto-optimise-store = true;

            # Disable flake registry to keep system pure and
            # avoid network calls at each nix invoation.
            flake-registry = "";

            use-xdg-base-directories = true;

            keep-going = true;

            extra-platforms = config.boot.binfmt.emulatedSystems;

            trusted-users = [ "root" ] ++ lib.optional (config.local ? user) config.local.user.username;
            extra-substituters = [ "https://nix-community.cachix.org" ];
            extra-trusted-public-keys = [
              "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
            ];
          };
        };

        # other disk space saver
        services.angrr = {
          enable = true;
          enableNixGcIntegration = true;

          settings = {
            profile-policies = {
              system = {
                keep-booted-system = true;
                keep-current-system = true;
                keep-latest-n = 5;
                keep-since = "14d";
                profile-paths = [
                  "/nix/var/nix/profiles/system"
                ];
              };
              user = {
                enable = false;
                keep-booted-system = false;
                keep-current-system = false;
                keep-latest-n = 1;
                keep-since = "1d";
                profile-paths = [
                  "~/.local/state/nix/profiles/profile"
                  "/nix/var/nix/profiles/per-user/root/profile"
                ];
              };
            };
            temporary-root-policies = {
              direnv = {
                path-regex = "/\\.direnv/";
                period = "14d";
              };
              result = {
                path-regex = "/result[^/]*$";
                period = "3d";
              };
            };
          };
        };

        programs.command-not-found.enable = false;
      };
    };
}
