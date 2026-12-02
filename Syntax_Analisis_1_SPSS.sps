* Encoding: UTF-8.
* Menetapkan judul ilmiah studi kasus untuk dokumen output.
TITLE 'Indeks Kesejahteraan Digital-Ekonomi, Tipologi Klaster Wilayah, dan Pemodelan Multilevel Pengeluaran Rumah Tangga (Simulasi N = 50.000)'.
SUBTITLE 'Alur Reproducible SPSS Syntax: Simulasi Mikrodata, Cleaning, PCA Index, K-Means Clustering, dan Linear Mixed Model'.

* Menetapkan seed acak agar hasil simulasi 50.000 baris konsisten.
SET SEED 20261202.

* Menutup/menghapus dataset lama jika ada lalu membuat 50.000 baris baru.
DATASET CLOSE ALL.

NEW FILE.
INPUT PROGRAM.
LOOP #i = 1 TO 50000.
  COMPUTE id_keluarga = #i.
  END CASE.
END LOOP.
END FILE.
END INPUT PROGRAM.
EXECUTE.

* Mengaktifkan nama dataset baru dan membawanya ke tampilan depan.
DATASET NAME data_50k_raw WINDOW=FRONT.

* Membentuk 25 klaster kabupaten/kota (2.000 keluarga per klaster) dan efek acak wilayah.
COMPUTE id_kabkota = TRUNC((id_keluarga - 1) / 2000) + 1.
COMPUTE u_klaster = NORMAL(0.16).

* Membentuk wilayah (1 = Perkotaan, 2 = Perdesaan) bervariasi antar-wilayah.
COMPUTE p_kota = 0.25 + 0.025 * MOD(id_kabkota, 10).
COMPUTE wilayah = 2.
IF (UNIFORM(1) < p_kota) wilayah = 1.

* Membentuk jumlah anggota rumah tangga (1 s.d. 10 ART).
COMPUTE jml_art = RND(RV.GAMMA(5.5, 0.65)).
IF (jml_art < 1) jml_art = 1.
IF (jml_art > 10) jml_art = 10.

* Membentuk pendidikan KRT (1 = SMP ke Bawah, 2 = SMA/SMK, 3 = Diploma/Sarjana).
COMPUTE u_dik = UNIFORM(1).
COMPUTE dik_krt = 1.
IF (wilayah = 1 AND u_dik > 0.34) dik_krt = 2.
IF (wilayah = 1 AND u_dik > 0.70) dik_krt = 3.
IF (wilayah = 2 AND u_dik > 0.60) dik_krt = 2.
IF (wilayah = 2 AND u_dik > 0.89) dik_krt = 3.

* Membentuk pendapatan per kapita bulanan (Rp) berdistribusi log-normal.
COMPUTE mu_kap = 14.08 + 0.26 * (wilayah = 1) + 0.22 * (dik_krt = 2) + 0.48 * (dik_krt = 3) + u_klaster.
COMPUTE kapita_bulanan = RND(EXP(NORMAL(0.40) + mu_kap)).

* Membentuk pengeluaran per kapita dan total pengeluaran keluarga bulanan (Rp).
COMPUTE rasio_sim = 0.62 + 0.08 * (wilayah = 2) - 0.04 * (dik_krt = 3) + NORMAL(0.10).
IF (rasio_sim < 0.25) rasio_sim = 0.25.
IF (rasio_sim > 1.25) rasio_sim = 1.25.
COMPUTE pengeluaran_kapita = RND(kapita_bulanan * rasio_sim).
COMPUTE pengeluaran_keluarga = RND(pengeluaran_kapita * jml_art).

* Membentuk status akses internet (0 = Tidak, 1 = Ya).
COMPUTE z_net = -1.60 + 1.15 * (wilayah = 1) + 0.65 * (dik_krt = 2) + 1.35 * (dik_krt = 3) + 0.00000045 * pengeluaran_kapita + 1.25 * u_klaster.
COMPUTE p_net = 1 / (1 + EXP(-z_net)).
COMPUTE akses_internet = 0.
IF (UNIFORM(1) < p_net) akses_internet = 1.

