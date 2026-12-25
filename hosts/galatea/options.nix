{
  services.automatic-timezoned.enable = true;
  cfg = {
    core = {
      username = "kamn";
      boot = {
        enable = true;
        nixos-core.enable = true;
      };
      kernel.type = "zen";
      networking = {
        enable = true;
        wifiBackend = "iwd";
        stevenblack = {
          enable = true;
          whitelistRegex = [
            ".*\\.donmai\\.us"
            ".*\\.4chan\\.org"
          ];
        };
      };
      zswap = {
        enable = true;
        maxPoolPercent = 30;
      };
    };
    desktops = {
      niri.enable = true;
      plasma6.enable = true;
    };
    hardware = {
      bluetooth.enable = true;
      atk-x1.enable = true;
      magic-trackpad-clone.enable = true;
    };
    programs = {
      fish.enable = true;
      foot.enable = true;
      git = {
        enable = true;
        name = "HigherOrderLogic";
        email = "73709188+HigherOrderLogic@users.noreply.github.com";
      };
      helix = {
        enable = true;
        defaultEditor = true;
        languages = {
          python.enable = false;
          java.enable = false;
        };
        integrations.jjui.enable = false;
      };
      nh.enable = true;
    };
    services = {
      fcitx5.enable = true;
      flatpak = {
        enable = true;
        packages = [ "one.ablaze.floorp" ];
      };
      ly.enable = true;
      pipewire.enable = true;
      scx.enable = true;
    };
  };
}
