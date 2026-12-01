{
  lib,
  config,
  pkgs,
  ...
}:
{
  options.ole = {
    profile.packages = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
    };
  };

  config = {
    home.activation =
      let
        installables = config.ole.profile.packages;

        additionCommand =
          if lib.length installables > 0 then
            "nix profile add --impure --quiet ${lib.strings.escapeShellArgs installables}"
          else
            "";
      in
      {
        nixProfileAdditions = lib.hm.dag.entryAfter [ "writeBoundary" ] additionCommand;
      };

    launchd.agents = {
      upgrade-nix-profile =
        let
          upgradeLog = "/tmp/upgrade-nix-profile.log";

          fishExe = lib.getExe pkgs.fish;

          jqEnvPath = lib.makeBinPath [
            pkgs.jq
            "/nix/var/nix/profiles/default"
            "/usr"
            "/"
          ];
        in
        {
          enable = true;
          config = {
            ProcessType = "Background";
            ProgramArguments = [
              fishExe
              "--no-config"
              "${./scripts/upgrade-nix-profile.fish}"
            ];
            EnvironmentVariables.PATH = jqEnvPath;
            StandardErrorPath = upgradeLog;
            StandardOutPath = upgradeLog;
            StartCalendarInterval = {
              Hour = 12;
              Minute = 0;
            };
          };
        };
    };
  };

}
