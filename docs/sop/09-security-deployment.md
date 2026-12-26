# 09. Security Deployment & Verification

Dokumen ini untuk developer/deployer, bukan staff operasional harian.

## Urutan deployment wajib

1. Backup database Supabase.
2. Jalankan migration `005_fix_decrement_stock_rpc_id_cast.sql` jika belum pernah diterapkan.
3. Jalankan migration `006_secure_order_pipeline.sql` melalui Supabase SQL Editor.
4. Pastikan seluruh statement selesai tanpa error.
5. Merge ke `main`. CI menerbitkan image, lalu jalankan `deploy/deploy.sh` (lihat **Server**).
6. Jalankan smoke test satu order kecil di environment QA/staging.

Migration database harus dijalankan sebelum deploy supaya checkout memakai satu
transaksi, idempotency, shared rate limit, dan pengurangan stok saat payment `paid`.
Aplikasi sengaja fail-closed: checkout dan perubahan status order tidak akan menulis
data sampai migration tersedia. Ini mencegah order parsial, duplikat, dan status stok
yang ambigu selama rollout.

## Server

Situs berjalan di VPS, bukan di Vercel. Container `moema` memakai Traefik milik Coolify.

- Rilis: `deploy/deploy.sh` memasang image dari commit `main` terakhir. Rollback memakai skrip yang sama dengan commit lama.
- Variabel rahasia ada di `~/moema/app.env` di VPS (mode 600). `NEXT_PUBLIC_*` ditanam saat build dari GitHub Actions variables.
- `deploy/cron` membuka katalog sekali sehari supaya project Supabase gratis tidak dijeda.
- Database dan foto produk tetap di Supabase.

## Checklist setelah deploy

- Order baru berstatus `pending` dan tidak langsung mengurangi stok.
- Mengulangi request dengan idempotency key yang sama tidak membuat order kedua.
- Harga `OrderItem` sama dengan harga database, bukan harga dari browser.
- Quantity `0`, pecahan, negatif, lebih dari 20, dan product ID invalid ditolak.
- Mengubah payment ke `paid` mengurangi stok tepat satu kali.
- Mengubah order paid yang belum dikirim ke `failed` mengembalikan stok tepat satu kali.
- Admin route tanpa session redirect ke `/admin/login`.
- Response HTML memiliki header `Content-Security-Policy` dengan nonce.
- `pnpm audit --prod` tidak memiliki advisory High/Critical.

## Rollback

Jika aplikasi perlu di-rollback, jangan hapus kolom atau function migration 006.
Kolom tambahan bersifat backward-compatible. Rollback aplikasi saja, lalu audit
order yang dibuat selama window rollback sebelum mengubah stok manual.
