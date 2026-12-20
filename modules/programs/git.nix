{
  config,
  pkgs,
  lib,
  lib',
  ...
}:
let
  cfg = config.cfg.programs.git;

  gitIni = pkgs.formats.gitIni { };
in
{
  options.cfg.programs.git = {
    enable = lib.mkEnableOption "git";
    name = lib.mkOption {
      type = lib.types.str;
      description = "Set your username for git.";
    };
    email = lib.mkOption {
      type = lib.types.str;
      description = "Set your email for git.";
    };
    integrations = {
      difftastic.enable = lib'.mkEnableTrueOption "difftastic integration";
    };
  };
  config = lib.mkIf cfg.enable {
    hj = {
      packages = with pkgs; [
        git
        gh
      ];
      xdg.config.files."git/config" = {
        generator = gitIni.generate "git-config";
        value = lib.mkMerge [
          {
            core.pager = lib.getExe pkgs.less;
            user = { inherit (cfg) name email; };
            signing.format = "https";
            init.defaultBranch = "main";
            push.autoSetupRemote = true;
            merge.conflictStyle = "zdiff3";
            url = {
              "https://github.com/".insteadOf = [
                "gh:"
                "github:"
              ];
              "https://codeberg.org/".insteadOf = [
                "cb:"
                "codeberg:"
              ];
            };
          }
          (
            let
              difftasticCmd = "${lib.getExe pkgs.difftastic} --display=side-by-side";
            in
            lib.mkIf cfg.integrations.difftastic.enable {
              diff = {
                tool = "difftastic";
                external = difftasticCmd;
              };
              difftool.difftastic.cmd = "${difftasticCmd} $LOCAL $REMOTE";
            }
          )
        ];
      };
      environment.shellAliases = {
        ga = "git add";
        gaa = "git add --all";
        gcm = "git commit --message";
        gca = "git commit --amend";
        gcan = "git commit --amend --no-edit";
        grb = "git rebase";
        grbi = "git rebase --interactive";
        grbc = "git rebase --continue";
        grba = "git rebase --abort";
        gst = "git stash";
        gsts = "git stash --staged";
        gstm = "git stash --message";
        gstsm = "git stash --staged --message";
        gstp = "git stash pop";
        gp = "git push";
        gpf = "git push --force-with-lease";
      };
    };
  };
}
