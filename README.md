# BoiForest Media Optimizer

`BoiForest Media Optimizer` হলো Ubuntu 24.04+ এর জন্য তৈরি একটি batch image ও
PDF compression CLI। একটি command দিয়ে হাজার হাজার বইয়ের cover, page image এবং
PDF recursively optimize করা যায়। Original file কখনো edit বা overwrite করা হয়
না।

## একদম নতুন ব্যবহারকারী: Terminal-এ কী লিখবেন

কোনো technical knowledge প্রয়োজন নেই। নিচের commandগুলো একটির পর একটি
copy-paste করুন।

### ধাপ ১: Terminal খুলুন

Ubuntu-তে `Ctrl + Alt + T` চাপুন।

### ধাপ ২: Project folder-এ প্রবেশ করুন

```bash
cd /home/rakibul/image_compress
```

### ধাপ ৩: প্রথমবার tool install করুন

```bash
./install.sh --dependencies
```

Ubuntu password চাইলে আপনার login password লিখে Enter চাপুন। Password লেখার
সময় terminal-এ কোনো অক্ষর বা `*` দেখা যাবে না—এটি স্বাভাবিক। Installation শুধু
প্রথমবার করতে হবে।

### ধাপ ৪: আপনার image/PDF folder compress করুন

ধরুন আপনার fileগুলো এই folder-এ আছে:

```text
/home/rakibul/Pictures/books
```

তাহলে terminal-এ লিখুন:

```bash
compress-books /home/rakibul/Pictures/books
```

কাজ শেষ হলে compressed file এখানে পাওয়া যাবে:

```text
/home/rakibul/Pictures/books_compressed
```

Original `/home/rakibul/Pictures/books` folder সম্পূর্ণ অপরিবর্তিত থাকবে।

### আপনার folder-এর নামে space থাকলে

Path-টি double quote-এর মধ্যে লিখুন। যেমন:

```bash
compress-books "/home/rakibul/Pictures/My Books"
```

Tip: File Manager থেকে folder-টি terminal-এর ওপর drag-and-drop করলে folder-এর
সঠিক path নিজে থেকেই terminal-এ চলে আসবে। Path আসার আগে শুধু
`compress-books ` লিখে রাখুন।

### সর্বোচ্চ 800 KB target চাইলে

```bash
compress-books "/home/rakibul/Pictures/My Books" --max-size 800K
```

### আগে পরীক্ষা করে দেখতে চাইলে

নিচের command শুধু কয়টি file process হবে তা দেখবে; compressed output লিখবে না:

```bash
compress-books "/home/rakibul/Pictures/My Books" --dry-run
```

### মাঝপথে বন্ধ হয়ে গেলে

আগের completed file আবার process না করে বাকি কাজ চালাতে:

```bash
compress-books "/home/rakibul/Pictures/My Books" --resume
```

সংক্ষেপে, installation হয়ে গেলে সাধারণত শুধু এই একটি command প্রয়োজন:

```bash
compress-books "/আপনার/image-and-pdf-folder/path"
```

এই default command-এ images-এর target `1 MB` এবং PDFs-এর target `2 MB`।

## সবচেয়ে সহজ ব্যবহার

প্রথমবার install করুন:

```bash
cd /home/rakibul/image_compress
./install.sh --dependencies
```

তারপর শুধু এই command চালান:

```bash
compress-books ~/books
```

এটি নিজে থেকে `~/books_compressed` directory তৈরি করবে। Input-এর subdirectory
structure output-এ হুবহু একই থাকবে:

```text
books/
├── Islamic/
│   ├── book1.jpg
│   └── book2.pdf
└── Novel/
    └── cover.png

books_compressed/
├── Islamic/
│   ├── book1.jpg
│   └── book2.pdf
└── Novel/
    └── cover.png
```

বর্তমান executable-এর নাম `compress-books`। পুরোনো `compress-books.sh` ব্যবহার
করার প্রয়োজন নেই।

## কী কী tool লাগবে

| Tool/package | কাজ |
|---|---|
| Bash 4.4+ | মূল CLI script চালায় |
| ImageMagick | image validate, auto-orient, metadata remove এবং resize করে |
| jpegoptim | JPEG metadata remove ও progressive optimization করে |
| pngquant | PNG color quantization করে file size কমায় |
| WebP (`cwebp`) | existing WebP optimize এবং `--webp` conversion করে |
| Ghostscript (`gs`) | PDF validate ও compress করে |
| GNU Parallel | সব CPU core ব্যবহার করে একসঙ্গে একাধিক file process করে |
| GNU coreutils | `find`, `stat`, `numfmt`, `readlink` ইত্যাদি দেয় |

Ubuntu package install command:

```bash
sudo apt update
sudo apt install imagemagick ghostscript jpegoptim pngquant webp parallel
```

Installation এবং configuration একবারেই করতে:

