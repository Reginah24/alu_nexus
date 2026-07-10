import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/startup.dart';
import '../models/opportunity.dart';
import '../models/application.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------- STARTUPS ----------

  Future<String> createStartup(Startup startup) async {
    final docRef = await _db.collection('startups').add(startup.toMap());
    return docRef.id;
  }

  Stream<List<Startup>> streamStartups() {
    return _db
        .collection('startups')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Startup.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<Startup?> streamStartupByOwner(String ownerUid) {
    return _db
        .collection('startups')
        .where('ownerUid', isEqualTo: ownerUid)
        .limit(1)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.isNotEmpty
              ? Startup.fromMap(
                  snapshot.docs.first.data(),
                  snapshot.docs.first.id,
                )
              : null,
        );
  }

  Future<void> updateStartupStatus(
    String startupId,
    VerificationStatus status,
  ) async {
    await _db.collection('startups').doc(startupId).update({
      'status': status.name,
    });
  }

  // ---------- OPPORTUNITIES ----------

  Future<String> createOpportunity(Opportunity opportunity) async {
    final docRef = await _db
        .collection('opportunities')
        .add(opportunity.toMap());
    return docRef.id;
  }

  Stream<List<Opportunity>> streamOpenOpportunities() {
    return _db
        .collection('opportunities')
        .where('isOpen', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Opportunity.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<Opportunity>> streamOpportunitiesByStartup(String startupId) {
    return _db
        .collection('opportunities')
        .where('startupId', isEqualTo: startupId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Opportunity.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> closeOpportunity(String opportunityId) async {
    await _db.collection('opportunities').doc(opportunityId).update({
      'isOpen': false,
    });
  }

  Future<void> deleteOpportunity(String opportunityId) async {
    await _db.collection('opportunities').doc(opportunityId).delete();
  }

  // ---------- APPLICATIONS ----------

  Future<void> submitApplication(Application application) async {
    await _db.collection('applications').add(application.toMap());
  }

  Stream<List<Application>> streamApplicationsByStudent(String studentUid) {
    return _db
        .collection('applications')
        .where('studentUid', isEqualTo: studentUid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Application.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Stream<List<Application>> streamApplicationsForOpportunity(
    String opportunityId,
  ) {
    return _db
        .collection('applications')
        .where('opportunityId', isEqualTo: opportunityId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Application.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  Future<void> updateApplicationStatus(
    String applicationId,
    ApplicationStatus status,
  ) async {
    await _db.collection('applications').doc(applicationId).update({
      'status': status.name,
    });
  }
}
