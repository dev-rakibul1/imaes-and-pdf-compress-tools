# PDF Compression Guide

এই tool একটি PDF file-এর path নয়, PDF রাখা **folder-এর path** নেয়। সেই folder ও
তার সব subfolder-এর PDF recursively compress করা হয়। Original PDF কখনো পরিবর্তন
বা delete করা হয় না।

## সবচেয়ে সহজ command

ধরুন আপনার PDF files এখানে আছে:

```text
/home/rakibul/Documents/books
```

PDF সর্বোচ্চ 2 MB target দিয়ে compress করতে terminal-এ চালান:

```bash
compress-books "/home/rakibul/Documents/books" \
  --pdf-max-size 2M \
  --pdf-profile ebook
```

Compressed PDF পাওয়া যাবে:

```text
/home/rakibul/Documents/books_compressed
```

Input-এর subfolder structure output-এ একই থাকবে। যেমন:

```text
books/Islamic/tafsir.pdf
```

এর output হবে:

```text
books_compressed/Islamic/tafsir.pdf
```

## শুধু default command

Default configuration-এই PDF target 2 MB এবং profile `ebook`। তাই সাধারণভাবে
এই ছোট command-টিই যথেষ্ট:

```bash
compress-books "/home/rakibul/Documents/books"
```

## PDF আরও ছোট করতে চাইলে

`screen` profile stronger compression ব্যবহার করে:

```bash
compress-books "/home/rakibul/Documents/books" \
  --pdf-max-size 2M \
  --pdf-profile screen
```

`screen` profile-এর output ছোট হতে পারে, তবে image quality `ebook` profile-এর
তুলনায় কম হতে পারে। সাধারণ বই ও website upload-এর জন্য আগে `ebook` ব্যবহার
করাই ভালো।

## Force করে 2 MB target করতে

Standard profile-এর পরেও PDF 2 MB-এর বেশি থাকলে explicit force mode ব্যবহার
করুন:

```bash
compress-books "/আপনার/PDF-folder/path" \
  --pdf-max-size 2M \
  --pdf-profile screen \
  --force-pdf
```

`--force-pdf` standard compression target miss করলে Ghostscript `pdfimage8`
দিয়ে প্রতিটি page rasterize করে। এটি 96, 84, 72, 60, 48, 36, 24, 18 এবং 12
DPI ধাপে target পরীক্ষা করে। শেষ ধাপেও target সম্ভব না হলে PDF-টি failed হয় না;
সর্বশেষ compressed version output-এর `large-pdf/` folder-এ যায় এবং processing
পরের PDF-এ চলে যায়।

উদাহরণ:

```text
Input:  books/Islamic/large-book.pdf
Output: books_compressed/large-pdf/Islamic/large-book.pdf
```

Final report-এর `Large PDFs` count থেকে কয়টি PDF target পূরণ করতে পারেনি তা দেখা
যাবে। `--resume` এই fallback file-ও চিনবে এবং পুনরায় process করবে না।

`Already <= target` মানে source PDF আগে থেকেই 2 MB-এর নিচে ছিল, তাই quality
নষ্ট না করে exact copy রাখা হয়েছে। এটি compression failure নয়।

Force mode-এ searchable text, selectable text, link এবং PDF metadata flatten
হতে পারে; scan/image quality ও ছোট লেখা ঝাপসা হতে পারে। Upload করার আগে output
PDF-এর প্রতিটি page readable কিনা পরীক্ষা করুন।

## PDF profile-এর পার্থক্য

| Profile | Size | Quality | ব্যবহার |
|---|---|---|---|
| `screen` | সবচেয়ে ছোট | কম | শুধু screen/mobile viewing |
| `ebook` | ছোট | ভালো | website ও ebook; recommended |
| `printer` | বড় | উন্নত | সাধারণ printing |
| `prepress` | সবচেয়ে বড় | সর্বোচ্চ | professional printing/archive |

Selected profile-এ PDF target-এর নিচে না এলে optimizer আরও শক্তিশালী profile
retry করে। যেমন `printer` দিয়ে শুরু করলে প্রয়োজন অনুসারে `ebook`, তারপর
`screen` চেষ্টা করা হয়।

## আগে পরীক্ষা করে দেখুন

কোনো output না লিখে কয়টি file পাওয়া গেছে দেখতে:

```bash
compress-books "/home/rakibul/Documents/books" \
  --pdf-max-size 2M \
  --pdf-profile ebook \
  --dry-run
```

## নির্দিষ্ট output folder

Compressed files অন্য জায়গায় রাখতে:

```bash
compress-books "/home/rakibul/Documents/books" \
  --pdf-max-size 2M \
  --pdf-profile ebook \
  --output "/home/rakibul/Documents/optimized-books"
```

## মাঝপথে বন্ধ হলে

আগে তৈরি হওয়া output skip করে বাকি কাজ করতে:

```bash
compress-books "/home/rakibul/Documents/books" \
  --pdf-max-size 2M \
  --pdf-profile ebook \
  --resume
```

## একই folder-এ images এবং PDFs থাকলে

Images 1 MB এবং PDFs 2 MB target করতে:

```bash
compress-books "/home/rakibul/Documents/books" \
  --max-size 1M \
  --pdf-max-size 2M \
  --pdf-profile ebook
```

`--max-size` JPG/JPEG/PNG/WebP-এর জন্য এবং `--pdf-max-size` শুধু PDF-এর জন্য।

## প্রয়োজনীয় tool

PDF validation ও compression-এর জন্য Ghostscript (`gs`) প্রয়োজন। Full project
dependencies install করতে:

```bash
cd /home/rakibul/image_compress
./install.sh --dependencies
```

শুধু Ghostscript manual installation:

```bash
sudo apt update
sudo apt install ghostscript
```

Installation check:

```bash
gs --version
compress-books --version
```

## গুরুত্বপূর্ণ সীমাবদ্ধতা

2 MB একটি best-effort target। অনেক page, high-resolution scan বা অনেক image
থাকা PDF readability ঠিক রেখে 2 MB-এর নিচে নাও আসতে পারে। Tool minimum readable
quality-এর পরে PDF-কে জোর করে নষ্ট করে না। এমন হলে:

1. প্রথমে `--pdf-profile screen` ব্যবহার করুন।
2. 2 MB কঠোর requirement হলে `--force-pdf` ব্যবহার করুন।
3. Output PDF খুলে লেখা ও image quality পরীক্ষা করুন।
4. Final report ও actual output file size দেখুন।

Password-protected, malformed বা corrupt PDF failed হিসেবে report হবে; অন্য
valid PDF processing চলতে থাকবে।

## Copy-paste command

সাধারণ ব্যবহারের জন্য এই command-টি শুধু আপনার folder path দিয়ে পরিবর্তন করুন:

```bash
compress-books "/আপনার/PDF-folder/path" --pdf-max-size 2M --pdf-profile ebook
```

2 MB strict target-এর force command:

```bash
compress-books "/আপনার/PDF-folder/path" --pdf-max-size 2M --pdf-profile screen --force-pdf
```


compress-books "/home/rakibul/Downloads/umed prokashon/উমেদ শর্ট পিডিএফ" --pdf-max-size 2M --pdf-profile screen --force-pdf
