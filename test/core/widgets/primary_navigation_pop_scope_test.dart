import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/widgets/primary_navigation_pop_scope.dart';

void main() {
  testWidgets('Back returns every secondary primary tab to Home',
      (tester) async {
    for (final tab in <String>['Designer', 'AI Bot', 'Calendar', 'Analytics']) {
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      await tester.pumpWidget(_TestApp(initialTab: tab));
      await tester.pump();
      await tester.tap(find.text('Open shell'));
      await tester.pumpAndSettle();

      expect(find.text(tab), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump();

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('selected: Home'), findsOneWidget);
    }
  });

  testWidgets('Back from Home keeps normal Navigator behavior', (tester) async {
    await tester.pumpWidget(const _TestApp());
    await tester.pump();
    await tester.tap(find.text('Open shell'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Open shell'), findsOneWidget);
  });

  testWidgets('Back pops nested pages before returning a secondary tab home',
      (tester) async {
    await tester.pumpWidget(const _TestApp(initialTab: 'Calendar'));
    await tester.pump();
    await tester.tap(find.text('Open shell'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open nested page'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Calendar'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Back dismisses dialogs before returning a secondary tab home',
      (tester) async {
    await tester.pumpWidget(const _TestApp(initialTab: 'AI Bot'));
    await tester.pump();
    await tester.tap(find.text('Open shell'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Dialog'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('AI Bot'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('repeated Back returns home once then pops the shell',
      (tester) async {
    await tester.pumpWidget(const _TestApp(initialTab: 'Designer'));
    await tester.pump();
    await tester.tap(find.text('Open shell'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(find.text('Home'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Open shell'), findsOneWidget);
  });

  testWidgets('a secondary tab can handle Back before the shell returns home',
      (tester) async {
    var handled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: PrimaryNavigationPopScope(
          selectedIndex: 1,
          onReturnToHome: () => fail('should not return Home'),
          onSecondaryTabBack: () {
            handled = true;
            return true;
          },
          child: const Scaffold(body: Text('Designer wizard')),
        ),
      ),
    );

    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(handled, isTrue);
    expect(find.text('Designer wizard'), findsOneWidget);
  });
}

class _TestApp extends StatelessWidget {
  const _TestApp({this.initialTab});

  final String? initialTab;

  @override
  Widget build(BuildContext context) => MaterialApp(
        home: _LaunchPage(initialTab: initialTab),
      );
}

class _LaunchPage extends StatelessWidget {
  const _LaunchPage({this.initialTab});

  final String? initialTab;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => _NavigationShell(initialTab: initialTab),
              ),
            ),
            child: const Text('Open shell'),
          ),
        ),
      );
}

class _NavigationShell extends StatefulWidget {
  const _NavigationShell({this.initialTab});

  final String? initialTab;

  @override
  State<_NavigationShell> createState() => _NavigationShellState();
}

class _NavigationShellState extends State<_NavigationShell> {
  static const _tabs = [
    'Home',
    'Designer',
    'AI Bot',
    'Calendar',
    'Analytics',
  ];
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = _tabs.indexOf(widget.initialTab ?? 'Home');
  }

  @override
  Widget build(BuildContext context) => PrimaryNavigationPopScope(
        selectedIndex: _selectedIndex,
        onReturnToHome: () => setState(() => _selectedIndex = 0),
        child: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_tabs[_selectedIndex]),
                Text('selected: ${_tabs[_selectedIndex]}'),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(
                        body: Center(child: Text('Nested page')),
                      ),
                    ),
                  ),
                  child: const Text('Open nested page'),
                ),
                ElevatedButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(title: Text('Dialog')),
                  ),
                  child: const Text('Open dialog'),
                ),
              ],
            ),
          ),
        ),
      );
}
