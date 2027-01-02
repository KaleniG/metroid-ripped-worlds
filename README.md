<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Metroid: Ripped Worlds</h1>

*Metroid: Ripped Worlds* (2005) by Scott Cawthon is a small fan game after Nintendo's *Metroid*.
This is its full version. This runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Metroid Ripped Worlds (full version).rar`. It is not in the git repository; the
zip version of this project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `MetroidRIPP/MetroidRIP.exe` | `ad29e36114cd1f7833ec0e07f8296db3b9ed100a268d39a7a34cf237c3ce8925` |
| `MetroidRIPP/Cncs232.dll` | `e4ac9d0a652ffc4e13c204ef57205a52f1e0f1814fd3de9f0f1b5a610695df86` |

Also about 0.4 GB of disk space.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/metroid-ripped-worlds -- install ~/Downloads/"Metroid Ripped Worlds (full version).rar"
nix run github:KaleniG/metroid-ripped-worlds
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.metroid-ripped-worlds = {
  url = "github:KaleniG/metroid-ripped-worlds";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.metroid-ripped-worlds.nixosModules.default ];
programs.metroid-ripped-worlds.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.metroid-ripped-worlds.homeManagerModules.default ];
programs.metroid-ripped-worlds.enable = true;
```

Rebuild, then install the game itself once:

```sh
metroid-ripped-worlds install ~/Downloads/"Metroid Ripped Worlds (full version).rar"
```

After that, *Metroid: Ripped Worlds* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.metroid-ripped-worlds = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/MetroidRippedWorlds"
                      # null: ~/.local/share/metroid-ripped-worlds
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.metroid-ripped-worlds`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 libarchive-tools xdotool gcc libx11-dev xwayland libxrandr-dev zenity fluidsynth fluid-soundfont-gm
```

Then, in the folder with this README:

```sh
./metroid-ripped-worlds install    # with the file or a folder behind it, if it is somewhere else
./metroid-ripped-worlds menu       # adds it to your app menu
./metroid-ripped-worlds            # starts it
```

## Fedora

```sh
sudo dnf install wine bsdtar xdotool gcc libX11-devel xorg-x11-server-Xwayland libXrandr-devel zenity fluidsynth fluid-soundfont-gm
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine libarchive xdotool gcc libx11 xorg-xwayland libxrandr zenity fluidsynth soundfont-fluid
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `bsdtar` for the archive, `xdotool`,
`gcc` with the headers of X11, `Xwayland`, `zenity`, `fluidsynth` with a sound font. Then use the
same three commands as for [Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `MetroidRIPP/MetroidRIP.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

**Keys.** Arrow keys move, Enter goes on in menus and texts; Shift and Ctrl are the usual keys for
actions in games made with this engine. In many of them, Ctrl + Y opens a window where you can
choose other keys or a gamepad. Escape or Alt + F4 leaves the game.

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or run `metroid-ripped-worlds play` or `metroid-ripped-worlds window`. The
window is exactly as large as the game's picture, 640x480 points; for another size, put it behind,
for example `metroid-ripped-worlds window 960x720`. The window needs a desktop with Wayland.

All commands:

```
metroid-ripped-worlds                  start the game; asks whether to use full screen or a window
metroid-ripped-worlds play             start it in full screen
metroid-ripped-worlds window [SIZE]    start it in a window, 640x480 if you don't say how large
metroid-ripped-worlds install [FILE]   set everything up
metroid-ripped-worlds menu             add the game to the app menu (not needed on NixOS)
metroid-ripped-worlds status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/metroid-ripped-worlds`; to keep it somewhere
else, set `METROIDRIPPEDWORLDS_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove
everything, delete that folder and, if you used `menu`, also
`~/.local/share/applications/metroid-ripped-worlds.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/metroid-ripped-worlds.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**Full screen.** The game switches the screen to a small resolution. With Wine's setting
`EmulateModeset`, Wine enlarges the picture instead, and the real screen stays as it is.

**A screen of its own.** On the desktop, GNOME often misses that this game draws anything, and the
picture stays black. So the game runs in an X server of its own (`Xwayland`, in full screen). This
needs a desktop with Wayland; elsewhere, the game starts without it.

**The black bars.** White pieces of the game's window can stay beside the picture. `bars.c`, a small
program, paints them black a few times while the game starts.

**The small window.** The game itself only knows full screen. For the window, it gets an X server of
its own (`Xwayland`), which is that window: the game fills its screen as always, and that is just
the window. `frame.c` gives the window the name and icon of the game, and keeps its size.

**While it starts,** the game shows a small window and white areas before its picture. `cover.c`, a
small program, keeps the screen black until the picture is there.

**The music.** It is MIDI: only notes, no sound. Windows has a synthesizer that plays them, Wine
doesn't. So the script starts [FluidSynth](https://www.fluidsynth.org) together with the game. The
instruments come from a sound font: with Nix, that is [GeneralUser
GS](https://schristiancollins.com/generaluser.php), elsewhere the one of your system, so the music
may sound a bit different there.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/metroid-ripped-worlds/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon; *Metroid* belongs to Nintendo. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- GeneralUser GS, which only the Nix package uses: © S. Christian Collins, under
  [its own free license](https://github.com/mrbumpy409/GeneralUser-GS/blob/main/documentation/LICENSE.txt).

`./make-zip "Metroid Ripped Worlds (full version).rar"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `bsdtar`).
