import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:soloforte/core/constants/app_routes.dart';
import 'package:soloforte/features/laboratorio/presentation/lab_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Laboratório mostra os quatro caminhos em cards', (tester) async {
    final pushed = <String>[];
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const LabPage(),
        ),
        GoRoute(
          path: AppRoutes.labCalibracao,
          builder: (context, state) {
            pushed.add(state.uri.path);
            return const Scaffold(body: Text('destino-calibracao'));
          },
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('Escolha o próximo passo.'), findsOneWidget);
    expect(find.text('Calibração'), findsOneWidget);
    expect(find.text('Seu critério para ler o laudo.'), findsOneWidget);
    expect(find.text('Recomendação'), findsOneWidget);
    expect(find.text('Da análise à dose, no campo.'), findsOneWidget);
    expect(find.text('Referências'), findsOneWidget);
    expect(find.text('Tabelas que explicam o número.'), findsOneWidget);
    expect(find.text('Histórico'), findsOneWidget);
    expect(find.text('O que você já recomendou.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('lab_destino_calibracao')));
    await tester.pumpAndSettle();

    expect(find.text('destino-calibracao'), findsOneWidget);
    expect(pushed, [AppRoutes.labCalibracao]);
  });
}
