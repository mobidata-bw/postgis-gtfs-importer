#!/usr/bin/env bash
set -e
set -u
set -E # abort if subshells fail
set -o pipefail

source "$(dirname "$(realpath "$0")")/lib.sh"

# shellcheck disable=SC2016
ua="${GTFS_DOWNLOAD_USER_AGENT:?'missing/empty $GTFS_DOWNLOAD_USER_AGENT'}"
# shellcheck disable=SC2016
gtfs_url="${GTFS_DOWNLOAD_URL:?'missing/empty $GTFS_DOWNLOAD_URL'}"

if [ "$verbose" != false ]; then
	set -x # enable xtrace
fi

print_bold "Downloading the GTFS feed from $GTFS_DOWNLOAD_URL."

curl_mirror_flags=()
if [ "$verbose" = true ]; then
	curl_mirror_flags+=('--debug-curl')
fi
# e.g. CURL_MIRROR_ADDITIONAL_ARGS='--header X-Foo:\ Bar'
read -a curl_additional_args <<< "${CURL_MIRROR_ADDITIONAL_ARGS:-}"

mkdir -p "$gtfs_tmp_dir"

# custom curl-based HTTP mirroring/download script
# > curl-mirror [--tmp-prefix …] [--log-level …] <url> <dest-path> [-- curl-opts...]
# see https://gist.github.com/derhuerst/745cf09fe5f3ea2569948dd215bbfe1a
	# --times \
curl-mirror \
	--tmp-prefix "$zip_path.mirror-" \
	"$gtfs_url" "$zip_path" \
	"${curl_mirror_flags[@]}" \
	-- \
	-H "User-Agent: $ua" \
	"${curl_mirror_additional_args[@]}"
