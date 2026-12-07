<?php

/*
 * PanelAlpha: Kanka's own config/filesystems.php, moved to
 * panelalpha/kanka-filesystems.php at build, with its `s3` disk on the local
 * `public` disk. Kanka writes the main images and the gallery to the default
 * disk, but entity files, editor uploads and campaign exports to `s3` by
 * name, and there is no S3 here: the repository's MinIO image is gone from
 * Docker Hub. Both now land in storage/app/public, served at /storage.
 */
$config = require __DIR__.'/../panelalpha/kanka-filesystems.php';

if (env('PA_KANKA_S3', 'local') === 'local') {
    $config['disks']['s3'] = $config['disks']['public'];
}

return $config;
