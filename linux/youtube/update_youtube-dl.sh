#!/usr/bin/env bash

export BIN_DIR="bin"

function get_github_dl_links {
    # get_github_dl_links <user> <repository>
    # e.g. 'get_github_dl_links prometheus node_exporter' for 'https://github.com/prometheus/node_exporter'
    REPO="$1/$2" && \
    PAGE="$(curl -s https://api.github.com/repos/${REPO}/releases/latest)" && \
    VER="$(
        echo "${PAGE}" \
        | grep "tag_name" \
        | cut -d ":" -f 2,3 \
        | tr -d '\", '\
    )" && \
    URL="$(
        echo "${PAGE}" \
        | grep "browser_download_url" \
        | grep "${VER}" \
        | cut -d ":" -f 2,3 \
        | tr -d ' \"'\
    )" && \
    echo "${URL}"
}

get_file() {
    echo "Download '${1}' to '${2}' as '${3}'"
    aria2c \
        --continue \
        --dir="${2}" \
        --out="${3}" \
        --file-allocation=none \
        --max-connection-per-server=$(nproc) \
        --split=$(nproc) \
        "${1}";
}

get_file "$(get_github_dl_links "ytdl-org" "youtube-dl" | grep 'youtube-dl$')" "${BIN_DIR}" "youtube-dl"
get_file "$(get_github_dl_links "yt-dlp" "yt-dlp" | grep 'yt-dlp$')" "${BIN_DIR}" "yt-dlp"
get_file "$(get_github_dl_links "quickjs-ng" "quickjs" | grep 'qjs-linux-x86_64')" "${BIN_DIR}" "quickjs"

get_file "$(get_github_dl_links "yt-dlp" "FFmpeg-Builds" | grep 'linux64-gpl.tar.xz$')" "/tmp/" "ffmpeg.tar.xz"
tar -xvf "/tmp/ffmpeg.tar.xz" -C /tmp
find "$(find /tmp -type d -name bin -exec echo "{}" +)" -type f -exec mv "{}" "${BIN_DIR}"/ \;

get_file "$(get_github_dl_links "denoland" "deno" | grep 'deno-x86_64-unknown-linux-gnu.zip$')" "/tmp/" "deno.zip"
unzip -o "/tmp/deno.zip" -d ./bin

get_file "$(get_github_dl_links "oven-sh" "bun" | grep 'bun-linux-x64-baseline-profile.zip$')" "/tmp/" "bun.zip"
unzip -o "/tmp/bun.zip" -d /tmp
mv -v "/tmp/bun-linux-x64-baseline-profile/"* "${BIN_DIR}"/

chmod -Rv +x "${BIN_DIR}"

echo Done
