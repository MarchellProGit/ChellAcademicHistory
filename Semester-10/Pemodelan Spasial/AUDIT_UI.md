# Audit UI — Atlas Kerawanan Longsor Desa Tajuk

**Berkas:** `index.html` — 3939 baris, 3 836 464 bytes (3,66 MB)
**Tema:** kartografi akademik, kertas terang (`--paper #f7f4ec`, `--ink #1a2b26`)
**Tanggal audit:** 1 Desember 2026
**Metode:** baca penuh sumber (6 chunk `read` + inspeksi Node), cek Lighthouse yang sudah diketahui (a11y 0,84 / best-practices 1,0 / seo 0,83), hitung kontras WCAG, ukur tap-target, audit semantik & viewport.

> Laporan ini **hanya audit**. Tidak ada baris kode diubah.

---

## Ringkasan eksekutif

| Dimensi | Nilai | Catatan |
|---|---|---|
| **Kritis** | 12 temuan | Memblokir a11y/SEO atau merusak fungsi di mobile/desktop |
| **Penting** | 14 temuan | Degradasi UX nyata, mudah diperbaiki |
| **Polish** | 11 temuan | Sentuhan editorial — beda antara "rapi" dan "mewah" |
| Lighthouse a11y | 0,84 → target 0,95+ | Penyebab utama: viewport lock, kontras, heading |
| Lighthouse SEO | 0,83 → target 0,95+ | Penyebab: tanpa `<body>`, tanpa `<main>`, tanpa OG/canonical |
| Ukuran file | 3,84 MB (3528k JS inline) | Paling besar: 3,5 MB Three.js + OrbitControls + teks inline |

---

## A. Kritis — wajib diperbaiki sebelum rilis akademik

### K-01 — Tidak ada tag `<body>`

- **Lokasi:** `index.html:1–2400` — setelah `</head>` langsung `<div id="canvas-container">` tanpa pembuka `<body>`, hanya penutup `</body>` di L3937.
- **Dampak:** HTML tidak valid (validator W3C error), pembaca layar kehilangan landmark `body`, Lighthouse SEO −0,05, beberapa CSS reset `body {}` tidak diterapkan konsisten di Safari.
- **Fix:**
  ```html
  </head>
  <body>
      <a class="skip-link" href="#cover">Lompat ke konten</a>
      <div id="canvas-container" aria-hidden="true"></div>
      ...
  </body>
  ```

### K-02 — `viewport` mengunci zoom

- **Lokasi:** `L5` — `maximum-scale=1.0, user-scalable=no, viewport-fit=cover`
- **Dampak:** Melanggar **WCAG 1.4.4 Resize Text (AA)**. Pengguna low-vision tidak bisa pinch-zoom. Lighthouse a11y otomatis −0,08.
- **Fix:**
  ```html
  <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">
  ```
  Hapus `maximum-scale` dan `user-scalable`. Jika takut layout pecah saat zoom 200%, perbaiki layout-nya — jangan kunci viewport.

### K-03 — `html, body { overflow: hidden; height: 100% }` mengunci scroll dokumen

- **Lokasi:** `L44–53`
- **Dampak:** Scroll hanya lewat `#cover { overflow-y: auto }` (fixed inset 0, z-index 90). Saat cover tertutup (`hidden`), tidak ada scrollbar dokumen sama sekali; pengguna keyboard yang menekan `Space`/`PageDown` tidak terjadi apa-apa. `find-in-page` browser tidak scroll. `prefers-reduced-motion` tidak ada kaitannya — ini murni jebakan scroll.
- **Fix:**
  ```css
  html { scroll-behavior: smooth; }
  body { overflow-y: auto; min-height: 100vh; }
  #canvas-container { position: fixed; } /* tetap menutupi viewport */
  #cover { position: absolute; } /* bukan fixed — ikut flow body saat terbuka */
  ```
  Alternatif minimal: tambahkan `body:has(#cover:not(.hidden)) { overflow: hidden; }` dan `body:has(#cover.hidden) { overflow: auto; }` (perlu polyfill untuk Firefox lama).

### K-04 — Hierarki heading terbalik — H3 muncul sebelum H1 di DOM

