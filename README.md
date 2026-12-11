<p align="center">
  <img src="assets/brand/ashfall-icon.svg" width="88" height="88" alt="AshFall">
</p>

<h1 align="center">AshFall for the Retroid Pocket 5</h1>

One command installs AshFall on an RP5: the AshFall system image (LineageOS 24
GSI), the **AshFall settings** app (fan, lighting, controller, power) and,
unless you pass `--no-oc`, the GPU-capable `vendor_boot` (Adreno 650 table with
850/940/1000 MHz available; the GPU cap itself stays stock until you opt in).

```
git clone https://github.com/ashfall-rom/ashfall-install.git
cd ashfall-install
./install.sh
```

The installer checks your device, downloads the pinned release, **verifies every
checksum**, asks once, flashes, reboots twice and waits until AshFall boots.
It never flashes anything outside `system_<slot>`, `vendor_boot_<slot>`,
`vbmeta_<slot>`, and (if mismatched or `--flash-kernel`) the stock `.31`
`boot_<slot>`, and it **always erases userdata + metadata**. Back up first:
there is no no-wipe path.

> **Alpha, and a private release repo.** The release contains the stock
> Retroid/Qualcomm `vendor_boot` payload. Do not redistribute the release
> assets. The installer needs `gh` logged in with access to this repo.

## What you need

| | |
|---|---|
| Device | Retroid Pocket 5 (SM8250 "kona"), bootloader **unlocked** |
| Base firmware | the pre-release stock **`.31`** vendor (Android 13, 5.15 GKI). Retail `.34`–`.189` units ship an Android 11 vendor + 4.19 kernel and are **not** supported; the installer refuses them (vendor SDK check) |
| Cable | USB-C data cable (not charge-only) |
| Computer | Linux, macOS or WSL with `adb`, `fastboot`, `gh`, `xz` |
| Disk | ~5 GB free for the download + unpacked image |
| Device battery | at least 30 % |
| Device setting | **USB debugging** on: Settings → About → tap *Build number* seven times, then Developer options → USB debugging |

Install the tools in one line:

```bash
# macOS (Homebrew)
brew install android-platform-tools gh xz
# Debian/Ubuntu
sudo apt install adb fastboot gh xz-utils
# Arch
sudo pacman -S android-tools github-cli xz
```

Then `gh auth login` once (the release repo is private).

## Unlock the bootloader (once, erases data)

1. On the RP5: **Settings → About** → tap **Build number** seven times.
2. **Settings → System → Developer options**: enable **USB debugging** and
   **OEM unlocking**.
3. Connect USB, accept the debugging prompt, then on the computer:

   ```bash
   adb reboot bootloader
   fastboot flashing unlock
   ```

   Confirm with the volume keys + power on the device. It wipes data.
4. After setup, enable **USB debugging** again (the unlock wipes the setting).

## Install

```bash
./install.sh              # install the pinned version
./install.sh --check      # look, do not touch: device, battery, release
./install.sh --dry-run    # download + verify, print the plan, write nothing
```

Useful options:

