#!/usr/bin/env bash

set -euo pipefail

SOURCE_DIR="${1:-${SOURCE_DIR:-}}"
WORKSPACE_DIR="${GITHUB_WORKSPACE:-/workspace}"
TARGET_BRANCH="${TARGET_BRANCH:-gh-pages}"
COMMIT_MESSAGE="${COMMIT_MESSAGE:-Auto deploy to gh-pages}"
GIT_USER_NAME="${GIT_USER_NAME:-${GITHUB_ACTOR:-github-actions[bot]}}"
GIT_USER_EMAIL="${GIT_USER_EMAIL:-${GITHUB_ACTOR:-github-actions[bot]}@users.noreply.github.com}"

if [[ -z "$SOURCE_DIR" ]]; then
  echo "Usage: deploy-gh-pages <source-dir>"
  echo "Or set SOURCE_DIR."
  exit 1
fi

if [[ ! -d "$SOURCE_DIR" ]]; then
  echo "Source directory does not exist: $SOURCE_DIR"
  exit 1
fi

if [[ -n "${TARGET_LINK:-}" ]]; then
  DEPLOY_REPO="$TARGET_LINK"
elif [[ -n "${GITHUB_REPOSITORY:-}" && -n "${ACCESS_TOKEN:-}" ]]; then
  DEPLOY_REPO="https://x-access-token:${ACCESS_TOKEN}@github.com/${GITHUB_REPOSITORY}.git"
elif [[ -n "${REPOSITORY_URL:-}" ]]; then
  DEPLOY_REPO="$REPOSITORY_URL"
elif git -C "$WORKSPACE_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  DEPLOY_REPO="$(git -C "$WORKSPACE_DIR" remote get-url origin)"
else
  echo "Set TARGET_LINK, or set GITHUB_REPOSITORY + ACCESS_TOKEN, or set REPOSITORY_URL."
  exit 1
fi

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

echo "==> Deploy source: $SOURCE_DIR"
echo "==> Target branch: $TARGET_BRANCH"

cp -a "$SOURCE_DIR"/. "$WORK_DIR"/
cd "$WORK_DIR"

git config --global --add safe.directory "*"
git init
git config user.name "$GIT_USER_NAME"
git config user.email "$GIT_USER_EMAIL"

if [[ -n "${CNAME:-}" ]]; then
  echo "$CNAME" > CNAME
fi

if [[ -z "$(git status --porcelain)" ]]; then
  echo "Nothing to deploy."
  exit 0
fi

git add .
git commit -m "$COMMIT_MESSAGE"
git branch -M deploy
git push --force "$DEPLOY_REPO" deploy:"$TARGET_BRANCH"

echo "Successfully deployed to $TARGET_BRANCH."