* Menyisipkan sekitar 0,5% kasus anomali/missing terkontrol untuk latihan cleaning.
COMPUTE u_anom = UNIFORM(1).
IF (u_anom <= 0.0015) kapita_bulanan = -50000.
IF (u_anom > 0.0015 AND u_anom <= 0.0030) jml_art = 0.
IF (u_anom > 0.0030 AND u_anom <= 0.0045) pengeluaran_keluarga = $SYSMIS.
IF (u_anom > 0.0045 AND u_anom <= 0.0055) wilayah = 9.
EXECUTE.

* Menghapus variabel bantu simulasi dan merapikan format serta label.
DELETE VARIABLES u_klaster p_kota u_dik mu_kap rasio_sim z_net p_net u_anom.

FORMATS id_keluarga id_kabkota (F6.0) jml_art dik_krt wilayah akses_internet (F2.0)
  kapita_bulanan pengeluaran_kapita pengeluaran_keluarga (F12.0).

VARIABLE LABELS
  id_keluarga 'Identitas unik keluarga'
  id_kabkota 'Kode wilayah kabupaten/kota (1-25)'
  wilayah 'Klasifikasi wilayah tempat tinggal'
  jml_art 'Jumlah anggota rumah tangga (ART)'
  dik_krt 'Tingkat pendidikan kepala rumah tangga'
  kapita_bulanan 'Pendapatan per kapita bulanan (Rp)'
  pengeluaran_kapita 'Pengeluaran per kapita bulanan (Rp)'
  pengeluaran_keluarga 'Total pengeluaran keluarga bulanan (Rp)'
  akses_internet 'Kepemilikan akses internet rumah tangga'.

VALUE LABELS wilayah 1 'Perkotaan' 2 'Perdesaan'.
VALUE LABELS dik_krt 1 'SMP ke Bawah' 2 'SMA / SMK' 3 'Diploma / Sarjana'.
VALUE LABELS akses_internet 0 'Tidak' 1 'Ya'.

* Menyimpan dataset simulasi mentah ke 01_Raw_Data dan menampilkan ringkasan 50.000 baris.
SAVE OUTFILE='E:\SPSS_Mikro\Analisis 1 SPSS\dummy_keluarga_50k.sav'.
FREQUENCIES VARIABLES=id_kabkota wilayah dik_krt akses_internet
  /ORDER=ANALYSIS.

* -----------------------------------------------------------------------------------------------------------------------
Bagian 2: Data Cleaning, Transformasi & Pembentukan Indeks Komposit (PCA)
-------------------------------------------------------------------------------------------------------------------------.
* Membuka data mentah 50.000 keluarga.
GET FILE='E:\SPSS_Mikro\Analisis 1 SPSS\dummy_keluarga_50k.sav'.
DATASET NAME data_50k WINDOW=FRONT.

* Deteksi anomali per variabel.
COMPUTE anom_id = (SYSMIS(id_keluarga) OR id_keluarga <= 0).
COMPUTE anom_kab = (SYSMIS(id_kabkota) OR NOT RANGE(id_kabkota, 1, 25)).
COMPUTE anom_wil = (SYSMIS(wilayah) OR NOT ANY(wilayah, 1, 2)).
COMPUTE anom_art = (SYSMIS(jml_art) OR jml_art < 1 OR jml_art > 15).
COMPUTE anom_dik = (SYSMIS(dik_krt) OR NOT ANY(dik_krt, 1, 2, 3)).
COMPUTE anom_kap = (SYSMIS(kapita_bulanan) OR kapita_bulanan <= 0).
COMPUTE anom_pkap = (SYSMIS(pengeluaran_kapita) OR pengeluaran_kapita <= 0).
COMPUTE anom_pkel = (SYSMIS(pengeluaran_keluarga) OR pengeluaran_keluarga <= 0).
COMPUTE anom_net = (SYSMIS(akses_internet) OR NOT ANY(akses_internet, 0, 1)).
COMPUTE anom_total = (MAX(anom_id, anom_kab, anom_wil, anom_art, anom_dik, anom_kap, anom_pkap, anom_pkel, anom_net) = 1).
EXECUTE.

