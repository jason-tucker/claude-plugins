#!/usr/bin/env bash
# Mirror SRC_DIR into the wiki repo at WIKI_URL (branch WIKI_BRANCH).
set -euo pipefail
: "${SRC_DIR:?}" "${WIKI_URL:?}" "${SOURCE_SHA:?}"
WIKI_BRANCH="${WIKI_BRANCH:-master}"
REPO_LABEL="${REPO_LABEL:-this repository}"
[ -d "$SRC_DIR" ] || { echo "::error::Source folder '$SRC_DIR' not found."; exit 1; }
[ -f "$SRC_DIR/Home.md" ] || { echo "::error::$SRC_DIR/Home.md is missing; refusing to mirror (it would wipe the wiki)."; exit 1; }

# Token (CI only) is read from WIKI_TOKEN at run time; never placed in argv or URL.
cred=()
if [ -n "${WIKI_TOKEN:-}" ]; then
  cred=(-c credential.helper= -c 'credential.helper=!f() { echo username=x-access-token; echo "password=${WIKI_TOKEN}"; }; f')
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

if ! git "${cred[@]}" ls-remote --exit-code --heads "$WIKI_URL" "$WIKI_BRANCH" >/dev/null 2>&1; then
  echo "::error::The wiki for $REPO_LABEL does not exist yet (no '$WIKI_BRANCH' branch at the wiki remote). Open the repository's Wiki tab, click 'Create the first page', save it, then re-run this workflow."
  exit 1
fi

git "${cred[@]}" clone --quiet --depth 1 --branch "$WIKI_BRANCH" "$WIKI_URL" "$work/wiki"
cd "$work/wiki"

# Mirror: remove everything except .git, then copy the source tree.
find . -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -R "$SRC_DIR"/. .

git add -A
if git diff --cached --quiet; then
  echo "Wiki already matches $SOURCE_SHA; nothing to commit."
  exit 0
fi

git -c user.name='github-actions[bot]' \
    -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
    commit --quiet -m "Sync wiki from ${SOURCE_SHA}"
if ! git "${cred[@]}" push --quiet origin "$WIKI_BRANCH:$WIKI_BRANCH"; then
  echo "::error::Push to the wiki was refused. If GITHUB_TOKEN lacks wiki write access, add a fine-grained token secret WIKI_PUSH_TOKEN (Contents: read and write on this repo)."
  exit 1
fi
echo "Wiki updated from $SOURCE_SHA."
