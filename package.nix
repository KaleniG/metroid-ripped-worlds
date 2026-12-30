{ lib
, stdenv
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libx11
, libarchive
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
  # Where the game is kept, e.g. "$HOME/Games/MetroidRippedWorlds".
  # null: ~/.local/share/metroid-ripped-worlds
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "METROIDRIPPEDWORLDS_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux libarchive xdotool xwayland
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export METROIDRIPPEDWORLDS_DIR="''${METROIDRIPPEDWORLDS_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "metroid-ripped-worlds";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./metroid-ripped-worlds ./icon.png ./bars.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "metroid-ripped-worlds";
      desktopName = "Metroid: Ripped Worlds";
      comment = "Samus in a small world by a fan";
      exec = "metroid-ripped-worlds";
      icon = "metroid-ripped-worlds";
      categories = [ "Game" ];
      startupWMClass = "metroidrip.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 metroid-ripped-worlds $out/bin/metroid-ripped-worlds
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/metroid-ripped-worlds.png
    install -Dm755 bars $out/libexec/metroid-ripped-worlds/bars
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/metroid-ripped-worlds ${lib.escapeShellArgs wrapperArgs} --set METROIDRIPPEDWORLDS_BARS $out/libexec/metroid-ripped-worlds/bars
  '';

  meta = {
    description = "Setup and launcher for Metroid: Ripped Worlds (2005) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/metroid-ripped-worlds";
    license = lib.licenses.mit;
    mainProgram = "metroid-ripped-worlds";
    platforms = [ "x86_64-linux" ];
  };
}
