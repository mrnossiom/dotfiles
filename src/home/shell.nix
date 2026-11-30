{ moduleWithSystem, ... }:
{
  flake.modules.homeManager.shell = moduleWithSystem (
    { self', ... }:
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      flags = config.local.flags;
    in
    {
      config = {
        programs.starship = {
          enable = true;

          settings = {
            git_branch.disabled = true;
            git_commit.disabled = true;
            git_metrics.disabled = false;
            git_state.disabled = true;
            git_status.disabled = true;

            nix_shell = {
              # remove nix shell name
              format = "via [$symbol]($style) ";
              symbol = " ";
            };
          };
        };

        programs.direnv = {
          enable = true;
          nix-direnv.enable = true;
          # angrr.enable = true;

          stdlib = ''
            _angrr_auto_use "$@"
          '';

          config.hide_env_diff = true;
        };
        # TODO: depend on osConfig
        xdg.configFile."direnv/lib/angrr.sh".source = "${pkgs.angrr}/share/direnv/lib/angrr.sh";
        home.packages = [ pkgs.angrr ];

        programs.zoxide = {
          enable = true;
          options = [ "--cmd cd" ];
        };
        home.sessionVariables._ZO_EXCLUDE_DIRS = "$HOME:/nix/store/*:/tmp/*";

        programs.command-not-found.enable = false;

        programs.fish = {
          enable = true;

          interactiveShellInit = ''
            abbr -a !! --position anywhere --function last_history_item
          '';

          shellAliases = {
            # Use `eza` for `ls` invocations
            #
            # This is also a more pure version than using `__fish_ls_*` variables
            # that depends on fish internal ls wrappers and can be overridden by
            # bad configuration. (e.g. NixOS `environment.shellAliases` default)
            ls = "${lib.getExe pkgs.eza}";

            pasters = "${lib.getExe pkgs.curl} --data-binary @- https://paste.rs/";

            mkcd = "mkdir $argv[1] && builtin cd $argv[1]";
          };

          shellAbbrs = {
            # Edit utilities
            cp = "cp -iv";
            ln = "ln -v";
            mv = "mv -iv";
            mkdir = "mkdir -v";

            # Listing utilities
            l = "ls -A1";
            ll = "ls -Al";

            # Nix-related
            ur = " unlink result";

            # Do not keep these commands in history
            exit = " exit";
            history = " history";
            reboot = " reboot";
            shutdown = " shutdown";
            fg = " fg";
            bg = " bg";
          };

          functions = {
            # Executed on interactive shell start
            fish_greeting = ""; # do nothing

            # Used in interactiveShellInit
            last_history_item = "echo $history[1]";

            repeat = ''
              set -l command (string join ' ' -- $argv)

              while true
                  # Prompt for package name
                  read -P "\$ "(set_color brgreen)"$command "(set_color normal) package_name

                  # Check if nothing was entered to quit
                  test "$package_name" = "" && break

                  # Run 'apt info' command with the provided package name
                  fish -c "$command $package_name"
              end
            '';

            launch = "nohup $argv &> /dev/null &";

            # Transform a store link file to a real one
            # Useful when playing with config files
            unnix = ''
              set -l path $argv[1]
              set -l realpath (readlink $path)
              set -l nstore "/nix/store"
              test (echo $realpath | head -c(string length $nstore)) = "$nstore"

              unlink $path
              cp "$realpath" "$path"
              chmod 644 "$path"
            '';

            # Quickly explore a derivation (using registry syntax)
            # e.g. `cdd nixpkgs#fontforge` or `cdd unixpkgs#fontforge`
            cdd = "cd (nix build --no-link --print-out-paths $argv | ${lib.getExe pkgs.fzf})";
          }
          // lib.optionalAttrs (!flags.onlyCached) {
            # Quickly get outta here to test something
            cdtmp = ''
              set -l name $argv[1] (${lib.getExe self'.packages.names})
              set -l dir /tmp/$name[1]

              mkdir $dir
              cd $dir
            '';
          }
          // lib.optionalAttrs (!pkgs.stdenv.isDarwin) {
            change-mac = ''
              set dev (nmcli --get-values GENERAL.DEVICE,GENERAL.TYPE device show | sed '/^wifi/!{h;d;};x;q')
              sudo ip link set $dev down

              if test "$argv[1]" = "reset";
                  sudo ${lib.getExe pkgs.macchanger} --permanent $dev
              else;
                  sudo ${lib.getExe pkgs.macchanger} --ending --another $dev
              end

              sudo ip link set $dev up
            '';
          };
        };

        programs.nushell = {
          enable = true;
          loadSessionVariables = true;

          settings = {
            show_banner = false;
          };

          configFile.text = ''
            def gcdu [
                --processes (-p)    # also show roots from running processes
            ]: nothing -> table {
              let roots = ^nix-store --gc --print-roots
                | parse "{root} -> {closure}"
                | where root !~ '{censored}|^/proc' or $processes
                | group-by --to-table closure
                | rename path roots
                | update roots { get root | sort | str join "\n" }

              let pathinfo = ^nix path-info --closure-size --json-format 1 ...($roots | get path)
                | from json
                | select closureSize narSize path
                | into filesize closureSize narSize

              $roots | join $pathinfo path
                | update path { path basename }
                | rename -c { path: "store path" }
                | sort-by -r closureSize
            }
          '';
        };
      };
    }
  );
}
