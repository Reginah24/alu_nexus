import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/startup_provider.dart';
import '../../providers/opportunity_provider.dart';
import '../../providers/application_provider.dart';
import '../../models/startup.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StartupProvider>().listenToAllStartups();
    });
  }

  Color _statusColor(VerificationStatus status) {
    switch (status) {
      case VerificationStatus.verified:
        return Colors.green;
      case VerificationStatus.rejected:
        return Colors.red;
      case VerificationStatus.pending:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final startupProvider = context.watch<StartupProvider>();
    final startups = startupProvider.allStartups;
    final pending = startups
        .where((s) => s.status == VerificationStatus.pending)
        .toList();
    final reviewed = startups
        .where((s) => s.status != VerificationStatus.pending)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('ALU Nexus · Admin'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<OpportunityProvider>().reset();
              context.read<ApplicationProvider>().reset();
              context.read<StartupProvider>().reset();
              context.read<AuthProvider>().signOut();
            },
          ),
        ],
      ),
      body: startupProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : startups.isEmpty
          ? const Center(child: Text('No startups registered yet'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (pending.isNotEmpty) ...[
                  const Text(
                    'Pending Review',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  ...pending.map(
                    (startup) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              startup.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              startup.industry,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            const SizedBox(height: 6),
                            Text(startup.description),
                            if (startup.website != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                startup.website!,
                                style: const TextStyle(color: Colors.indigo),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                TextButton.icon(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.red,
                                  ),
                                  label: const Text(
                                    'Reject',
                                    style: TextStyle(color: Colors.red),
                                  ),
                                  onPressed: () =>
                                      startupProvider.updateStartupStatus(
                                        startup.id,
                                        VerificationStatus.rejected,
                                      ),
                                ),
                                ElevatedButton.icon(
                                  icon: const Icon(Icons.check),
                                  label: const Text('Verify'),
                                  onPressed: () =>
                                      startupProvider.updateStartupStatus(
                                        startup.id,
                                        VerificationStatus.verified,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (reviewed.isNotEmpty) ...[
                  const Text(
                    'Reviewed',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  ...reviewed.map(
                    (startup) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(startup.name),
                        subtitle: Text(startup.industry),
                        trailing: Chip(
                          label: Text(
                            startup.status.name,
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: _statusColor(startup.status),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