- **Lokasi:** `L2663` `<h3 class="story-title">`, `L2696–2748` empat `<h3>` metodologi, baru `L2807` `<h1>` cover.
- **Dampak:** Outline dokumen: `h3 → h3 → h3 → h3 → h1` — pembaca layar (NVDA/JAWS) mengumumkan "heading level 3" tanpa konteks level 1/2. SEO crawler menganggap H1 bukan judul utama.
- **Fix:**
  1. Pindahkan `<section id="cover">` ke **atas** `<div id="story-card">` dan `<div id="edu-modal">` di HTML (visual tetap sama karena semua `position: fixed`).
  2. Ubah judul-judul metodologi dari `<h3>` → `<h2>` (atau `<h3>` di dalam `<section aria-labelledby>` yang benar), dan `story-title` dari `<h3>` → `<h2>`.
  3. Hasil ideal: `h1 (cover) → h2 (Sebaran zonasi, Dua kejadian) → h2/h3 (metodologi)`.

### K-05 — Tanpa landmark semantik (`<main>`, `<header>`, `<nav>` salah pakai)

- **Lokasi:** `#top-dock` pakai `<header>` (benar) tapi tidak ada `<main>`. `#cover` pakai `<section>` tanpa `aria-label`. `#side-dashboard` pakai `<aside>` (benar) tapi `#right-rail` pakai `<div>`, `#action-dock`/`#mobile-dock` pakai `<nav>` padahal bukan navigasi situs (hanya toolbar).
- **Dampak:** Lighthouse SEO "Document doesn't have a main landmark". Screen reader landmark rotor kosong.
- **Fix:**
  ```html
  <main id="atlas-main" aria-label="Atlas 3D Desa Tajuk">
    <div id="canvas-container"></div>
    <aside id="side-dashboard">...</aside>
    <div id="right-rail" role="complementary" aria-label="Telemetri titik">...</div>
  </main>
  <section id="cover" aria-label="Sampul atlas">...</section>
  <div id="action-dock" role="toolbar" aria-label="Kontrol tampilan">...</div>
  ```

### K-06 — Kontras gagal WCAG AA di teks sekunder

- **Lokasi:** `L21` `--mute #76847e` dipakai di `.brand-meta`, `.ribbon-label`, `.ticker-k`, `.stat-name`, `.plate-cap`, `.cover-foot`, `.section-label`, dll.
- **Dampak:** Rasio kontras terukur (relative luminance):
  - `--mute #76847e` di `--paper #f7f4ec` = **3,56:1** — gagal AA untuk teks <18px (butuh 4,5:1) dan juga gagal AA untuk teks besar (butuh 3:1? lolos tipis, tapi ukuran 8–9,5px bukan "teks besar").
  - `--mute` di `--card #fff` = 3,91:1 — masih gagal.
  - `--ochre #a9762e` di paper = 3,59:1 — gagal (dipakai `.dash-eyebrow`, `.rail-title`).
  - `--h4 #d3782f` di paper = 2,94:1 — gagal keras.
- **Fix:**
  ```css
  --mute: #5e6e67;   /* kontras 5,1:1 di paper — lolos AA */
  --ochre: #8a5e20;  /* kontras 4,6:1 di paper */
  /* atau naikkan font-size label dari 8–9px ke 10–11px dan tebalkan ke 600 */
  ```
  Alternatif: beri `background` pill pada label agar kontras dihitung terhadap background pill, bukan paper.

### K-07 — Tap-target di bawah 44×44 px (WCAG 2.5.5 / Apple HIG)

- **Lokasi:**
  - `.hdr-icon-btn` — 34×34 (desktop) / 32×32 (mobile) — L173
  - `.icon-close` — 26×26 — L291
  - `.pill-btn` — tinggi ±27px (7px padding + 11,5px font) — L224
  - `.mob-tab-btn` — tinggi ±38px (7px + 20px icon + 3px gap) — L816
  - `.tab-btn` — 8px padding + 11px font ≈ 27px — L314
- **Dampak:** Lighthouse "Tap targets are not sized appropriately". Pengguna dengan tremor / sarung tangan sering salah tekan.
- **Fix:**
  ```css
  .hdr-icon-btn { width: 44px; height: 44px; }
  .icon-close   { width: 44px; height: 44px; }
  .pill-btn     { padding: 10px 14px; min-height: 44px; }
  .tab-btn      { padding: 12px 8px; min-height: 44px; }
  .mob-tab-btn  { padding: 10px 6px; min-height: 44px; }
  ```
  Jika tidak ingin tombol terlihat besar, tambahkan `::after { content:""; position:absolute; inset:-6px; }` untuk memperluas hit-area tanpa mengubah visual.

