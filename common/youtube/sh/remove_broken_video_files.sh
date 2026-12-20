#!/usr/bin/env bash

if [[ -z "${1}" || ! -e "${1}" ]]; then
    echo "Error: Target path '${1}' is empty or does not exist." >&2
    exit 1
fi

export SEP="------------------------------------------"
banner() {
    printf "\n%s\n%s\n%s\n" "${SEP}" "$*" "${SEP}"
}
export -f banner

export DIRECTORY="${1}"
banner "Check the directory '${DIRECTORY}'"

check_video() {
    local file="${1}"
    local err
    echo "Check '${file}'"
    err="$(
        ffmpeg \
            -nostdin \
            -v error \
            -xerror \
            -threads 1 \
            -i "${file}" \
            -map 0:v? \
            -map 0:a? \
            -f null \
            - \
            2>&1
    )"

    if [ -n "$err" ]
        then
        banner "Delete broken file: '${file}' based on the output: '${err}'"
        # rm -fv -- "${file}"
        else
        echo "Skip good file: '${file}'"
    fi
}
export -f check_video

find "${DIRECTORY}" \
    -type f \( -iname "*.mkv" -o -iname "*.mp4" -o -iname "*.webm" \) \
    -print0 \
| xargs -0 -n 1 -P "$(nproc)" bash -c 'check_video "$@"' _
