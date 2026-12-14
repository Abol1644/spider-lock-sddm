# Spider Lock

A spider-themed SDDM login theme for Qt 6, forked from [SilentSDDM](https://github.com/uiriansan/SilentSDDM) by uiriansan.

## Features

- Lock screen with the spider logo centred; pressing a key slides the wallpaper right so the logo sits in the centre of the right half.
- Login column (avatar, name, password) centred in the left half.
- Staggered scale + blur entrance animation for the login elements.
- Password characters appear with their own scale + blur animation.
- Pill-shaped password field and login button.
- Bundled Hasklig font for the password field.
- Plasma (`plasma.desktop`) selected as the default session.

## Requirements

- SDDM >= 0.21
- Qt >= 6.5
- `qt6-svg`, `qt6-virtualkeyboard`, `qt6-multimedia`
- ImageMagick (only for `change_avatar.sh`)

## Test without logging out

```bash
./test.sh
```

## Install

```bash
./install.sh
./change_avatar.sh "$USER" assets/profile.png
```

See the main configuration in `configs/default.conf`.

## Customising

- Wallpaper: `backgrounds/spider.png` (1920x1080, logo centred).
- Sizes, colours and fonts: `configs/default.conf`.
- Entrance animation: `components/Reveal.qml`.
- Password dot animation: `components/Input.qml`.

## License

GPL-3.0-or-later. See `LICENSE`. Original theme © uiriansan. Hasklig and Red Hat fonts are under the SIL OFL (`fonts/OFL.txt`).

## Plasma lock screen (Super + L)

SDDM only handles the login screen. The matching Plasma lock screen lives in `plasma-lockscreen/`.

```bash
./plasma-lockscreen/install.sh          # install (per-user override)
/usr/lib/kscreenlocker_greet --testing  # test without locking
./plasma-lockscreen/install.sh --uninstall
```

Re-run the installer after Plasma updates.