```bash
cd /home/rakibul/image_compress
./install.sh --dependencies
```

এরপর আলাদা করে কোনো tool চালাতে হবে না। `compress-books` নিজেই extension দেখে
সঠিক optimizer নির্বাচন করবে।

`bc` বা `pv` প্রয়োজন নেই। Development-এর সময় code check করার জন্য optional
`shellcheck` install করা যায়:

```bash
sudo apt install shellcheck
```

## Tool কীভাবে কাজ করে

একটি run-এর সম্পূর্ণ flow:

1. CLI argument এবং `config.conf` validate করা হয়।
2. Input directory-র সব subdirectory recursively scan করা হয়।
3. JPG, JPEG, PNG, WebP এবং PDF আলাদা করা হয়; unsupported file skip করা হয়।
4. GNU Parallel প্রতিটি supported file একটি আলাদা worker-এ পাঠায়।
5. Corrupt file আগে validate করা হয় এবং corrupt হলে safely failed হিসেবে report
   করা হয়।
6. Target file প্রথমে temporary filename-এ তৈরি হয়। Success হলেই atomic rename
   করে final output করা হয়। তাই Ctrl+C বা crash হলেও partial final file থাকে না।
7. Optimization-এর result original-এর চেয়ে বড় হলে original file-টি output-এ
   copy করা হয়। Input file কোনো অবস্থাতেই পরিবর্তন করা হয় না।
8. শেষে compressed/copied/skipped/failed count, original size, output size,
   saved space, ratio এবং elapsed time দেখানো হয়।

বিস্তারিত flow: [How it works](docs/how-it-works.md)

## Image compression pipeline

### JPEG/JPG

1. Corruption check
2. EXIF orientation apply
3. Metadata remove
4. Progressive JPEG তৈরি
5. Quality ধাপে ধাপে কমানো
6. Size target পূরণ না হলে width resize করা
7. Larger result হলে original copy রাখা

Final size limit-এর বেশি থাকলে result success হিসেবে accept করা হয় না। অত্যন্ত
বড় বা tall/wide scan-এর জন্য width ও height—দুটির bounded fallback ব্যবহার হয়।

### PNG

1. Corruption check ও metadata cleanup
2. `pngquant` দিয়ে visual-quality preserving quantization
3. প্রয়োজন হলে progressive resize
4. Larger result হলে original copy রাখা

PNG-তেও final byte size verify হয় এবং প্রয়োজন হলে আরও ছোট bounded dimensions ও
stronger quantization ব্যবহার হয়।

### WebP

`cwebp` দিয়ে metadata বাদ দিয়ে quality ধাপে কমানো হয়। প্রয়োজন হলে resize করা
হয়। Default-এ অন্য format WebP-তে convert হয় না। Conversion করতে explicit
`--webp` দিতে হবে।

## PDF compression pipeline

Ghostscript দিয়ে PDF validate এবং `pdfwrite` output তৈরি করা হয়। Available
profile:

| Profile | ব্যবহার |
|---|---|
| `screen` | সবচেয়ে ছোট size, screen viewing |
| `ebook` | quality/size balance; default |
| `printer` | ভালো print quality |
| `prepress` | সর্বোচ্চ fidelity, বড় output |

Selected profile-এ target পূরণ না হলে tool ধাপে ধাপে stronger compression
profile retry করে। Readability নষ্ট হওয়ার ঝুঁকি থাকলে target size best-effort;
সব PDF-কে জোর করে নির্দিষ্ট size-এর নিচে আনা হয় না।

## Images 1 MB এবং PDFs 2 MB-এর নিচে কীভাবে করবেন

Image ও PDF একই folder-এর মধ্যে থাকলেও একটি command যথেষ্ট:

```bash
compress-books "/home/rakibul/Pictures/My Books" \
  --max-size 1M \
  --pdf-max-size 2M \
  --pdf-profile ebook
```

এখানে:

- `--max-size 1M` শুধু JPG, JPEG, PNG এবং WebP-এর target নির্ধারণ করে।
- `--pdf-max-size 2M` PDF-এর আলাদা target নির্ধারণ করে।
- `--pdf-profile ebook` readable quality ও ছোট size-এর balance রাখে।
- Original files পরিবর্তিত হয় না; output হবে `My Books_compressed` folder-এ।

এগুলোই default setting, তাই একই কাজ সংক্ষেপে করা যায়:

```bash
compress-books "/home/rakibul/Pictures/My Books"
```

প্রথমে কী process হবে পরীক্ষা করতে:

```bash
compress-books "/home/rakibul/Pictures/My Books" \
  --max-size 1M --pdf-max-size 2M --pdf-profile ebook --dry-run
```

PDF 2 MB-এর ওপরে থেকে গেলে stronger `screen` profile চেষ্টা করুন:

```bash
compress-books "/home/rakibul/Pictures/My Books" \
  --max-size 1M --pdf-max-size 2M --pdf-profile screen
```

