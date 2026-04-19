#!/usr/bin/env bash
# Run Lighthouse against a set of key storefront URLs and drop HTML reports
# into reports/. Requires: npm i -g lighthouse (and a Chrome/Chromium binary).
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root_dir="$(cd "${script_dir}/.." && pwd)"
cd "${root_dir}"

if [[ -f .env ]]; then
  set -a
  # shellcheck disable=SC1091
  source .env
  set +a
fi

BASE_URL="${BASE_URL:-https://mopssys.com}"
OUT="reports/lighthouse-$(date +%Y%m%d-%H%M%S)"
mkdir -p "${OUT}"

if ! command -v lighthouse >/dev/null 2>&1; then
  echo "lighthouse not installed. Install with: npm i -g lighthouse" >&2
  exit 1
fi

# Adjust path= and product_id= to match representative URLs for the store.
PATHS=(
  "/"
  "/index.php?route=product/category&path=20"
  "/index.php?route=product/product&product_id=1"
  "/index.php?route=checkout/cart"
)

for p in "${PATHS[@]}"; do
  safe=$(echo "${p}" | tr '/?&=' '____')
  url="${BASE_URL}${p}"
  echo "==> ${url}"
  lighthouse "${url}" \
    --only-categories=performance,seo,best-practices,accessibility \
    --output=html --output-path="${OUT}/${safe}.html" \
    --chrome-flags="--headless=new --no-sandbox" \
    --quiet || echo "   (failed; continuing)"
done

echo "Reports in: ${OUT}"
