#!/bin/sh
# Lint every QML file of the shell with qmllint.
#
# Quickshell resolves `import qs.<dir>` itself at runtime; qmllint does not.
# This script copies the shell into a temporary `qs` module tree, writes a
# qmldir per directory (singletons marked as such), and lints from there.
#
# Usage: scripts/qmllint.sh [shell-dir]
# Env:   QS_QML_PATH  Quickshell's QML import dir (…/lib/qt-6/qml). In the dev
#                     shell it is found from the `quickshell` binary on PATH.
set -eu

root=${1:-shell}

if [ -z "${QS_QML_PATH:-}" ] && command -v quickshell >/dev/null 2>&1; then
	QS_QML_PATH=$(dirname "$(dirname "$(readlink -f "$(command -v quickshell)")")")/lib/qt-6/qml
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp/qs"
cp -r "$root"/. "$tmp/qs/"
chmod -R u+w "$tmp/qs"

find "$tmp/qs" -type d | while read -r dir; do
	module=$(printf 'qs%s' "${dir#"$tmp/qs"}" | tr / .)
	{
		echo "module $module"
		for f in "$dir"/*.qml; do
			[ -e "$f" ] || continue
			name=$(basename "$f" .qml)
			if grep -q '^pragma Singleton' "$f"; then
				echo "singleton $name 1.0 $name.qml"
			else
				echo "$name 1.0 $name.qml"
			fi
		done
	} >"$dir/qmldir"
done

# Qt's own modules (QtQuick…) live next to the qmllint binary.
qt_qml=$(dirname "$(dirname "$(readlink -f "$(command -v qmllint)")")")/lib/qt-6/qml

# PanelWindow/FloatingWindow are built by a Quickshell factory and are marked
# uncreatable in its qmltypes: a false positive.
set -- --max-warnings 0 --uncreatable-type disable -I "$tmp" -I "$qt_qml"
[ -n "${QS_QML_PATH:-}" ] && set -- "$@" -I "$QS_QML_PATH"

# shellcheck disable=SC2046
qmllint "$@" $(find "$tmp/qs" -name '*.qml')
