# Performance

GNU Parallel runs one file per worker. `auto` uses all detected logical CPUs.
For 5,000–10,000 files, put input/output on fast local SSD storage and keep free
space near the original dataset size. On memory-constrained machines use
`--jobs 2` or `--jobs 4`; PDF and high-resolution PNG workers can consume more
memory than JPEG workers.

Run `--dry-run` first to confirm counts and paths. If interrupted, repeat the
same output/options with `--resume`. Avoid placing a custom output directory
inside input; if you do, the currently selected output tree is excluded.
