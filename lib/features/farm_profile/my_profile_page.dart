import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_designer_module.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/my_greenhouses_page.dart';
import 'package:smart_gebere/features/personal_profile/edit_personal_profile_page.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/features/personal_profile/profile_photo.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/settings_page.dart';

/// The account dashboard replacing the former agricultural questionnaire.
class MyProfilePage extends StatefulWidget {
  const MyProfilePage({
    this.auth,
    this.profileRepository,
    this.planRepository,
    super.key,
  });

  final FirebaseAuth? auth;
  final PersonalProfileGateway? profileRepository;
  final GreenhousePlanRepository? planRepository;

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  late final FirebaseAuth _auth;
  late final PersonalProfileGateway _profiles;
  late final GreenhousePlanRepository _plans;
  Future<List<GreenhousePlan>>? _planFuture;

  @override
  void initState() {
    super.initState();
    _auth = widget.auth ?? FirebaseAuth.instance;
    _profiles = widget.profileRepository ?? PersonalProfileRepository();
    _plans = widget.planRepository ?? GreenhousePlanRepository();
    _reloadPlans();
  }

  void _reloadPlans() {
    final uid = _auth.currentUser?.uid;
    _planFuture = uid == null
        ? Future.value(const [])
        : _plans.loadPlans(uid).then((result) => result.plans);
  }

  Future<void> _openEditProfile() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const EditPersonalProfilePage()),
    );
    if (saved == true && mounted) setState(() {});
  }

  Future<void> _openGreenhouses() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => MyGreenhousesPage.forOwner(uid)),
    );
    if (mounted) setState(_reloadPlans);
  }

  Future<void> _openDesigner({GreenhousePlan? plan}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => GreenhouseDesignerModule(
          ownerUid: uid,
          repository: _plans,
          initialPlanId: plan?.id,
          openCreateFlow: plan == null,
        ),
      ),
    );
    if (mounted) setState(_reloadPlans);
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmLogoutTitle),
        content: Text(l10n.confirmLogoutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
    if (confirmed == true) await _auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    if (user == null) {
      return Scaffold(
        body: Center(
          child: Text(AppLocalizations.of(context).text('profileSignedOut')),
        ),
      );
    }
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: Text(AppLocalizations.of(context).myProfile)),
      body: StreamBuilder<PersonalProfile?>(
        stream: _profiles.watchCurrent(),
        builder: (context, profileSnapshot) {
          final profile = profileSnapshot.data;
          final name = _displayName(user, profile);
          final phone = profile?.phone?.trim().isNotEmpty == true
              ? profile!.phone!
              : user.phoneNumber;
          return RefreshIndicator(
            onRefresh: () async => setState(_reloadPlans),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                _ProfileHeader(
                  user: user,
                  profile: profile,
                  displayName: name,
                  phone: phone,
                  onEdit: _openEditProfile,
                ),
                const SizedBox(height: 20),
                FutureBuilder<List<GreenhousePlan>>(
                  future: _planFuture,
                  builder: (context, plansSnapshot) {
                    if (plansSnapshot.hasError) {
                      return _LoadError(
                        onRetry: () => setState(_reloadPlans),
                      );
                    }
                    if (!plansSnapshot.hasData) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return _GreenhouseOverview(
                      plans: plansSnapshot.data!,
                      onOpenPlan: (plan) => _openDesigner(plan: plan),
                      onViewAll: _openGreenhouses,
                      onDesignNew: () => _openDesigner(),
                    );
                  },
                ),
                const SizedBox(height: 20),
                _SectionCard(
                  title: AppLocalizations.of(context).text('profileActions'),
                  child: Column(children: [
                    _ActionTile(
                      icon: Icons.settings_outlined,
                      label: AppLocalizations.of(context).settings,
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(builder: (_) => const SettingsPage()),
                      ),
                    ),
                    const Divider(height: 1),
                    _ActionTile(
                      icon: Icons.logout,
                      label: AppLocalizations.of(context).logout,
                      destructive: true,
                      onTap: _signOut,
                    ),
                  ]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _displayName(User user, PersonalProfile? profile) {
    final profileName = profile?.displayName.trim() ?? '';
    if (profileName.isNotEmpty) return profileName;
    final authName = user.displayName?.trim() ?? '';
    return authName.isNotEmpty ? authName : (user.email ?? 'GreenPlan user');
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.user,
    required this.profile,
    required this.displayName,
    required this.phone,
    required this.onEdit,
  });
  final User user;
  final PersonalProfile? profile;
  final String displayName;
  final String? phone;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(children: [
          ProfilePhotoAvatar(
            photoPath: profile?.photoPath,
            photoUrl: profile?.profileImage?.secureUrl,
            initials: displayName,
            radius: 34,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(displayName,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 3),
                Text(user.email ?? '', overflow: TextOverflow.ellipsis),
                if (phone?.isNotEmpty == true) ...[
                  const SizedBox(height: 3),
                  Text(phone!, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: AppLocalizations.of(context).inlineText('Edit Profile'),
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
        ]),
      );
}

class _GreenhouseOverview extends StatelessWidget {
  const _GreenhouseOverview({
    required this.plans,
    required this.onOpenPlan,
    required this.onViewAll,
    required this.onDesignNew,
  });
  final List<GreenhousePlan> plans;
  final ValueChanged<GreenhousePlan> onOpenPlan;
  final VoidCallback onViewAll;
  final VoidCallback onDesignNew;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final area =
        plans.fold<double>(0, (sum, plan) => sum + plan.areaSquareMeters);
    final activeCrops = plans.where((plan) => plan.activeCrop != null).length;
    return _SectionCard(
      title: l10n.myGreenhouses,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LayoutBuilder(builder: (context, constraints) {
          final width = (constraints.maxWidth - 16) / 3;
          return Row(children: [
            _Metric(
                width: width,
                value: '${plans.length}',
                label: 'Total Greenhouses'),
            const SizedBox(width: 8),
            _Metric(
                width: width,
                value: '${area.toStringAsFixed(1)} m²',
                label: 'Total Area'),
            const SizedBox(width: 8),
            _Metric(width: width, value: '$activeCrops', label: 'Active Crops'),
          ]);
        }),
        const SizedBox(height: 18),
        if (plans.isEmpty)
          _EmptyGreenhouses()
        else ...[
          ...plans.take(3).map((plan) => _GreenhousePreview(
                plan: plan,
                onTap: () => onOpenPlan(plan),
              )),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onViewAll,
              icon: const Icon(Icons.arrow_forward),
              label: Text(l10n.inlineText('View All')),
            ),
          ),
        ],
        const SizedBox(height: 4),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onDesignNew,
            icon: const Icon(Icons.add_business_outlined),
            label: Text(l10n.inlineText('Design New Greenhouse')),
          ),
        ),
      ]),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(
      {required this.width, required this.value, required this.label});
  final double width;
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondaryContainer,
            borderRadius: BorderRadius.circular(14),
          ),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall),
          ]),
        ),
      );
}

