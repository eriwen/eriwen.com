#!/usr/bin/env bash
set -euo pipefail

BUCKET="${S3_BUCKET:-www.eriwen.com}"
DISTRIBUTION_ID="${CLOUDFRONT_DISTRIBUTION_ID:-E1DBFHSZYGNG6X}"
DRY_RUN=""

if [[ "${1:-}" == "--dry-run" ]]; then
  DRY_RUN="--dryrun"
  echo "==> Dry run mode enabled (no files will be uploaded or invalidated)"
fi

echo "==> Building site with Hugo"
rm -rf public
hugo --gc --minify

echo "==> Syncing fingerprinted stylesheets and scripts to s3://${BUCKET}/"
aws s3 sync public/stylesheets/ "s3://${BUCKET}/stylesheets/" \
  --cache-control "public, max-age=31536000, immutable" \
  ${DRY_RUN}

aws s3 sync public/js/ "s3://${BUCKET}/js/" \
  --cache-control "public, max-age=31536000, immutable" \
  ${DRY_RUN}

aws s3 sync public/javascripts/ "s3://${BUCKET}/javascripts/" \
  --cache-control "public, max-age=31536000" \
  ${DRY_RUN}

echo "==> Syncing images to s3://${BUCKET}/images/"
aws s3 sync public/images/ "s3://${BUCKET}/images/" \
  --cache-control "public, max-age=31536000" \
  ${DRY_RUN}

echo "==> Syncing HTML, feeds, and remaining static files to s3://${BUCKET}/"
# Deliberately omits --delete so legacy S3-only paths (e.g. cheqlist/, video/) remain live
aws s3 sync public/ "s3://${BUCKET}/" \
  --exclude "stylesheets/*" \
  --exclude "js/*" \
  --exclude "javascripts/*" \
  --exclude "images/*" \
  --cache-control "public, max-age=300" \
  ${DRY_RUN}

if [[ -z "${DRY_RUN}" ]]; then
  echo "==> Creating CloudFront invalidation for ${DISTRIBUTION_ID}"
  aws cloudfront create-invalidation \
    --distribution-id "${DISTRIBUTION_ID}" \
    --paths "/*"
else
  echo "==> Skipping CloudFront invalidation (dry run)"
fi

echo "==> Done!"
