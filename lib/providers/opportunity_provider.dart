import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/opportunity.dart';
import '../services/firestore_service.dart';

class OpportunityProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  StreamSubscription? _subscription;

  List<Opportunity> _opportunities = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _categoryFilter = 'All';

  List<Opportunity> get opportunities => _filterOpportunities();
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get categoryFilter => _categoryFilter;

  void listenToOpportunities() {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _subscription = _firestoreService.streamOpenOpportunities().listen(
      (data) {
        _opportunities = data;
        _isLoading = false;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  void listenToStartupOpportunities(String startupId) {
    _subscription?.cancel();
    _isLoading = true;
    notifyListeners();

    _subscription = _firestoreService
        .streamOpportunitiesByStartup(startupId)
        .listen(
          (data) {
            _opportunities = data;
            _isLoading = false;
            notifyListeners();
          },
          onError: (_) {
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  List<Opportunity> _filterOpportunities() {
    return _opportunities.where((o) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          o.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          o.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _categoryFilter == 'All' || o.category == _categoryFilter;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String category) {
    _categoryFilter = category;
    notifyListeners();
  }

  Future<void> createOpportunity(Opportunity opportunity) async {
    await _firestoreService.createOpportunity(opportunity);
  }

  Future<void> closeOpportunity(String opportunityId) async {
    await _firestoreService.closeOpportunity(opportunityId);
  }

  Future<void> deleteOpportunity(String opportunityId) async {
    await _firestoreService.deleteOpportunity(opportunityId);
  }

  void reset() {
    _subscription?.cancel();
    _subscription = null;
    _opportunities = [];
    _isLoading = false;
    _searchQuery = '';
    _categoryFilter = 'All';
    notifyListeners();
  }
}
