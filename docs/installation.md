# Installation

## Ubuntu 24.04+

Runtime-এ ImageMagick, Ghostscript, jpegoptim, pngquant, WebP এবং GNU Parallel
লাগবে। এক command-এ dependency ও CLI install করতে repository root থেকে চালান:

```bash
./install.sh --dependencies
```

Without dependency installation, use `./install.sh`. The executable is copied
to `/usr/local/bin/compress-books`; a default user config is created only when
one does not already exist. Override the prefix with `PREFIX=/opt/local`.

Manual dependency installation:

```bash
sudo apt update
sudo apt install imagemagick ghostscript jpegoptim pngquant webp parallel
```

Installed command এবং tools verify করুন:

```bash
compress-books --version
command -v convert identify gs jpegoptim pngquant cwebp parallel
```

Ubuntu 24.04 package-এ ImageMagick 6 হলে `convert` ও `identify`, আর newer
ImageMagick হলে `magick` পাওয়া যেতে পারে। CLI দুই ধরনের installation support
করে। `bc` ও `pv` runtime dependency নয়।

Verify with `compress-books --version`. Remove the executable with
`./uninstall.sh`. Uninstallation deliberately keeps user configuration.

## Development tools

Shell source check করতে optional ShellCheck install করুন:

```bash
sudo apt install shellcheck
shellcheck compress-books install.sh uninstall.sh tests/test-cli.sh
```
