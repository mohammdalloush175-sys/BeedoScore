import 'package:flutter/material.dart';

import '../../../../data/repositories/match_repository.dart';
import '../../../../data/services/update_service.dart';
import '../../../../domain/engine/game_engine.dart';
import '../../../../domain/models/match_state.dart';
import '../../../../domain/models/round_preview.dart';

/// Coordinates Setup state, live Beedo match state, round inputs, undo,
/// and automatic local persistence.
class MatchViewModel extends ChangeNotifier {
  MatchViewModel({
    required this._repository,
    this._engine = const GameEngine(),
    UpdateService? updateService,
  }) : _updateService = updateService ?? UpdateService() {
    _loadInitialState();
  }

  final MatchRepository _repository;
  final GameEngine _engine;
  final UpdateService _updateService;

  // --- Setup Draft State ---
  List<String> _draftPlayers = [];
  List<String> get draftPlayers => List.unmodifiable(_draftPlayers);

  int _initialDealerIndex = 0;
  int get initialDealerIndex => _draftPlayers.isEmpty
      ? 0
      : _initialDealerIndex.clamp(0, _draftPlayers.length - 1);

  int _startingScore = GameEngine.defaultStartingScore;
  int get startingScore => _startingScore;

  // --- Theme Preference ---
  bool _isDarkMode = true;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  // --- App Update State ---
  CurrentAppVersion _currentVersion =
      const CurrentAppVersion(versionName: '1.1.0', versionCode: 2);
  CurrentAppVersion get currentVersion => _currentVersion;

  UpdateCheckResult? _updateResult;
  UpdateCheckResult? get updateResult => _updateResult;

  bool _isCheckingForUpdate = false;
  bool get isCheckingForUpdate => _isCheckingForUpdate;

  bool _updateBannerDismissed = false;
  bool get hasUpdateAvailable => _updateResult?.hasUpdate ?? false;
  bool get shouldShowUpdateBanner =>
      hasUpdateAvailable && !_updateBannerDismissed;

  bool get canStartMatch => _draftPlayers.length >= GameEngine.minPlayers;

  // --- Active Match State ---
  MatchState? _activeMatch;
  MatchState? get activeMatch => _activeMatch;
  bool get hasActiveMatch => _activeMatch != null;

  // --- Pending Round Selection State ---
  String? _selectedWinnerId;
  String? get selectedWinnerId => _selectedWinnerId;

  final Set<String> _withdrawnIds = {};
  Set<String> get withdrawnIds => Set.unmodifiable(_withdrawnIds);

  final Set<String> _blindIds = {};
  Set<String> get blindIds => Set.unmodifiable(_blindIds);

  bool _isDoubled = false;
  bool get isDoubled => _isDoubled;

  // Tracks players eliminated on the most recently confirmed round to trigger shake.
  Set<String> _recentlyEliminatedIds = const {};
  Set<String> get recentlyEliminatedIds => _recentlyEliminatedIds;

  // Monotonically increasing counter so widgets can key animations cleanly.
  int _eliminationEventSeq = 0;
  int get eliminationEventSeq => _eliminationEventSeq;

  void _loadInitialState() {
    _draftPlayers = List<String>.from(_repository.loadLastPlayerNames());
    _startingScore = _repository.loadLastStartingScore();
    _isDarkMode = _repository.loadIsDarkMode();
    _activeMatch = _repository.loadActiveMatch();
  }

  Future<void> setDarkMode(bool isDark) async {
    if (_isDarkMode == isDark) return;
    _isDarkMode = isDark;
    await _repository.saveIsDarkMode(isDark);
    notifyListeners();
  }

  Future<void> toggleThemeMode() => setDarkMode(!_isDarkMode);

  // --- Update Actions ---

  Future<void> loadCurrentAppVersion() async {
    _currentVersion = await _updateService.getCurrentVersion();
    notifyListeners();
  }

  Future<UpdateCheckResult> checkForUpdates({bool silent = false}) async {
    if (_isCheckingForUpdate && _updateResult != null) {
      return _updateResult!;
    }
    _isCheckingForUpdate = true;
    if (!silent) {
      notifyListeners();
    }

    final result = await _updateService.checkForUpdate();
    _currentVersion = result.currentVersion;
    _isCheckingForUpdate = false;

    if (silent && result.status == UpdateCheckStatus.error) {
      // Keep startup completely quiet when offline.
      return result;
    }

    _updateResult = result;
    if (result.hasUpdate) {
      _updateBannerDismissed = false;
    }
    notifyListeners();
    return result;
  }