| flag | effect |
|---|---|
| `--no-oc` | keep the stock `vendor_boot` (no GPU overclock steps at all) |
| `--flash-kernel` | always flash the stock `.31` `boot_<slot>` kernel (also auto-flashed if the device's `uname -r` differs from `.31`) |
| `--wipe` | accepted for compatibility; the installer always erases userdata + metadata |
| `--release TAG` | install another version pinned in `releases/` (rollback) |
| `--serial X` | pick a device when several are attached |
| `--resume` | phase 1 (system) already flashed: rerun only the bootloader phase |
| `--fresh-download` | ignore files already in `ashfall-download/` |
| `--yes` | no confirmation prompt |

The first boot takes 2–5 minutes. When it is up: **Settings → AshFall settings**.

Long writes can look stalled for several minutes after the transfer bar reaches
100 % (`Writing 'boot_a'` took ~10 minutes once on this UFS). That is the flash
completing, not a hang: the base batch allows 60 minutes and the installer
refuses to run beside another `fastboot` client. Do not unplug.

## What gets written

| partition | content | why |
|---|---|---|
| `system_<slot>` | AshFall system image (GSI, ext4) | the ROM |
| `boot_<slot>` | stock `.31` boot image (`lun4_boot_a.bin`) | flashed automatically if `uname -r` mismatches `.31` (or with `--flash-kernel`) |
| `vendor_boot_<slot>` | stock image + the Adreno 650 power table | makes 850/940/1000 MHz selectable; `--no-oc` skips it |
| `vbmeta_<slot>` | stock vbmeta, flashed with verity + verification disabled | required to boot a GSI |

Nothing else is touched — not `vendor`, `odm`, `product`,
`system_ext`, `userdata` (always erased), and never any partition on the
NEVER-flash list. `vbmeta_<slot>`, optional `boot_<slot>` and
`vendor_boot_<slot>` are written in **one fastboot process**, because the RP5
bootloader wedges when a second one opens between transfers.

## Back to stock

The installer can put the device back on the stock `.31` firmware (3.1 GB
download, ~13 GB temp disk, `super` + boot chain in one fastboot process,
**erases data**):

```bash
./restore-stock.sh                 # restore stock .31 and stay there
./restore-stock.sh --189           # roll back to retail stock 1.0.0.189 (via .31 + Local FOTA)
./restore-stock.sh --then-install  # restore, then wait until you re-enable
                                   # USB debugging and install AshFall again
```

With `--189` (or `./install.sh --stock-189`), the installer ensures clean stock
`.31` is installed first (so the Retroid Pocket FOTA updater is present), then
downloads and SHA-256 verifies the signed `1.0.0.168-full-1.0.0.189.zip` full
OTA (2.3 GiB), pushes it to `/sdcard/update.zip`, and opens Retroid Pocket FOTA
so you can apply it with **⋮ → Local update → `update.zip`**. Note that `1.0.0.189`
cannot run AshFall and may advance anti-rollback counters so downgrading back
to `.31`/`.34` is refused without EDL/QFIL.

With `--then-install` the script stops after the stock flash, prints the
Developer-options steps, polls until adb is authorised again and then continues
with the normal install in the same run — so a "clean reinstall" is one command.
Without it the device simply stays on stock `.31`; run `./install.sh` when you
want AshFall back.

If the device cannot boot Android or fastbootd at all (crash-dump mode
`05c6:900e`, wedged slot, half-finished install), use the bootloader-only
rescue:

```bash
# device in the bootloader (Power 15 s, then Volume Down + Power)
./install.sh --rescue
```

It rewrites the **complete** stock `.31` base — `super`, boot chain, `vbmeta`,
`vbmeta_system` and `recovery` — pins slot A, wipes data, and needs no adb.
This is also the supported fix if a previous installer ever left you with a
black screen after the logo.

Both are the same code path the installer uses to migrate a retail `.189`
device, so there is one implementation, one set of pinned hashes.

## First boot, updates, recovery

- **Bootloop or stuck on the animation**: usually stale `/data` from another
  ROM → `./install.sh` (it always wipes).
- **"no space left" during the system flash**: the installer prints the two
  `delete-logical-partition` commands to free the stock `product_*` /
  `system_ext_*` and re-run.
- **Back to stock**: `./restore-stock.sh` (full stock `.31`, wipes data) or
  `./restore-stock.sh --then-install` (restore + reinstall AshFall). Partial
  recovery (stock `vendor_boot` only, keeping the current install) is in
  `docs/recovery.md`.
- **Updates**: `git pull` (new `VERSION` + `releases/<tag>/SHA256SUMS`), then
  `./install.sh`. The installer erases userdata + metadata on every install, so
  back up first.

## Versions

| tag | ROM build | notes |
|---|---|---|
| `v1.0.0` | `b273263` | First signed user release (`release-keys`, SELinux enforcing): action button remapping & launcher switcher, 5%-step device haptics strength, 30 media volume steps, preset editor/UI overhaul, idle power fixes & debloat/branding |
| `v0.2.0` | `798b2ab` | Match screen LED sync with colour boost and dim, external-display pointer with R1/R2 clicks, Home/Back under Gamepad Fusion |
| `v0.1.0` | `phase5-v3-1` (`eef852a`) | first public install: fan graph + fan output limits, GPU OC vendor_boot, AshFall settings v3 |

`docs/manual-install.md` has the same steps as raw commands (also the Windows
path without WSL). `docs/how-it-works.md` explains what each artifact is and
why. This repository is Apache-2.0; the firmware inside the release assets is
not.

## Releasing a new version

The ROM repository builds, this repository ships. For a new ROM build:

1. Build it there (`scripts/build.sh`), then compress the artifact on the build
   host: `xz -T12 -6 -c system.img > system.img.xz` (~880 MB).
2. Create a new tag here with the assets `system.img.xz`, `vendor_boot.img`
   (from the pinned `ashfall-rom/rp5-vendor_boot` release), `vbmeta.img`
   (stock) and `SHA256SUMS`.
3. Add `releases/<tag>/SHA256SUMS` (compressed **and** unpacked `system.img`
   hashes) and bump `VERSION`, then commit.
4. `./install.sh --release <tag> --dry-run` against the new tag before
   announcing it.

