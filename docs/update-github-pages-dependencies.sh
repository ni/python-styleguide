#!/usr/bin/env bash
# Must be run on Linux with Docker installed; Git Bash and WSL are not supported.
set -euo pipefail

if ! command -v docker >/dev/null 2>&1; then
  echo "Docker is required. Install Docker and retry." >&2
  exit 1
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd -- "${script_dir}/.." && pwd)"

docker_image="$(awk '$1 == "FROM" { print $2; exit }' "${script_dir}/Dockerfile")"

if [[ -z "${docker_image}" ]]; then
  echo "Could not find a base image in ${script_dir}/Dockerfile." >&2
  exit 1
fi

echo "Updating GitHub Pages gems and building the site in ${docker_image}..."

docker run --rm \
  --mount "type=bind,source=${repo_root},target=/workspace" \
  --workdir /workspace/docs \
  "${docker_image}" \
  sh -euc '
    apk add --no-cache build-base linux-headers libxml2-dev libxslt-dev libffi-dev openssl-dev zlib-dev
    gem update --system
    gem install bundler --no-document
    bundle update --bundler
    bundle update --all
    bundle exec jekyll build --destination /tmp/github-pages-site
  '

echo "Gemfile.lock is updated and the GitHub Pages build succeeded."