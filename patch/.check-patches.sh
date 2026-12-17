#!/bin/bash
#                              _   _ ____  _
#                          ___| | | |  _ \| |
#                         / __| | | | |_) | |
#                        | (__| |_| |  _ <| |___
#                         \___|\___/|_| \_\_____|

set -euo pipefail

readonly BASE_DIR="$(realpath "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/..")"
if [[ -z "${BASE_DIR}" ]]; then
	echo "Failed to determine the base directory!"
	exit 1
fi

readonly CURL_VER="$(grep -m1 -oP '\bMY_VERSION=\K\S*' "${BASE_DIR}/build.sh")"
if [[ -z "${CURL_VER}" ]]; then
	echo "Failed to determine the cURL version!"
	exit 1
fi

readonly TEMP_DIR="$(mktemp -d)"
trap "rm -rf \"${TEMP_DIR}\"" EXIT

function do_patch() {
	test -n "${1}"
	printf "\e[96m[${1}]\e[0m\n"
	patch --fuzz=0 -p1 -b < "${BASE_DIR}/patch/${1}"
}

curl --proto '=https' --tlsv1.2 -sSf "https://curl.se/download/curl-${CURL_VER}.tar.gz" | tar -C "${TEMP_DIR}" --strip-components=1 -xz
pushd "${TEMP_DIR}"

do_patch "curl_configure.diff"
do_patch "curl_getenv.diff"
do_patch "curl_threads.diff"
do_patch "curl_fopen.diff"
do_patch "curl_easy_lock.diff"
do_patch "curl_rand.diff"
do_patch "curl_tool_doswin.diff"
do_patch "curl_tool_getparam.diff"
do_patch "curl_tool_operate.diff"
do_patch "curl_tool_parsecfg.diff"
do_patch "curl_tool_util.diff"
do_patch "curl_ssh_setopts.diff"

popd
printf "\e[92mAll patches applied successfully.\e[0m\n"
