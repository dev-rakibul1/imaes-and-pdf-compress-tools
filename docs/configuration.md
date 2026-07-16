# Installation ও Configuration Guide

এই document অনুসরণ করলে নতুন Ubuntu laptop/PC-তে BoiForest Media Optimizer
সম্পূর্ণভাবে setup করে image 1 MB এবং PDF 2 MB target-এ compress করতে পারবেন।

## ১. Laptop/PC requirements

### Operating system

- Ubuntu 24.04 বা পরবর্তী version
- 64-bit processor
- Bash 4.4 বা পরবর্তী version
- Package install করার জন্য internet connection ও `sudo` access

### Recommended hardware

| কাজের পরিমাণ | RAM | CPU | Free disk space |
|---|---:|---:|---:|
| 500 file পর্যন্ত | 4 GB | 2 cores | Input folder-এর অন্তত 1 গুণ |
| 1,000–5,000 file | 8 GB | 4 cores | Input folder-এর অন্তত 1–1.5 গুণ |
| 5,000–10,000 file | 16 GB+ | 8 cores+ | Input folder-এর অন্তত 1.5 গুণ |

SSD ব্যবহার করলে scanning ও compression দ্রুত হবে। কম RAM থাকলে `--jobs 2`
ব্যবহার করুন।

## ২. কী কী software/tool install থাকতে হবে

| Ubuntu package | Command/tool | কাজ |
|---|---|---|
| `imagemagick` | `magick` অথবা `convert`, `identify` | Image validate, rotate, metadata remove, resize |
| `ghostscript` | `gs` | PDF validate ও compress |
| `jpegoptim` | `jpegoptim` | JPEG optimize ও metadata remove |
| `pngquant` | `pngquant` | PNG quantization ও compression |
| `webp` | `cwebp` | WebP compression/conversion |
| `parallel` | `parallel` | সব CPU core-এ parallel processing |
| `coreutils` | `stat`, `numfmt`, `readlink` | File size, path ও report operations |
| Bash | `bash` | মূল CLI চালানো |

`bc` এবং `pv` এই application-এর জন্য প্রয়োজন নেই। `shellcheck` শুধু developer
দের optional code-quality tool; সাধারণ compression-এর জন্য এটি লাগবে না।

## ৩. সবচেয়ে সহজ installation

Terminal খুলতে `Ctrl + Alt + T` চাপুন। তারপর:

```bash
cd /home/rakibul/image_compress
./install.sh --dependencies
```

এই command:

1. Ubuntu package list update করবে।
2. প্রয়োজনীয় সব optimizer install করবে।
3. CLI-টি `/usr/local/bin/compress-books`-এ install করবে।
4. User configuration directory তৈরি করবে।

Password চাইলে Ubuntu login password লিখে Enter চাপুন। Password লেখার সময়
terminal-এ কিছু দেখা না যাওয়া স্বাভাবিক।

## ৪. Manual installation

Installer ব্যবহার না করতে চাইলে:

```bash
sudo apt update
sudo apt install imagemagick ghostscript jpegoptim pngquant webp parallel
```

তারপর project directory থেকে:

```bash
./install.sh
```

## ৫. Installation ঠিক হয়েছে কিনা পরীক্ষা

একসঙ্গে সব প্রধান command check করুন:

```bash
compress-books --version
command -v identify
command -v gs
command -v jpegoptim
command -v pngquant
command -v cwebp
command -v parallel
```

প্রতিটি `command -v` একটি path দেখালে tool install আছে। ImageMagick version
check করতে:

```bash
convert --version
```

Newer ImageMagick installation-এ প্রয়োজনে:

```bash
magick --version
```

Application ImageMagick 6-এর `convert` এবং newer version-এর `magick`—দুটিই
support করে।

## ৬. Configuration file কোথায়

Project checkout থেকে সরাসরি চালালে:

```text
/home/rakibul/image_compress/config.conf
```

Install করা command-এর user configuration:

```text
~/.config/boiforest-media-optimizer/config.conf
```

Terminal থেকে installed config edit করতে:

```bash
nano ~/.config/boiforest-media-optimizer/config.conf
```

Save করতে `Ctrl + O`, Enter এবং বের হতে `Ctrl + X` চাপুন।

## ৭. Recommended configuration

Images 1 MB এবং PDFs 2 MB target-এর জন্য config file-এ রাখুন:

```ini
MAX_SIZE=1048576
PDF_MAX_SIZE=2097152
JPEG_QUALITY=85
MAX_WIDTH=1400
PDF_PROFILE=ebook
FORCE_PDF=false
OUTPUT_SUFFIX=_compressed
PARALLEL_JOBS=auto
```

এই configuration project-এর default হিসেবেও দেওয়া আছে। তাই সাধারণত config
edit না করেও সরাসরি compression করা যাবে।

## ৮. প্রতিটি setting-এর কাজ

| Setting | Default | ব্যাখ্যা |
|---|---:|---|
| `MAX_SIZE` | `1048576` | JPG/JPEG/PNG/WebP-এর best-effort target; 1 MiB |
| `PDF_MAX_SIZE` | `2097152` | PDF-এর আলাদা best-effort target; 2 MiB |
| `JPEG_QUALITY` | `85` | JPEG/WebP initial quality; valid range 1–100 |
| `MAX_WIDTH` | `1400` | Quality কমিয়েও বড় থাকলে প্রথম resize width |
| `PDF_PROFILE` | `ebook` | PDF quality/size profile |
| `FORCE_PDF` | `false` | Aggressive PDF downsampling চালু/বন্ধ করে |
| `OUTPUT_SUFFIX` | `_compressed` | Automatic output folder suffix |
| `PARALLEL_JOBS` | `auto` | `auto` হলে সব logical CPU core ব্যবহার হবে |

