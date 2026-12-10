// Run once from the vippy-admin folder:  node migrate-large.js
// Needs Node 18+. Safe to re-run: photos that already have "large" are skipped.
const fs = require('fs').promises;
const path = require('path');
const sharp = require('sharp');
const B2 = require('backblaze-b2');

const LARGE_SIZE = 2560;
const DATA_DIR = path.join(__dirname, '..', '_data', 'photography');
const cfg = require('./.b2-config.json');

(async () => {
    const b2 = new B2({ applicationKeyId: cfg.application_key_id, applicationKey: cfg.application_key });
    await b2.authorize();

    const files = (await fs.readdir(DATA_DIR)).filter(f => f.endsWith('.json') && !f.startsWith('_'));

    for (const file of files) {
        const jsonPath = path.join(DATA_DIR, file);
        const images = JSON.parse(await fs.readFile(jsonPath, 'utf8'));

        for (let i = 0; i < images.length; i++) {
            const img = images[i];
            if (img.large) continue;

            // slug/thumb/id.webp  ->  slug/large/id.webp
            const largeName = new URL(img.thumb).pathname.split('/').slice(-3).join('/').replace('/thumb/', '/large/');
            process.stdout.write(`${file} ${i + 1}/${images.length} ... `);

            const res = await fetch(img.url);
            if (!res.ok) { console.log(`download failed (${res.status}), skipped`); continue; }
            const original = Buffer.from(await res.arrayBuffer());

            const large = await sharp(original)
                .resize({ width: LARGE_SIZE, height: LARGE_SIZE, fit: 'inside', withoutEnlargement: true })
                .webp({ quality: 85 })
                .toBuffer();

            const up = await b2.getUploadUrl({ bucketId: cfg.bucket_id });
            await b2.uploadFile({
                uploadUrl: up.data.uploadUrl,
                uploadAuthToken: up.data.authorizationToken,
                fileName: largeName,
                data: large,
                contentType: 'image/webp'
            });

            img.large = img.thumb.replace('/thumb/', '/large/');
            await fs.writeFile(jsonPath, JSON.stringify(images, null, 2)); // save after each photo
            console.log(`done (${Math.round(large.length / 1024)} KB)`);
        }
    }
    console.log('Finished.');
})().catch(err => { console.error(err); process.exit(1); });