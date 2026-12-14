# OBS Studio for Renga: status and plan

Branch `renga` of `Techniix/OBS-Studio_HaikuOS`. This file is the port's own record of where it stands and
what is left. Renga's notes for this port are `docs/partners/OBS.md` on `ce/main` of `Techniix/haiku`; what
OBS asks of Renga and Quasar is in [RENGA-REQUESTS.md](RENGA-REQUESTS.md).

State of this plan: **Accepted** by the maintainer (2026-12-14). Items 1-4 done (2026-12-14), not yet built with
GCC or run.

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

1. **Software rendering without OSMesa.** Done (2026-12-14). Mesa 26.3 has no OSMesa and the image dropped
   `mesa_swpipe`. Checked first: Renga's Haiku EGL driver creates llvmpipe instead of Zink when
   `LIBGL_ALWAYS_SOFTWARE` is set before `eglInitialize()` (RengaPorts mesa 26.3 patch 6/6), so no request was
   needed to make it work; O-23 asks Renga to document it. `gl-haiku.c` now has one EGL backend with a GPU and a
   software mode; the self-test failure, the hang record, the watchdog's restart and `--no-gpu` all use the
   software mode. Without `EGL_KHR_surfaceless_context` the context is current with a 1x1 pbuffer (Renga's
   mesa patch 4/6). The probe got `--software`. The `main` branch (stock Haiku, Mesa 22) keeps OSMesa.
2. **EGL display.** Done (2026-12-14), no code change needed: Renga's Mesa is built with `-Dplatforms=haiku`
   only, so `EGL_DEFAULT_DISPLAY` cannot become X11 or Wayland whatever `DISPLAY` says (there is no surfaceless
   platform to ask for either). Mesa 22 comments and fallbacks are gone from `libobs-opengl` and the docs.
3. **Dependencies.** Done (2026-12-14): `install-deps.sh` requires `mesa_devel mesa_eglvnd libglvnd_devel` and
   no longer asks for `mesa_swpipe`. FFmpeg stays `ffmpeg8_devel`: OBS 33 requires FFmpeg 8 and cannot build
   against Renga's ffmpeg6 6.1.6, so this is request O-22.
4. **Renderer setting (GUI).** Done (2026-12-14): *Settings → Advanced → Video → Renderer* on Haiku offers
   Automatic, OpenGL on the GPU and OpenGL in software (`Video/HaikuRenderer`, restart required); an
   `OBS_HAIKU_GL` already in the environment wins. `OBS_HAIKU_VA_ALLOW_SOFTWARE`, `OBS_HAIKU_GL_PROBE*` and
   `OBS_HAIKU_GL_WATCHDOG` stay developer switches, documented in ARCHITECTURE.md.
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

## Requests from this plan

- **O-22** FFmpeg 8 for ports (priority 1): OBS 33 cannot build against ffmpeg6.
- **O-23** Document `LIBGL_ALWAYS_SOFTWARE` and windowless EGL as supported (priority 2).
