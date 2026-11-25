import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../services/private_cache_session.dart';

/// Recreates private form/state on every owner change, including A -> B -> A.
class PrivateCacheBoundary extends StatelessWidget {
  const PrivateCacheBoundary({
    required this.session,
    required this.builder,
    super.key,
  });

  final PrivateCacheSession session;
  final Widget Function(BuildContext, PrivateCacheLease) builder;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: session,
        builder: (context, _) {
          final lease = session.capture();
          if (lease == null) {
            return Scaffold(
              body: Center(
                child:
                    Text(AppLocalizations.of(context).text('pleaseLoginFirst')),
              ),
            );
          }
          return KeyedSubtree(
            key: ValueKey((session, lease.uid, lease.generation)),
            child: builder(context, lease),
          );
        },
      );
}

/// A sheet/dialog lives on a separate route from its disposed owner screen.
/// Hide its private contents immediately and remove only its own route.
class PrivateCacheOverlay extends StatelessWidget {
  const PrivateCacheOverlay({
    required this.lease,
    required this.child,
    super.key,
  });

  final PrivateCacheLease lease;
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: lease.session,
        builder: (context, _) {
          if (lease.isCurrent) return child;
          final route = ModalRoute.of(context);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (route is PopupRoute<dynamic> && route.isActive) {
              route.navigator?.removeRoute(route);
            }
          });
          return const SizedBox.shrink();
        },
      );
}