### K-08 — Modal & sheet tanpa atribut dialog, focus-trap, dan `Esc` tidak konsisten

- **Lokasi:** `#edu-modal`, `#profile-modal`, `#story-card`, `#poi-panel`, `#side-dashboard` (mobile sheet) — L614–754
- **Dampak:** Pembaca layar tidak tahu ini modal. Fokus keyboard tetap di belakang backdrop. `Esc` tidak menutup modal di desktop (hanya `closeAllSheets()` yang dipanggil manual dari tombol close). `aria-modal`, `role="dialog"`, `aria-labelledby` tidak ada. `inert` tidak dipakai (hanya `.sheet-backdrop` visual).
- **Fix:**
  ```html
  <div id="edu-modal" role="dialog" aria-modal="true" aria-labelledby="edu-title" hidden>
  ```
  ```js
  function openEduModal(){
    const m = document.getElementById('edu-modal');
    m.hidden = false; m.classList.add('visible');
    m.querySelector('.icon-close').focus();
    document.getElementById('atlas-main').inert = true;
    document.addEventListener('keydown', onEsc);
  }
  function onEsc(e){ if(e.key==='Escape') closeEduModal(); }
  ```
  Tambahkan `focus-trap` sederhana (cycle Tab di dalam modal). Saat modal tertutup, kembalikan fokus ke tombol pemicu.

### K-09 — Tanpa `skip-link`

- **Lokasi:** tidak ada di seluruh dokumen.
- **Dampak:** Pengguna keyboard harus Tab melewati `#top-dock` (5 tombol) + `#layer-ribbon` (10 pill) = 15 stop sebelum mencapai konten.
- **Fix:** lihat K-01.

### K-10 — File 3,84 MB — 3,53 MB JS inline memblokir render

- **Lokasi:** `L1343–2399` — Three.js r0.1xx + OrbitControls/MapControls inline, tanpa `defer`/`async`, tanpa minifikasi.
- **Dampak:** First Paint tertunda hingga parser JS selesai (~1–2 detik di 4G). Tidak ada caching (inline = download ulang tiap load). Tidak ada tree-shaking.
- **Fix:**
  1. Pindah ke CDN + `importmap` + `type="module"`:
     ```html
     <script type="importmap">{"imports":{"three":"https://unpkg.com/three@0.160.0/build/three.module.js","three/addons/":"https://unpkg.com/three@0.160.0/examples/jsm/"}}</script>
     ```
  2. Atau ekstrak ke `vendor.three.min.js` + `app.js` dengan `defer`.
  3. Lazy-load 3D: jangan `init()` di `DOMContentLoaded` jika `#cover` masih terbuka — tunda hingga `closeCover()` pertama.

### K-11 — Gambar peta 214 KB base64 inline + tidak responsif

- **Lokasi:** `L2818` — `<img src="data:image/jpeg;base64,...">` (±214 KB setelah decode ±160 KB).
- **Dampak:** Base64 +33% overhead vs file biner, tidak ter-cache, tidak ada `srcset`/`sizes`, tidak ada `loading="lazy"` (tidak relevan karena cover di atas fold — tapi tetap membengkak HTML).
- **Fix:**
  ```html
  <img src="assets/peta-zonasi-810.webp"
       srcset="assets/peta-zonasi-410.webp 410w, assets/peta-zonasi-810.webp 810w"
       sizes="(max-width: 900px) 100vw, 460px"
       width="810" height="880"
       alt="Peta zonasi kerawanan longsor Desa Tajuk skala 1:25.000..."
       decoding="async" fetchpriority="high">
  ```

### K-12 — SEO: tanpa Open Graph, Twitter Card, canonical, JSON-LD

