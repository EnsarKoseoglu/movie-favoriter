import 'package:flutter_test/flutter_test.dart';
import 'package:movie_favoriter/src/movie_service.dart';

void main() {
  test('partial title search finds a movie or show', () async {
    final results = await MovieService().search('break');

    expect(results, hasLength(1));
    expect(results.single.title, 'Breaking Bad');
    expect(results.single.mediaType, 'tv');
  });
}
