import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gridline/core/models/daily_quiz.dart';
import 'package:gridline/core/models/driver_record.dart';
import 'package:gridline/core/models/race.dart';
import 'package:gridline/core/providers/pro_provider.dart';
import 'package:gridline/core/providers/rewards.dart';
import 'package:gridline/screens/rewards_screen.dart';
import 'package:gridline/core/services/iap_service.dart';
import 'pit_billing_test.dart' show Store, purchase;
import 'package:in_app_purchase/in_app_purchase.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime time;
  late DailyQuiz quiz;
  setUpAll(() async {
    quiz = DailyQuiz(await DriverRecord.load());
  });
  setUp(() {
    time = DateTime.utc(2027, 1, 1, 17, 30);
    SharedPreferences.setMockInitialValues({});
  });
  Future<Rewards> load() async {
    final r = Rewards(clock: () => time);
    addTearDown(r.dispose);
    await r.load();
    return r;
  }

  test(
      'The daily deck uses only single-holder records with four distinct choices',
      () {
    for (int day = 20000; day < 20365; day++) {
      final qs = quiz.forDay(day);
      expect(qs.map((q) => q.record.title).toSet(), hasLength(5));
      for (final q in qs) {
        expect(q.options.toSet(), hasLength(4));
        expect(q.options, contains(q.answer));
        expect(q.record.year, isNull);
        expect(q.record.group, isFalse);
      }
    }
  });
  test(
      'One answer per question, resume, reject replays and reset at midnight UTC',
      () async {
    final r = await load();
    final day = r.day;
    final q = quiz.forDay(day);
    final first = r.answer(day, 0, q.first, q.first.answer);
    expect(await r.answer(day, 0, q.first, q.first.answer), isFalse);
    expect(await first, isTrue);
    final restored = await load();
    expect(restored.balance, 10);
    expect(restored.answers, [q.first.answer]);
    expect(await restored.answer(day, 0, q.first, q.first.answer), isFalse);
    expect(
        await restored.answer(
            day, 1, q[1], q[1].options.firstWhere((v) => v != q[1].answer)),
        isTrue);
    expect(restored.balance, 10);
    time = DateTime.utc(2027, 1, 2);
    expect(restored.answers, isEmpty);
    expect(restored.todayPoints, 0);
    expect(await restored.answer(day, 0, q.first, q.first.answer), isFalse);
    final next = quiz.forDay(restored.day).first;
    expect(await restored.answer(restored.day, 0, next, next.answer), isTrue);
    time = DateTime.utc(2027, 1, 1);
    expect(await restored.answer(day, 0, q.first, q.first.answer), isFalse);
    expect(restored.balance, 20);
  });
  test('Twenty perfect quizzes buy one month and the pass survives relaunch',
      () async {
    final pro =
        ProProvider(rewards: Rewards(clock: () => time), store: Store());
    addTearDown(pro.dispose);
    await pro.initialize();
    final r = pro.rewards;
    for (int i = 0; i < 20; i++) {
      time = DateTime.utc(2027, 1, 12 + i, 17, 30);
      expect(await pro.redeemMonth(), isFalse);
      for (final (index, q) in quiz.forDay(r.day).indexed) {
        expect(await r.answer(r.day, index, q, q.answer), isTrue);
      }
      expect(r.todayPoints, 50);
    }
    expect(r.balance, 1000);
    expect(await pro.redeemMonth(), isTrue);
    expect(await pro.redeemMonth(), isFalse);
    expect(pro.isPro, isTrue);
    expect(pro.unlockMethod, 'reward');
    expect(r.balance, 0);
    expect(r.expires, DateTime.utc(2027, 2, 28, 17, 30));
    final restored = await load();
    expect(restored.active, isTrue);
    expect(restored.balance, 0);
    time = r.expires!;
    r.refresh();
    expect(pro.isPro, isFalse);
    expect(restored.active, isFalse);
  });
  test('A paid plan blocks spending and survives a pass expiring', () async {
    SharedPreferences.setMockInitialValues({
      Rewards.storageKey: jsonEncode({'balance': 2100})
    });
    final store = Store();
    final pro = ProProvider(rewards: Rewards(clock: () => time), store: store);
    addTearDown(pro.dispose);
    await pro.initialize();
    expect(await pro.redeemMonth(), isTrue);
    expect(await pro.redeemMonth(), isFalse);
    store.items = [purchase(plans.keys.first, PurchaseStatus.purchased)];
    await pro.refresh();
    time = pro.rewards.expires!;
    expect(pro.isPro, isTrue);
    expect(await pro.redeemMonth(), isFalse);
    expect(pro.rewards.balance, 1100);
  });
  test('Predictions lock at qualifying, score the saved entry once and persist',
      () async {
    final race = Race.fromJson({
      'season': '2027',
      'round': '1',
      'date': '2027-01-03',
      'time': '12:00:00Z',
      'Qualifying': {'date': '2027-01-02', 'time': '11:00:00Z'}
    });
    final r = await load();
    final picks = ['a', 'b', 'a', 'c'];
    expect(await r.save(race, ['a', 'b', 'b', 'a']), isFalse);
    expect(await r.save(race, picks), isTrue);
    picks[0] = 'c';
    time = race.qualifyingDateTime!;
    expect(await r.save(race, picks), isFalse);
    expect(await r.settle(race, (_) async => 12), isNull);
    time = race.raceDateTime!.add(const Duration(hours: 3));
    expect(
        await r.settle(race, (entry) async {
          expect(entry.first, 'a');
          return 12;
        }),
        120);
    final restored = await load();
    expect(await restored.settle(race, (_) async => 12), isNull);
    expect(restored.balance, 120);
  });
  testWidgets(
      'Quiz credits each tap once, shows results and confirms redemption',
      (t) async {
    SharedPreferences.setMockInitialValues({
      Rewards.storageKey: jsonEncode({'balance': 950})
    });
    final pro =
        ProProvider(rewards: Rewards(clock: () => time), store: Store());
    await pro.initialize();
    await t.binding.setSurfaceSize(const Size(320, 580));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(ChangeNotifierProvider.value(
        value: pro, child: const MaterialApp(home: RewardsScreen())));
    await t.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 150));
    });
    await t.pumpAndSettle();
    Future<void> tap(String label) async {
      final target = find.text(label);
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      await t.tap(target);
      await t.pumpAndSettle();
    }

    final qs = quiz.forDay(pro.rewards.day);
    for (final (i, q) in qs.indexed) {
      await tap(q.answer);
      expect(find.text('Correct!  +10 points'), findsOneWidget);
      await tap(i == 4 ? 'See results' : 'Next question');
    }
    expect(find.text('5 of 5 correct'), findsOneWidget);
    await tap('Redeem one month');
    await tap('Cancel');
    expect(pro.rewards.balance, 1000);
    await tap('Redeem one month');
    await tap('Spend 1,000 points');
    expect(pro.rewardOnly, isTrue);
    expect(pro.rewards.balance, 0);
    await t.pumpWidget(const SizedBox.shrink());
    pro.dispose();
  });
}
