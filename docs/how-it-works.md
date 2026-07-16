# BoiForest Media Optimizer কীভাবে কাজ করে

## 1. Argument ও configuration

Program প্রথমে built-in defaults নেয়, তারপর `config.conf` পড়ে, সবশেষে CLI
options apply করে। ফলে command line-এর value সবসময় config-এর ওপর priority পায়।
Config file shell script হিসেবে source করা হয় না; শুধু অনুমোদিত key/value parse
করা হয়।

## 2. Recursive scan

GNU `find` NUL-delimited filename ব্যবহার করে input-এর সব directory scan করে।
এ কারণে space বা special character থাকা filename নিরাপদ থাকে। Extension
case-insensitive ভাবে JPG, JPEG, PNG, WebP এবং PDF হিসেবে classify করা হয়।
অন্য file unsupported count-এ যায় এবং output-এ copy হয় না।

## 3. Parallel worker

GNU Parallel-এর প্রতিটি job একটি file process করে। `PARALLEL_JOBS=auto` বা
`--jobs auto` হলে সব logical CPU ব্যবহার হয়। প্রতিটি worker independent হওয়ায়
shared counter lock লাগে না এবং বড় batch memory-তে একসঙ্গে load করা হয় না।

## 4. Validation

ImageMagick `identify` দিয়ে image এবং Ghostscript null-page device দিয়ে PDF
আগে validate হয়। Corrupt বা password-protected input failed হিসেবে report হয়;
অন্য file processing বন্ধ হয় না।

## 5. Optimization

- JPEG: orientation, metadata removal, progressive encoding, quality steps,
  তারপর resize fallback।
- PNG: metadata cleanup, pngquant, তারপর resize fallback।
- WebP: cwebp quality steps, তারপর resize fallback।
- PDF: selected Ghostscript profile এবং প্রয়োজন হলে stronger retry।

Target size best-effort। Readability/visual quality রক্ষার জন্য optimizer-এর
minimum quality ও width boundary রয়েছে।

Image-এর ক্ষেত্রে worker final byte size verify করে; `MAX_SIZE`-এর বেশি output
success হিসেবে accept করে না। `<= MAX_SIZE` source exact copy হয়, আর বড় image
quality steps ও progressively smaller width/height bounds দিয়ে target করা হয়।

Image worker `MAX_SIZE`/`--max-size` এবং PDF worker আলাদা
`PDF_MAX_SIZE`/`--pdf-max-size` ব্যবহার করে। Defaults যথাক্রমে 1 MiB ও 2 MiB।
Explicit `--force-pdf` mode standard profiles-এর পরে Ghostscript `pdfimage8`
দিয়ে pages rasterize করে এবং progressively 96 থেকে 12 DPI retry করে। Target না
পাওয়া গেলে সর্বশেষ attempt `OUTPUT/large-pdf/`-এ preserve হয়; worker non-failing
status দিয়ে পরের file-এ চলে যায়। Rasterization text selection/search ও links
flatten করতে পারে।

## 6. Atomic output

Worker final path-এর পাশে unique temporary file তৈরি করে। Optimization এবং
validation সফল হলে `mv` দিয়ে atomically final name দেওয়া হয়। Error, crash বা
Ctrl+C হলে cleanup trap temporary file সরায়। Original input write করা হয় না।

Output original-এর চেয়ে বড় হলে non-conversion mode-এ byte-for-byte source copy
রাখা হয়। `--webp` explicit থাকলেই JPG/PNG extension `.webp` হয়।

## 7. Resume ও report

`--resume` দিলে existing non-empty output skip হয়। প্রতিটি worker temporary run
directory-তে একটি result record লেখে। Parent process records aggregate করে
counts, bytes saved, compression ratio এবং elapsed time report করে। Interactive
terminal-এ progress/ETA এবং শেষে persistent log path দেখানো হয়।


cd /home/rakibul/image_compress
./install.sh


compress-books "/home/rakibul/Downloads/umed prokashon/উমেদ শর্ট পিডিএফ" --pdf-max-size 2M --pdf-profile screen --force-pdf
