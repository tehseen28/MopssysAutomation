<?php
/**
 * Walk image/catalog/ and image/cache/ and write .webp siblings next to every
 * .jpg/.jpeg/.png whose .webp is missing or stale. Idempotent; safe to re-run.
 *
 * Usage (from the OpenCart root directory, via SSH or cPanel terminal):
 *     php storefront-theme/tools/webp-convert.php
 *     php storefront-theme/tools/webp-convert.php "image/catalog image/cache" 82
 */
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    fwrite(STDERR, "Run from CLI only.\n");
    exit(1);
}

$roots   = $argv[1] ?? 'image/catalog image/cache';
$quality = (int)($argv[2] ?? 82);
$converted = 0;
$skipped   = 0;
$errors    = 0;

foreach (preg_split('/\s+/', trim($roots)) as $root) {
    if ($root === '' || !is_dir($root)) {
        fwrite(STDERR, "Skipping missing dir: {$root}\n");
        continue;
    }
    $it = new RecursiveIteratorIterator(
        new RecursiveDirectoryIterator($root, FilesystemIterator::SKIP_DOTS)
    );
    foreach ($it as $file) {
        $path = $file->getPathname();
        if (!preg_match('/\.(jpe?g|png)$/i', $path)) {
            continue;
        }
        $webp = preg_replace('/\.(jpe?g|png)$/i', '.webp', $path);
        if (is_file($webp) && filemtime($webp) >= filemtime($path)) {
            $skipped++;
            continue;
        }
        $ext = strtolower(pathinfo($path, PATHINFO_EXTENSION));
        $img = false;
        if ($ext === 'jpg' || $ext === 'jpeg') {
            $img = @imagecreatefromjpeg($path);
        } elseif ($ext === 'png') {
            $img = @imagecreatefrompng($path);
        }
        if (!$img) {
            fwrite(STDERR, "Failed to read: {$path}\n");
            $errors++;
            continue;
        }
        if (function_exists('imagepalettetotruecolor')) {
            imagepalettetotruecolor($img);
        }
        if (!@imagewebp($img, $webp, $quality)) {
            fwrite(STDERR, "Failed to write: {$webp}\n");
            $errors++;
        } else {
            $converted++;
        }
        imagedestroy($img);
    }
}

echo "Converted: {$converted}, Skipped: {$skipped}, Errors: {$errors}\n";
exit($errors > 0 ? 1 : 0);
