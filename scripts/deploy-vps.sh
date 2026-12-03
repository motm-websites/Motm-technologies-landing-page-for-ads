#!/usr/bin/env bash
set -Eeuo pipefail

REPO="/var/www/Motm-technologies-landing-page-for-ads"
WEB="/var/www/motm-ads-preview"
API="/opt/motm-ads-lead"
BRANCH="main"

cd "$REPO"

npm ci --prefix "$REPO/server"
npm test --prefix "$REPO/server"

# Copy only public website files; do not touch other projects.
rsync -a "$REPO/index.html" "$REPO/favicon-motm.png" \
  "$REPO/logo-mark.png" "$WEB/"
rsync -a --delete "$REPO/images/" "$WEB/images/"
rsync -a --delete "$REPO/insights/" "$WEB/insights/"
rsync -a --delete "$REPO/case-studies/" "$WEB/case-studies/"
# QuickSEO pages. Without this line new pages were committed to GitHub but
# never copied to the live site, so they stayed "not found".
if [ -d "$REPO/pseo-pages" ]; then
  mkdir -p "$WEB/pseo-pages"
  rsync -a "$REPO/pseo-pages/" "$WEB/pseo-pages/"
  echo "Copied QuickSEO pages: $(ls "$REPO/pseo-pages" | grep -c "\.html$")"
fi

# Copy root-level SEO and Google verification files.
install -m 0644 "$REPO/sitemap.xml" "$REPO/robots.txt" "$REPO/google8a75b9f8d97a9f01.html" "$WEB/"

# Update only this project's API code and dependencies.
install -o root -g root -m 0644 "$REPO/server/lead-server.js" "$API/lead-server.js"
install -o root -g root -m 0644 "$REPO/server/package.json" "$API/package.json"
install -o root -g root -m 0644 "$REPO/server/package-lock.json" "$API/package-lock.json"
npm ci --omit=dev --prefix "$API"

systemctl restart motm-ads-lead
sleep 2
systemctl is-active --quiet motm-ads-lead
curl -fsS --max-time 10 http://127.0.0.1:8788/api/health

echo
echo "Deployment completed successfully."
