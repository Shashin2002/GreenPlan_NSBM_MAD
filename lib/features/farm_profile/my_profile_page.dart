// ignore_for_file: require_trailing_commas, use_if_null_to_convert_nulls_to_bools

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/my_greenhouses_page.dart';
import 'package:smart_gebere/features/personal_profile/edit_personal_profile_page.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/features/personal_profile/profile_photo.dart';
import 'package:smart_gebere/features/phone/country_phone.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/settings_page.dart';

/// The account-focused replacement for the legacy agricultural profile form.
/// It reads account data from `user_data/{uid}` and plan data exclusively from
/// the canonical greenhouse repository.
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
  late FirebaseAuth _auth;
  late PersonalProfileGateway _profiles;
  late GreenhousePlanRepository _plans;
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

  Future<void> _openGreenhouses() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => MyGreenhousesPage.forOwner(uid)),
    );
    if (mounted) setState(_reloadPlans);
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).confirmLogoutTitle),
        content: Text(AppLocalizations.of(context).confirmLogoutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).logout),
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
            child: Text(AppLocalizations.of(context).text('profileSignedOut'))),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF2FAF4),
      body: SafeArea(
        child: StreamBuilder<PersonalProfile?>(
          stream: _profiles.watchCurrent(),
          builder: (context, profileSnapshot) {
            final profile = profileSnapshot.data;
            final displayName = profile?.displayName ??
                user.displayName ??
                user.email ??
                AppLocalizations.of(context).message('deepGreenplanuser3b9fd8');
            return RefreshIndicator(
              onRefresh: () async => setState(_reloadPlans),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  _Header(
                    user: user,
                    profile: profile,
                    displayName: displayName,
                    onEdit: () => Navigator.push<void>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EditPersonalProfilePage(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _section(
                      AppLocalizations.of(context)
                          .text('profileAccountDetails'),
                      [
                        _detail(
                            Icons.person_outline,
                            AppLocalizations.of(context).message('fullName'),
                            displayName),
                        _detail(
                            Icons.email_outlined,
                            AppLocalizations.of(context)
                                .message('emailAddress'),
                            user.email ??
                                AppLocalizations.of(context)
                                    .message('uiUnavailable')),
                        if (profile?.phone?.isNotEmpty == true)
                          _detail(
                              Icons.phone_outlined,
                              AppLocalizations.of(context)
                                  .message('uiPhoneNumber'),
                              profile!.phone!),
                        if (profile?.country?.isNotEmpty == true)
                          _detail(
                              Icons.public_outlined,
                              AppLocalizations.of(context)
                                  .message('uiPreferredLanguageCountry'),
                              _countryDisplayName(profile!.country!)),
                        if (profile?.province?.isNotEmpty == true)
                          _detail(
                              Icons.map_outlined,
                              AppLocalizations.of(context)
                                  .message('profileProvince'),
                              profile!.province!),
                        if (profile?.district?.isNotEmpty == true)
                          _detail(
                              Icons.location_city_outlined,
                              AppLocalizations.of(context)
                                  .message('profileDistrict'),
                              profile!.district!),
                        if (profile?.city?.isNotEmpty == true)
                          _detail(
                              Icons.location_on_outlined,
                              AppLocalizations.of(context)
                                  .message('profileCity'),
                              profile!.city!),
                        if (profile?.address?.isNotEmpty == true)
                          _detail(
                              Icons.home_outlined,
                              AppLocalizations.of(context)
                                  .message('profileAddress'),
                              profile!.address!),
                        if (user.metadata.creationTime != null)
                          _detail(
                              Icons.calendar_today_outlined,
                              AppLocalizations.of(context)
                                  .message('uiAccountCreated'),
                              _date(user.metadata.creationTime!)),
                      ]),
                  const SizedBox(height: 20),
                  FutureBuilder<List<GreenhousePlan>>(
                    future: _planFuture,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return _errorCard(() => setState(_reloadPlans));
                      }
                      if (!snapshot.hasData) {
                        return const Center(
                            child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator(),
                        ));
                      }
                      return _greenhouseSection(snapshot.data!);
                    },
                  ),
                  const SizedBox(height: 20),
                  _section(
                      AppLocalizations.of(context).text('profileActions'), [
                    _action(
                        Icons.edit_outlined,
                        AppLocalizations.of(context).message('editProfile'),
                        () => Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const EditPersonalProfilePage()))),
                    _action(
                        Icons.warehouse_outlined,
                        AppLocalizations.of(context).message('myGreenhouses'),
                        _openGreenhouses),
                    _action(
                        Icons.settings_outlined,
                        AppLocalizations.of(context).message('settings'),
                        () => Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SettingsPage()))),
                    _action(
                        Icons.lock_outline,
                        AppLocalizations.of(context).message('changePassword'),
                        () => Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SettingsPage()))),
                    _action(
                        Icons.logout,
                        AppLocalizations.of(context).message('signOut'),
                        _signOut,
                        destructive: true),
                  ]),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _greenhouseSection(List<GreenhousePlan> plans) {
    final drafts = plans
        .where((plan) => plan.lifecycle == GreenhousePlanLifecycle.draft)
        .length;
    final completed = plans.length - drafts;
    final positions =
        plans.fold<int>(0, (sum, plan) => sum + plan.layout.plantCount);
    return _section(AppLocalizations.of(context).message('myGreenhouses'), [
      Wrap(spacing: 10, runSpacing: 10, children: [
        _metric(
            AppLocalizations.of(context).message('uiTotal'), '${plans.length}'),
        _metric(AppLocalizations.of(context).message('uiDrafts'), '$drafts'),
        _metric(
            AppLocalizations.of(context).message('completed'), '$completed'),
        _metric(AppLocalizations.of(context).message('uiPlantPositions'),
            '$positions'),
      ]),
      const SizedBox(height: 14),
      if (plans.isEmpty)
        Text(AppLocalizations.of(context)
            .message('uiNoSavedGreenhousePlansYetCreateAPlanTo'))
      else
        ...plans.take(3).map((plan) => Card(
              child: ListTile(
                leading:
                    const CircleAvatar(child: Icon(Icons.warehouse_outlined)),
                title: Text(plan.name),
                subtitle: Text(AppLocalizations.of(context).inlineText(
                    '${plan.lengthMeters} × ${plan.widthMeters} m • ${plan.activeCrop?.name ?? AppLocalizations.of(context).message('uiNoCropSelected')}')),
                trailing: Text(
                    plan.lifecycle == GreenhousePlanLifecycle.completed
                        ? AppLocalizations.of(context).message('completed')
                        : AppLocalizations.of(context).message('uiDraft')),
                onTap: _openGreenhouses,
              ),
            )),
      TextButton.icon(
          onPressed: _openGreenhouses,
          icon: const Icon(Icons.arrow_forward),
          label: Text(
              AppLocalizations.of(context).message('uiViewMyGreenhouses'))),
    ]);
  }

  Widget _section(String title, List<Widget> children) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x120B3D24),
                  blurRadius: 14,
                  offset: Offset(0, 5))
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF17452D))),
          const SizedBox(height: 12),
          ...children
        ]),
      );
  String _countryDisplayName(String stored) {
    final country = CountryPhone.resolveStoredCountry(stored);
    return country == null
        ? stored
        : AppLocalizations.of(context)
            .countryName(country.countryCode, country.name);
  }

  Widget _detail(IconData icon, String label, String value) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: const Color(0xFF198754)),
      title: Text(label),
      subtitle: Text(value));
  Widget _metric(String label, String value) => SizedBox(
      width: 130,
      child: DecoratedBox(
          decoration: BoxDecoration(
              color: const Color(0xFFE9F7EC),
              borderRadius: BorderRadius.circular(14)),
          child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Color(0xFF126B36))),
                    Text(label)
                  ]))));
  Widget _action(IconData icon, String label, VoidCallback onTap,
          {bool destructive = false}) =>
      ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon,
              color: destructive ? Colors.red : const Color(0xFF198754)),
          title: Text(label,
              style: TextStyle(color: destructive ? Colors.red : null)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap);
  Widget _errorCard(VoidCallback retry) =>
      _section(AppLocalizations.of(context).message('myGreenhouses'), [
        Text(AppLocalizations.of(context)
            .message('uiCouldNotLoadGreenhousePlans')),
        TextButton(
            onPressed: retry,
            child: Text(AppLocalizations.of(context).message('retry')))
      ]);
  String _date(DateTime value) => '${value.day}/${value.month}/${value.year}';
}

class _Header extends StatelessWidget {
  const _Header(
      {required this.user,
      required this.profile,
      required this.displayName,
      required this.onEdit});
  final User user;
  final PersonalProfile? profile;
  final String displayName;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF063C22), Color(0xFF198754)]),
            borderRadius: BorderRadius.circular(24)),
        child: Row(children: [
          ProfilePhotoAvatar(
              photoPath: profile?.photoPath,
              photoUrl: profile?.profileImage?.secureUrl,
              initials: displayName,
              radius: 34),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(AppLocalizations.of(context).message('myProfile'),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: Colors.white70)),
                Text(displayName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                Text(user.email ?? '',
                    style: const TextStyle(color: Colors.white70)),
                Text(
                    user.emailVerified
                        ? AppLocalizations.of(context)
                            .message('uiEmailVerified')
                        : AppLocalizations.of(context)
                            .message('uiEmailNotVerified'),
                    style: const TextStyle(color: Colors.white70))
              ])),
          IconButton(
              onPressed: onEdit,
              color: Colors.white,
              tooltip: AppLocalizations.of(context).message('editProfile'),
              icon: const Icon(Icons.edit_outlined)),
        ]),
      );
}
