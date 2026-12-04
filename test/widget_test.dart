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
  test('для всех двенадцати знаков указана соответствующая стихия', () {
    expect(
      {
        for (final sign in ZodiacSign.values)
          if (sign.element == ZodiacElement.fire) sign.label,
      },
      {'Овен', 'Лев', 'Стрелец'},
    );
    expect(
      {
        for (final sign in ZodiacSign.values)
          if (sign.element == ZodiacElement.earth) sign.label,
      },
      {'Телец', 'Дева', 'Козерог'},
    );
    expect(
      {
        for (final sign in ZodiacSign.values)
          if (sign.element == ZodiacElement.air) sign.label,
      },
      {'Близнецы', 'Весы', 'Водолей'},
    );
    expect(
      {
        for (final sign in ZodiacSign.values)
          if (sign.element == ZodiacElement.water) sign.label,
      },
      {'Рак', 'Скорпион', 'Рыбы'},
    );
  });

  testWidgets('AC-1: лайк без взаимности открывает Мишу без мэтча', (
    tester,
  ) async {
    await tester.pumpWidget(const AstroTinderApp());
    expect(find.text('Саша'), findsOneWidget);

    await tapButton(tester, 'like_button');

    expect(find.text('Миша'), findsOneWidget);
    expect(find.text('У вас мэтч!'), findsNothing);
    expect(find.text('Астроразбор'), findsNothing);
  });

  testWidgets('AC-2: мэтч с Мишей показывает одинаковые стихии', (
    tester,
  ) async {
    await tester.pumpWidget(const AstroTinderApp());
    await tapButton(tester, 'like_button');
    await tapButton(tester, 'like_button');

    expect(find.text('Вы и Миша понравились друг другу'), findsOneWidget);
    expect(find.text('Астроразбор'), findsOneWidget);
    expect(find.text('Весы — Воздух'), findsOneWidget);
    expect(find.text('Близнецы — Воздух'), findsOneWidget);
    expect(find.text('Оба знака относятся к стихии Воздуха'), findsOneWidget);
  });

  testWidgets('AC-3: мэтч с Аней показывает разные стихии', (tester) async {
    await tester.pumpWidget(const AstroTinderApp());
    await tapButton(tester, 'skip_button');
    await tapButton(tester, 'skip_button');
    await tapButton(tester, 'like_button');

    expect(find.text('Вы и Аня понравились друг другу'), findsOneWidget);
    expect(find.text('Астроразбор'), findsOneWidget);
    expect(find.text('Весы — Воздух'), findsOneWidget);
    expect(find.text('Лев — Огонь'), findsOneWidget);
    expect(find.text('Ваши знаки относятся к разным стихиям'), findsOneWidget);
  });

  testWidgets('AC-4: после мэтча с Мишей открывается Аня', (tester) async {
    await tester.pumpWidget(const AstroTinderApp());
    await tapButton(tester, 'like_button');
    await tapButton(tester, 'like_button');
    expect(find.text('Вы и Миша понравились друг другу'), findsOneWidget);

    await tapButton(tester, 'continue_button');

    expect(find.text('Аня'), findsOneWidget);
    expect(find.text('Астроразбор'), findsNothing);
  });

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
    await tapButton(tester, 'like_button');
    expect(find.text('Астроразбор'), findsOneWidget);
    await tester.ensureVisible(
      find.text('Оба знака относятся к стихии Воздуха'),
    );
    await tester.pumpAndSettle();
    await tapButton(tester, 'continue_button');
    expect(find.text('Аня'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
