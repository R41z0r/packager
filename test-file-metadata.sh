#!/usr/bin/env bash
# Exercise the packager filters without running a build or contacting a remote.
set -eo pipefail
cd "$(dirname "$0")"
source <(sed -n '/^set_info_file() {/,/^}/p; /^vcs_filter() {/,/^}/p; /^escape_substr() {/,/^}/p' release.sh)
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
si_repo_type=git
si_project_version=1.2.3
git() {
	echo call >> "$fixture/calls"
	case "$*" in
		*--format=%an*) echo 'A & B' ;;
		*--format=%at*) echo 1704067200 ;;
		*--format=%H*) echo abcdef123456 ;;
		*--format=%h*) echo abcdef1 ;;
		*rev-list*) echo 42 ;;
		*) return 1 ;;
	esac
}
file="$fixture/with spaces.lua"
echo '@file-revision@ @file-hash@ @file-abbreviated-hash@ @file-author@ @file-date-iso@ @file-date-integer@ @file-timestamp@' > "$file"
set_info_file "$file"
[[ $(vcs_filter < "$file") == '42 abcdef123456 abcdef1 A & B 2024-01-01T00:00:00Z 20240101000000 1704067200' ]]
: > "$fixture/calls"
echo '@project-version@' > "$file"
set_info_file "$file"
[[ ! -s $fixture/calls && $(vcs_filter < "$file") == 1.2.3 ]]
[[ -z $si_file_revision$si_file_hash$si_file_abbreviated_hash$si_file_author$si_file_date_iso$si_file_date_integer$si_file_timestamp ]]
# A failed scan must not be mistaken for an absent keyword.
grep() { return 2; }
set_info_file "$file"
[[ -s $fixture/calls && $si_file_revision == 42 ]]