FREQUENCIES VARIABLES=anom_total.

* Menyaring kasus bersih dan membentuk variabel transformasi dasar.
SELECT IF (anom_total = 0).
DELETE VARIABLES anom_id anom_kab anom_wil anom_art anom_dik anom_kap anom_pkap anom_pkel anom_net anom_total.

COMPUTE ln_kapita = LN(kapita_bulanan).
COMPUTE ln_peng_kap = LN(pengeluaran_kapita).
COMPUTE ln_peng_kel = LN(pengeluaran_keluarga).
COMPUTE indeks_pendidikan = (dik_krt - 1) / 2.
EXECUTE.

* Analisis Multivariat 1: Pembentukan Indeks Kesejahteraan Digital-Ekonomi via PCA (FACTOR).
* Menggunakan 4 indikator terstandarisasi: ln_kapita, ln_peng_kap, indeks_pendidikan, dan akses_internet.
FACTOR
  /VARIABLES ln_kapita ln_peng_kap indeks_pendidikan akses_internet
  /MISSING LISTWISE
  /ANALYSIS ln_kapita ln_peng_kap indeks_pendidikan akses_internet
  /PRINT INITIAL KMO EXTRACTION
  /CRITERIA FACTORS(1) ITERATE(25)
  /EXTRACTION PC
  /ROTATION NOROTATE
  /SAVE REG(ALL)
  /METHOD=CORRELATION.

* Menghitung nilai minimum dan maksimum skor komponen utama (FAC1_1) untuk normalisasi skala 0-100.
AGGREGATE
  /OUTFILE=* MODE=ADDVARIABLES
  /fac_min = MIN(FAC1_1)
  /fac_max = MAX(FAC1_1).

COMPUTE indeks_kesejahteraan = ((FAC1_1 - fac_min) / (fac_max - fac_min)) * 100.
DELETE VARIABLES fac_min fac_max.
FORMATS ln_kapita ln_peng_kap ln_peng_kel FAC1_1 indeks_kesejahteraan (F8.2).

VARIABLE LABELS
  FAC1_1 'Skor komponen utama pertama (PCA Z-score)'
  indeks_kesejahteraan 'Indeks Kesejahteraan Digital-Ekonomi Rumah Tangga (0-100)'.

* Menyimpan dataset bersih 50k lengkap dengan skor indeks PCA ke 03_Processed.
SAVE OUTFILE='E:\SPSS_Mikro\Analisis 1 SPSS\dummy_keluarga_50k_clean.sav'.

*----------------------------------------------------------------------------------------------------------------------------------------------------------
Bagian 3: Agregasi Wilayah, Clustering Kabupaten/Kota (QUICK CLUSTER) & Gambar Tipologi Wilayah
-----------------------------------------------------------------------------------------------------------------------------------------------------------.
* Membuka dataset bersih level keluarga.
GET FILE='E:\SPSS_Mikro\Dasar SPSS\03_Processed\dummy_keluarga_50k_clean.sav'.
DATASET NAME data_50k_clean WINDOW=FRONT.

* Mengagregasi data mikro ke level 25 kabupaten/kota untuk analisis klaster wilayah.
AGGREGATE
  /OUTFILE='E:\SPSS_Mikro\Analisis 1 SPSS\agregat_25_kabkota.sav'
  /BREAK=id_kabkota
  /jumlah_keluarga = N
  /mean_indeks = MEAN(indeks_kesejahteraan)
  /mean_ln_peng = MEAN(ln_peng_kel)
  /persen_internet = MEAN(akses_internet)
  /persen_kota = MEAN(wilayah).

