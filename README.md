# Perde — Film keşfet ve favorile

Kullanımı kolay, Türkçe bir film keşif uygulaması. Keşfet ekranında arama yapabilir, türlere göre filtreleyebilir, film özetlerini açabilir ve favorilerini cihazında saklayabilirsin.

## Başlatma

```sh
flutter pub get
flutter run
```

Varsayılan olarak örnek film kataloğu kullanılır. IMDb'nin doğrudan herkese açık bir uygulama API'si olmadığından canlı arama ve haftalık trendler TMDB üzerinden sağlanır. [TMDB API anahtarı](https://www.themoviedb.org/settings/api) aldıktan sonra:

```sh
flutter run --dart-define=TMDB_API_KEY=anahtarınız
```

Anahtar olmadan uygulama örnek içerikle ve yerel aramayla çalışır. Favoriler cihazda `shared_preferences` ile saklanır.
