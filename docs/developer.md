# Developer guide

The project targets Bash 4.4+ with strict mode. The main process validates CLI
and config, scans with NUL-delimited paths, then exports isolated optimizer
functions to GNU Parallel. Workers write atomic outputs and one tab-separated
result file each; the parent aggregates them without shared counters or locks.

Quality gates:

```bash
shellcheck compress-books install.sh uninstall.sh tests/test-cli.sh
bash -n compress-books install.sh uninstall.sh tests/test-cli.sh
tests/test-cli.sh
```

Keep file handling quoted and NUL-safe. New formats require validation,
optimizer, scanner classification, documentation, and tests. Do not write into
the source tree. Release changes belong in `CHANGELOG.md`.
