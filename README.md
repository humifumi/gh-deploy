# gh-pages Docker deploy

Build image:

```bash
docker build -t gh-pages-deploy .
```

Deploy a local folder to this repository's `gh-pages` branch:

```bash
docker run --rm \
  -v "$PWD:/workspace" \
  -e GITHUB_REPOSITORY="owner/repo" \
  -e ACCESS_TOKEN="ghp_xxx" \
  gh-pages-deploy /workspace/dist
```

If the mounted `/workspace` is already a git repository and its `origin` remote can push, you can omit `GITHUB_REPOSITORY` and `ACCESS_TOKEN`.

Optional environment variables:

- `TARGET_BRANCH`: default `gh-pages`
- `COMMIT_MESSAGE`: default `Auto deploy to gh-pages`
- `CNAME`: writes a `CNAME` file
- `TARGET_LINK`: full git remote URL, overrides `GITHUB_REPOSITORY` + `ACCESS_TOKEN`
- `REPOSITORY_URL`: fallback full git remote URL
