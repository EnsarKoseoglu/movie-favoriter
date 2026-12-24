# Perde — Film keşfet ve favorile

Perde; Türkçe, İngilizce ve Almanca arayüz sunan bir film ve dizi keşif uygulamasıdır. Kısmi adlarla arama yapabilir, türlere göre filtreleyebilir, yapım ayrıntılarını görüntüleyebilir ve favorilerini cihazında saklayabilirsin.

## Projenin amacı

Google Arama'da bir film veya dizi arandığında, sonuç detaylarında yer alan “İzleme listesine ekle” seçeneği izlenmek istenen yapımların kolayca kaydedilmesini sağlıyordu. Bu seçeneğin artık kullanılamaması, benzer bir listeleme deneyimine duyulan ihtiyacı ortaya çıkardı. Perde, kullanıcıların filmleri keşfedip kişisel favori listelerine ekleyebilecekleri erişilebilir bir alternatif sunmak amacıyla geliştirilmiştir.

## Başlatma

```sh
flutter pub get
flutter run
```

Varsayılan olarak örnek film kataloğu kullanılır. IMDb'nin doğrudan herkese açık bir uygulama API'si olmadığından canlı arama ve haftalık trendler TMDB üzerinden sağlanır. [TMDB API anahtarı](https://www.themoviedb.org/settings/api) aldıktan sonra:

```sh
flutter run --dart-define=TMDB_API_KEY=anahtarınız
```

Anahtar olmadan uygulama örnek içerikle ve yerel aramayla çalışır. Favoriler cihazda `shared_preferences` ile saklanır. Arayüz dilini sağ üstteki dil menüsünden değiştirebilirsin.
