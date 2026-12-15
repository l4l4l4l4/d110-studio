{
  sources ? import ./npins,
  android ? false,
}:
let
  pkgs = import sources.nixpkgs {
    config = {
      allowUnfree = true;
      android_sdk.accept_license = true;
    };
  };
  flutter = pkgs.flutter.override { extraPkgConfigPackages = [ pkgs.bluez ]; };
  basePackages = [
    flutter.sdk
    pkgs.dart
    pkgs.bluez
    pkgs.git
    pkgs.npins
  ];
  androidSdk =
    (pkgs.androidenv.composeAndroidPackages {
      platformVersions = [ "36" ];
      buildToolsVersions = [
        "35.0.0"
        "36.0.0"
      ];
      cmakeVersions = [ "3.22.1" ];
      includeCmake = true;
      cmdLineToolsVersion = "13.0";
      includeNDK = true;
      ndkVersions = [ "28.2.13676358" ];
      includeEmulator = false;
    }).androidsdk;
in
pkgs.mkShell (
  {
    packages = basePackages ++ pkgs.lib.optionals android [ pkgs.jdk17 androidSdk ];
  }
  // pkgs.lib.optionalAttrs android {
    ANDROID_HOME = "${androidSdk}/libexec/android-sdk";
    ANDROID_SDK_ROOT = "${androidSdk}/libexec/android-sdk";
    JAVA_HOME = "${pkgs.jdk17}";
  }
)
