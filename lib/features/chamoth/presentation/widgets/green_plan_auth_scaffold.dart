import 'package:flutter/material.dart';

/// Shared responsive canvas for the GreenPlan entry flow.
class GreenPlanAuthScaffold extends StatelessWidget {
  const GreenPlanAuthScaffold({
    required this.child,
    super.key,
    this.showBottomArtwork = false,
    this.stretchToViewport = false,
  });

  final Widget child;
  final bool showBottomArtwork;
  final bool stretchToViewport;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8F2),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFF7FCF8), Color(0xFFEAF7EF)],
                    ),
                  ),
                ),
              ),
              if (showBottomArtwork)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: constraints.maxHeight * .38,
                  child: IgnorePointer(
                    child: ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black],
                        stops: [.04, 1],
                      ).createShader(bounds),
                      child: Image.asset(
                        'assets/auth/onboarding_greenhouse.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                    child: stretchToViewport
                        ? ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight > 52
                                  ? constraints.maxHeight - 52
                                  : 0,
                            ),
                            child: IntrinsicHeight(child: child),
                          )
                        : child,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
