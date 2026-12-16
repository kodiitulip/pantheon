{
  flake.nixosModules.development =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    {
      options.preferences.android-dev-kit.enable = lib.mkEnableOption "Android Development Kit";

      config = {
        nixpkgs.config.android_sdk.accept_license = true;
        environment.systemPackages = [
          pkgs.godot
        ]
        ++ lib.optionals config.preferences.android-dev-kit.enable (
          with pkgs;
          [
            android-tools
            androidenv.androidPkgs.androidsdk
            jdk
          ]
        );
      };
    };
}
