import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_favoriter/src/movie_service.dart';
import 'package:movie_favoriter/src/screens.dart';

void main() {
  testWidgets('genre filters narrow results and See all resets them', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MovieHome(
          service: MovieService(),
          favorites: const {},
          savedMovies: const [],
          onToggleFavorite: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final actionFilter = find.text('Aksiyon').first;
    await tester.ensureVisible(actionFilter);
    await tester.pumpAndSettle();
    await tester.tap(actionFilter);
    await tester.pumpAndSettle();
    expect(find.text('Kara Şövalye'), findsOneWidget);

    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, 900),
    );
    await tester.pumpAndSettle();
    final seeAll = find.text('Hepsini gör  ›');
    await tester.tap(seeAll);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Yıldızlararası'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Yıldızlararası'), findsOneWidget);

  });

  testWidgets('language menu switches the interface to English and German', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MovieHome(
          service: MovieService(),
          favorites: const {},
          savedMovies: const [],
          onToggleFavorite: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('TR'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Discover'), findsNWidgets(2));

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deutsch'));
    await tester.pumpAndSettle();
    expect(find.text('Entdecken'), findsNWidgets(2));
  });
}
