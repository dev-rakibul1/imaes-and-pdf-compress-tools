# Changelog

## 1.0.0 - 2026-07-11

- Initial production release: parallel image/PDF optimization, atomic output,
  progress and ETA, resume, dry-run, logs, reports, documentation, and tests.
- Added separate PDF targets and explicit aggressive `--force-pdf` mode.
- Force-mode PDFs still above target are preserved under `large-pdf/` and no
  longer fail the batch.
- Store runtime logs in the user's XDG state directory so installed commands do
  not require write access to `/usr/local/bin`.
- Replace ineffective force retries with Ghostscript raster-PDF fallback from
  96 to 12 DPI for predictable strict-size results on scanned books.
- Enforce image byte targets with final-size validation and deeper bounded
  JPEG, PNG, and WebP quality/resize fallbacks.
