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
}
