import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:beedo_score/data/repositories/match_repository.dart';
import 'package:beedo_score/data/services/local_storage_service.dart';
import 'package:beedo_score/domain/engine/game_engine.dart';

void main() {
  group('MatchRepository', () {
    late MatchRepository repository;
    const engine = GameEngine();

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repository = MatchRepository(storageService: LocalStorageService(prefs));
    });

    test('persists and restores active match state', () async {
      var match = engine.createMatch(
        playerNames: ['عمر', 'رامي', 'سارة'],
        startingScore: 10,
      );
      match = engine.commitRound(
        state: match,
        winnerId: 'p_1',
        withdrawnIds: {'p_3'},
        isDoubled: true,
      );

      await repository.saveActiveMatch(match);
      final restored = repository.loadActiveMatch();

      expect(restored, isNotNull);
      expect(restored!.totalPoints, 30);
      expect(restored.lastRoundWinnerId, 'p_1');
      expect(restored.rounds.length, 1);
      expect(restored.playerById('p_1')!.score, 12);
      expect(restored.playerById('p_2')!.score, 8);
      expect(restored.playerById('p_3')!.score, 10);
    });

    test('persists last used player names and starting score', () async {
      await repository.saveLastPlayerNames(['أحمد', 'طارق', 'ندى']);
      await repository.saveLastStartingScore(15);

      expect(repository.loadLastPlayerNames(), ['أحمد', 'طارق', 'ندى']);
      expect(repository.loadLastStartingScore(), 15);
    });

    test('clears active match without wiping last player names', () async {
      final match = engine.createMatch(playerNames: ['أحمد', 'طارق']);
      await repository.saveLastPlayerNames(['أحمد', 'طارق']);
      await repository.saveActiveMatch(match);

      await repository.clearActiveMatch();

      expect(repository.loadActiveMatch(), isNull);
      expect(repository.loadLastPlayerNames(), ['أحمد', 'طارق']);
    });

    test('defaults to dark mode and persists light/dark theme preference',
        () async {
      expect(repository.loadIsDarkMode(), isTrue);

      await repository.saveIsDarkMode(false);
      expect(repository.loadIsDarkMode(), isFalse);

      await repository.saveIsDarkMode(true);
      expect(repository.loadIsDarkMode(), isTrue);
    });
  });
}
