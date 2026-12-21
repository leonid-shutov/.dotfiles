# ov5693-surface: Surface Pro 8 front camera fix (DKMS)

Patched `ov5693` sensor driver for the Surface Pro 8 front camera on the
linux-surface 7.3.x kernel. Installed 2026-12-21; tested in Google Meet
(Chromium and Firefox via PipeWire, 1280x720 at ~28.6 fps).

The source of truth is `setup/surface-camera/ov5693-surface` in the dotfiles
repo. `./install setup surface-camera` copies it to
`/usr/src/ov5693-surface-<PACKAGE_VERSION>` and builds it for every installed
linux-surface kernel; DKMS rebuilds it on kernel updates.

## What the patch fixes

The stock linux-surface 7.3 driver gets no frames on IPU6. Three changes, all
in `drivers/media/i2c/ov5693.c`:

1. `MIPI_CTRL00` (`0x4800`) is written (`0x2d`) before stream-on. Without it
   the IPU6 CSI-2 receiver never locks and no frames arrive.
   Upstream: mainline 7.4 (`0e12587945f6`, sets bit 5 only, enabled through
   ipu-bridge `clock-noncontinuous`, `8e3def7bf410`).
2. 2x2-binned 1296x972 mode: per-mode PLL/readout registers, readout window,
   mode-dependent vflip bits, 30 fps cap. From linux-surface PR #2252
   (D. Manresa). libcamera picks this mode for 720p with both flips on, so
   without it Meet most likely gets a black picture.
   Upstream: NOT in 7.4.
3. `ov5693_mode_configure()` is called on every stream-on, not only on
   runtime resume, so a format set while the sensor is still powered (after
   a stream shorter than the 1 s autosuspend, or with power/control=on) is
   applied. Reproduced against the stock module and confirmed fixed by
   reading the sensor's output-size registers, 2026-12-21.
   Upstream: NOT in 7.4.

## Files

- `ov5693.c` - the patched driver that is built
- `ov5693.c.v7.3.10` - stock stable v7.3.10 source
- `0001-linux-surface-7.3-ov5693.patch` - linux-surface 7.3 camera patchset, ov5693 part
- `0002-ov5693-mipi-ctrl00-for-ipu6.patch` - fix 1
- `0003-ov5693-binned-mode-on-ipu6.patch` - fix 2
- `0004-ov5693-mode-configure-on-stream-on.patch` - fix 3
- `check-base.sh` - PRE_BUILD guard: refuses to build when the kernel's stock
  ov5693.c differs from the one the patches were made against
- `repro-0004.sh` - reproduces the stale-mode bug fix 3 addresses on the
  stock module and checks 0004 alone fixes it; needs sudo, stops WirePlumber
- `dkms.conf`, `Makefile`

`ov5693.c.v7.3.10` + 0001..0004 in order reproduces `ov5693.c` exactly.
0003 and 0004 also apply and build without 0002.

## TODO when linux-surface moves to 7.4

On 7.4 kernels DKMS silently skips the build (`BUILD_EXCLUSIVE_KERNEL`), the
stock module loads, and the front camera most likely shows black in Meet
(fix 2 missing). To port:

1. Take `drivers/media/i2c/ov5693.c` from the new kernel version plus the
   ov5693 hunks of linux-surface `patches/7.4/*cameras.patch`; check that a
   plain build of it gives the same `srcversion` as the installed stock
   module (`modinfo -F srcversion ov5693`).
2. Skip 0002 (upstream now gates bit 5 via ipu-bridge); apply 0003 and 0004.
   7.4 changed the pad ops signature (`v4l2_subdev_client_info`,
   `7eef49c16461`) and devm allocation helpers, so expect to rebase 0003.
3. In the repo: bump `PACKAGE_VERSION`, update `BUILD_EXCLUSIVE_KERNEL` and
   `expected` in `check-base.sh` to the new stock srcversion, then run
   `./install setup surface-camera`. Until then that command reports the 7.4
   kernel as skipped by DKMS (exit 77).
4. Check: `modinfo -n ov5693` points to `updates/dkms`,
   `cam -c 1 --capture=60 --stream width=1280,height=720` delivers frames,
   Meet shows the picture.

Also check first whether linux-surface or mainline picked up the binned-mode
fix (#2252, issue #2234); if it did, this package can be removed.

## Remove

    sudo dkms remove ov5693-surface/1 --all && sudo rm -r /usr/src/ov5693-surface-1

DKMS restores the stock module it archived under
`/var/lib/dkms/ov5693-surface/original_module/`.
