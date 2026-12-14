-- =====================================================
-- DEMO PERINTAH SQL - Sistem Informasi Presensi Siswa
-- Jalankan satu per satu di phpMyAdmin > tab SQL
-- (database: db_presensi_siswa)
-- =====================================================
USE db_presensi_siswa;

-- ============ 1. CREATE ============
-- (Database & seluruh tabel dibuat pada file db_presensi_siswa.sql)
CREATE TABLE IF NOT EXISTS log_contoh (
  id INT AUTO_INCREMENT PRIMARY KEY,
  catatan VARCHAR(100)
);

-- ============ 2. ALTER ============
ALTER TABLE siswa ADD COLUMN email_ortu VARCHAR(100) NULL AFTER alamat;    
ALTER TABLE siswa MODIFY COLUMN email_ortu VARCHAR(150) NULL;            
ALTER TABLE siswa ADD INDEX idx_siswa_nama (nama_siswa);                     
ALTER TABLE siswa DROP INDEX idx_siswa_nama;                         
ALTER TABLE siswa DROP COLUMN email_ortu;                                  
DROP TABLE log_contoh;                                                        -- hapus tabel contoh

-- ============ 3. INSERT ============
INSERT INTO mapel (kode_mapel, nama_mapel) VALUES ('SBK', 'Seni Budaya');
INSERT INTO siswa (nis, nama_siswa, jenis_kelamin, tanggal_lahir, alamat, id_kelas)
VALUES ('20260031', 'Dani Kurnia', 'L', '2010-05-17', 'Jl. Contoh No. 1, Bandar Lampung', 1);

-- ============ 4. UPDATE ============
UPDATE siswa 
SET alamat = 'Jl. Baru No. 99, Bandar Lampung' 
WHERE nis = '20260031';
UPDATE presensi SET status = 'Izin', keterangan = 'Surat izin orang tua'
WHERE status = 'Alpha' AND tanggal = '2026-12-07';

-- ============ 5. DELETE ============
DELETE FROM siswa WHERE nis = '20260031';
DELETE FROM mapel WHERE kode_mapel = 'SBK';

-- ============ 6. SELECT + WHERE + ORDER BY ============
SELECT * FROM siswa 
WHERE jenis_kelamin = 'P' 
ORDER BY nama_siswa ASC;
SELECT nis, nama_siswa FROM siswa WHERE nama_siswa LIKE 'A%';
SELECT * FROM presensi WHERE status IN ('Sakit','Izin') AND tanggal BETWEEN '2026-12-01' AND '2026-12-11' ORDER BY tanggal DESC;

-- ============ 7. JOIN ============
-- Daftar siswa beserta kelas dan wali kelas
SELECT s.nis, s.nama_siswa, k.nama_kelas, g.nama_guru AS wali_kelas
FROM siswa s
JOIN kelas k ON k.id_kelas = s.id_kelas
LEFT JOIN guru g ON g.id_guru = k.id_wali
ORDER BY k.nama_kelas, s.nama_siswa;

-- Jadwal pelajaran lengkap
SELECT j.hari, j.jam_mulai, j.jam_selesai, k.nama_kelas, m.nama_mapel, g.nama_guru
FROM jadwal j
JOIN kelas k ON k.id_kelas = j.id_kelas
JOIN mapel m ON m.id_mapel = j.id_mapel
JOIN guru g  ON g.id_guru  = j.id_guru
ORDER BY FIELD(j.hari,'Senin','Selasa','Rabu','Kamis','Jumat','Sabtu'), j.jam_mulai;

-- Detail presensi (4 tabel)
SELECT p.tanggal, s.nama_siswa, k.nama_kelas, m.nama_mapel, p.status, p.keterangan
FROM presensi p
JOIN siswa s  ON s.id_siswa  = p.id_siswa
JOIN jadwal j ON j.id_jadwal = p.id_jadwal
JOIN kelas k  ON k.id_kelas  = j.id_kelas
JOIN mapel m  ON m.id_mapel  = j.id_mapel
ORDER BY p.tanggal DESC, k.nama_kelas;

-- ============ 8. GROUP BY + FUNGSI AGREGAT ============
-- COUNT: jumlah siswa per kelas
SELECT k.nama_kelas, COUNT(s.id_siswa) AS jumlah_siswa
FROM kelas k LEFT JOIN siswa s ON s.id_kelas = k.id_kelas
GROUP BY k.id_kelas, k.nama_kelas;

-- COUNT: rekap status presensi keseluruhan
SELECT status, COUNT(*) AS jumlah 
FROM presensi 
GROUP BY status 
ORDER BY jumlah DESC;

-- Rekap kehadiran per siswa + persentase (SUM, COUNT, ROUND)
SELECT s.nis, s.nama_siswa,
       SUM(p.status='Hadir') AS hadir, SUM(p.status='Izin') AS izin,
       SUM(p.status='Sakit') AS sakit, SUM(p.status='Alpha') AS alpha,
       COUNT(*) AS total,
       ROUND(100*SUM(p.status='Hadir')/COUNT(*),1) AS persen_hadir
FROM siswa s JOIN presensi p ON p.id_siswa = s.id_siswa
GROUP BY s.id_siswa, s.nis, s.nama_siswa
ORDER BY persen_hadir ASC;

-- AVG, MIN, MAX: persentase kehadiran, tanggal awal & akhir per mapel
SELECT m.nama_mapel, ROUND(AVG(p.status='Hadir')*100,1) AS rata_hadir_persen,
       MIN(p.tanggal) AS tanggal_awal, MAX(p.tanggal) AS tanggal_akhir
FROM presensi p
JOIN jadwal j ON j.id_jadwal = p.id_jadwal
JOIN mapel m  ON m.id_mapel  = j.id_mapel
GROUP BY m.id_mapel, m.nama_mapel;

-- HAVING: siswa dengan Alpha minimal 1 kali
SELECT s.nama_siswa, COUNT(*) AS jumlah_alpha
FROM presensi p JOIN siswa s ON s.id_siswa = p.id_siswa
WHERE p.status = 'Alpha'
GROUP BY s.id_siswa, s.nama_siswa
HAVING COUNT(*) >= 1
ORDER BY jumlah_alpha DESC;

-- Beban mengajar guru (jumlah jadwal)
SELECT g.nama_guru, COUNT(j.id_jadwal) AS jumlah_jadwal
FROM guru g LEFT JOIN jadwal j ON j.id_guru = g.id_guru
GROUP BY g.id_guru, g.nama_guru ORDER BY jumlah_jadwal DESC;