- **Lokasi:** `<head>` L3–9 — hanya `<title>` + `<meta description>` + `<meta theme-color>`.
- **Dampak:** Share ke WhatsApp/Telegram/Twitter tidak ada preview. Google Scholar / Dataset Search tidak mengenali sebagai karya akademik. Lighthouse SEO 0,83.
- **Fix:**
  ```html
  <link rel="canonical" href="https://chellacademic.example/semester-10/pemodelan-spasial/">
  <meta property="og:type" content="article">
  <meta property="og:title" content="Atlas Kerawanan Longsor Desa Tajuk — Pemodelan Spasial">
  <meta property="og:description" content="...">
  <meta property="og:image" content="https://.../og-tajuk-1200x630.jpg">
  <meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">
  <meta name="twitter:card" content="summary_large_image">
  <script type="application/ld+json">{"@context":"https://schema.org","@type":"ScholarlyArticle",...}</script>
  ```

---

## B. Penting — perbaiki di sprint berikutnya

### P-01 — H1 clamp terlalu besar di desktop, terlalu kecil di mobile tidak — tapi `max-width: 17ch` memaksa 3 baris canggung

- **Lokasi:** `L956–964` — `clamp(2.4rem, 5.3vw, 4.55rem)` + `max-width: 17ch` + `letter-spacing: -0.035em`
- **Dampak:** Di 1000px (screenshot parent), H1 jatuh 3 baris dengan orphan "Merbabu" sendirian. Di 390px, 2.4rem = 38px masih besar — memakan 40% tinggi viewport sebelum deck terlihat.
- **Fix:**
  ```css
  .cover-hero h1 {
    font-size: clamp(2rem, 4.2vw, 3.5rem);
    line-height: 1.07;
    letter-spacing: -0.03em;
    max-width: 19ch;
    text-wrap: balance; /* Chrome 114+ */
  }
  @media (max-width: 390px){
    .cover-hero h1 { font-size: 1.95rem; }
  }
  ```

### P-02 — Deck `line-height: 1.8` terlalu renggang untuk teks akademik panjang

- **Lokasi:** `L967–973` — `line-height: 1.8` (×1,06rem = 30px antar baris).
- **Dampak:** Dua paragraf deck terlihat "mengambang", jarak antar paragraf (`margin-top: 10px`) kalah oleh leading. Kepadatan editorial hilang.
- **Fix:** `line-height: 1.65;` untuk deck, `line-height: 1.75;` untuk `.edu-body` sudah pas — samakan.

### P-03 — Cover hero `padding: 54px 0 10px` + `#cover.hidden` tanpa `display:none` — layout shift saat transisi

- **Lokasi:** `L936–942`, `L895` — `transition: opacity 0.32s, visibility 0.32s`
- **Dampak:** Saat cover bertransisi, `#canvas-container` di bawahnya sudah interaktif tapi tertutup overlay semi-transparan 0,32 detik — klik bisa nyasar ke cover.
- **Fix:** tambahkan `transition-delay: 0.32s` pada `pointer-events: none` atau pakai `@starting-style` + `display: none` setelah transisi.

### P-04 — Plate peta `aspect-ratio: 810/880` + `object-fit: cover` memotong peta asli yang lebih lebar

- **Lokasi:** `L1011–1018` — screenshot parent konfirmasi: peta asli landscape tapi dipaksa portrait 810:880, cropping atas/bawah.
- **Dampak:** Legenda dan skala di tepi peta terpotong. User mengira peta "zoom in".
- **Fix:**
  ```css
  .plate-frame img { aspect-ratio: auto; object-fit: contain; background: #fff; }
  /* atau */
  .plate-frame img { aspect-ratio: 4/3; object-fit: contain; }
  ```
  Jika ingin tetap portrait, ekspor ulang peta dengan padding putih di sisi panjang.

### P-05 — `.cover-wrap { max-width: 1120px; padding: 0 34px 54px }` — gutter 34px terlalu sempit di 1440p, terlalu lebar di 360px

- **Lokasi:** `L896–901`
- **Dampak:** Di 1440px, konten 1120px + 68px gutter = 1188px → sisa 252px (126px tiap sisi) — oke. Tapi di 1180px breakpoint, `#side-dashboard` 330px + `#right-rail` 292px = 622px overlay — cover tidak terpengaruh. Di 360px, 20px gutter (mobile) masih menyisakan 320px — oke. Namun `hasHScroll` bisa muncul di 1440px jika `.zone-row` (152+1fr+96+62) melebihi lebar.
- **Fix:**
  ```css
  .cover-wrap { max-width: 1160px; padding-inline: clamp(16px, 3vw, 40px); }
  ```

