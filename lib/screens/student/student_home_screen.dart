import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/opportunity_provider.dart';
import '../../providers/application_provider.dart';
import '../../providers/startup_provider.dart';
import '../../providers/theme_provider.dart';
import '../../models/opportunity.dart';
import '../../models/application.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  int _tabIndex = 0;

  static const categories = [
    'All',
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
      final authUid = context.read<AuthProvider>().currentUser!.uid;
      context.read<OpportunityProvider>().listenToOpportunities();
      context.read<ApplicationProvider>().listenToStudentApplications(authUid);
    });
  }

  void _showApplyDialog(Opportunity opportunity) {
    final messageController = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Apply to ${opportunity.title}'),
        content: TextField(
          controller: messageController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Why are you a good fit?',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final user = context.read<AuthProvider>().currentUser!;
              final application = Application(
                id: '',
                opportunityId: opportunity.id,
                opportunityTitle: opportunity.title,
                studentUid: user.uid,
                studentName: user.fullName,
                message: messageController.text.trim(),
                createdAt: DateTime.now(),
              );
              await context.read<ApplicationProvider>().submitApplication(
                application,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Application submitted!')),
                );
              }
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  void _showDetailSheet(Opportunity opportunity) {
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
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: scrollController,
            children: [
              Text(
                opportunity.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                opportunity.startupName,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  Chip(label: Text(opportunity.category)),
                  Chip(
                    label: Text(opportunity.isRemote ? 'Remote' : 'On-site'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Description',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(opportunity.description),
              const SizedBox(height: 16),
              if (opportunity.requiredSkills.isNotEmpty) ...[
                const Text(
                  'Skills needed',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  children: opportunity.requiredSkills
                      .map(
                        (s) => Chip(
                          label: Text(s),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                'Deadline: ${DateFormat.yMMMd().format(opportunity.deadline)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _showApplyDialog(opportunity);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Apply Now'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrowseTab() {
    final opportunityProvider = context.watch<OpportunityProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search opportunities...',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) => opportunityProvider.setSearchQuery(value),
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final selected =
                  opportunityProvider.categoryFilter == categories[i];
              return ChoiceChip(
                label: Text(categories[i]),
                selected: selected,
                onSelected: (_) =>
                    opportunityProvider.setCategoryFilter(categories[i]),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: opportunityProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : opportunityProvider.opportunities.isEmpty
              ? const Center(child: Text('No opportunities found'))
              : ListView.builder(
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
                        subtitle: Text('${opp.startupName} · ${opp.category}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showDetailSheet(opp),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildApplicationsTab() {
    final applicationProvider = context.watch<ApplicationProvider>();

    if (applicationProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (applicationProvider.applications.isEmpty) {
      return const Center(child: Text('You have not applied to anything yet'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: applicationProvider.applications.length,
      itemBuilder: (_, i) {
        final app = applicationProvider.applications[i];
        Color statusColor;
        switch (app.status) {
          case ApplicationStatus.accepted:
            statusColor = Colors.green;
            break;
          case ApplicationStatus.rejected:
            statusColor = Colors.red;
            break;
          default:
            statusColor = Colors.orange;
        }
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(
              app.opportunityTitle,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Applied ${DateFormat.yMMMd().format(app.createdAt)}',
            ),
            trailing: Chip(
              label: Text(
                app.status.name,
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: statusColor,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ALU Nexus'),
        actions: [
          IconButton(
            icon: Icon(
              context.watch<ThemeProvider>().isDarkMode
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
          ),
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
      body: _tabIndex == 0 ? _buildBrowseTab() : _buildApplicationsTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Browse',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'My Applications',
          ),
        ],
      ),
    );
  }
}
