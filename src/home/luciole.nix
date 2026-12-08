{ inputs, ... }:
{
  flake.modules.homeManager.luciole = { inputs', ... }: {
    imports = [ inputs.luciole.homeModules.default ];

    config = {
      programs.luciole.enable = true;

      xdg.portal = {
        extraPortals = [ inputs'.luciole.packages.default ];
      };
    };
  };
}
