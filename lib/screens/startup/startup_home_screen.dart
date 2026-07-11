import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/startup_provider.dart';
import '../../providers/opportunity_provider.dart';
import '../../providers/application_provider.dart';
import '../../models/startup.dart';
import '../../models/opportunity.dart';
import '../../models/application.dart';

class StartupHomeScreen extends StatefulWidget {
  const StartupHomeScreen({super.key});

  @override
  State<StartupHomeScreen> createState() => _StartupHomeScreenState();
}

class _StartupHomeScreenState extends State<StartupHomeScreen> {
  static const categories = [
    'Software Dev',
    'Design',
    'Marketing',
    'Operations',
    'Research',
    'Business Analysis',
    'Content Creation',
    'Community Management',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthProvider>().currentUser!.uid;
      context.read<StartupProvider>().listenToMyStartup(uid);
    });
  }

  void _showCreateStartupDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final industryController = TextEditingController();
    final websiteController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Register Your Startup'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Startup Name'),
              ),
              TextField(
                controller: industryController,
                decoration: const InputDecoration(labelText: 'Industry'),
              ),
              TextField(
                controller: descController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextField(
                controller: websiteController,
                decoration: const InputDecoration(
                  labelText: 'Website (optional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty) return;
              final uid = context.read<AuthProvider>().currentUser!.uid;
              final startup = Startup(
                id: '',
                ownerUid: uid,
                name: nameController.text.trim(),
                description: descController.text.trim(),
                industry: industryController.text.trim(),
                website: websiteController.text.trim().isEmpty
                    ? null
                    : websiteController.text.trim(),
                createdAt: DateTime.now(),
              );
              await context.read<StartupProvider>().createStartup(startup);
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Submit for Review'),
          ),
        ],
      ),
    );
  }

  void _showPostOpportunityDialog(Startup startup) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final skillsController = TextEditingController();
    String selectedCategory = categories.first;
    DateTime deadline = DateTime.now().add(const Duration(days: 14));
    bool isRemote = true;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Post Opportunity'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                TextField(
                  controller: skillsController,
                  decoration: const InputDecoration(
                    labelText: 'Required skills (comma separated)',
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedCategory = v!),
                ),
                SwitchListTile(
                  title: const Text('Remote'),
                  value: isRemote,
                  onChanged: (v) => setDialogState(() => isRemote = v),
                ),
                ListTile(
                  title: Text(
                    'Deadline: ${DateFormat.yMMMd().format(deadline)}',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: deadline,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setDialogState(() => deadline = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.trim().isEmpty) return;
                final opportunity = Opportunity(
                  id: '',
                  startupId: startup.id,
                  startupName: startup.name,
                  title: titleController.text.trim(),
                  description: descController.text.trim(),
                  category: selectedCategory,
                  requiredSkills: skillsController.text
                      .split(',')
                      .map((s) => s.trim())
                      .where((s) => s.isNotEmpty)
                      .toList(),
                  isRemote: isRemote,
                  deadline: deadline,
                  createdAt: DateTime.now(),
                );
                await context.read<OpportunityProvider>().createOpportunity(
                  opportunity,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('Post'),
            ),
          ],
        ),
      ),
    );
  }

  void _showApplicantsSheet(Opportunity opportunity) {
    context.read<ApplicationProvider>().listenToOpportunityApplications(
      opportunity.id,
    );
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollController) => Consumer<ApplicationProvider>(
          builder: (context, appProvider, _) {
            if (appProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (appProvider.applications.isEmpty) {
              return const Center(child: Text('No applicants yet'));
            }
            return ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: appProvider.applications.length,
              itemBuilder: (_, i) {
                final app = appProvider.applications[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          app.studentName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(app.message),
                        const SizedBox(height: 8),
                        if (app.status == ApplicationStatus.pending)
                          Row(
                            children: [
                              TextButton(
                                onPressed: () =>
                                    appProvider.updateApplicationStatus(
                                      app.id,
                                      ApplicationStatus.rejected,
                                    ),
                                child: const Text('Reject'),
                              ),
                              ElevatedButton(
                                onPressed: () =>
                                    appProvider.updateApplicationStatus(
                                      app.id,
                                      ApplicationStatus.accepted,
                                    ),
                                child: const Text('Accept'),
                              ),
                            ],
                          )
                        else
                          Chip(
                            label: Text(app.status.name),
                            backgroundColor:
                                app.status == ApplicationStatus.accepted
                                ? Colors.green
                                : Colors.red,
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildVerificationBanner(VerificationStatus status) {
    late String text;
    late Color color;
    late IconData icon;
    switch (status) {
      case VerificationStatus.pending:
        text = 'Your startup is pending ALU verification';
        color = Colors.orange;
        icon = Icons.hourglass_empty;
        break;
      case VerificationStatus.rejected:
        text = 'Your startup verification was rejected';
        color = Colors.red;
        icon = Icons.error_outline;
        break;
      case VerificationStatus.verified:
        text = 'Verified startup';
        color = Colors.green;
        icon = Icons.verified_outlined;
        break;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: color.withValues(alpha: 0.15),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startupProvider = context.watch<StartupProvider>();
    final startup = startupProvider.myStartup;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ALU Nexus · Startup'),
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
      body: startup == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.rocket_launch_outlined,
                      size: 64,
                      color: Colors.indigo,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Register your startup to start posting opportunities',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _showCreateStartupDialog,
                      child: const Text('Register Startup'),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                _buildVerificationBanner(startup.status),
                Expanded(
                  child: startup.status != VerificationStatus.verified
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'Once verified, you will be able to post opportunities here.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : _StartupOpportunityList(
                          startup: startup,
                          onViewApplicants: _showApplicantsSheet,
                        ),
                ),
              ],
            ),
      floatingActionButton:
          (startup != null && startup.status == VerificationStatus.verified)
          ? FloatingActionButton.extended(
              onPressed: () => _showPostOpportunityDialog(startup),
              icon: const Icon(Icons.add),
              label: const Text('Post Opportunity'),
            )
          : null,
    );
  }
}

class _StartupOpportunityList extends StatefulWidget {
  final Startup startup;
  final void Function(Opportunity) onViewApplicants;

  const _StartupOpportunityList({
    required this.startup,
    required this.onViewApplicants,
  });

  @override
  State<_StartupOpportunityList> createState() =>
      _StartupOpportunityListState();
}

class _StartupOpportunityListState extends State<_StartupOpportunityList> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OpportunityProvider>().listenToStartupOpportunities(
        widget.startup.id,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final opportunityProvider = context.watch<OpportunityProvider>();

    if (opportunityProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (opportunityProvider.opportunities.isEmpty) {
      return const Center(
        child: Text('You have not posted any opportunities yet'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: opportunityProvider.opportunities.length,
      itemBuilder: (_, i) {
        final opp = opportunityProvider.opportunities[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(
              opp.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(opp.category),
            trailing: Wrap(
              spacing: 4,
              children: [
                IconButton(
                  icon: const Icon(Icons.people_outline),
                  tooltip: 'View applicants',
                  onPressed: () => widget.onViewApplicants(opp),
                ),
                if (opp.isOpen)
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Close opportunity',
                    onPressed: () => context
                        .read<OpportunityProvider>()
                        .closeOpportunity(opp.id),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
