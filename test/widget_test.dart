import 'package:astrotinder/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> tapButton(WidgetTester tester, String key) async {
  final button = find.byKey(Key(key));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('основной сценарий с двумя взаимными мэтчами', (tester) async {
    await tester.pumpWidget(const AstroTinderApp());
    expect(find.text('Астротиндер'), findsOneWidget);
    expect(find.text('Ваш знак — Весы'), findsOneWidget);
    expect(find.text('Саша'), findsOneWidget);
    expect(find.text('Телец'), findsOneWidget);
    expect(find.text('Любит кофе и утренние прогулки'), findsOneWidget);

    await tapButton(tester, 'like_button');
    expect(find.text('Миша'), findsOneWidget);
    expect(find.text('Близнецы'), findsOneWidget);
    expect(find.text('Собирает настолки и ходит на квизы'), findsOneWidget);
    expect(find.text('У вас мэтч!'), findsNothing);

    await tapButton(tester, 'like_button');
    expect(find.text('У вас мэтч!'), findsOneWidget);
    expect(find.text('Вы и Миша понравились друг другу'), findsOneWidget);
    await tapButton(tester, 'continue_button');

    expect(find.text('Аня'), findsOneWidget);
    expect(find.text('Лев'), findsOneWidget);
    expect(
      find.text('Фотографирует город и ищет новые выставки'),
      findsOneWidget,
    );
    await tapButton(tester, 'like_button');
    expect(find.text('Вы и Аня понравились друг другу'), findsOneWidget);
    await tapButton(tester, 'continue_button');
    expect(find.text('Анкеты закончились'), findsOneWidget);
    expect(find.byKey(const Key('like_button')), findsNothing);
    expect(find.byKey(const Key('skip_button')), findsNothing);
  });

  testWidgets('пропуск не создаёт мэтч, повтор возвращает к Саше', (
    tester,
  ) async {
    await tester.pumpWidget(const AstroTinderApp());
    await tapButton(tester, 'skip_button');
    await tapButton(tester, 'skip_button');
    expect(find.text('Аня'), findsOneWidget);
    expect(find.text('У вас мэтч!'), findsNothing);
    await tapButton(tester, 'skip_button');
    expect(find.text('Анкеты закончились'), findsOneWidget);

    await tapButton(tester, 'replay_button');
    expect(find.text('Саша'), findsOneWidget);
    await tapButton(tester, 'skip_button');
    await tapButton(tester, 'skip_button');
    expect(find.text('Аня'), findsOneWidget);
  });

  testWidgets('возврат со страницы мэтча открывает следующую анкету', (
    tester,
  ) async {
    await tester.pumpWidget(const AstroTinderApp());
    await tapButton(tester, 'skip_button');
    await tapButton(tester, 'like_button');
    expect(find.text('Вы и Миша понравились друг другу'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Аня'), findsOneWidget);
  });

  testWidgets('системная кнопка назад завершает просмотр после мэтча с Аней', (
    tester,
  ) async {
    await tester.pumpWidget(const AstroTinderApp());
    await tapButton(tester, 'skip_button');
    await tapButton(tester, 'skip_button');
    await tapButton(tester, 'like_button');
    expect(find.text('Вы и Аня понравились друг другу'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Анкеты закончились'), findsOneWidget);
  });

  testWidgets('повторное нажатие не лайкает ещё не показанную анкету', (
    tester,
  ) async {
    await tester.pumpWidget(const AstroTinderApp());
    final likeButton = find.byKey(const Key('like_button'));
    await tester.ensureVisible(likeButton);
    await tester.tap(likeButton);
    await tester.tap(likeButton);
    await tester.pumpAndSettle();
    expect(find.text('Миша'), findsOneWidget);
    expect(find.text('У вас мэтч!'), findsNothing);
  });

  testWidgets('экран работает при небольшом размере окна', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AstroTinderApp());
    await tapButton(tester, 'like_button');
    expect(find.text('Миша'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
