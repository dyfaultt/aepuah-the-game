#!/bin/zsh
# Both Mac-hosted exporters pass a clean staging folder and a new ZIP path.
set -eu
stage="${1:A}"
archive="${2:A}"
cd "${0:A:h:h}"
mkdir "$stage/licenses"
cp game/art/Anton-LICENSE.txt "$stage/licenses/"
cp game/companions/LICENSE.txt "$stage/licenses/Companions-LICENSE.txt"
cp heroic/blender/neutral/NOTICE.md "$stage/licenses/Neutral-head-NOTICE.md"
cp "${3:-tools/lan-readme.txt}" "$stage/README.txt"
cd "$stage"
COPYFILE_DISABLE=1 zip -q -X -y -r "$archive" .
unzip -tq "$archive"