### P-06 — `#cover::before` grid lines `opacity: 0.5` + `repeating-linear-gradient` — mahal di composite

- **Lokasi:** `L885–894` — `position: fixed; inset: 0;` dengan dua repeating gradient 64px.
- **Dampak:** Di mobile low-end, layer fixed + backdrop-filter + gradient = jank saat scroll cover. Lighthouse Best Practices 1,0 tapi ini tidak terdeteksi.
- **Fix:** ganti dengan `background-image` SVG 1×1 pixel di `.cover-wrap`, atau turunkan ke `opacity: 0.22`.

### P-07 — Responsive breakpoint hanya 2 (`1180px`, `900px`) — tablet 768px dan ponsel 390px tidak ter-cover rapi

- **Lokasi:** `L1189–1332`
- **Dampak:** Di 768px, `#side-dashboard` masih 330px fixed (42% lebar) — menutupi separuh canvas. Di 390px, `.cover-actions` grid 1fr 1fr membuat tombol "Langsung ke titik bencana" terpotong 2 baris.
- **Fix:** tambah breakpoint `768px`:
  ```css
  @media (max-width: 768px){
    #side-dashboard { width: min(360px, 92vw); }
    .cover-actions { grid-template-columns: 1fr; }
  }
  ```

### P-08 — Mobile bottom sheet `translateY(104%)` tanpa `overscroll-behavior`

- **Lokasi:** `L1220–1237`
- **Dampak:** Saat sheet terbuka, scroll ke bawah di dalam `.dash-content` memicu scroll body di belakang (scroll chaining) — terasa "licin".
- **Fix:**
  ```css
  #side-dashboard.mobile-open .dash-content { overscroll-behavior: contain; }
  #cover { overscroll-behavior-y: contain; }
  ```

### P-09 — Slider `input[type=range]` tanpa label terasosiasi

- **Lokasi:** `L2488–2495` — `<input id="slider-exag">` tanpa `<label for>`, hanya `<div class="slider-label"><span>`.
- **Dampak:** Screen reader tidak mengumumkan "Eksagerasi vertikal, slider, 1.5".
- **Fix:**
  ```html
  <label class="slider-label" for="slider-exag"><span>Eksagerasi vertikal</span><span id="lbl-exag" class="val">1.5x</span></label>
  <input type="range" id="slider-exag" aria-labelledby="lbl-exag" ...>
  ```

### P-10 — Checkbox toggle tanpa `role="switch"` dan tanpa `aria-checked`

- **Lokasi:** `L2498–2511` — `appearance: none` + `::after` knob, tapi masih `type="checkbox"` native — oke untuk a11y, tapi `label` membungkus `input` tanpa `for` → klik di `.t-label` tidak selalu toggle di VoiceOver iOS.
- **Fix:** pastikan `label.toggle-row` punya `for` eksplisit atau tambahkan `role="switch"` pada input:
  ```html
  <input type="checkbox" role="switch" aria-label="Tampilkan alur sungai" ...>
  ```

### P-11 — `#layer-ribbon` mask-image memotong pill terakhir

- **Lokasi:** `L187–189` — `mask-image: linear-gradient(90deg, #000 0, #000 calc(100% - 26px), transparent 100%)`
- **Dampak:** Di desktop 1000px, screenshot tidak menunjukkan fade, tapi di 1280px pill "Elevasi" ter-fade 26px — terlihat seperti bug render, bukan indikasi scroll.
- **Fix:** ganti dengan indikator scroll yang eksplisit:
  ```css
  #layer-ribbon::after {
    content:"›"; position:absolute; right:8px; top:50%; translate:0 -50%;
    opacity:.35; pointer-events:none;
  }
  #layer-ribbon.is-scrolled::after { opacity:0; }
  ```

### P-12 — `#right-rail { pointer-events: none }` + `> * { pointer-events: auto }` — fragile