class _GreenhousePreview extends StatelessWidget {
  const _GreenhousePreview({required this.plan, required this.onTap});
  final GreenhousePlan plan;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.only(bottom: 10),
        child: ListTile(
          onTap: onTap,
          leading: const CircleAvatar(child: Icon(Icons.warehouse_outlined)),
          title: Text(plan.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${plan.activeCrop?.name ?? AppLocalizations.of(context).noActiveCrop} · ${plan.areaSquareMeters.toStringAsFixed(1)} m²',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Chip(
            label: Text(
              plan.lifecycle == GreenhousePlanLifecycle.completed
                  ? 'Completed'
                  : 'Draft',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ),
      );
}

class _EmptyGreenhouses extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(children: [
          Icon(Icons.warehouse_outlined,
              size: 44, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 8),
          Text(AppLocalizations.of(context).noGreenhousesYet),
          const SizedBox(height: 4),
          Text(AppLocalizations.of(context).createFirstGreenhouseDescription,
              textAlign: TextAlign.center),
        ]),
      );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => _SectionCard(
        title: AppLocalizations.of(context).myGreenhouses,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(AppLocalizations.of(context).greenhouseLoadFailed),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ]),
      );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ]),
        ),
      );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile(
      {required this.icon,
      required this.label,
      required this.onTap,
      this.destructive = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
  @override
  Widget build(BuildContext context) {
    final color = destructive ? Theme.of(context).colorScheme.error : null;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: color)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
