# eriwen.com

Static website for [www.eriwen.com](https://www.eriwen.com), built with [Hugo](https://gohugo.io) and hosted on AWS S3 + CloudFront.

## Prerequisites

- [Hugo](https://gohugo.io/installation/) (`brew install hugo`)
- [AWS CLI](https://aws.amazon.com/cli/) configured with permissions for the `www.eriwen.com` S3 bucket and CloudFront distribution `E1DBFHSZYGNG6X` (only required for deploying)

## Repository Layout

```text
.
├── hugo.toml           # Site config, permalinks, taxonomies, GA4, Atom feed
├── content/
│   ├── archives.md     # /archives/ page
│   └── posts/          # Blog posts (Markdown; migrated posts pin exact `url`)
├── layouts/            # HTML & Atom templates (homepage, posts, archives, categories, 404)
├── assets/
│   ├── css/            # Stylesheets bundled, minified, and fingerprinted via Hugo Pipes
│   └── js/             # Custom JS minified and fingerprinted via Hugo Pipes
├── static/             # Copied as-is to site root (images, favicon, robots.txt, stacktrace.min.js)
├── archetypes/         # Front-matter template for `hugo new`
└── deploy.sh           # Build, S3 sync, and CloudFront invalidation script
```

## Common Operations

### Local preview

```bash
hugo server
```

Include draft posts while writing:

```bash
hugo server -D
```

### Build

```bash
hugo --gc --minify
```

Output is written to `public/` (gitignored).

### Create a new post

```bash
hugo new content posts/$(date +%Y-%m-%d)-my-post-slug.md
```

Edit the generated file in `content/posts/`, set `categories`, and remove `draft: true` when ready to publish. New posts default to `/posts/<slug>/`, or set `url: "/<category>/<slug>/"` in front matter to match the legacy URL format.

### Deploy

Preview what will be uploaded without modifying S3 or CloudFront:

```bash
./deploy.sh --dry-run
```

Build and deploy live:

```bash
./deploy.sh
```

`deploy.sh` builds with `hugo --gc --minify`, syncs `public/` to `s3://www.eriwen.com/` (long `Cache-Control` for fingerprinted CSS/JS and images, 5-minute cache for HTML/feeds), and invalidates CloudFront (`E1DBFHSZYGNG6X`, `/*`). It intentionally omits `--delete` so legacy S3-only paths remain live.

You can override the target bucket or distribution via `S3_BUCKET` and `CLOUDFRONT_DISTRIBUTION_ID`.