2 MB strict requirement হলে force mode ব্যবহার করুন:

```bash
compress-books "/home/rakibul/Pictures/My Books" \
  --pdf-max-size 2M --pdf-profile screen --force-pdf
```

Force mode PDF pages rasterize করে progressively 96 থেকে 12 DPI কমায়। এতে text
selection/search এবং links flatten হতে পারে। Target সম্ভব না হলে
সর্বশেষ compressed version `OUTPUT/large-pdf/` folder-এ যায়, `Large PDFs`
report count বাড়ে এবং batch পরের file process করে। এটি failed হিসেবে গণনা হয়
না। Upload করার আগে output readability পরীক্ষা করুন।

একটি বহু-page scanned PDF-কে 2 MB-এর নিচে আনা সবসময় সম্ভব নয়। Tool readability
বজায় রাখে; minimum safe quality-এর পরেও file বড় থাকলে সেটি 2 MB-এর ওপরে থাকতে
পারে। Final report ও output file size পরীক্ষা করুন।

## প্রয়োজনীয় command

```bash
# Default: image 1 MiB, PDF 2 MiB
compress-books ~/books

# সর্বোচ্চ 800 KiB
compress-books ~/books --max-size 800K

# Image quality ও resize fallback
compress-books ~/books --quality 85 --width 1400

# নির্দিষ্ট worker count
compress-books ~/books --jobs 8

# PDF profile
compress-books ~/books --pdf-max-size 2M --pdf-profile ebook

# Custom output directory
compress-books ~/books --output ~/optimized

# কোনো output না লিখে আগে plan দেখুন
compress-books ~/books --dry-run

# Interrupted run continue করুন
compress-books ~/books --resume

# প্রতিটি file-এর result দেখুন
compress-books ~/books --verbose

# JPG/PNG explicit WebP conversion
compress-books ~/books --webp
```

সব option দেখতে:

```bash
compress-books --help
```

## Configuration

Install হওয়ার পর config path:

```text
~/.config/boiforest-media-optimizer/config.conf
```

Default configuration:

```ini
MAX_SIZE=1048576
PDF_MAX_SIZE=2097152
JPEG_QUALITY=85
MAX_WIDTH=1400
PDF_PROFILE=ebook
OUTPUT_SUFFIX=_compressed
PARALLEL_JOBS=auto
```

এখানে `MAX_SIZE` হলো image limit এবং `PDF_MAX_SIZE` হলো PDF limit। CLI option
config value-কে override করে। যেমন config-এ image 1 MB থাকলেও নিচের command
image-এর জন্য 800 KiB ব্যবহার করবে:

```bash
compress-books ~/books --max-size 800K
```

## Progress, log এবং report

Interactive terminal-এ GNU Parallel progress bar ও ETA দেখায়। `--verbose` দিলে
প্রতিটি file-এর status দেখা যায়। Run শেষে report-এ থাকবে:

- Found images এবং PDFs
- Compressed, already-within-target, copied-without-gain, resumed/skipped এবং
  failed count
- Unsupported file count
- Original এবং final size
- মোট saved space এবং percentage
- Elapsed time
- Output ও log path

Log file user-writable location-এ রাখা হয়:

```text
~/.local/state/boiforest-media-optimizer/logs/
```

## নিরাপত্তা

- Input directory read-only হিসেবে ব্যবহার করা হয়।
- Output কখনো input directory-এর সমান হতে পারে না।
- Temporary file success হওয়ার আগে final filename পায় না।
- Unsafe shell expression config file থেকে execute করা হয় না।
- Filename-এ space থাকলেও সঠিকভাবে process হয়।
- Ctrl+C দিলে completed output safe থাকে; `--resume` দিয়ে চালানো যায়।

## Troubleshooting

### Dependency missing

```bash
./install.sh --dependencies
```

### আগের run বন্ধ হয়ে গেছে

আগের একই options ও output দিয়ে চালান:

```bash
compress-books ~/books --resume
```

### RAM বেশি ব্যবহার হচ্ছে

Worker কমিয়ে দিন:

```bash
compress-books ~/books --jobs 2
```

### File target size-এর ওপরে আছে

Image-এর জন্য কম `--quality`/`--width`, PDF-এর জন্য `screen` profile ব্যবহার
করুন। কিছু complex file readability বজায় রাখার জন্য target-এর ওপরে থাকতে পারে।

## Documentation

- [Installation এবং dependency](docs/installation.md)
- [সম্পূর্ণ internal workflow](docs/how-it-works.md)
- [Configuration](docs/configuration.md)
- [Image optimization](docs/images.md)
- [PDF optimization](docs/pdf.md)
- [Performance tuning](docs/performance.md)
- [Developer guide](docs/developer.md)

## License

[MIT License](LICENSE)
# imaes-and-pdf-compress-tools
