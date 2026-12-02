# 📊 Indeks Kesejahteraan Digital-Ekonomi, Tipologi Klaster Wilayah, dan Pemodelan Multilevel Pengeluaran Rumah Tangga (Simulasi $N = 50.000$)

[![IBM SPSS](https://img.shields.io/badge/IBM%20SPSS-Syntax%20%26%20MIXED-00549F?style=for-the-badge&logo=ibm&logoColor=white)](#)
[![Sample](https://img.shields.io/badge/Microdata-50%2C000%20Households%20%7C%2025%20Clusters-10B981?style=for-the-badge)](#)
[![Methods](https://img.shields.io/badge/Methods-PCA%20%7C%20K--Means%20%7C%20REML%20MIXED-8B5CF6?style=for-the-badge)](#)
[![Author](https://img.shields.io/badge/Author-Qorinul%20Huda%20(%40qorinulhuda)-F59E0B?style=for-the-badge&logo=github&logoColor=white)](https://github.com/qorinulhuda)

> **Ringkasan Proyek:** Repositori ini menyajikan alur kerja **IBM SPSS Syntax** yang terstruktur dan *reproducible* untuk mensimulasikan **50.000 rumah tangga** dalam **25 klaster kabupaten/kota** (`id_kabkota`), melakukan validasi dan *data cleaning*, membentuk **Indeks Kesejahteraan Digital-Ekonomi** melalui *Principal Component Analysis* (`FACTOR`), menyusun **tipologi klaster wilayah** (`AGGREGATE` dan `QUICK CLUSTER` *K-Means*), serta mengestimasi determinan logaritma natural total pengeluaran keluarga (`ln_peng_kel`) menggunakan **Linear Mixed Model (`MIXED`)** berbasis *Restricted Maximum Likelihood* (`REML`).

---

## 🌐 Pendahuluan

Perkembangan ekonomi digital dan kesenjangan akses informasi membuat analisis pengeluaran rumah tangga tidak lagi cukup dipandang semata dari sisi pendapatan nominal atau ukuran demografi dasar, melainkan juga dari kapasitas kesejahteraan komposit serta konteks wilayah tempat tinggal. Dalam praktik pengolahan mikrodata—seperti survei ketenagakerjaan dan sosial-ekonomi rumah tangga—ketidakseragaman skala variabel, kecondongan distribusi (*skewness*) pada pendapatan dan pengeluaran, keberadaan nilai hilang atau anomali input, serta struktur data berjenjang antar-wilayah sering kali menjadi tantangan utama yang memengaruhi validitas estimasi statistik apabila tidak ditangani secara sistematis.

Di sisi lain, reproduksibilitas dan keterlacakan alur analisis merupakan aspek krusial dalam riset kuantitatif maupun penyusunan portofolio teknis. Mengandalkan eksekusi berbasis antarmuka grafis (*point-and-click*) tanpa dokumentasi skrip yang terstruktur menyulitkan proses audit data, pengulangan eksperimen, maupun penyesuaian parameter ketika skala data bertambah besar. Oleh karena itu, pendekatan berbasis **IBM SPSS Syntax** yang terorganisasi rapi menjadi fondasi yang efisien dan mudah direproduksi.

Studi kasus ini dirancang sebagai *workflow* end-to-end berbasis **IBM SPSS Syntax** atas data simulasi berskala **50.000 observasi keluarga** yang terkelompok ke dalam **25 klaster kabupaten/kota** (`id_kabkota`), mencakup:
1. **Validasi dan pembersihan mikrodata** (`SYSMIS`, pengecekan batas kewajaran, dan penyaringan anomali) untuk menghasilkan dataset bersih yang siap diolah.
2. **Transformasi variabel dan analisis multivariat**, meliputi pembentukan **Indeks Kesejahteraan Digital-Ekonomi** melalui *Principal Component Analysis* (`FACTOR`) serta agregasi dan pengelompokan tipologi wilayah (`AGGREGATE` dan `QUICK CLUSTER` *K-Means*).
3. **Pemodelan multilevel (`MIXED`)** berbasis *Restricted Maximum Likelihood* (`REML`) guna mengkaji pengaruh karakteristik wilayah, indeks kesejahteraan, dan ukuran rumah tangga terhadap logaritma natural total pengeluaran keluarga (`ln_peng_kel`) dengan memperhitungkan efek klaster kabupaten/kota, disertai dokumentasi laporan PDF dan repositori GitHub.

---

## 📁 Inventaris Berkas dalam Repositori

| Nama Berkas | Jenis | Fungsi dalam Alur Kerja |
| :--- | :--- | :--- |
| **`Syntax_Analisis_1_SPSS.sps`** | SPSS Syntax | Skrip utama pembangkitan data simulasi 50k, *cleaning*, transformasi, PCA, *clustering*, visualisasi, `MIXED`, dan ekspor laporan |
| **`dummy_keluarga_50k.sav`** | SPSS Data (Level 1) | Dataset simulasi mentah berskala 50.000 observasi keluarga pada 25 kabupaten/kota beserta anomali terkontrol |
| **`dummy_keluarga_50k_clean.sav`** | SPSS Data (Level 1) | Dataset rumah tangga bersih beserta variabel transformasi (`ln_peng_kel`, `indeks_01`, `c_jml_art`) dan skor indeks kesejahteraan |
| **`agregat_25_kabkota.sav`** | SPSS Data (Level 2) | Dataset agregat 25 kabupaten/kota hasil perangkuman indikator ekonomi, akses internet, dan wilayah |
| **`agregat_25_kabkota_clustered.sav`** | SPSS Data (Level 2) | Dataset 25 kabupaten/kota yang telah memuat hasil pengelompokan klaster wilayah (*K-Means*) dan jarak ke pusat klaster |
| **`Output_Analisis_1_SPSS.spv`** | SPSS Output | Berkas *Output Viewer* asli berisi tabel ringkasan, matriks PCA, hasil *clustering*, grafik, dan estimasi `MIXED` |
| **`Laporan_Multivariat_Multilevel_50k.pdf`** | Dokumen PDF | Laporan hasil *run* yang diekspor dari SPSS untuk dokumentasi dan pembacaan cepat |
| **`README.md`** | Dokumentasi | Panduan teknis proyek, latar belakang, struktur berkas, ringkasan hasil `MIXED`, dan catatan reproduksibilitas |

---

## 🔬 Ringkasan Metodologi & Alur Analisis

1. **Simulasi Data Mikro Berjenjang ($N = 50.000$, $J = 25$):**
   * Membentuk 50.000 observasi rumah tangga (`id_keluarga`) terkelompok ke dalam 25 wilayah (`id_kabkota`, masing-masing 2.000 keluarga) dengan variasi klaster, status wilayah (`wilayah`), ukuran keluarga (`jml_art`), pendidikan KRT (`dik_krt`), pendapatan/pengeluaran per kapita serta total pengeluaran keluarga, dan kepemilikan akses internet (`akses_internet`).
2. **Validasi, Cleaning & Transformasi (`SYSMIS`, `COMPUTE`, `RECODE`, `IF`):**
   * Mendeteksi dan menyaring nilai hilang sistem (`$SYSMIS` / `SYSMIS(...)`), nilai negatif/nol pada variabel keuangan atau jumlah ART, serta kode kategori di luar rentang.
   * Membentuk transformasi logaritma natural (`ln_peng_kel`), normalisasi indeks skala `0–1` (`indeks_01`), dan pemusatan jumlah ART (`c_jml_art = jml_art - 4`).
3. **Analisis Multivariat — Indeks & Tipologi Klaster Wilayah:**
   * **Indeks Komposit (PCA / `FACTOR`):** Mengekstraksi komponen utama dari indikator ekonomi, pendidikan, dan akses digital, lalu menormalisasinya menjadi indeks kesejahteraan.
   * **Clustering Wilayah (`AGGREGATE` & `QUICK CLUSTER`):** Meringkas data ke level 25 kabupaten/kota dan mengelompokkan wilayah dengan metode *K-Means* serta memvisualisasikan sebaran klaster.
4. **Pemodelan Multilevel (`MIXED` dengan `REML`):**
   * Memodelkan `ln_peng_kel` dengan efek tetap (`wilayah` sebagai faktor `BY`, serta `indeks_01` dan `c_jml_art` sebagai kovariat `WITH`) dan *random intercept* per `id_kabkota`.

---

## 📈 Ringkasan Hasil Estimasi Efek Tetap (`MIXED` — `ln_peng_kel`)

* **Variabel Dependen:** `ln_peng_kel` (Logaritma natural total pengeluaran bulanan keluarga).
* **Spesifikasi Model:** `MIXED ln_peng_kel BY wilayah WITH indeks_01 c_jml_art` dengan `FIXED` tipe SS(3), metode `REML`, dan `RANDOM INTERCEPT | SUBJECT(id_kabkota) COVTYPE(VC)`.

| Parameter | Estimate ($\beta$) | Std. Error | $t$ | Sig. | 95% CI (Lower – Upper) | Interpretasi Singkat |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Intercept** | `13.817836` | `.003771` | `3664.404` | `.000` | `[13.810445, 13.825227]` | Nilai ekspektasi `ln_peng_kel` pada kategori acuan & kovariat terpusat |
| **`[wilayah=1]`** (Perkotaan) | `-.137351` | `.002231` | `-61.567` | `.000` | `[-.141724, -.132978]` | Lebih rendah dibanding Perdesaan (`wilayah=2`), ceteris paribus |
| **`[wilayah=2]`** (Perdesaan) | `0` *(ref.)* | `0` | — | — | — | Kategori referensi (*redundant* di SPSS) |
| **`indeks_01`** (skala `0–1`) | `3.300901` | `.007469` | `441.971` | `.000` | `[3.286262, 3.315539]` | Kenaikan indeks meningkatkan `ln_peng_kel` secara positif dan signifikan |
| **`c_jml_art`** (selisih dari `4`) | `.157624` | `.000435` | `362.443` | `.000` | `[.156772, .158476]` | Tambahan 1 ART meningkatkan `ln_peng_kel` ($\approx +17,07\%$ eksak) |

> [!NOTE]
> **Catatan Data Simulasi:** Seluruh dataset `.sav` dalam repositori ini merupakan **data simulasi (*dummy microdata*)** yang dirancang untuk keperluan latihan metodologi, validasi sintaks SPSS, dan dokumentasi portofolio analisis mikrodata.

---

## 👤 Penulis & Profil

* **Nama:** Qorinul Huda
* **GitHub:** [@qorinulhuda](https://github.com/qorinulhuda)
* **RPubs:** [@Huda12](https://rpubs.com/Huda12)
