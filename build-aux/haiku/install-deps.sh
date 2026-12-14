#!/bin/bash
# Installs the packages needed to build OBS Studio on Renga (x86_64): Renga's own (RengaPorts) where Renga
# ships one, HaikuPorts for the rest. Never installs a replacement for a Renga package.
# Usage: build-aux/haiku/install-deps.sh [--optional]

set -u

# Notes on the list:
#  - Mesa: Renga's mesa 26.3 and libglvnd 1.7 (RengaPorts, in the image since batch 15). OBS renders through
#    its EGL vendor (mesa_eglvnd): Zink on the GPU, or llvmpipe for the software renderer. There is no OSMesa
#    any more, and mesa_swpipe is gone.
#  - FFmpeg: OBS 33 requires FFmpeg 8 (find_package(FFmpeg 8.0)). Renga's image carries ffmpeg6 6.1.6 for the
#    system's own use; ffmpeg8 comes from HaikuPorts and its libraries live next to ffmpeg6's (different
#    sonames). See RENGA-REQUESTS.md, O-22. If pkgman reports a conflict between ffmpeg6_devel and
#    ffmpeg8_devel, uninstall ffmpeg6_devel (only the headers; ffmpeg6 itself stays).
REQUIRED=(
	cmake ninja pkgconfig
	ffmpeg8_devel x264_devel jansson_devel curl_devel mbedtls3_devel zlib_devel uthash
	qt6_base_devel qt6_svg_devel
	haiku_devel
	mesa_devel mesa_eglvnd libglvnd_devel
	freetype_devel fontconfig_devel
	nlohmann_json libdatachannel_devel
)

# Scripting (Lua/Python), the noise suppression filters, the VLC video source and the browser source/docks
# (build.sh turns off whatever is missing). cmd:python3 is whichever Python HaikuPorts currently installs as
# the default python3 (3.14 at the time of writing); its headers come with the main package.
RECOMMENDED=(
	luajit_devel swig cmd:python3
	speexdsp_devel rnnoise_devel
	vlc_devel
	haikuwebkit_devel
)

# FDK AAC encoder (Asio, WebSocket++, qrcodegen, SRT and RIST are bundled in deps/)
OPTIONAL=(
	fdk_aac_devel
)

echo "==> Installing required packages"
if ! pkgman install -y "${REQUIRED[@]}"; then
	# pkgman rejects the whole list if one name is unknown; retry one by one to find out which
	echo "==> Retrying the required packages one at a time"
	failed=()
	for p in "${REQUIRED[@]}"; do
		pkgman install -y "$p" || failed+=("$p")
	done
	if [ ${#failed[@]} -gt 0 ]; then
		echo "!! These required packages could not be installed: ${failed[*]}" >&2
		echo "!! Run 'pkgman refresh' and try again; if a name is reported as not found, report it." >&2
		exit 1
	fi
fi

echo "==> Installing recommended packages (one at a time, failures are not fatal)"
for p in "${RECOMMENDED[@]}"; do
	pkgman install -y "$p" || echo "!! could not install $p (the matching feature will be disabled)"
done

if [ "${1:-}" = "--optional" ]; then
	echo "==> Installing optional packages"
	for p in "${OPTIONAL[@]}"; do
		pkgman install -y "$p" || echo "!! could not install $p"
	done
fi

echo "==> Done"
