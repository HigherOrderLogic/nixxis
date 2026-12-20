{
  pins,
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (config.cfg.core) username;
in
{
  options.cfg.core.username = lib.mkOption {
    type = lib.types.str;
    description = "Set the username for your user.";
  };
  imports = [
    (import "${pins.hjem}/modules/nixos/default.nix").default
    (lib.mkAliasOptionModule [ "hj" ] [ "hjem" "users" username ])
  ];
  config = {
    programs.less.enable = lib.mkForce false;
    hjem = {
      extraModules = [ ./hjemModules ];
      linker = pkgs.smfh;
      clobberByDefault = true;
      users.${username} = {
        enable = true;
        user = username;
        packages =
          let
            realwhich = pkgs.writeShellScriptBin "realwhich" ''
              realpath $(which $1)
            '';
          in
          builtins.attrValues {
            inherit (pkgs) bat eza msedit;
            inherit (pkgs.localPackages) comma-with-db;
            inherit realwhich;
          };
        environment.sessionVariables = {
          EDITOR = lib.mkDefault "edit";
          PAGER = lib.getExe pkgs.bat;
        };
      };
    };
    users.users.${username} = {
      isNormalUser = true;
      initialPassword = "1234";
      extraGroups = [
        "wheel"
        "video"
        "input"
      ];
      uid = 1000;
    };
  };
}
