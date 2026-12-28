import '../../domain/engine/game_engine.dart';
import '../../domain/models/match_state.dart';
import '../services/local_storage_service.dart';

/// Repository responsible for persisting and restoring Beedo matches and setup preferences.
class MatchRepository {
  MatchRepository({required this._storageService});

  final LocalStorageService _storageService;

  MatchState? loadActiveMatch() {
    final json = _storageService.readMatchJson();
    if (json == null) return null;
    try {
      return MatchState.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveActiveMatch(MatchState state) async {
    await _storageService.writeMatchJson(state.toJson());
  }

  Future<void> clearActiveMatch() async {
    await _storageService.clearMatch();
  }

  List<String> loadLastPlayerNames() {
    return _storageService.readLastPlayerNames();
  }

  Future<void> saveLastPlayerNames(List<String> names) async {
    await _storageService.writeLastPlayerNames(names);
  }

  int loadLastStartingScore() {
    final saved = _storageService.readLastStartingScore();
    if (saved == null ||
        saved < GameEngine.minStartingScore ||
        saved > GameEngine.maxStartingScore) {
      return GameEngine.defaultStartingScore;
    }
    return saved;
  }

  Future<void> saveLastStartingScore(int score) async {
    await _storageService.writeLastStartingScore(score);
  }

  bool loadIsDarkMode() {
    return _storageService.readIsDarkMode();
  }

  Future<void> saveIsDarkMode(bool isDarkMode) async {
    await _storageService.writeIsDarkMode(isDarkMode);
  }
}
