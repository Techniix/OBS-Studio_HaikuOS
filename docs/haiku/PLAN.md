# OBS Studio for Renga: status and plan

Branch `renga` of `Techniix/OBS-Studio_HaikuOS`. This file is the port's own record of where it stands and
what is left. Renga's notes for this port are `docs/partners/OBS.md` on `ce/main` of `Techniix/haiku`; what
OBS asks of Renga and Quasar is in [RENGA-REQUESTS.md](RENGA-REQUESTS.md).

State of this plan: **Proposed** (2026-12-14). Waiting for the maintainer's review before work starts.

## Status (2026-12-14)

- Every Renga interface OBS asked for has landed except O-10 (GPU stage), O-11's GPU back end (Quasar Q-3),
  and O-14/O-15 (Renga batch 19). Renga batches 5 and 11 are adopted (hide from capture, crash-safe default
  format, virtual devices).
- Testing so far: the last hardware runs of `test.sh` (2026-11-11, `425e0f7`) were on a Renga image older than
  every OBS request, before the Renga adoption work. Everything since then is checked only by
  the cross syntax check (`build-aux/haiku/crosscheck`, 561 files, 0 errors against `ce/main` headers). Nothing
  on this branch has been built with GCC or run on a current Renga.
- Known hardware problem: with the NVIDIA GPU (Quasar), a GL fence wait can hang the system (Q-1). OBS runs a
  GL self-test, a hang watchdog and a CPU fallback against it.

## What is left

Items 1 to 4 are needed before the next hardware test on a batch 17 or newer image; the rest follows.

1. **Software rendering without OSMesa.** The batch 15+ image ships Mesa 26.3, which has no OSMesa, and drops
   `mesa_swpipe`. OBS's CPU fallback, `OBS_HAIKU_GL=osmesa` and `test.sh --no-gpu` therefore load nothing, and a
   driver hang leaves OBS without a fallback. Replace the OSMesa backend with EGL on llvmpipe, chosen explicitly
   (`EGL_EXT_device_enumeration` plus the software device, `EGL_MESA_device_software`), and use it wherever the
   OSMesa fallback is used today (probe failure, hang record, watchdog, the setting below). Checked first: what
   Renga's Mesa 26.3 offers. If an application cannot ask EGL for llvmpipe while Zink and NVK are present, that
   becomes request O-22 (BLOCKER for the fallback). The `main` branch (stock Haiku, Mesa 22) keeps OSMesa.
2. **EGL display by platform.** Ask for the surfaceless platform by name (`eglGetPlatformDisplay`) instead of
   `EGL_DEFAULT_DISPLAY`, in OBS and in the probe, so `DISPLAY` (Xwayland, now on by default) can never steer
   it. Drop the Mesa 22 comments and fallbacks in `libobs-opengl` and the docs.
3. **Dependencies.** `install-deps.sh`: `ffmpeg6_devel` 6.1.6-101 (RengaPorts) instead of `ffmpeg8_devel`;
   `libglvnd_devel` and Mesa 26.3 required; `mesa_swpipe` gone. Check that the build uses only Renga's
   protected packages and installs no replacement for any of them.
4. **Renderer setting (GUI).** The GL backend can only be forced with environment variables today. Add
   *Settings → Advanced → Renderer* on Haiku: *Automatic* (default: GPU if the self-test passes), *OpenGL (GPU)*,
   *OpenGL (software)*. The same audit for the other environment-only switches (`OBS_HAIKU_VA_ALLOW_SOFTWARE`
   stays a developer switch and is documented as such).
5. **Hardware test on the newest image** (maintainer): `build-aux/haiku/test.sh`, first with the software
   renderer, then automatic. Report what breaks; fix it here.
6. **The startup hang in "Testing encoder".** Most likely the auto-configuration wizard: its encoder and
   resolution tests restart OBS's video pipeline several times (`obs_reset_video()`), which the GL self-test
   does not cover. Add that pattern to the self-test, so a driver that hangs on it is caught and falls back to
   software. Needs the log or the screen text from the maintainer to confirm.
7. **Hardware encode (O-11, O-14, O-15).** Adapt `plugins/haiku-video-accel` when batch 19 lands; test with
   the software reference back end first, then with Quasar's back end (Q-3).
8. **Streamer mode.** Read Renga's streamer-mode setting (never set it) and hide the browser docks' content while
   it is on, with an on/off setting.
9. **Window Capture of X11 and Wayland windows.** Test it, now that Xwayland is on by default; file a request if
   their windows are not offered or not captured.
10. **GPU stage (O-10, F-47).** Capture into GPU buffers and zero-copy preview when Renga's GPU stage lands.
11. **Package.** A RengaPorts recipe (`obs_studio`) built from this branch, depending only on Renga and
    RengaPorts packages.

## Requests this plan may add

- **O-22** (only if item 1 finds no way): an EGL software device, or another documented way for an
  application to get llvmpipe while a GPU Vulkan driver is installed.
