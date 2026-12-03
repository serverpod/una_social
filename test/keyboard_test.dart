import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';
import 'package:una_social/data.dart';
import 'package:una_social/navigation.dart';
import 'package:una_social/screens/messages_screen.dart';
import 'package:una_social/screens/search_screen.dart';
import 'package:una_social/widgets/stories.dart';

import 'support.dart';

/// A phone with its keyboard up: 390 x 844, as una's keyboard guide asks.
const keyboardPhone = Size(390, 844);

/// Types in every text field on the screen with the keyboard up, and
/// expects each one to end above it and the screen not to overflow.
///
/// Copied from una's keyboard guide
/// (`skills/una-overview/guides/keyboard.md`).
Future<void> expectFieldsClearTheKeyboard(
  WidgetTester tester, {
  double keyboard = 336,
}) async {
  final view = tester.view;
  final ratio = view.devicePixelRatio;
  final keyboardTop = view.physicalSize.height / ratio - keyboard;
  addTearDown(view.resetViewInsets);

  final fields = find.byType(EditableText);
  final count = fields.evaluate().length;
  expect(count, greaterThan(0), reason: 'no text field on this screen');
  for (var i = 0; i < count; i++) {
    final field = fields.at(i);
    await tester.ensureVisible(field);
    await tester.pump();
    await tester.showKeyboard(field);
    view.viewInsets = FakeViewPadding(bottom: keyboard * ratio);
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      tester.takeException(),
      isNull,
      reason: 'the screen overflowed with field $i focused',
    );
    expect(
      tester.getRect(field).bottom,
      lessThanOrEqualTo(keyboardTop),
      reason: 'field $i is behind the keyboard',
    );
    view.resetViewInsets();
    await tester.pump();
  }
}

/// Every screen, sheet and overlay with a text field, on a phone with the
/// keyboard up: each field ends above the keys and nothing overflows.
void main() {
  setUpAll(setUpFonts);

  Future<void> pumpPhone(WidgetTester tester) =>
      pumpApp(tester, size: keyboardPhone);

  testWidgets('the feed\'s comment fields clear the keyboard', (tester) async {
    await pumpPhone(tester);
    await expectFieldsClearTheKeyboard(tester);
  });

  testWidgets('the post composer\'s sheet clears the keyboard', (tester) async {
    await pumpPhone(tester);
    await tester.tap(find.text('What\'s on your mind, Alex?'));
    await settle(tester, frames: 20);
    expect(find.byType(UnaSheet), findsOneWidget);
    await expectFieldsClearTheKeyboard(tester);
  });

  for (final destination in [
    Destination.friends,
    Destination.marketplace,
    Destination.messages,
  ]) {
    testWidgets('${destination.name}\' search clears the keyboard', (
      tester,
    ) async {
      await pumpPhone(tester);
      await goTo(tester, destination);
      await expectFieldsClearTheKeyboard(tester);
    });
  }

  testWidgets('a conversation\'s composer clears the keyboard', (tester) async {
    await pumpPhone(tester);
    await goTo(tester, Destination.messages);
    await tester.tap(find.text(Chats.all.first.person.name).first);
    await settle(tester, frames: 20);
    expect(find.byType(ThreadComposer), findsOneWidget);
    await expectFieldsClearTheKeyboard(tester);
  });

  testWidgets('the newest message stands on the composer, keyboard or not', (
    tester,
  ) async {
    await pumpPhone(tester);
    await goTo(tester, Destination.messages);
    await tester.tap(find.text(Chats.all.first.person.name).first);
    await settle(tester, frames: 20);

    // The composer is the scaffold's footer, laid over the end of the
    // messages: the newest one has to end above it.
    double newest() => tester
        .widgetList(find.byType(UnaChatBubble))
        .map((bubble) => tester.getRect(find.byWidget(bubble)).bottom)
        .reduce((a, b) => a > b ? a : b);
    double composer() => tester.getRect(find.byType(ThreadComposer)).top;
    expect(newest(), lessThanOrEqualTo(composer()));
    expect(tester.getRect(find.byType(ThreadComposer)).bottom, 844);

    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    addTearDown(tester.view.resetViewInsets);
    await settle(tester);
    expect(tester.getRect(find.byType(ThreadComposer)).bottom, 844 - 336);
    expect(newest(), lessThanOrEqualTo(composer()));
  });

  testWidgets('the search page clears the keyboard', (tester) async {
    await pumpPhone(tester);
    await push(tester, (context) => const SearchScreen());
    await expectFieldsClearTheKeyboard(tester);
  });

  testWidgets('a story\'s reply field clears the keyboard', (tester) async {
    await pumpPhone(tester);
    await push(tester, (context) => const StoryViewer());
    await expectFieldsClearTheKeyboard(tester);
  });
}
