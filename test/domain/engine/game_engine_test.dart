import 'package:flutter_test/flutter_test.dart';
import 'package:beedo_score/domain/engine/game_engine.dart';
import 'package:beedo_score/domain/models/match_state.dart';
import 'package:beedo_score/domain/models/player.dart';
import 'package:beedo_score/domain/models/round_preview.dart';

void main() {
  group('GameEngine', () {
    const engine = GameEngine();

    test('creates match with default starting score of 10 and variable players', () {
      final state = engine.createMatch(
        playerNames: ['أحمد', 'سامي', 'ليلى', 'نور'],
      );

      expect(state.players.length, 4);
      expect(state.startingScore, 10);
      expect(state.totalPoints, 40);
      expect(state.currentRoundNumber, 1);
      expect(state.lastRoundWinnerId, isNull);
      expect(state.isMatchOver, isFalse);
      expect(state.canUndo, isFalse);
      for (final player in state.players) {
        expect(player.score, 10);
        expect(player.isActive, isTrue);
      }
    });

    test('rejects fewer than 2 players or invalid starting score', () {
      expect(
        () => engine.createMatch(playerNames: ['أحمد']),
        throwsArgumentError,
      );
      expect(
        () => engine.createMatch(playerNames: ['أحمد', '   ']),
        throwsArgumentError,
      );
      expect(
        () => engine.createMatch(playerNames: ['أحمد', 'سامي'], startingScore: 0),
        throwsArgumentError,
      );
    });

    test('normal round (stake = 1) transfers 1 point from each loser to winner', () {
      final initial = engine.createMatch(
        playerNames: ['أحمد', 'سامي', 'ليلى', 'نور'],
      );

      final afterRound1 = engine.commitRound(
        state: initial,
        winnerId: 'p_1',
        isDoubled: false,
      );

      expect(afterRound1.playerById('p_1')!.score, 13);
      expect(afterRound1.playerById('p_2')!.score, 9);
      expect(afterRound1.playerById('p_3')!.score, 9);
      expect(afterRound1.playerById('p_4')!.score, 9);
      expect(afterRound1.totalPoints, 40);
      expect(afterRound1.lastRoundWinnerId, 'p_1');
      expect(afterRound1.rounds.length, 1);
      expect(afterRound1.rounds.first.isDoubled, isFalse);
      expect(afterRound1.rounds.first.deltas, {
        'p_1': 3,
        'p_2': -1,
        'p_3': -1,
        'p_4': -1,
      });
    });

    test('doubled round (stake = 2) transfers 2 points from each loser to winner', () {
      final initial = engine.createMatch(
        playerNames: ['أحمد', 'سامي', 'ليلى'],
      );

      final afterRound1 = engine.commitRound(
        state: initial,
        winnerId: 'p_2',
        isDoubled: true,
      );

      expect(afterRound1.playerById('p_1')!.score, 8);
      expect(afterRound1.playerById('p_2')!.score, 14);
      expect(afterRound1.playerById('p_3')!.score, 8);
      expect(afterRound1.totalPoints, 30);
      expect(afterRound1.lastRoundWinnerId, 'p_2');
      expect(afterRound1.rounds.first.isDoubled, isTrue);
      expect(afterRound1.rounds.first.stake, 2);
    });

    test('withdrawn players lose 0, pay nothing, and stay in game for future rounds', () {
      final initial = engine.createMatch(
        playerNames: ['أحمد', 'سامي', 'ليلى', 'نور'],
      );

      final round1 = engine.commitRound(
        state: initial,
        winnerId: 'p_1',
        withdrawnIds: {'p_3'},
        isDoubled: true,
      );

      expect(round1.playerById('p_1')!.score, 14); // +2 from p_2, +2 from p_4
      expect(round1.playerById('p_2')!.score, 8);
      expect(round1.playerById('p_3')!.score, 10); // withdrawn
      expect(round1.playerById('p_4')!.score, 8);
      expect(round1.totalPoints, 40);
      expect(round1.rounds.first.withdrawnIds, ['p_3']);
      expect(round1.rounds.first.deltas['p_3'], 0);

      // Next round: p_3 can participate and even win.
      final round2 = engine.commitRound(
        state: round1,
        winnerId: 'p_3',
        isDoubled: false,
      );
      expect(round2.playerById('p_3')!.score, 13);
      expect(round2.totalPoints, 40);
    });

    test('validation blocks fewer than 2 non-withdrawn active players or withdrawn winner', () {
      final initial = engine.createMatch(
        playerNames: ['أحمد', 'سامي', 'ليلى'],
      );

      // 2 of 3 withdraw -> only 1 participating
      final tooManyWithdrawn = engine.previewRound(
        state: initial,
        winnerId: 'p_1',
        withdrawnIds: {'p_2', 'p_3'},
      );
      expect(tooManyWithdrawn.isValid, isFalse);
      expect(
        tooManyWithdrawn.error,
        RoundValidationError.notEnoughActivePlayers,
      );

      // No winner selected
      final noWinner = engine.previewRound(
        state: initial,
        winnerId: null,
      );
      expect(noWinner.isValid, isFalse);
      expect(noWinner.error, RoundValidationError.noWinnerSelected);

      // Winner is withdrawn
      final withdrawnWinner = engine.previewRound(
        state: initial,
        winnerId: 'p_1',
        withdrawnIds: {'p_1'},
      );
      expect(withdrawnWinner.isValid, isFalse);
      expect(withdrawnWinner.error, RoundValidationError.winnerIsWithdrawn);
    });

    test('CRITICAL EDGE CASE: 1-point player losing a doubled (x2) round pays ONLY 1 and preserves zero-sum', () {
      final state = MatchState(
        players: const [
          Player(id: 'p_1', name: 'أحمد', score: 15),
          Player(id: 'p_2', name: 'سامي', score: 1),
          Player(id: 'p_3', name: 'ليلى', score: 14),
        ],
        rounds: const [],
        startingScore: 10,
      );

      final preview = engine.previewRound(
        state: state,
        winnerId: 'p_1',
        isDoubled: true,
      );

      expect(preview.isValid, isTrue);
      expect(preview.deltas, {
        'p_1': 3, // +1 from p_2 (clamped!) + 2 from p_3
        'p_2': -1,
        'p_3': -2,
      });
      expect(preview.willBeEliminatedIds, {'p_2'});

      final next = engine.commitRound(
        state: state,
        winnerId: 'p_1',
        isDoubled: true,
      );

      expect(next.playerById('p_1')!.score, 18);
      expect(next.playerById('p_2')!.score, 0);
      expect(next.playerById('p_2')!.isEliminated, isTrue);
      expect(next.playerById('p_3')!.score, 12);
      expect(next.totalPoints, 30); // Strict zero-sum preserved
      expect(next.rounds.first.eliminatedInRoundIds, ['p_2']);
    });

    test('elimination excludes player from future rounds and match ends when 1 player remains', () {
      var state = engine.createMatch(
        playerNames: ['أحمد', 'سامي', 'ليلى'],
        startingScore: 2,
      );

      // Round 1 (doubled): p_1 wins, p_2 and p_3 both drop from 2 to 0 -> instant victory!
      state = engine.commitRound(
        state: state,
        winnerId: 'p_1',
        isDoubled: true,
      );

      expect(state.playerById('p_1')!.score, 6);
      expect(state.playerById('p_2')!.isEliminated, isTrue);
      expect(state.playerById('p_3')!.isEliminated, isTrue);
      expect(state.activePlayers.length, 1);
      expect(state.eliminatedPlayers.length, 2);
      expect(state.isMatchOver, isTrue);
      expect(state.champion?.id, 'p_1');
      expect(state.totalPoints, 6);

      // Cannot commit another round once match is over
      final afterVictoryPreview = engine.previewRound(
        state: state,
        winnerId: 'p_1',
      );
      expect(afterVictoryPreview.isValid, isFalse);
      expect(
        afterVictoryPreview.error,
        RoundValidationError.matchAlreadyFinished,
      );
    });

    test('undo after elimination and match victory restores scores, lastRoundWinnerId, and un-eliminates players', () {
      var state = engine.createMatch(
        playerNames: ['أحمد', 'سامي', 'ليلى'],
        startingScore: 2,
      );

      // Round 1: p_2 wins normal round -> scores: p_1=1, p_2=4, p_3=1
      state = engine.commitRound(
        state: state,
        winnerId: 'p_2',
        isDoubled: false,
      );
      expect(state.lastRoundWinnerId, 'p_2');
      expect(state.playerById('p_1')!.isOnePointDanger, isTrue);
      expect(state.playerById('p_3')!.isOnePointDanger, isTrue);

      // Round 2 (doubled): p_1 wins -> p_3 drops 1->0 (eliminated!), p_2 drops 4->2, p_1 gains +3 -> 4
      state = engine.commitRound(
        state: state,
        winnerId: 'p_1',
        isDoubled: true,
      );
      expect(state.playerById('p_1')!.score, 4);
      expect(state.playerById('p_2')!.score, 2);
      expect(state.playerById('p_3')!.score, 0);
      expect(state.playerById('p_3')!.isEliminated, isTrue);
      expect(state.lastRoundWinnerId, 'p_1');
      expect(state.totalPoints, 6);

      // Round 3 (doubled): p_1 wins -> p_2 drops 2->0 (eliminated!), p_1 becomes champion (6)
      state = engine.commitRound(
        state: state,
        winnerId: 'p_1',
        isDoubled: true,
      );
      expect(state.isMatchOver, isTrue);
      expect(state.champion?.id, 'p_1');
      expect(state.totalPoints, 6);

      // Undo Round 3 -> match is alive again, p_2 restored to 2, p_3 stays eliminated (0), lastWinner is p_1
      final afterUndo3 = engine.undoLastRound(state);
      expect(afterUndo3.isMatchOver, isFalse);
      expect(afterUndo3.champion, isNull);
      expect(afterUndo3.playerById('p_1')!.score, 4);
      expect(afterUndo3.playerById('p_2')!.score, 2);
      expect(afterUndo3.playerById('p_2')!.isActive, isTrue);
      expect(afterUndo3.playerById('p_3')!.isEliminated, isTrue);
      expect(afterUndo3.lastRoundWinnerId, 'p_1');
      expect(afterUndo3.rounds.length, 2);

      // Undo Round 2 -> p_3 un-eliminated back to 1, lastRoundWinnerId restored to p_2
      final afterUndo2 = engine.undoLastRound(afterUndo3);
      expect(afterUndo2.playerById('p_1')!.score, 1);
      expect(afterUndo2.playerById('p_2')!.score, 4);
      expect(afterUndo2.playerById('p_3')!.score, 1);
      expect(afterUndo2.playerById('p_3')!.isActive, isTrue);
      expect(afterUndo2.lastRoundWinnerId, 'p_2');
      expect(afterUndo2.rounds.length, 1);

      // Undo Round 1 -> back to starting scores and null lastRoundWinnerId
      final afterUndo1 = engine.undoLastRound(afterUndo2);
      expect(afterUndo1.playerById('p_1')!.score, 2);
      expect(afterUndo1.playerById('p_2')!.score, 2);
      expect(afterUndo1.playerById('p_3')!.score, 2);
      expect(afterUndo1.lastRoundWinnerId, isNull);
      expect(afterUndo1.canUndo, isFalse);
    });

    test('JSON serialization round-trip preserves entire MatchState accurately', () {
      var state = engine.createMatch(
        playerNames: ['أحمد', 'سامي', 'ليلى'],
        startingScore: 10,
      );
      state = engine.commitRound(
        state: state,
        winnerId: 'p_2',
        withdrawnIds: {'p_3'},
        isDoubled: true,
      );

      final restored = MatchState.fromJson(state.toJson());
      expect(restored.startingScore, state.startingScore);
      expect(restored.lastRoundWinnerId, state.lastRoundWinnerId);
      expect(restored.players, state.players);
      expect(restored.rounds.length, 1);
      expect(restored.rounds.first.winnerId, 'p_2');
      expect(restored.rounds.first.withdrawnIds, ['p_3']);
      expect(restored.rounds.first.isDoubled, isTrue);
      expect(restored.rounds.first.deltas, state.rounds.first.deltas);
    });

    test('restartWithSamePlayers resets scores and history while preserving players and startingScore', () {
      var state = engine.createMatch(
        playerNames: ['أحمد', 'سامي', 'ليلى'],
        startingScore: 12,
      );
      state = engine.commitRound(state: state, winnerId: 'p_1', isDoubled: true);

      final restarted = engine.restartWithSamePlayers(state);
      expect(restarted.startingScore, 12);
      expect(restarted.rounds, isEmpty);
      expect(restarted.lastRoundWinnerId, isNull);
      expect(restarted.players.map((p) => p.name).toList(), ['أحمد', 'سامي', 'ليلى']);
      expect(restarted.players.every((p) => p.score == 12), isTrue);
    });
  });
}
