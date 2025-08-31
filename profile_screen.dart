import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:week_6_state_management_provider/models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart'; // Add this import
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(user),
            const SizedBox(height: 32),
            // Statistics
            _buildStatistics(context), // Pass context here
            const SizedBox(height: 32),
            // Settings
            _buildSettings(),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(User? user) {
    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundImage: NetworkImage(user?.profileImage ?? ''),
          child: user?.profileImage == null
              ? const Icon(Icons.person, size: 50)
              : null,
        ).animate().scale(duration: 600.ms),
        const SizedBox(height: 16),
        Text(
          user?.name ?? 'User',
          style: AppTheme.lightTheme.textTheme.displayMedium,
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 8),
        Text(
          user?.email ?? '',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }

  Widget _buildStatistics(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatCard('Total Tasks', taskProvider.tasks.length.toString()),
            _buildStatCard('Completed', taskProvider.completedTasksCount.toString()),
            _buildStatCard('Pending', taskProvider.pendingTasksCount.toString()),
          ],
        ).animate().slideY(duration: 600.ms);
      },
    );
  }

  Widget _buildStatCard(String title, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Settings',
          style: AppTheme.lightTheme.textTheme.displaySmall,
        ).animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 16),
        _buildSettingsItem(
          icon: Icons.notifications,
          title: 'Notifications',
          onTap: () {},
        ).animate().fadeIn(delay: 300.ms),
        _buildSettingsItem(
          icon: Icons.lock,
          title: 'Privacy & Security',
          onTap: () {},
        ).animate().fadeIn(delay: 400.ms),
        _buildSettingsItem(
          icon: Icons.help,
          title: 'Help & Support',
          onTap: () {},
        ).animate().fadeIn(delay: 500.ms),
        _buildSettingsItem(
          icon: Icons.info,
          title: 'About',
          onTap: () {},
        ).animate().fadeIn(delay: 600.ms),
      ],
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryColor),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthProvider>(context, listen: false).logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}