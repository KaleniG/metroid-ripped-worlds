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
, libxrandr
, libarchive
, libnotify
, p7zip
, util-linux
, xdotool
, xwayland
, zenity
, fluidsynth
, soundfont-generaluser-gs
  # Where the game is kept, e.g. "$HOME/Games/MetroidRippedWorlds".
  # null: ~/.local/share/metroid-ripped-worlds
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "METROIDRIPPEDWORLDS_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux libarchive xdotool xwayland zenity fluidsynth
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
    fileset = lib.fileset.unions [ ./metroid-ripped-worlds ./icon.png ./bars.c ./frame.c ./cover.c ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  buildInputs = [ libx11 libxrandr ];
  dontConfigure = true;
  buildPhase = ''
    runHook preBuild
    $CC -O2 -Wall -Wextra -o bars bars.c -lX11
    $CC -O2 -Wall -Wextra -shared -fPIC -o frame.so frame.c -ldl
    $CC -O2 -Wall -Wextra -o cover cover.c -lX11 -lXrandr
    runHook postBuild
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "metroid-ripped-worlds";
      desktopName = "Metroid: Ripped Worlds";
      comment = "Samus in a small world by a fan";
      exec = "metroid-ripped-worlds choose";
      icon = "metroid-ripped-worlds";
      categories = [ "Game" ];
      startupWMClass = "metroidrip.exe";
      actions.full = { name = "Play in Full Screen"; exec = "metroid-ripped-worlds play"; };
      actions.window = { name = "Play in a Small Window"; exec = "metroid-ripped-worlds window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 metroid-ripped-worlds $out/bin/metroid-ripped-worlds
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/metroid-ripped-worlds.png
    install -Dm755 bars $out/libexec/metroid-ripped-worlds/bars
    install -Dm755 frame.so $out/libexec/metroid-ripped-worlds/frame.so
    install -Dm755 cover $out/libexec/metroid-ripped-worlds/cover
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/metroid-ripped-worlds ${lib.escapeShellArgs wrapperArgs} --set METROIDRIPPEDWORLDS_BARS $out/libexec/metroid-ripped-worlds/bars --set METROIDRIPPEDWORLDS_FRAME $out/libexec/metroid-ripped-worlds/frame.so --set METROIDRIPPEDWORLDS_COVER $out/libexec/metroid-ripped-worlds/cover --set METROIDRIPPEDWORLDS_SOUNDFONT ${soundfont-generaluser-gs}/share/soundfonts/GeneralUser-GS.sf2
  '';

  meta = {
    description = "Setup and launcher for Metroid: Ripped Worlds (2005) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/metroid-ripped-worlds";
    license = lib.licenses.mit;
    mainProgram = "metroid-ripped-worlds";
    platforms = [ "x86_64-linux" ];
  };
}
