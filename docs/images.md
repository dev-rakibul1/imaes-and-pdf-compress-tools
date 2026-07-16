# Image processing

JPG/JPEG, PNG, and WebP names are matched case-insensitively. ImageMagick first
validates each input. Corrupt files are counted as failed without stopping other
workers.

JPEG processing removes metadata, applies EXIF orientation, enables progressive
encoding, and lowers quality in steps. Resize begins only at lower qualities.
PNG processing uses lossless cleanup, `pngquant`, and progressive resize. WebP
uses `cwebp` with no metadata, quality steps, and resize fallback.

Files at or below the maximum are copied byte-for-byte and reported as
`Already <= target`। Target-এর চেয়ে বড় JPG/JPEG, PNG ও WebP success হিসেবে
accept করার আগে final byte size আবার check করা হয়। Quality reduction যথেষ্ট না
হলে progressively bounded resize হয়; unusually tall/wide image-এর ক্ষেত্রেও
width ও height দুটোই শেষ fallback-এ সীমিত হয়। Target miss করা oversized image
`compressed` হিসেবে report হয় না। `--webp` একমাত্র conversion mode এবং
JPG/JPEG/PNG output extension `.webp` করে।

Default image target 1 MiB। এটি PDF limit থেকে আলাদা। Example:

```bash
compress-books ~/books --max-size 1M --pdf-max-size 2M
```

Strict 1 MiB image target:

```bash
compress-books "/আপনার/image-folder/path" --max-size 1M
```

পুরোনো incorrect output আবার process করতে `--resume` দেবেন না।
