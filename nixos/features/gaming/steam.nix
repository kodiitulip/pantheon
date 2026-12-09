{ inputs, self, ... }:
{
  flake.nixosModules.gaming =
    { pkgs, config, ... }:
    let
      pkgs' = self.packages.${pkgs.stdenv.hostPlatform.system};
      username = config.preferences.user.name;
    in
    {
      nixpkgs.overlays = [ inputs.proton-cachyos.overlays.default ];
      programs = {
        gamemode.enable = true;
        gamescope.enable = true;
        steam = {
          enable = true;
          package = pkgs.steam.override {
            extraPkgs =
              pkgs': with pkgs'; [
                libXcursor
                libXi
                libXinerama
                libXScrnSaver
                libpng
                libpulseaudio
                libvorbis
                stdenv.cc.cc.lib # Provides libstdc++.so.6
                libkrb5
                keyutils
                nemo
                libnotify
              ];
          };
          extest.enable = true;
          protontricks.enable = true;
          remotePlay.openFirewall = true;
          localNetworkGameTransfers.openFirewall = true;
          extraPackages = with pkgs; [
            gamescope
            hidapi
            nemo
            libnotify
          ];
          extraCompatPackages = with pkgs; [
            proton-ge-bin
            proton-cachyos
            proton-cachyos-v3
          ];
        };
      };
      services = {
        udev.extraRules = ''
          KERNEL=="uinput", MODE="0666"
          KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="054c", ATTRS{idProduct}=="05c4", MODE="0666"
          KERNEL=="hidraw*", SUBSYSTEM=="hidraw", KERNELS=="0005:054C:05C4.*", MODE="0666"
          KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="054c", ATTRS{idProduct}=="09cc", MODE="0666"
          KERNEL=="hidraw*", SUBSYSTEM=="hidraw", KERNELS=="0005:054C:09CC.*", MODE="0666"
        '';
        flatpak = {
          packages = [
            {
              appId = "org.vinegarhq.Sober";
              origin = "flathub";
            }
          ];
          overrides.settings."org.vinegarhq.Sober".Context = {
            sockets = [
              "x11"
              "!wayland"
            ];
          };
        };
      };

      environment.sessionVariables = {
        PROTON_USE_WAYLAND = 1;
      };
      environment.systemPackages = with pkgs; [
        python314Packages.ds4drv
        steamcmd
        godot
      ];
      hjem.users.${username}.packages =
        with pkgs;
        with pkgs';
        [
          sgdboop
          protonup-qt
          hydralauncher
        ];
    };
}
