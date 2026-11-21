import 'package:flutter/material.dart';
import 'package:smart_gebere/core/widgets/green_plan_profile_menu.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class UnifiedDesignerDashboard extends StatelessWidget {
  const UnifiedDesignerDashboard({
    required this.onNewPlan,
    required this.onMyPlans,
    required this.onTemplates,
    required this.onMeasurement,
    this.onBack,
    this.onProfile,
    this.onGreenhouses,
    this.onOpenSettings,
    this.onLogout,
    this.onNotifications,
    this.notificationListenable,
    this.unreadCount,
    super.key,
  });

  final VoidCallback? onBack, onProfile, onNotifications;
  final VoidCallback? onGreenhouses, onOpenSettings, onLogout;
  final Listenable? notificationListenable;
  final int Function()? unreadCount;
  final VoidCallback onNewPlan;
  final VoidCallback onMyPlans;
  final VoidCallback onTemplates;
  final VoidCallback onMeasurement;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFEAF7EF),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 28),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 25),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF003D19), Color(0xFF087A2D)],
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(30)),
                ),
                child: _header(context),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: GridView.count(
                  crossAxisCount:
                      MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio:
                      MediaQuery.sizeOf(context).width < 400 ? .6 : .8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _ActionCard(
                      Icons.add,
                      AppLocalizations.of(context)
                          .message('uiNewGreenhousePlan'),
                      AppLocalizations.of(context)
                          .message('uiCreateACustomPlanStepByStep'),
                      onNewPlan,
                    ),
                    _ActionCard(
                      Icons.folder_open_outlined,
                      AppLocalizations.of(context).message('uiMyPlans'),
                      AppLocalizations.of(context)
                          .message('uiViewEditAndManageYourSavedPlans'),
                      onMyPlans,
                    ),
                    _ActionCard(
                      Icons.layers_outlined,
                      AppLocalizations.of(context).message('uiTemplates'),
                      AppLocalizations.of(context)
                          .message('uiStartWithAReadyMadeCropLayout'),
                      onTemplates,
                    ),
                    _ActionCard(
                      Icons.straighten,
                      AppLocalizations.of(context)
                          .message('uiPlanFromMeasurement'),
                      AppLocalizations.of(context)
                          .message('uiGenerateAnEditablePlanFromYourLand'),
                      onMeasurement,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  Widget _header(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Column builder(BuildContext context, Widget? child) {
      final unread = unreadCount?.call() ?? 0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('designer-back-button'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
                constraints:
                    const BoxConstraints.tightFor(width: 44, height: 44),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              const Icon(
                Icons.eco_rounded,
                color: Color(0xFF9AFB00),
                size: 30,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    AppLocalizations.of(context).message('appName'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              IconButton(
                key: const Key('designer-notifications-button'),
                tooltip: l10n.text('notifications'),
                onPressed: onNotifications,
                constraints:
                    const BoxConstraints.tightFor(width: 44, height: 44),
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: unread > 99 ? const Text('99+') : Text('$unread'),
                  child: const Icon(
                    Icons.notifications_none,
                    color: Colors.white,
                  ),
                ),
              ),
              GreenPlanProfileMenu(
                key: const Key('designer-profile-button'),
                onProfile: onProfile ?? () {},
                onGreenhouses: onGreenhouses,
                onOpenSettings: onOpenSettings,
                onLogout: onLogout,
                child: const CircleAvatar(
                  radius: 16,
                  child: Icon(Icons.person, size: 19),
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Text(
            AppLocalizations.of(context).message('uiGreenhouseDesigner'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)
                .message('uiPlanDesignAndGetAReadyToUseGreenhouse'),
            style: const TextStyle(color: Color(0xFFD9F4DF), height: 1.35),
          ),
          const Align(
            alignment: Alignment.centerRight,
            child: Icon(
              Icons.agriculture_rounded,
              color: Color(0xAA9AFB00),
              size: 76,
            ),
          ),
        ],
      );
    }

    final listener = notificationListenable;
    return listener == null
        ? builder(context, null)
        : AnimatedBuilder(animation: listener, builder: builder);
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard(this.icon, this.title, this.message, this.onTap);
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        elevation: 2,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE1F7E4),
                  foregroundColor: const Color(0xFF00941F),
                  child: Icon(icon),
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(fontSize: 12, color: Color(0xFF526658)),
                ),
                const SizedBox(height: 8),
                const Icon(
                  Icons.arrow_circle_right_outlined,
                  color: Color(0xFF00941F),
                ),
              ],
            ),
          ),
        ),
      );
}
