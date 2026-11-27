import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/widgets/mascot.dart';
import '../../providers/app_state.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _editNameAndPhone(BuildContext context, AppState appState) {
    final nameCtrl = TextEditingController(text: appState.profile.name);
    final phoneCtrl = TextEditingController(text: appState.profile.phone);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.w900)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
            const SizedBox(height: 12),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone Number')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              appState.updateProfileNameAndPhone(nameCtrl.text.trim(), phoneCtrl.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmResetData(BuildContext context, AppState appState) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Reset App Data?', style: TextStyle(fontWeight: FontWeight.w900)),
        content: const Text(
          'This will reset your profile, tickets, passes, and travel history back to the initial starter seed.',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentTomato),
            onPressed: () async {
              await appState.resetAllData();
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('App data reset and re-seeded with realistic starter history! 🔄')),
                );
              }
            },
            child: const Text('Reset Data', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showHelpFaq(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Center(child: BusMascot(size: 60, expression: MascotExpression.happy)),
            SizedBox(height: 16),
            Text('Frequently Asked Questions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            SizedBox(height: 12),
            Text('Q: How do city bus tickets work?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
            Text('A: City buses are first come, first served. You pay exact fare once you board and get a digital ticket to show the conductor.', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
            SizedBox(height: 10),
            Text('Q: How do passes work?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
            Text('A: Apply for a 30, 45, 60 or 90 day pass on your daily route. Students get an instant 50% discount. When on the bus, just tap "Log this trip".', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
            SizedBox(height: 10),
            Text('Q: What is "Always-on service"?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
            Text('A: Vadodara city buses operate from 5:45 AM to 11:00 PM. Always-on service keeps simulated buses running 24/7 so testers and judges can test the app at any hour.', style: TextStyle(fontSize: 12.5, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          // Profile User Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderLight, width: 1.2),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(profile.avatarColorValue),
                  child: Text(
                    profile.name.isNotEmpty ? profile.name[0] : 'U',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.phone,
                        style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.textPrimary),
                  onPressed: () => _editNameAndPhone(context, appState),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Simulation Settings: Always-on Service Toggle (Section 6.9)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Simulation & Hours',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Always-on service', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  subtitle: const Text(
                    'Extends city bus schedule to 24 hours so buses appear even during night tests.',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  activeColor: AppColors.primaryYellow,
                  value: profile.alwaysOnService,
                  onChanged: (val) => appState.toggleAlwaysOnService(val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Notification Preferences
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Arrival Alert Timing',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [0, 2, 5].map((m) {
                    final isSel = profile.alertTimingMinutes == m;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => appState.setAlertTimingMinutes(m),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSel ? AppColors.primaryYellow : AppColors.surfaceSubtle,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSel ? AppColors.primaryYellow : AppColors.borderLight,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            m == 0 ? 'At stop' : '$m min before',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSel ? FontWeight.w900 : FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Saved Places List
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saved Places',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                ...profile.savedPlaces.map((sp) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.bookmark_rounded, color: AppColors.accentTomato),
                    title: Text(sp.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                    subtitle: Text(sp.destinationName, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Reset Data Button (Section 10)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Data & Diagnostics',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.help_outline_rounded, color: AppColors.textPrimary),
                  title: const Text('Help & FAQs', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showHelpFaq(context),
                ),
                const Divider(color: AppColors.borderLight),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restart_alt_rounded, color: AppColors.accentTomato),
                  title: const Text('Reset app data', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.accentTomato)),
                  subtitle: const Text('Wipes local tickets and re-seeds starter history', style: TextStyle(fontSize: 11.5)),
                  onTap: () => _confirmResetData(context, appState),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
