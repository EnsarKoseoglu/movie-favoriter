class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.rating,
    required this.genre,
    required this.overview,
    required this.poster,
    this.backdrop = '',
    this.isFeatured = false,
    this.mediaType = 'movie',
    this.genreIds = const [],
  });

  final int id;
  final String title;
  final int year;
  final double rating;
  final String genre;
  final String overview;
  final String poster;
  final String backdrop;
  final bool isFeatured;
  final String mediaType;
  final List<int> genreIds;
  String get favoriteKey => '$mediaType:$id';

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'year': year,
    'rating': rating,
    'genre': genre,
    'overview': overview,
    'poster': poster,
    'backdrop': backdrop,
    'mediaType': mediaType,
    'genreIds': genreIds,
  };

  factory Movie.fromSavedJson(Map<String, dynamic> json) => Movie(
    id: json['id'] as int,
    title: json['title'] as String,
    year: json['year'] as int,
    rating: (json['rating'] as num).toDouble(),
    genre: json['genre'] as String,
    overview: json['overview'] as String,
    poster: json['poster'] as String,
    backdrop: (json['backdrop'] ?? '') as String,
    mediaType: (json['mediaType'] ?? 'movie') as String,
    genreIds: ((json['genreIds'] ?? []) as List).cast<int>(),
  );

  factory Movie.fromJson(Map<String, dynamic> json) {
    final mediaType = (json['media_type'] ?? 'movie') as String;
    final date = (json['release_date'] ?? json['first_air_date'] ?? '') as String;
    return Movie(
      id: json['id'] as int,
      title: (json['title'] ?? json['name'] ?? 'Untitled') as String,
      year: date.length >= 4 ? int.tryParse(date.substring(0, 4)) ?? 0 : 0,
      rating: ((json['vote_average'] ?? 0) as num).toDouble(),
      genre: mediaType == 'tv' ? 'TV' : 'Movie',
      overview: (json['overview'] ?? '') as String,
      poster: json['poster_path'] == null
          ? ''
          : 'https://image.tmdb.org/t/p/w500${json['poster_path']}',
      backdrop: json['backdrop_path'] == null
          ? ''
          : 'https://image.tmdb.org/t/p/w1280${json['backdrop_path']}',
      mediaType: mediaType,
      genreIds: ((json['genre_ids'] ?? []) as List).cast<int>(),
    );
  }
}

const demoMovies = <Movie>[
  Movie(
    id: 27205,
    title: 'Başlangıç',
    year: 2010,
    rating: 8.7,
    genre: 'Bilim Kurgu',
    genreIds: [878],
    overview:
        'Zihinlerin en savunmasız olduğu rüya anında, değerli bir sırrı çalmak neredeyse imkânsızdır. Dom Cobb ise tam da bunu yapan yetenekli bir hırsızdır.',
    poster: 'https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg',
    backdrop:
        'https://image.tmdb.org/t/p/w1280/s3TBrRGB1iav7gFOCNx3H31MoES.jpg',
    isFeatured: true,
  ),
  Movie(
    id: 155,
    title: 'Kara Şövalye',
    year: 2008,
    rating: 9.0,
    genre: 'Aksiyon',
    genreIds: [28],
    overview:
        'Batman, Gotham şehrinde düzeni sağlamaya çalışırken Joker adında gizemli ve kaotik bir suçluyla karşı karşıya gelir.',
    poster: 'https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg',
  ),
  Movie(
    id: 157336,
    title: 'Yıldızlararası',
    year: 2014,
    rating: 8.7,
    genre: 'Bilim Kurgu',
    genreIds: [878],
    overview:
        'Dünya yaşanmaz hale gelirken bir grup araştırmacı, insanlık için yeni bir yuva bulmak üzere yıldızlararası yolculuğa çıkar.',
    poster: 'https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg',
  ),
  Movie(
    id: 550,
    title: 'Dövüş Kulübü',
    year: 1999,
    rating: 8.4,
    genre: 'Dram',
    genreIds: [18],
    overview:
        'Uykusuzluk çeken bir ofis çalışanı ile gizemli bir sabun satıcısının yolları kesişir ve hayatları değişir.',
    poster: 'https://image.tmdb.org/t/p/w500/pB8BM7pdSp6B6Ih7QZ4DrQ3PmJK.jpg',
  ),
  Movie(
    id: 680,
    title: 'Ucuz Roman',
    year: 1994,
    rating: 8.5,
    genre: 'Suç',
    genreIds: [80],
    overview:
        'Los Angeles’ın suç dünyasından karakterlerin iç içe geçen hikâyeleri, unutulmaz bir anlatımla bir araya geliyor.',
    poster: 'https://image.tmdb.org/t/p/w500/d5iIlFn5s0ImszYzBPb8JPIfbXD.jpg',
  ),
  Movie(
    id: 13,
    title: 'Forrest Gump',
    year: 1994,
    rating: 8.5,
    genre: 'Dram',
    genreIds: [18],
    overview:
        'İyi kalpli Forrest, tesadüflerle dolu hayatında tarihin önemli anlarına tanıklık eder.',
    poster: 'https://image.tmdb.org/t/p/w500/arw2vcBveWOVZr6pxd9XTd1TdQa.jpg',
  ),
  Movie(
    id: 603,
    title: 'Matrix',
    year: 1999,
    rating: 8.2,
    genre: 'Bilim Kurgu',
    genreIds: [878],
    overview:
        'Bir bilgisayar programcısı, yaşadığı dünyanın gerçekliğini sorgulamasına neden olan bir gerçeği keşfeder.',
    poster: 'https://image.tmdb.org/t/p/w500/f89U3ADr1oiB1s9GkdPOEpXUk5H.jpg',
  ),
  Movie(
    id: 238,
    title: 'Baba',
    year: 1972,
    rating: 8.7,
    genre: 'Suç',
    genreIds: [80],
    overview:
        'Corleone ailesinin hikâyesi ve ailenin yeni kuşağının güçle kurduğu ilişki.',
    poster: 'https://image.tmdb.org/t/p/w500/3bhkrj58Vtu7enYsRolD1fZdja1.jpg',
  ),
  Movie(
    id: 1396,
    title: 'Breaking Bad',
    year: 2008,
    rating: 9.5,
    genre: 'Dram',
    genreIds: [18, 80],
    mediaType: 'tv',
    overview: 'A chemistry teacher turns to producing drugs after receiving a life-changing diagnosis.',
    poster: 'https://image.tmdb.org/t/p/w500/ggFHVNu6YYI5L9pCfOacjizRGt.jpg',
  ),
];