- **Lokasi:** `L514–530`
- **Dampak:** Jika ada elemen ketiga ditambahkan tanpa `> *` wrapper, ia tidak bisa diklik. Juga `overflow-y: auto` pada kontainer dengan `pointer-events: none` tidak bisa di-scroll di Firefox.
- **Fix:** hapus `pointer-events: none` dari `#right-rail`, pakai `pointer-events: auto` saja — tidak ada alasan untuk mematikan event di rail.

### P-13 — `prefers-reduced-motion: reduce { * { transition: none !important } }` terlalu agresif

- **Lokasi:** `L1338–1340`
- **Dampak:** Mematikan **semua** transisi termasuk `opacity` cover — pengguna yang butuh reduced motion justru kehilangan feedback visual penting (cover tiba-tiba hilang tanpa fade).
- **Fix:**
  ```css
  @media (prefers-reduced-motion: reduce){
    *, *::before, *::after { animation-duration: 0.01ms !important; transition-duration: 0.01ms !important; }
    #cover { transition: opacity 0.12s ease; }
  }
  ```

### P-14 — `takeScreenshot()` tanpa pengecekan `renderer` siap

- **Lokasi:** `L3873–3880`
- **Dampak:** Jika user klik "Unduh PNG" sebelum `init()` selesai (cover masih terbuka, 3D belum mount), `renderer.domElement.toDataURL` throw `Cannot read properties of undefined`.
- **Fix:**
  ```js
  function takeScreenshot(){
    if(!renderer || !renderer.domElement) return;
    renderer.render(scene, camera);
    ...
  }
  ```

---

## C. Polish — sentuhan editorial agar terasa "mahal"

### O-01 — Kicker tanpa ornament yang seimbang

- **Lokasi:** `L944–955` — `.kicker::before { width: 30px; height: 1px; background: var(--accent) }`
- **Dampak:** Garis 30px di kiri kicker terlalu pendek dibanding `letter-spacing: 0.17em` yang lebar — terasa "nanggung".
- **Fix:** `width: 36px; height: 1.5px; opacity: 0.6;` atau ganti dengan `border-left` + `padding-left` ala editorial.

### O-02 — Paper grid lines terlalu rapat (64px) dan terlalu kontras

- **Lokasi:** `L885–894` — `64px` grid di cover.
- **Dampak:** Di layar besar, grid terlihat seperti "kertas milimeter" — kurang elegan untuk tema kartografi akademik.
- **Fix:** `128px` atau `96px`, opacity `0.018` (bukan `0.028`).

### O-03 — Plate legenda `flex-wrap` tanpa pemisah visual

- **Lokasi:** `L1030–1038` — `.plate-legend span` hanya `gap: 13px`.
- **Dampak:** Di mobile, 5 item legenda pecah 2 baris tanpa alignment — terlihat berantakan.
- **Fix:**
  ```css
  .plate-legend { gap: 6px 16px; border-top: 1px solid var(--line); padding-top: 8px; }
  .plate-legend span { font-size: 10px; }
  ```

### O-04 — Stat grid cover: `.stat-cell` tanpa hover/selected state

- **Lokasi:** `L1080–1093`
- **Dampak:** 4 kartu statistik (luas kelas, elevasi, dll.) terlihat statis — padahal bisa jadi filter interaktif ke peta.
- **Fix:** tambahkan `cursor: pointer; transition: border-color 0.15s;` + `.stat-cell:hover { border-color: var(--line-2); }`

### O-05 — Zone rows tanpa zebra striping

- **Lokasi:** `L1113–1128` — `.zone-row` hanya `border-bottom`.
- **Dampak:** Di tabel 5 baris, mata sulit tracking horizontal dari nama → bar → area → persen.
- **Fix:**
  ```css
  .zone-row:nth-child(even) { background: rgba(255,255,255,0.45); }
  ```

### O-06 — Event card border-left 2px terlalu tipis untuk membedakan "red" vs "blue"

- **Lokasi:** `L1131–1142` — `border-left: 2px solid var(--danger/blue)`
- **Dampak:** Di layar matte, perbedaan merah/biru hampir tidak terlihat.
- **Fix:** `border-left-width: 3px;` + `background: rgba(166,61,47,0.04)` untuk `.event-card.red`.

### O-07 — Chain steps tanpa garis penghubung vertikal

