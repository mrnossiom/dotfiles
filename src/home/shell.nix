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
            format = lib.concatStrings (
              map (x: "$" + x) [
                "nix_shell"
                "username"
                "hostname"
                "local_ip"
                "directory"
                "vcs"

                /*nixfmt:disable*/
                "singularity" "kubernetes" "nats" "docker_context" "package"
                "bun" "c" "cmake" "cobol" "cpp" "daml" "dart" "deno" "dotnet"
                "elixir" "elm" "erlang" "fennel" "fortran" "gleam" "golang"
                "gradle" "haskell" "haxe" "helm" "java" "julia" "kotlin" "lua"
                "maven" "mojo" "nim" "nodejs" "ocaml" "odin" "opa" "perl" "php"
                "pulumi" "purescript" "python" "quarto" "raku" "rlang" "red"
                "ruby" "rust" "scala" "solidity" "swift" "terraform" "typst"
                "vlang" "vagrant" "xmake" "zig" "buf" "conda" "pixi" "meson"
                "spack" "aws" "gcloud" "openstack" "azure" "scaleway" "crystal"
                /*nixfmt:enable */

                "cmd_duration"

                "line_break"

                "jobs"
                "status"
                "container"
                "netns"
                "shell"
                "character"
              ]
            );

            nix_shell = {
              # remove nix shell name
              format = "[$symbol]($style)";
              symbol = " ";
            };

            vcs.order = [
              "jj"
              "git"
            ];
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

            mkcd = "mkdir $argv[1] && builtin cd $argv[1]";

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
