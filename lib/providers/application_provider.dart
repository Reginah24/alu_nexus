import 'package:flutter/foundation.dart';
import '../models/application.dart';
import '../services/firestore_service.dart';

class ApplicationProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Application> _applications = [];
  bool _isLoading = false;

  List<Application> get applications => _applications;
  bool get isLoading => _isLoading;

  void listenToStudentApplications(String studentUid) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.streamApplicationsByStudent(studentUid).listen((data) {
      _applications = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  void listenToOpportunityApplications(String opportunityId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.streamApplicationsForOpportunity(opportunityId).listen((
      data,
    ) {
      _applications = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> submitApplication(Application application) async {
    await _firestoreService.submitApplication(application);
  }

  Future<void> updateApplicationStatus(
    String applicationId,
    ApplicationStatus status,
  ) async {
    await _firestoreService.updateApplicationStatus(applicationId, status);
  }
}