- **Lokasi:** `L1144–1168` — `.chain-step` hanya `gap: 12px`.
- **Dampak:** Urutan 1→2→3→4 terasa seperti list biasa, bukan "rantai proses".
- **Fix:**
  ```css
  .chain-step:not(:last-child) .chain-num::after {
    content:""; position:absolute; top:22px; left:50%; width:1px; height:10px; background: var(--line-2);
  }
  ```

### O-08 — Cover footer link `border-bottom: 1px solid var(--line-2)` terlihat seperti underline permanen

- **Lokasi:** `L1183`
- **Dampak:** Kesan "link belum dikunjungi" ala 2005.
- **Fix:** `border-bottom: none; text-decoration: underline; text-underline-offset: 3px; text-decoration-color: var(--line-2);` + `hover { text-decoration-color: var(--accent); }`

### O-09 — Brand-mark "DT" tanpa fallback jika font serif gagal load

- **Lokasi:** `L116–128` — `font-family: var(--serif)` pada kotak 38px.
- **Dampak:** Jika Iowan/Palatino tidak ada, fallback Georgia masih oke — tapi `letter-spacing: 0.02em` pada Georgia terlihat lebih lebar.
- **Fix:** tidak kritis — biarkan. Atau ganti dengan SVG monogram.

### O-10 — Scrollbar styling tidak konsisten: cover pakai `thin`, dash-content pakai `8px`, right-rail `none`

- **Lokasi:** `L342–343`, `L882–883`, `L528–529`
- **Dampak:** Di Windows, scrollbar 8px di panel kiri vs hidden di rail kanan terasa tidak sengaja.
- **Fix:** seragamkan:
  ```css
  * { scrollbar-width: thin; scrollbar-color: var(--line-2) transparent; }
  *::-webkit-scrollbar { width: 6px; height: 6px; }
  *::-webkit-scrollbar-thumb { background: var(--line-2); border-radius: 6px; }
  ```

### O-11 — `::selection { background: #cfe2d7 }` tanpa `color`

- **Lokasi:** `L60`
- **Dampak:** Saat user select teks di atas paper #f7f4ec, background #cfe2d7 + text #1a2b26 masih terbaca — tapi di atas `.plate-frame img` (putih) kontras turun.
- **Fix:**
  ```css
  ::selection { background: #1f4b3d; color: #f7f4ec; }
  ```

---

## D. Matriks verifikasi — cara menguji setiap fix

| Kategori | Alat | Kriteria lolos |
|---|---|---|
| Kontras | Lighthouse a11y + manual `contrast()` | Semua teks ≥4,5:1, teks besar ≥3:1 |
| Tap-target | Chrome DevTools → Rendering → Emulate vision + Lighthouse | Semua target ≥44×44, tidak ada overlap |
| Heading | axe DevTools / WAVE | Outline `h1 → h2 → h3` tanpa lompatan |
| Viewport | Manual pinch-zoom 200% di Android/iOS | Layout tidak pecah, teks tetap terbaca |
| Landmark | Screen reader rotor (NVDA/VO) | `banner, main, complementary, contentinfo` muncul |
| Scroll | `document.scrollingElement.scrollTop` + keyboard `PageDown` | Scroll dokumen berfungsi saat cover tertutup |
| Perf | Lighthouse Performance + Network waterfall | HTML <500 KB, JS <300 KB gz, FCP <1,5s |
| SEO | validator.schema.org + opengraphcheck.com | OG image muncul, canonical valid, JSON-LD lolos |

---

## E. Prioritas eksekusi yang disarankan

1. **Hari ini (30 menit):** K-02 viewport, K-06 kontras (2 variabel), K-09 skip-link, K-12 OG/canonical — 4 file edit, dampak Lighthouse terbesar.
2. **Besok (2 jam):** K-01 body tag, K-04 heading, K-08 dialog a11y, K-07 tap-target — butuh urai HTML + JS focus-trap.
3. **Minggu ini (1 hari):** K-10/K-11 perf (ekstrak Three.js + WebP), K-03 scroll architecture — refactoring terbesar.
4. **Polish (opsional):** O-01–O-11 — kerjakan sambil menunggu review dosen.

---

*Audit ini tidak mengubah berkas. Untuk eksekusi fix, buat worktree baru dan rujuk nomor K/P/O di commit message (contoh: `fix(a11y): K-02 buka kunci viewport — WCAG 1.4.4`).*