Size value bytes অথবা readable unit-এ লেখা যায়:

```ini
MAX_SIZE=1M
PDF_MAX_SIZE=2M
```

Supported examples: `500K`, `800K`, `1M`, `2M`, `2MB`।

## ৯. PDF profile configuration

| Profile | Compression | Quality | কখন ব্যবহার করবেন |
|---|---|---|---|
| `screen` | সবচেয়ে বেশি | কম | PDF খুব ছোট করা জরুরি হলে |
| `ebook` | balanced | ভালো | Website/book upload; recommended |
| `printer` | কম | উন্নত | Printing |
| `prepress` | সবচেয়ে কম | সর্বোচ্চ | Professional printing/archive |

প্রথমে `ebook` ব্যবহার করুন। PDF 2 MB-এর ওপরে থাকলে `screen` চেষ্টা করুন।
Strict 2 MB target দরকার হলে `FORCE_PDF=true` ব্যবহার করা যায়। এতে PDF-এর
image quality ও readability কমতে পারে; safe default হলো `false`।

## ১০. আপনার জন্য প্রয়োজনীয় command

Images 1 MB এবং PDFs 2 MB target করতে:

```bash
compress-books "/আপনার/books-folder/path" \
  --max-size 1M \
  --pdf-max-size 2M \
  --pdf-profile ebook
```

উদাহরণ:

```bash
compress-books "/home/rakibul/Downloads/umed prokashon" \
  --max-size 1M \
  --pdf-max-size 2M \
  --pdf-profile ebook
```

Folder path-এ space থাকলে অবশ্যই double quote ব্যবহার করুন। Output হবে:

```text
/home/rakibul/Downloads/umed prokashon_compressed
```

## ১১. শুধু PDF compress

```bash
compress-books "/আপনার/PDF-folder/path" \
  --pdf-max-size 2M \
  --pdf-profile ebook
```

আরও শক্তিশালী PDF compression:

```bash
compress-books "/আপনার/PDF-folder/path" \
  --pdf-max-size 2M \
  --pdf-profile screen \
  --force-pdf
```

Force mode target না পাওয়া পর্যন্ত 96 থেকে 12 DPI raster-PDF steps চেষ্টা করে।
Target সম্ভব না হলে সর্বশেষ compressed PDF `OUTPUT/large-pdf/` directory-তে
যায়, `Large PDFs` count বাড়ে এবং batch পরের PDF process করে; file failed হয় না।

## ১২. শুধু images compress

```bash
compress-books "/আপনার/image-folder/path" --max-size 1M
```

## ১৩. CLI option বনাম config

Priority order:

1. Built-in default
2. Configuration file
3. CLI option—সর্বোচ্চ priority

Config-এ PDF 2 MB থাকলেও নিচের command শুধু সেই run-এর জন্য 3 MB ব্যবহার করবে:

```bash
compress-books ~/books --pdf-max-size 3M
```

অন্য config file ব্যবহার করতে:

```bash
compress-books ~/books --config /path/to/config.conf
```

Unknown config key warning দেখাবে। নিরাপত্তার জন্য shell command, expression এবং
space-containing value config থেকে execute/accept করা হয় না।

## ১৪. কম RAM বা CPU configuration

4 GB RAM বা পুরোনো PC:

```ini
PARALLEL_JOBS=2
```

8 GB RAM:

```ini
PARALLEL_JOBS=4
```

ভালো CPU/RAM থাকলে:

```ini
PARALLEL_JOBS=auto
```

একটি run-এর জন্য config না বদলে:

```bash
compress-books ~/books --jobs 2
```

## ১৫. প্রথমে dry-run

কোনো compressed output না লিখে file count ও plan দেখতে:

```bash
compress-books "/আপনার/books-folder/path" \
  --max-size 1M \
  --pdf-max-size 2M \
  --dry-run
```

## ১৬. গুরুত্বপূর্ণ তথ্য

- Original file কখনো modify হয় না।
- Output আলাদা `_compressed` folder-এ যায়।
- Unsupported file skip হয়।
- Corrupt file failed হিসেবে report হয়; পুরো batch বন্ধ হয় না।
- 1 MB/2 MB limit best-effort। Minimum readable/visual quality-এর পরেও complex
  image বা বড় scanned PDF target-এর ওপরে থাকতে পারে।
- Interrupted run একই options-এর সঙ্গে `--resume` দিয়ে চালানো যায়।

## ১৭. Log file location

Run report-এর log সাধারণ user-এর writable state directory-তে থাকে:

```text
~/.local/state/boiforest-media-optimizer/logs/
```

`XDG_STATE_HOME` set করা থাকলে `${XDG_STATE_HOME}/boiforest-media-optimizer/logs/`
ব্যবহার হবে। `/usr/local/bin/logs`-এ কোনো directory তৈরির প্রয়োজন নেই।


compress-books "/home/rakibul/Downloads/umed prokashon/উমেদ শর্ট পিডিএফ" --pdf-max-size 2M --pdf-profile screen --force-pdf
