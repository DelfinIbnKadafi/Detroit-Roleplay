# Detroit Roleplay - Open Source Gamemode

Detroit Roleplay adalah gamemode berbasis open source untuk server San Andreas Multiplayer (SA-MP)
Gamemode ini dirancang dengan konsep roleplay sederhana yang bertujuan untuk menjadi fondasi dalam
mengembangkan server roleplay SA-MP.

## Instalasi

Anda dapat memilih salah satu dari dua metode instalasi di bawah ini:

### 1. Clone Repositori

Gunakan perintah Git berikut untuk menyalin repositori ke perangkat lokal Anda:

    git clone https://github.com/DelfinIbnKadafi/Detroit-Roleplay.git

### 2. Unduh Melalui Tab Release

Jika Anda menginginkan versi yang sudah stabil, silakan kunjungi tab Releases
pada repositori ini dan unduh versi yang Anda butuhkan.

## Menjalankan Server

Untuk menjalankan server Detroit Roleplay, ikuti langkah-langkah berikut:

### 1. Kompilasi Gamemode

Compile terlebih dahulu file gamemode utama menggunakan compiler Pawn pilihan Anda.

### 2. Setup ``mysql.ini``

Buat terlebih dahulu file ``mysql.ini`` kemudian isi credentials nya.
Silahkan lihat dokumentasi dari ``mysql_connect_file`` disini [docs](https://sampwiki.blast.hk/wiki/MySQL#mysql_connect_file)

Contoh :

    hostname = localhost
    username = root
    password = ujang
    database = dtrp

### 3. Jalankan Server

Anda dapat menjalankan server ini di local host maupun cloud hosting dengan mengeksekusi
file biner yang sesuai dengan sistem operasi Anda:

Linux: samp03svr
Windows: samp-server.exe

## Kontribusi

Kontribusi Anda sangat dihargai untuk pengembangan gamemode ini.
Jika Anda ingin berkontribusi, silakan lakukan Fork pada repositori ini,
buat perubahan, lalu kirimkan Pull Request.

## Lisensi

Gamemode ini bersifat terbuka. Anda bebas menggunakan, memodifikasi, dan membagikan
gamemode ini sesuai dengan kebutuhan Anda. Terima kasih telah menggunakan Detroit Roleplay.

MIT LICENSE
