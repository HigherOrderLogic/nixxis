{ lib, ... }: {
  config = {
    boot.tmp = {
      useTmpfs = true;
      tmpfsSize = "50%";
    };
    system.tools.nixos-generate-config.enable = lib.mkDefault false;
    programs.command-not-found.enable = false;
    services.journald.settings.Journal = {
      Storage = "volatile";
      MaxRetensionSec = "1day";
    };
    security = {
      sudo.enable = false;
      run0 = {
        enable = true;
        enableSudoAlias = true;
        persistentAuth.enable = true;
      };
    };
    documentation = {
      info.enable = false;
      nixos.enable = false;
    };
    environment.defaultPackages = lib.mkDefault [ ];
  };
}