  void dismissUpdateBanner() {
    if (_updateBannerDismissed) return;
    _updateBannerDismissed = true;
    notifyListeners();
  }

  Future<bool> openUpdatePage() {
    return _updateService.openUpdatePage(_updateResult?.remoteInfo);
  }

  // --- Setup Actions ---

  /// Adds a player to the setup list. Returns false if blank or duplicate.
  bool addDraftPlayer(String rawName) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) return false;
    _draftPlayers = [..._draftPlayers, trimmed];
    _persistSetupDraft();
    notifyListeners();
    return true;
  }

  void removeDraftPlayerAt(int index) {
    if (index < 0 || index >= _draftPlayers.length) return;
    final next = List<String>.from(_draftPlayers)..removeAt(index);
    _draftPlayers = next;
    if (_draftPlayers.isEmpty) {
      _initialDealerIndex = 0;
    } else if (index < _initialDealerIndex) {
      _initialDealerIndex -= 1;
    } else if (_initialDealerIndex >= _draftPlayers.length) {
      _initialDealerIndex = _draftPlayers.length - 1;
    }
    _persistSetupDraft();
    notifyListeners();
  }

  void reorderDraftPlayers(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _draftPlayers.length) return;
    if (newIndex < 0 || newIndex >= _draftPlayers.length) return;
    final next = List<String>.from(_draftPlayers);
    final moved = next.removeAt(oldIndex);
    next.insert(newIndex, moved);
    _draftPlayers = next;
    if (_initialDealerIndex == oldIndex) {
      _initialDealerIndex = newIndex;
    } else if (oldIndex < _initialDealerIndex &&
        newIndex >= _initialDealerIndex) {
      _initialDealerIndex -= 1;
    } else if (oldIndex > _initialDealerIndex &&
        newIndex <= _initialDealerIndex) {
      _initialDealerIndex += 1;
    }
    _persistSetupDraft();
    notifyListeners();
  }

  void setInitialDealerIndex(int index) {
    if (index < 0 || index >= _draftPlayers.length) return;
    if (_initialDealerIndex == index) return;
    _initialDealerIndex = index;
    notifyListeners();
  }

  void clearAllDraftPlayers() {
    if (_draftPlayers.isEmpty) return;
    _draftPlayers = [];
    _initialDealerIndex = 0;
    _persistSetupDraft();
    notifyListeners();
  }

  void incrementStartingScore() {
    if (_startingScore >= GameEngine.maxStartingScore) return;
    _startingScore += 1;
    _repository.saveLastStartingScore(_startingScore);
    notifyListeners();
  }

  void decrementStartingScore() {
    if (_startingScore <= GameEngine.minStartingScore) return;
    _startingScore -= 1;
    _repository.saveLastStartingScore(_startingScore);
    notifyListeners();
  }

  void setStartingScore(int value) {
    final clamped = value.clamp(
      GameEngine.minStartingScore,
      GameEngine.maxStartingScore,
    );
    if (clamped == _startingScore) return;
    _startingScore = clamped;
    _repository.saveLastStartingScore(_startingScore);
    notifyListeners();
  }

  Future<void> startMatch() async {
    if (!canStartMatch) return;
    final match = _engine.createMatch(
      playerNames: _draftPlayers,
      startingScore: _startingScore,
      initialDealerIndex: initialDealerIndex,
    );
    _activeMatch = match;
    _resetPendingRound();
    _recentlyEliminatedIds = const {};
    await _repository.saveLastPlayerNames(_draftPlayers);
    await _repository.saveLastStartingScore(_startingScore);
    await _repository.saveActiveMatch(match);
    notifyListeners();
  }

  Future<void> setCurrentDealer(String playerId) async {
    final match = _activeMatch;
    if (match == null || match.isMatchOver) return;
    final updated = _engine.setCurrentDealer(match, playerId);
    if (updated.currentDealerId == match.currentDealerId) return;
    _activeMatch = updated;
    await _repository.saveActiveMatch(updated);
    notifyListeners();
  }

  // --- Live Match Actions ---

  RoundPreview? get currentPreview {
    final match = _activeMatch;
    if (match == null) return null;
    return _engine.previewRound(
      state: match,
      winnerId: _selectedWinnerId,
      withdrawnIds: _withdrawnIds,
      blindIds: _blindIds,
      isDoubled: _isDoubled,
    );
  }

  bool get canConfirmRound => currentPreview?.isValid ?? false;

  /// Returns a concise Arabic hint when too many players withdraw.
  String? get validationHint {
    final preview = currentPreview;
    if (preview == null || preview.isValid) return null;
    if (preview.error == RoundValidationError.notEnoughActivePlayers) {
      return 'يلزم لاعبان نشطان على الأقل بدون انسحاب';
    }
    return null;
  }

  void toggleSelectWinner(String playerId) {
    final match = _activeMatch;
    if (match == null || match.isMatchOver) return;
    final player = match.playerById(playerId);
    if (player == null || !player.isActive) return;
    if (_withdrawnIds.contains(playerId)) return;

    if (_selectedWinnerId == playerId) {
      _selectedWinnerId = null;
    } else {
      _selectedWinnerId = playerId;
    }
    notifyListeners();
  }

  void toggleWithdraw(String playerId) {
    final match = _activeMatch;
    if (match == null || match.isMatchOver) return;
    final player = match.playerById(playerId);
    if (player == null || !player.isActive) return;

    if (_withdrawnIds.contains(playerId)) {
      _withdrawnIds.remove(playerId);
    } else {
      _withdrawnIds.add(playerId);
      if (_selectedWinnerId == playerId) {
        _selectedWinnerId = null;
      }
    }
    notifyListeners();
  }

  void toggleBlind(String playerId) {
    final match = _activeMatch;
    if (match == null || match.isMatchOver) return;
    final player = match.playerById(playerId);
    if (player == null || !player.isActive) return;

    if (_blindIds.contains(playerId)) {
      _blindIds.remove(playerId);
    } else {
      _blindIds.add(playerId);
    }
    notifyListeners();
  }

  void toggleDouble() {
    final match = _activeMatch;
    if (match == null || match.isMatchOver) return;
    _isDoubled = !_isDoubled;
    notifyListeners();
  }

  /// Commits the current round. Returns the list of player IDs eliminated
  /// in this round so the UI can trigger stronger haptic feedback.
  Future<List<String>> confirmRound() async {
    final match = _activeMatch;
    final winnerId = _selectedWinnerId;
    if (match == null || winnerId == null || !canConfirmRound) {
      return const [];
    }

    final nextMatch = _engine.commitRound(
      state: match,
      winnerId: winnerId,
      withdrawnIds: _withdrawnIds,
      blindIds: _blindIds,
      isDoubled: _isDoubled,
    );

    final eliminatedNow = nextMatch.rounds.last.eliminatedInRoundIds;
    _activeMatch = nextMatch;
    _resetPendingRound();
    _recentlyEliminatedIds = eliminatedNow.toSet();
    if (eliminatedNow.isNotEmpty) {
      _eliminationEventSeq += 1;
    }

    await _repository.saveActiveMatch(nextMatch);
    notifyListeners();
    return eliminatedNow;
  }

  Future<void> undoLastRound() async {
    final match = _activeMatch;
    if (match == null || !match.canUndo) return;

    final restored = _engine.undoLastRound(match);
    _activeMatch = restored;
    _resetPendingRound();
    _recentlyEliminatedIds = const {};
    await _repository.saveActiveMatch(restored);
    notifyListeners();
  }

  Future<void> playAgainSamePlayers() async {
    final match = _activeMatch;
    if (match == null) return;

    final fresh = _engine.restartWithSamePlayers(match);
    _activeMatch = fresh;
    _resetPendingRound();
    _recentlyEliminatedIds = const {};
    await _repository.saveActiveMatch(fresh);
    notifyListeners();
  }

  Future<void> exitToNewSession() async {
    final match = _activeMatch;
    if (match != null) {
      _draftPlayers = match.players.map((p) => p.name).toList();
      _startingScore = match.startingScore;
      await _repository.saveLastPlayerNames(_draftPlayers);
      await _repository.saveLastStartingScore(_startingScore);
    }
    _activeMatch = null;
    _resetPendingRound();
    _recentlyEliminatedIds = const {};
    await _repository.clearActiveMatch();
    notifyListeners();
  }

  void _resetPendingRound() {
    _selectedWinnerId = null;
    _withdrawnIds.clear();
    _blindIds.clear();
    _isDoubled = false;
  }

  void _persistSetupDraft() {
    _repository.saveLastPlayerNames(_draftPlayers);
  }
}
