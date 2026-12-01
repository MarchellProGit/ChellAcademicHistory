-- Migration 001: Data warga per KK dan SOP wisata Desa Tajuk
-- localStorage MVP sekarang, siap migrasi ke Turso libSQL
-- Jalankan: turso db shell <db> < 001_tajuk_residents_sop.sql

PRAGMA journal_mode = WAL;
PRAGMA foreign_keys = ON;

-- Profil keluarga, perwakilan satu akun per KK
CREATE TABLE IF NOT EXISTS families (
    id TEXT PRIMARY KEY,
    role TEXT NOT NULL CHECK (role IN ('warga','unit_desa')) DEFAULT 'warga',
    nama_kk TEXT NOT NULL,
    no_kk TEXT,
    dusun TEXT,
    rt_rw TEXT,
    lat REAL,
    lng REAL,
    dibuat_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ','now'))
);
CREATE INDEX IF NOT EXISTS idx_families_dusun ON families(dusun);
CREATE INDEX IF NOT EXISTS idx_families_role ON families(role);

-- Kendaraan milik keluarga, untuk rencana evakuasi
CREATE TABLE IF NOT EXISTS vehicles (
    id TEXT PRIMARY KEY,
    family_id TEXT NOT NULL REFERENCES families(id) ON DELETE CASCADE,
    jenis TEXT NOT NULL CHECK (jenis IN ('motor','mobil','pickup','truk','gerobak','sepeda_lainnya')),
    nopol TEXT,
    kapasitas_orang INTEGER NOT NULL DEFAULT 1 CHECK (kapasitas_orang >= 1),
    kondisi TEXT NOT NULL CHECK (kondisi IN ('baik','rusak_ringan','tidak_layak')) DEFAULT 'baik',
    keterangan TEXT,
    dibuat_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ','now'))
);
CREATE INDEX IF NOT EXISTS idx_vehicles_family ON vehicles(family_id);

-- Kelompok rentan per anggota keluarga
CREATE TABLE IF NOT EXISTS vulnerable_residents (
    id TEXT PRIMARY KEY,
    family_id TEXT NOT NULL REFERENCES families(id) ON DELETE CASCADE,
    nik TEXT,
    nama TEXT NOT NULL,
    kategori TEXT NOT NULL CHECK (kategori IN ('balita','lansia','disabilitas','ibu_hamil','lainnya')),
    usia_angka INTEGER CHECK (usia_angka >= 0 AND usia_angka <= 120),
    kebutuhan_khusus TEXT NOT NULL CHECK (kebutuhan_khusus IN ('kursi_roda','obat_rutin','pendamping','tidak_ada')) DEFAULT 'tidak_ada',
    catatan TEXT,
    dibuat_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ','now'))
);
CREATE INDEX IF NOT EXISTS idx_vuln_family ON vulnerable_residents(family_id);
CREATE INDEX IF NOT EXISTS idx_vuln_kategori ON vulnerable_residents(kategori);

-- Hewan peliharaan dan ternak
CREATE TABLE IF NOT EXISTS pets_livestock (
    id TEXT PRIMARY KEY,
    family_id TEXT NOT NULL REFERENCES families(id) ON DELETE CASCADE,
    jenis TEXT NOT NULL CHECK (jenis IN ('ayam','kambing','sapi','kerbau','kucing','anjing','burung','lainnya')),
    jumlah INTEGER NOT NULL CHECK (jumlah >= 1),
    lokasi_kandang TEXT NOT NULL CHECK (lokasi_kandang IN ('samping_rumah','kandang_komunal','kebun','lainnya')) DEFAULT 'samping_rumah',
    catatan_evakuasi TEXT,
    dibuat_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ','now'))
);
CREATE INDEX IF NOT EXISTS idx_pets_family ON pets_livestock(family_id);

-- SOP wisata dan kebencanaan, dikelola unit desa
CREATE TABLE IF NOT EXISTS sops (
    id TEXT PRIMARY KEY,
    judul TEXT NOT NULL,
    unit TEXT NOT NULL DEFAULT 'Unit Wisata Desa Tajuk',
    deskripsi_singkat TEXT,
    kategori TEXT NOT NULL CHECK (kategori IN ('jalur_evakuasi','kedatangan_pengunjung','cuaca_ekstrem','kebencanaan','umum')) DEFAULT 'umum',
    langkah TEXT NOT NULL DEFAULT '[]',
    status TEXT NOT NULL CHECK (status IN ('draft','publish')) DEFAULT 'draft',
    penulis TEXT,
    diperbarui_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%SZ','now'))
);
CREATE INDEX IF NOT EXISTS idx_sops_status ON sops(status);
CREATE INDEX IF NOT EXISTS idx_sops_kategori ON sops(kategori);
