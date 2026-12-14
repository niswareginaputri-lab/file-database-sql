CREATE DATABASE IF NOT EXISTS `db_presensi_siswa`
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `db_presensi_siswa`;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `presensi`;
DROP TABLE IF EXISTS `jadwal`;
DROP TABLE IF EXISTS `siswa`;
DROP TABLE IF EXISTS `kelas`;
DROP TABLE IF EXISTS `mapel`;
DROP TABLE IF EXISTS `guru`;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------- STRUKTUR TABEL ----------------------
CREATE TABLE `guru` (
  `id_guru`   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nip`       VARCHAR(20)  NOT NULL,
  `nama_guru` VARCHAR(100) NOT NULL,
  `email`     VARCHAR(100) DEFAULT NULL,
  `telepon`   VARCHAR(15)  DEFAULT NULL,
  PRIMARY KEY (`id_guru`),
  UNIQUE KEY `uk_guru_nip` (`nip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `kelas` (
  `id_kelas`     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama_kelas`   VARCHAR(30)  NOT NULL,
  `tahun_ajaran` VARCHAR(9)   NOT NULL,
  `id_wali`      INT UNSIGNED DEFAULT NULL,
  PRIMARY KEY (`id_kelas`),
  UNIQUE KEY `uk_kelas_nama` (`nama_kelas`, `tahun_ajaran`),
  CONSTRAINT `fk_kelas_wali` FOREIGN KEY (`id_wali`) REFERENCES `guru` (`id_guru`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `siswa` (
  `id_siswa`      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `nis`           VARCHAR(15)  NOT NULL,
  `nama_siswa`    VARCHAR(100) NOT NULL,
  `jenis_kelamin` ENUM('L','P') NOT NULL,
  `tanggal_lahir` DATE         NOT NULL,
  `alamat`        VARCHAR(200) DEFAULT NULL,
  `id_kelas`      INT UNSIGNED NOT NULL,
  PRIMARY KEY (`id_siswa`),
  UNIQUE KEY `uk_siswa_nis` (`nis`),
  CONSTRAINT `fk_siswa_kelas` FOREIGN KEY (`id_kelas`) REFERENCES `kelas` (`id_kelas`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `mapel` (
  `id_mapel`   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode_mapel` VARCHAR(10)  NOT NULL,
  `nama_mapel` VARCHAR(80)  NOT NULL,
  PRIMARY KEY (`id_mapel`),
  UNIQUE KEY `uk_mapel_kode` (`kode_mapel`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `jadwal` (
  `id_jadwal`   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_kelas`    INT UNSIGNED NOT NULL,
  `id_mapel`    INT UNSIGNED NOT NULL,
  `id_guru`     INT UNSIGNED NOT NULL,
  `hari`        ENUM('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu') NOT NULL,
  `jam_mulai`   TIME NOT NULL,
  `jam_selesai` TIME NOT NULL,
  PRIMARY KEY (`id_jadwal`),
  CONSTRAINT `chk_jadwal_jam` CHECK (`jam_selesai` > `jam_mulai`),
  CONSTRAINT `fk_jadwal_kelas` FOREIGN KEY (`id_kelas`) REFERENCES `kelas` (`id_kelas`) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_jadwal_mapel` FOREIGN KEY (`id_mapel`) REFERENCES `mapel` (`id_mapel`) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_jadwal_guru`  FOREIGN KEY (`id_guru`)  REFERENCES `guru`  (`id_guru`)  ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `presensi` (
  `id_presensi` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `id_jadwal`   INT UNSIGNED NOT NULL,
  `id_siswa`    INT UNSIGNED NOT NULL,
  `tanggal`     DATE NOT NULL,
  `status`      ENUM('Hadir','Izin','Sakit','Alpha') NOT NULL DEFAULT 'Hadir',
  `keterangan`  VARCHAR(150) DEFAULT NULL,
  PRIMARY KEY (`id_presensi`),
  UNIQUE KEY `uk_presensi` (`id_jadwal`, `id_siswa`, `tanggal`),
  CONSTRAINT `fk_presensi_jadwal` FOREIGN KEY (`id_jadwal`) REFERENCES `jadwal` (`id_jadwal`) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_presensi_siswa`  FOREIGN KEY (`id_siswa`)  REFERENCES `siswa`  (`id_siswa`)  ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------- DATA UJI ----------------------
INSERT INTO `guru` (`nip`, `nama_guru`, `email`, `telepon`) VALUES
('197805122005011002', 'Drs. Ahmad Fauzi', 'ahmad.fauzi@smanusantara.sch.id', '081234567801'),
('198003142006042001', 'Siti Nurhaliza, S.Pd', 'siti.nurhaliza@smanusantara.sch.id', '081234567802'),
('198212202008011003', 'Budi Santoso, S.Pd', 'budi.santoso@smanusantara.sch.id', '081234567803'),
('198507082010012004', 'Dewi Lestari, M.Pd', 'dewi.lestari@smanusantara.sch.id', '081234567804'),
('197911302003121001', 'Hendra Wijaya, S.Si', 'hendra.wijaya@smanusantara.sch.id', '081234567805'),
('198609172011012002', 'Rina Marlina, S.Pd', 'rina.marlina@smanusantara.sch.id', '081234567806'),
('198101252007011005', 'Agus Prasetyo, S.Pd', 'agus.prasetyo@smanusantara.sch.id', '081234567807'),
('198804032012022001', 'Lilis Suryani, S.E', 'lilis.suryani@smanusantara.sch.id', '081234567808'),
('199002142015011001', 'Reza Pratama, S.Kom', 'reza.pratama@smanusantara.sch.id', '081234567809'),
('198206062009011006', 'Doni Kurniawan, S.Pd', 'doni.kurniawan@smanusantara.sch.id', '081234567810');

INSERT INTO `kelas` (`nama_kelas`, `tahun_ajaran`, `id_wali`) VALUES
('X IPA 1', '2026/2027', 1),
('X IPA 2', '2026/2027', 2),
('X IPS 1', '2026/2027', 3),
('X IPS 2', '2026/2027', 4),
('XI IPA 1', '2026/2027', 5),
('XI IPA 2', '2026/2027', 6),
('XI IPS 1', '2026/2027', 7),
('XI IPS 2', '2026/2027', 8),
('XII IPA 1', '2026/2027', 9),
('XII IPS 1', '2026/2027', 10);

INSERT INTO `siswa` (`nis`, `nama_siswa`, `jenis_kelamin`, `tanggal_lahir`, `alamat`, `id_kelas`) VALUES
('20260001', 'Aditya Pratama', 'L', '2010-01-01', 'Jl. Kartini No. 12, Bandar Lampung', 1),
('20260002', 'Aisyah Putri', 'P', '2010-02-04', 'Jl. Ahmad Yani No. 45, Bandar Lampung', 1),
('20260003', 'Bagas Saputra', 'L', '2010-03-07', 'Jl. Diponegoro No. 7, Bandar Lampung', 1),
('20260004', 'Citra Maharani', 'P', '2010-04-10', 'Jl. Sudirman No. 88, Bandar Lampung', 2),
('20260005', 'Dimas Anggara', 'L', '2010-05-13', 'Jl. Pahlawan No. 3, Bandar Lampung', 2),
('20260006', 'Eka Wulandari', 'P', '2010-06-16', 'Jl. Cendana No. 21, Bandar Lampung', 2),
('20260007', 'Farhan Hidayat', 'L', '2010-07-19', 'Jl. Melati No. 9, Bandar Lampung', 3),
('20260008', 'Gita Permata', 'P', '2010-08-22', 'Jl. Mawar No. 15, Bandar Lampung', 3),
('20260009', 'Hafiz Ramadhan', 'L', '2010-09-25', 'Jl. Kenanga No. 30, Bandar Lampung', 3),
('20260010', 'Indah Sari', 'P', '2010-10-01', 'Jl. Flamboyan No. 5, Bandar Lampung', 4),
('20260011', 'Joko Susilo', 'L', '2010-11-04', 'Jl. Kartini No. 12, Bandar Lampung', 4),
('20260012', 'Kirana Dewi', 'P', '2010-12-07', 'Jl. Ahmad Yani No. 45, Bandar Lampung', 4),
('20260013', 'Lutfi Hakim', 'L', '2009-01-10', 'Jl. Diponegoro No. 7, Bandar Lampung', 5),
('20260014', 'Maya Anggraini', 'P', '2009-02-13', 'Jl. Sudirman No. 88, Bandar Lampung', 5),
('20260015', 'Naufal Akbar', 'L', '2009-03-16', 'Jl. Pahlawan No. 3, Bandar Lampung', 5),
('20260016', 'Olivia Rahma', 'P', '2009-04-19', 'Jl. Cendana No. 21, Bandar Lampung', 6),
('20260017', 'Putra Mahendra', 'L', '2009-05-22', 'Jl. Melati No. 9, Bandar Lampung', 6),
('20260018', 'Qonita Azzahra', 'P', '2009-06-25', 'Jl. Mawar No. 15, Bandar Lampung', 6),
('20260019', 'Rizky Firmansyah', 'L', '2009-07-01', 'Jl. Kenanga No. 30, Bandar Lampung', 7),
('20260020', 'Salsabila Nur', 'P', '2009-08-04', 'Jl. Flamboyan No. 5, Bandar Lampung', 7),
('20260021', 'Taufik Hidayat', 'L', '2009-09-07', 'Jl. Kartini No. 12, Bandar Lampung', 7),
('20260022', 'Umi Kalsum', 'P', '2009-10-10', 'Jl. Ahmad Yani No. 45, Bandar Lampung', 8),
('20260023', 'Vino Aditya', 'L', '2009-11-13', 'Jl. Diponegoro No. 7, Bandar Lampung', 8),
('20260024', 'Winda Lestari', 'P', '2009-12-16', 'Jl. Sudirman No. 88, Bandar Lampung', 8),
('20260025', 'Xavier Putra', 'L', '2008-01-19', 'Jl. Pahlawan No. 3, Bandar Lampung', 9),
('20260026', 'Yuni Astuti', 'P', '2008-02-22', 'Jl. Cendana No. 21, Bandar Lampung', 9),
('20260027', 'Zaki Mubarak', 'L', '2008-03-25', 'Jl. Melati No. 9, Bandar Lampung', 9),
('20260028', 'Anisa Fitri', 'P', '2008-04-01', 'Jl. Mawar No. 15, Bandar Lampung', 10),
('20260029', 'Bayu Nugroho', 'L', '2008-05-04', 'Jl. Kenanga No. 30, Bandar Lampung', 10),
('20260030', 'Cahya Ningsih', 'P', '2008-06-07', 'Jl. Flamboyan No. 5, Bandar Lampung', 10);

INSERT INTO `mapel` (`kode_mapel`, `nama_mapel`) VALUES
('MTK', 'Matematika'),
('BIN', 'Bahasa Indonesia'),
('BING', 'Bahasa Inggris'),
('FIS', 'Fisika'),
('KIM', 'Kimia'),
('BIO', 'Biologi'),
('SEJ', 'Sejarah'),
('EKO', 'Ekonomi'),
('INF', 'Informatika'),
('PJOK', 'Pendidikan Jasmani');

INSERT INTO `jadwal` (`id_kelas`, `id_mapel`, `id_guru`, `hari`, `jam_mulai`, `jam_selesai`) VALUES
(1, 1, 1, 'Senin', '07:00:00', '08:30:00'),
(2, 2, 2, 'Senin', '08:30:00', '10:00:00'),
(3, 3, 3, 'Selasa', '07:00:00', '08:30:00'),
(4, 4, 4, 'Selasa', '08:30:00', '10:00:00'),
(5, 5, 5, 'Rabu', '07:00:00', '08:30:00'),
(6, 6, 6, 'Rabu', '08:30:00', '10:00:00'),
(7, 7, 7, 'Kamis', '07:00:00', '08:30:00'),
(8, 8, 8, 'Kamis', '08:30:00', '10:00:00'),
(9, 9, 9, 'Jumat', '07:00:00', '08:30:00'),
(10, 10, 10, 'Jumat', '08:30:00', '10:00:00'),
(1, 9, 9, 'Rabu', '10:15:00', '11:45:00'),
(5, 4, 4, 'Kamis', '10:15:00', '11:45:00');

INSERT INTO `presensi` (`id_jadwal`, `id_siswa`, `tanggal`, `status`, `keterangan`) VALUES
(1, 1, '2026-11-23', 'Hadir', ''),
(1, 2, '2026-11-23', 'Hadir', ''),
(1, 3, '2026-11-23', 'Hadir', ''),
(1, 1, '2026-11-30', 'Sakit', 'Flu'),
(1, 2, '2026-11-30', 'Hadir', ''),
(1, 3, '2026-11-30', 'Hadir', ''),
(1, 1, '2026-12-07', 'Hadir', ''),
(1, 2, '2026-12-07', 'Hadir', ''),
(1, 3, '2026-12-07', 'Hadir', ''),
(2, 4, '2026-11-23', 'Izin', 'Keperluan keluarga'),
(2, 5, '2026-11-23', 'Hadir', ''),
(2, 6, '2026-11-23', 'Hadir', ''),
(2, 4, '2026-11-30', 'Hadir', ''),
(2, 5, '2026-11-30', 'Izin', 'Mengurus dokumen'),
(2, 6, '2026-11-30', 'Izin', 'Mengurus dokumen'),
(2, 4, '2026-12-07', 'Hadir', ''),
(2, 5, '2026-12-07', 'Hadir', ''),
(2, 6, '2026-12-07', 'Sakit', 'Flu'),
(3, 7, '2026-11-24', 'Hadir', ''),
(3, 8, '2026-11-24', 'Hadir', ''),
(3, 9, '2026-11-24', 'Izin', 'Keperluan keluarga'),
(3, 7, '2026-12-01', 'Hadir', ''),
(3, 8, '2026-12-01', 'Hadir', ''),
(3, 9, '2026-12-01', 'Hadir', ''),
(3, 7, '2026-12-08', 'Hadir', ''),
(3, 8, '2026-12-08', 'Hadir', ''),
(3, 9, '2026-12-08', 'Hadir', ''),
(4, 10, '2026-11-24', 'Alpha', 'Tanpa keterangan'),
(4, 11, '2026-11-24', 'Hadir', ''),
(4, 12, '2026-11-24', 'Izin', 'Keperluan keluarga'),
(4, 10, '2026-12-01', 'Izin', 'Acara keluarga'),
(4, 11, '2026-12-01', 'Hadir', ''),
(4, 12, '2026-12-01', 'Sakit', 'Demam'),
(4, 10, '2026-12-08', 'Hadir', ''),
(4, 11, '2026-12-08', 'Hadir', ''),
(4, 12, '2026-12-08', 'Hadir', ''),
(5, 13, '2026-11-25', 'Hadir', ''),
(5, 14, '2026-11-25', 'Sakit', 'Surat dokter'),
(5, 15, '2026-11-25', 'Hadir', ''),
(5, 13, '2026-12-02', 'Hadir', ''),
(5, 14, '2026-12-02', 'Hadir', ''),
(5, 15, '2026-12-02', 'Hadir', ''),
(5, 13, '2026-12-09', 'Hadir', ''),
(5, 14, '2026-12-09', 'Hadir', ''),
(5, 15, '2026-12-09', 'Hadir', ''),
(6, 16, '2026-11-25', 'Sakit', 'Flu'),
(6, 17, '2026-11-25', 'Hadir', ''),
(6, 18, '2026-11-25', 'Hadir', ''),
(6, 16, '2026-12-02', 'Sakit', 'Flu'),
(6, 17, '2026-12-02', 'Hadir', ''),
(6, 18, '2026-12-02', 'Sakit', 'Flu'),
(6, 16, '2026-12-09', 'Hadir', ''),
(6, 17, '2026-12-09', 'Hadir', ''),
(6, 18, '2026-12-09', 'Alpha', 'Tanpa keterangan'),
(7, 19, '2026-11-26', 'Hadir', ''),
(7, 20, '2026-11-26', 'Hadir', ''),
(7, 21, '2026-11-26', 'Hadir', ''),
(7, 19, '2026-12-03', 'Alpha', 'Tanpa keterangan'),
(7, 20, '2026-12-03', 'Hadir', ''),
(7, 21, '2026-12-03', 'Hadir', ''),
(7, 19, '2026-12-10', 'Hadir', ''),
(7, 20, '2026-12-10', 'Hadir', ''),
(7, 21, '2026-12-10', 'Alpha', 'Tanpa keterangan'),
(8, 22, '2026-11-26', 'Hadir', ''),
(8, 23, '2026-11-26', 'Hadir', ''),
(8, 24, '2026-11-26', 'Hadir', ''),
(8, 22, '2026-12-03', 'Hadir', ''),
(8, 23, '2026-12-03', 'Hadir', ''),
(8, 24, '2026-12-03', 'Hadir', ''),
(8, 22, '2026-12-10', 'Hadir', ''),
(8, 23, '2026-12-10', 'Hadir', ''),
(8, 24, '2026-12-10', 'Hadir', ''),
(9, 25, '2026-11-27', 'Hadir', ''),
(9, 26, '2026-11-27', 'Hadir', ''),
(9, 27, '2026-11-27', 'Hadir', ''),
(9, 25, '2026-12-04', 'Hadir', ''),
(9, 26, '2026-12-04', 'Hadir', ''),
(9, 27, '2026-12-04', 'Hadir', ''),
(9, 25, '2026-12-11', 'Hadir', ''),
(9, 26, '2026-12-11', 'Hadir', ''),
(9, 27, '2026-12-11', 'Izin', 'Keperluan keluarga'),
(10, 28, '2026-11-27', 'Hadir', ''),
(10, 29, '2026-11-27', 'Hadir', ''),
(10, 30, '2026-11-27', 'Hadir', ''),
(10, 28, '2026-12-04', 'Izin', 'Mengurus dokumen'),
(10, 29, '2026-12-04', 'Hadir', ''),
(10, 30, '2026-12-04', 'Alpha', 'Tanpa keterangan'),
(10, 28, '2026-12-11', 'Hadir', ''),
(10, 29, '2026-12-11', 'Izin', 'Keperluan keluarga'),
(10, 30, '2026-12-11', 'Hadir', ''),
(11, 1, '2026-11-25', 'Sakit', 'Surat dokter'),
(11, 2, '2026-11-25', 'Hadir', ''),
(11, 3, '2026-11-25', 'Hadir', ''),
(11, 1, '2026-12-02', 'Hadir', ''),
(11, 2, '2026-12-02', 'Hadir', ''),
(11, 3, '2026-12-02', 'Hadir', ''),
(11, 1, '2026-12-09', 'Hadir', ''),
(11, 2, '2026-12-09', 'Hadir', ''),
(11, 3, '2026-12-09', 'Izin', 'Keperluan keluarga'),
(12, 13, '2026-11-26', 'Hadir', ''),
(12, 14, '2026-11-26', 'Hadir', ''),
(12, 15, '2026-11-26', 'Hadir', ''),
(12, 13, '2026-12-03', 'Hadir', ''),
(12, 14, '2026-12-03', 'Hadir', ''),
(12, 15, '2026-12-03', 'Hadir', ''),
(12, 13, '2026-12-10', 'Hadir', ''),
(12, 14, '2026-12-10', 'Hadir', ''),
(12, 15, '2026-12-10', 'Hadir', '');

