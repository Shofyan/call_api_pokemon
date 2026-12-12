import 'dart:async';

import 'package:call_api_pokemon/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('Menampilkan loading lalu daftar dari API', (tester) async {
    final response = Completer<http.Response>();
    await http.runWithClient(
      () async {
        await tester.pumpWidget(const MyApp());
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        response.complete(
          http.Response(
            '{"results":[{"name":"bulbasaur"},{"name":"ivysaur"},'
            '{"name":"venusaur"},{"name":"charmander"},{"name":"charmeleon"}]}',
            200,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ListTile), findsNWidgets(5));
        expect(find.text('bulbasaur'), findsOneWidget);
        expect(find.text('charmeleon'), findsOneWidget);
      },
      () => MockClient((request) {
        expect(
          request.url.toString(),
          'https://pokeapi.co/api/v2/pokemon?limit=5&offset=0',
        );
        return response.future;
      }),
    );
  });

  testWidgets('Dapat mencoba lagi setelah API gagal', (tester) async {
    var attempts = 0;
    await http.runWithClient(
      () async {
        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();
        expect(find.text('Coba lagi'), findsOneWidget);

        await tester.tap(find.text('Coba lagi'));
        await tester.pumpAndSettle();
        expect(find.text('bulbasaur'), findsOneWidget);
        expect(attempts, 2);
      },
      () => MockClient((_) async {
        attempts++;
        return attempts == 1
            ? http.Response('Server error', 500)
            : http.Response('{"results":[{"name":"bulbasaur"}]}', 200);
      }),
    );
  });

  testWidgets('Membuka detail, mencoba lagi, dan kembali ke daftar', (
    tester,
  ) async {
    var detailAttempts = 0;
    var listRequests = 0;
    await http.runWithClient(
      () async {
        await tester.pumpWidget(const MyApp());
        await tester.pumpAndSettle();
        await tester.tap(find.text('bulbasaur'));
        await tester.pumpAndSettle();
        expect(find.text('Gagal memuat detail Pokémon.'), findsOneWidget);

        await tester.tap(find.text('Coba lagi'));
        await tester.pumpAndSettle();
        expect(find.text('#1 bulbasaur'), findsOneWidget);
        expect(find.text('grass'), findsOneWidget);
        expect(find.text('poison'), findsOneWidget);
        expect(find.text('Tinggi: 0.7 m'), findsOneWidget);
        expect(find.text('Berat: 6.9 kg'), findsOneWidget);
        expect(find.text('hp'), findsOneWidget);
        expect(find.text('45'), findsOneWidget);
        expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Daftar Pokémon'), findsOneWidget);
        expect(find.text('bulbasaur'), findsOneWidget);
        expect(listRequests, 1);
        expect(detailAttempts, 2);
      },
      () => MockClient((request) async {
        if (request.url.queryParameters.containsKey('limit')) {
          listRequests++;
          return http.Response('{"results":[{"name":"bulbasaur"}]}', 200);
        }
        expect(
          request.url.toString(),
          'https://pokeapi.co/api/v2/pokemon/bulbasaur/',
        );
        detailAttempts++;
        if (detailAttempts == 1) return http.Response('Server error', 500);
        return http.Response(
          '{"id":1,"name":"bulbasaur","height":7,"weight":69,'
          '"sprites":{"front_default":null},'
          '"types":[{"type":{"name":"grass"}},{"type":{"name":"poison"}}],'
          '"stats":[{"base_stat":45,"stat":{"name":"hp"}}]}',
          200,
        );
      }),
    );
  });
}
