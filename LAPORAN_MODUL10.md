# LAPORAN PRAKTIKUM PEMROGRAMAN MOBILE
## MODUL 10: INTEGRASI REST API & SERIALISASI DATA JSON PADA FLUTTER

---

| Informasi | Keterangan |
| :--- | :--- |
| **Mata Kuliah** | Pemrograman Mobile |
| **Judul Projek** | Flutter Game Store (`game_app`) |
| **Sumber API** | FreeToGame REST API (`https://www.freetogame.com/api`) |
| **Repository GitHub** | [https://github.com/toni-dqffa/modul10](https://github.com/toni-dqffa/modul10) |

---

## 1. TUJUAN PRAKTIKUM

1. Memahami konsep integrasi REST API HTTP Request (metode `GET`) pada aplikasi Flutter menggunakan package `http`.
2. Memahami proses serialisasi dan deserialisasi data JSON ke dalam Data Model Dart menggunakan bantuan `json_annotation` dan `json_serializable`.
3. Memahami penerapan pola arsitektur **MVVM (Model - View - ViewModel)** dasar dalam penataan struktur projek Flutter.
4. Mengimplementasikan widget asynchronous `FutureBuilder` untuk menangani status *loading*, *error*, dan *success* saat memuat data dari jaringan.
5. Mengimplementasikan perpindahan halaman (*Navigation & Routing*) menggunakan *Named Routes* serta pengiriman argumen parameter antar screen.

---

## 2. RINGKASAN APLIKASI

Aplikasi **Flutter Game Store (`game_app`)** adalah aplikasi mobile berbasis Flutter yang menampilkan katalog game gratis (Free-to-Play) yang diambil secara *real-time* dari layanan public REST API [FreeToGame](https://www.freetogame.com/api/).

### Fitur Utama Aplikasi:
* **Halaman Utama (Home Screen)**:
  * Menampilkan bilah pencarian (*Search Bar*).
  * Mengambil dan menampilkan daftar game secara asynchronous dari API `https://www.freetogame.com/api/games`.
  * Menampilkan gambar thumbnail, judul game, genre, serta ikon navigator dalam bentuk daftar `Card` & `ListTile`.
  * Membatasi tampilan katalog utama sebanyak 25 item pertama.
* **Halaman Detail (Detail Screen)**:
  * Mengambil detail game spesifik berdasarkan `gameId` dari API `https://www.freetogame.com/api/game?id={id}`.
  * Menampilkan header gambar thumbnail berukuran besar beserta tombol navigasi kembali (*Back Button*).
  * Menampilkan spesifikasi kebutuhan sistem minimum (*Minimum System Requirements*): OS, Processor, Memory, Graphics, dan Storage.
  * Menampilkan galeri screenshot game yang dapat digeser secara horizontal (*Horizontal Scrollable List*).
  * Menampilkan deskripsi lengkap game dengan fitur *expand/collapse text* memanfaatkan package `readmore`.

---

## 3. STRUKTUR PROJEK

Struktur folder projek disusun rapi memisahkan antara layer **Model**, **View**, dan **ViewModel**:

```text
C:/Users/tonia/AndroidStudioProjects/game_app/
├── android/
├── ios/
├── lib/
│   ├── main.dart                 # Entry point aplikasi & konfigurasi Named Routes
│   ├── model/
│   │   ├── game.dart             # Model untuk ringkasan data game (Home)
│   │   ├── detailgame.dart       # Model untuk detail lengkap game (Detail)
│   │   └── detailgame.g.dart     # Auto-generated code dari json_serializable
│   ├── view/
│   │   ├── home.dart             # UI Halaman Utama (Daftar Game)
│   │   └── detail.dart           # UI Halaman Detail Game
│   └── viewmodel/
│       └── fetchgame.dart        # Logika pemanggilan HTTP API ke FreeToGame
├── pubspec.yaml                  # Konfigurasi dependensi projek
└── README.md
```

---

## 4. DEPENDENSI UTAMA (`pubspec.yaml`)

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0            # Mengirim HTTP Request (GET) ke REST API
  json_annotation: ^4.9.0 # Anotasi untuk kode generator JSON
  readmore: ^2.2.0        # Komponen UI untuk deskripsi panjang (Trim/Expand text)

dev_dependencies:
  flutter_test:
    sdk: flutter
  build_runner: ^2.4.8      # Tool untuk mengeksekusi code generation
  json_serializable: ^6.7.1 # Generator kode otomatis untuk deserialisasi JSON
```

---

## 5. PENJELASAN KODE PROGRAM & IMPLEMENTASI

### 5.1. Entry Point & Routing (`lib/main.dart`)
File `main.dart` bertindak sebagai titik masuk utama (*entry point*) aplikasi. Pada file ini diatur *transparent status bar* serta pendaftaran jalur navigasi (*Named Routes*).

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:game_app/view/home.dart';
import 'package:game_app/view/detail.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Game Store',
      initialRoute: '/',
      routes: {
        '/': (context) => const Home(),
        '/detail': (context) {
          final gameId = ModalRoute.of(context)!.settings.arguments as int;
          return Detail(gameTerpilih: gameId);
        },
      },
    );
  }
}
```

### 5.2. Layer Model (`lib/model/`)
1. **`game.dart`**: Model sederhana yang memetakan respon JSON daftar game dari API menggunakan *factory constructor* `fromJson`.
2. **`detailgame.dart`**: Model kompleks yang merepresentasikan rincian game, dilengkapi anotasi `@JsonSerializable()` untuk menangani spesifikasi sistem (`MinimumSystemRequirements`) dan daftar tangkapan layar (`Screenshot`).

```dart
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class DetailGame {
  final int id;
  final String title;
  final String thumbnail;
  final String status;
  final String shortDescription;
  final String description;
  final String gameUrl;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String freetogameProfileUrl;
  final MinimumSystemRequirements? minimumSystemRequirements;
  @JsonKey(defaultValue: [])
  final List<Screenshot> screenshots;

  // Constructor & Factory JSON
  factory DetailGame.fromJson(Map<String, dynamic> json) =>
      _$DetailGameFromJson(json);
}
```

### 5.3. Layer ViewModel (`lib/viewmodel/fetchgame.dart`)
File `fetchgame.dart` menangani seluruh komunikasi jaringan ke endpoint REST API:
* `fetchGames()`: Melakukan request `GET` ke endpoint `/api/games` untuk mengambil seluruh daftar game.
* `fetchDataFromAPI(int idGame)`: Melakukan request `GET` ke endpoint `/api/game?id={idGame}` untuk mengambil data spesifik game.

```dart
import 'dart:convert';
import 'package:game_app/model/game.dart';
import 'package:http/http.dart' as http;

Future<List<Game>> fetchGames() async {
  final response =
      await http.get(Uri.parse('https://www.freetogame.com/api/games'));

  if (response.statusCode == 200) {
    final List<dynamic> jsonData = json.decode(response.body);
    return jsonData.map((item) => Game.fromJson(item)).toList();
  } else {
    throw Exception('Gagal mengambil data game');
  }
}

Future<Map<String, dynamic>> fetchDataFromAPI(int idGame) async {
  final response = await http
      .get(Uri.parse('https://www.freetogame.com/api/game?id=$idGame'));

  if (response.statusCode == 200) {
    final jsonData = json.decode(response.body);
    if (jsonData != null && jsonData is Map<String, dynamic>) {
      return jsonData;
    } else {
      throw Exception('Data dari API tidak sesuai');
    }
  } else {
    throw Exception('Gagal mengambil data dari API');
  }
}
```

### 5.4. Layer View (`lib/view/`)

#### 1. Home View (`lib/view/home.dart`)
Menggunakan `FutureBuilder<List<Game>>` untuk memunculkan `CircularProgressIndicator` saat proses pemanggilan jaringan berlangsung, dan `ListView.builder` saat data telah siap.

```dart
FutureBuilder<List<Game>>(
  future: gameList,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Expanded(
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (snapshot.hasError) {
      return Text('Error: ${snapshot.error}');
    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
      return const Text('Tidak ada data game.');
    } else {
      final games = snapshot.data!.take(25).toList();
      return Expanded(
        child: ListView.builder(
          itemCount: games.length,
          itemBuilder: (context, index) {
            final game = games[index];
            return GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/detail',
                  arguments: game.id,
                );
              },
              child: _listItem(
                game.thumbnail,
                game.title,
                game.genre,
              ),
            );
          },
        ),
      );
    }
  },
)
```

#### 2. Detail View (`lib/view/detail.dart`)
Menerima `gameTerpilih` (ID game) melalui constructor, kemudian melakukan pemanggilan data detail secara asynchronous dan menampilkan:
1. Poster Thumbnail dengan tombol navigasi melayang (*Back Floating Button*).
2. Panel *Minimum System Requirements* (OS, CPU, RAM, GPU, Disk).
3. Galeri *Screenshots* secara horizontal.
4. Deskripsi naratif game dengan fitur `ReadMoreText`.

---

## 6. PENGUJIAN DAN HASIL ALUR APLIKASI

1. **Inisialisasi & Fetching Data**: Saat aplikasi dijalankan, `Home` dipanggil dan `fetchGames()` mengeksekusi request HTTP ke API.
2. **Display Katalog**: 25 data game pertama ditampilkan pada list dengan thumbnail, judul, dan genre.
3. **Interaksi Navigasi**: Pengguna menekan salah satu item game pada daftar. `Navigator.pushNamed('/detail', arguments: game.id)` dipanggil.
4. **Display Detail Game**: Halaman `Detail` menerima parameter ID, mengambil data spesifik via `fetchDataFromAPI(gameId)`, lalu merender seluruh spesifikasi dan screenshot game.

---

## 7. REPOSITORY GITHUB

Seluruh kode sumber projek ini telah berhasil diunggah dan disimpan pada versi kontrol Git di GitHub:

**Tautan Repository GitHub**: [https://github.com/toni-dqffa/modul10](https://github.com/toni-dqffa/modul10)

---

## 8. KESIMPULAN

1. Penggunaan paket `http` di Flutter memudahkan pengambilan data JSON dari layanan Web Service / REST API pihak ketiga secara asynchronous.
2. Pemisahan struktur kode berdasarkan pola MVVM (Model, View, ViewModel) membuat kode menjadi lebih rapi, terstruktur, dan mudah untuk dipelihara (*maintainable*).
3. Penggunaan `FutureBuilder` mempermudah penanganan status UI berdasarkan siklus hidup panggilan asynchronous (Loading, Error, dan Data Ready).
4. `json_serializable` membantu mengurangi penulisan kode boilerplate saat mengonversi struktur JSON yang kompleks menjadi objek Dart.
