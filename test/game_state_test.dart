import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studyquest/state/game_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a task reward is granted only once', () async {
    final state = GameState();
    await state.load();
    await state.addTask(
      title: 'مراجعة فصل',
      subject: 'أحياء',
      minutes: 30,
      priority: 'عالية',
    );
    final taskId = state.tasks.single.id;
    await state.completeTask(taskId);
    final rewardedXp = state.xp;
    await state.completeTask(taskId);
    expect(state.xp, rewardedXp);
    expect(state.coins, 12);
    expect(state.completedTasks, 1);
  });

  test('a focus session cannot be rewarded twice', () async {
    final state = GameState();
    await state.load();
    final start = DateTime(2026, 12, 4, 8);
    final first = await state.rewardFocusSession(
      sessionId: 'unique-session',
      startedAt: start,
      minutes: 30,
      subject: 'فيزياء',
    );
    final second = await state.rewardFocusSession(
      sessionId: 'unique-session',
      startedAt: start,
      minutes: 30,
      subject: 'فيزياء',
    );
    expect(first, isNotNull);
    expect(second, isNull);
    expect(state.sessions, hasLength(1));
    expect(state.xp, 15);
  });

  test('backup export can be imported into a fresh state', () async {
    final source = GameState();
    await source.load();
    await source.addTask(
      title: 'قانون نيوتن',
      subject: 'فيزياء',
      minutes: 20,
      priority: 'متوسطة',
    );
    final backup = source.exportBackup();
    final target = GameState();
    await target.load();
    expect(await target.importBackup(backup), isTrue);
    expect(target.tasks.single.title, 'قانون نيوتن');
  });
}