* Membuka dataset agregat 25 kabupaten/kota.
GET FILE='E:\SPSS_Mikro\Analisis 1 SPSS\agregat_25_kabkota.sav'.
DATASET NAME data_wilayah WINDOW=FRONT.

* Mengonversi proporsi akses internet menjadi persentase (0-100%).
COMPUTE pct_internet = persen_internet * 100.
FORMATS mean_indeks mean_ln_peng pct_internet (F8.2).

VARIABLE LABELS
  mean_indeks 'Rata-rata Indeks Kesejahteraan Digital-Ekonomi (0-100)'
  mean_ln_peng 'Rata-rata Log Pengeluaran Keluarga'
  pct_internet 'Persentase Rumah Tangga Berakses Internet (%)'.

* Standardisasi variabel sebelum clustering agar skala sebanding.
DESCRIPTIVES VARIABLES=mean_indeks pct_internet mean_ln_peng
  /SAVE.

* Analisis Multivariat 2: K-Means Clustering (3 Tipologi Klaster Wilayah).
QUICK CLUSTER Zmean_indeks Zpct_internet Zmean_ln_peng
  /MISSING=LISTWISE
  /CRITERIA=CLUSTER(3) MXITER(20) CONVERGE(0)
  /METHOD=KMEANS(NOUPDATE)
  /SAVE CLUSTER(klaster_wilayah) DISTANCE(jarak_klaster)
  /PRINT INITIAL ANOVA CLUSTER.

VALUE LABELS klaster_wilayah
  1 'Klaster 1'
  2 'Klaster 2'
  3 'Klaster 3'.

* Gambar Clustering Wilayah: Scatterplot 2D Indeks Kesejahteraan vs Akses Internet menurut Klaster Wilayah.
GRAPH
  /SCATTERPLOT(BIVAR)=pct_internet WITH mean_indeks BY klaster_wilayah
  /TITLE='Peta Tipologi Klaster 25 Kabupaten/Kota: Indeks Kesejahteraan vs Akses Internet'.

* Grafik Batang Perbandingan Rata-Rata Indeks per Klaster Wilayah.
GRAPH
  /BAR(SIMPLE)=MEAN(mean_indeks) BY klaster_wilayah
  /TITLE='Rata-Rata Indeks Kesejahteraan Digital-Ekonomi Menurut Klaster Wilayah'.

* Menyimpan hasil pengelompokan wilayah.
SAVE OUTFILE='E:\SPSS_Mikro\Analisis 1 SPSS\agregat_25_kabkota_clustered.sav'.

*---------------------------------------------------------------------------------------------------------------------------------------------------------
Bagian 4: Pemodelan Multilevel (MIXED) & Ekspor Laporan PDF
----------------------------------------------------------------------------------------------------------------------------------------------------------.
* Membuka kembali dataset bersih 50.000 keluarga.
GET FILE='E:\SPSS_Mikro\Analisis 1 SPSS\dummy_keluarga_50k_clean.sav'.
DATASET NAME data_50k_clean WINDOW=FRONT.

* Membuat variabel skala 0-1 untuk indeks kesejahteraan dan centered jml_art.
COMPUTE indeks_01 = indeks_kesejahteraan / 100.
COMPUTE c_jml_art = jml_art - 4.
EXECUTE.

* Estimasi ulang MIXED dengan wilayah sebagai faktor kategorik (BY) dan skala prediktor seimbang.
MIXED ln_peng_kel BY wilayah WITH indeks_01 c_jml_art
  /FIXED=wilayah indeks_01 c_jml_art | SSTYPE(3)
  /METHOD=REML
  /PRINT=SOLUTION TESTCOV
  /RANDOM INTERCEPT | SUBJECT(id_kabkota) COVTYPE(VC).

* Mengekspor seluruh laporan hasil analisis multivariat & multilevel ke PDF.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=VISIBLE MODELVIEWS=VISIBLE
  /PDF DOCUMENTFILE='E:\SPSS_Mikro\Analisis 1 SPSS\Laporan_Multivariat_Multilevel_50k.pdf'.
