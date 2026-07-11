import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/startup.dart';
import '../services/firestore_service.dart';

class StartupProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  StreamSubscription? _allStartupsSub;
  StreamSubscription? _myStartupSub;

  List<Startup> _allStartups = [];
  Startup? _myStartup;
  bool _isLoading = false;

  List<Startup> get allStartups => _allStartups;
  Startup? get myStartup => _myStartup;
  bool get isLoading => _isLoading;

  void listenToAllStartups() {
    _allStartupsSub?.cancel();
    _isLoading = true;
    notifyListeners();

    _allStartupsSub = _firestoreService.streamStartups().listen(
      (data) {
        _allStartups = data;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void listenToMyStartup(String ownerUid) {
    _myStartupSub?.cancel();

    _myStartupSub = _firestoreService
        .streamStartupByOwner(ownerUid)
        .listen(
          (data) {
            _myStartup = data;
            notifyListeners();
          },
          onError: (_) {
            notifyListeners();
          },
        );
  }

  Future<String> createStartup(Startup startup) async {
    return await _firestoreService.createStartup(startup);
  }

  Future<void> updateStartupStatus(
    String startupId,
    VerificationStatus status,
  ) async {
    await _firestoreService.updateStartupStatus(startupId, status);
  }

  void reset() {
    _allStartupsSub?.cancel();
    _myStartupSub?.cancel();
    _allStartupsSub = null;
    _myStartupSub = null;
    _allStartups = [];
    _myStartup = null;
    _isLoading = false;
    notifyListeners();
  }
}
