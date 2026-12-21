{ self, ... }:
{
  flake.modules.homeManager.profile-desktop =
    {
      config,
      pkgs,
      ...
    }:
    {
      imports = with self.modules.homeManager; [
        sops

        # Interface
        chromium
        compose-key
        epita
        firefox
        imv
        kanshi
        launcher
        stylix
        sway
        thunderbird
        waybar
        xdg-mime

        # Tools
        git
        helix
        jujutsu
        kitty
        rust
        shell
        tools
        vscodium
        zed
        zellij
      ];

      config = {
        home = {
          sessionVariables = {
            # Quick access to `~/Development` folder
            dev = "${config.home.homeDirectory}/Development";

            # Would love to get rid of the Desktop folder :(
            XDG_DESKTOP_DIR = "$HOME";

            # Makes electron apps use ozone and not crash because xwayland is not there
            NIXOS_OZONE_WL = "1";

            # Respect XDG spec
            BUN_INSTALL = "${config.xdg.dataHome}/bun";
            CALCHISTFILE = "${config.xdg.cacheHome}/calc_history";
            DOCKER_CONFIG = "${config.xdg.configHome}/docker";
            HISTFILE = "${config.xdg.dataHome}/bash_history";
            NPM_CONFIG_USERCONFIG = "${config.xdg.dataHome}/npm/npmrc";
            RAD_HOME = "${config.xdg.dataHome}/radicle";
            W3M_DIR = "${config.xdg.configHome}/w3m";
          };

          packages = with pkgs; [
            # Unfree
            aseprite
            # ida-free
            jetbrains-toolbox

            # GUIs
            audacity
            baobab
            blender
            (bottles.override { removeWarningPopup = true; })
            calibre
            cura-appimage
            darktable
            deltachat-desktop
            element-desktop
            evince
            figma-linux
            file-roller
            finamp
            freecad
            gimp
            gnome-disk-utility
            gradia
            insomnia
            kdePackages.kdenlive
            kicad
            libreoffice-qt
            localsend
            mpv
            nautilus
            nicotine-plus
            openscad
            pavucontrol
            prismlauncher
            rawtherapee
            scribus
            simple-scan
            songrec
            transmission_4-gtk
            wdisplays
            wev
            wireshark
            wl-mirror
            zint-qt

            # Needed for libreoffice spellchecking
            hunspell
            hunspellDicts.fr-moderne
            hunspellDicts.en_US-large
            hunspellDicts.en_GB-large

            # CLIs
            pandoc
            wf-recorder
            wl-clipboard
            xdg-utils
          ];
        };

        sops.defaultSopsFile = ../../secrets/desktop.yaml;

        # Make NPM respect XDG spec
        xdg.configFile."npm/npmrc".text = ''
          prefix=${config.xdg.dataHome}/npm
          cache=${config.xdg.cacheHome}/npm
          init-module=${config.xdg.configHome}/npm/config/npm-init.js
          logs-dir=${config.xdg.stateHome}/npm/logs
        '';

        home.file.".lldbinit".text = ''
          # very annoying behavior
          settings set show-statusline false
        '';

        xdg.configFile."gdb/gdbinit".text = ''
          set history save on
          set history remove-duplicates unlimited

          set disassembly-flavor intel
        '';

        programs.broot.enable = true;

        stylix.targets.qt.enable = false;
        stylix.targets.gtk.enable = false;

        programs.go = {
          enable = true;
          env.GOPATH = "${config.home.homeDirectory}/.local/share/go";
        };

        programs.gpg = {
          enable = true;
          homedir = "${config.xdg.dataHome}/gnupg";
        };

        programs.nix-index = {
          enable = true;
          enableBashIntegration = false;
          enableFishIntegration = false;
          enableZshIntegration = false;
        };

        programs.ssh = {
          enable = true;
          enableDefaultConfig = false;

          settings."weird-row" = {
            HostName = "weird-row.portal.wiro.world";
            User = "root";
            Port = 2222;
          };
        };

        services.tailscale-systray.enable = true;
      };
    };
}
