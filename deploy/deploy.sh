#!/usr/bin/env bash
# Put a commit of main on https://www.moemacollection.com. CI must have published its image.
#   deploy/deploy.sh [ref]     default: origin/main
# Roll back: run it again with an older commit of main.
# Old images stay on the VPS (about 300 MB each); clear them by hand when the disk needs it.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
sha=$(git rev-parse "${1:-origin/main}^{commit}")
dir=moema
vps() { ssh -o BatchMode=yes -o ClearAllForwardings=yes rahardjo-coolify "$@"; }

vps "sudo docker pull -q ghcr.io/iqbalraihanfr/moema:sha-$sha"
git archive "$sha" deploy | vps "tar -C ~/$dir --strip-components=1 -xf -"
vps "cd ~/$dir && sed -i 's/^SHA=.*/SHA=$sha/' .env && sudo docker compose up -d --wait &&
  sudo install -m 644 -o root cron /etc/cron.d/moema"
curl -4fsS --retry 10 --retry-all-errors -o /dev/null -w "live %{http_code} $sha\n" https://www.moemacollection.com/robots.txt
