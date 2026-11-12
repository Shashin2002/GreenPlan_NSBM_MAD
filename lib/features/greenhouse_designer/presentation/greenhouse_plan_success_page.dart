import 'package:flutter/material.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class GreenhousePlanSuccessPage extends StatelessWidget {
  const GreenhousePlanSuccessPage({
    required this.plan,
    required this.onDetails,
    required this.onAnother,
    super.key,
  });
  final GreenhousePlan plan;
  final VoidCallback onDetails;
  final VoidCallback onAnother;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(AppLocalizations.of(context).inlineText('New greenhouse plan · 4 of 4'))),
        body: Center(
            child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const CircleAvatar(
                      radius: 54,
                      backgroundColor: Color(0xFF00941F),
                      child: Icon(Icons.check, size: 70, color: Colors.white)),
                  const SizedBox(height: 20),
                  Text(AppLocalizations.of(context).inlineText('Greenhouse Plan Created!'),
                      style:
                          TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(AppLocalizations.of(context).inlineText('Your greenhouse plan has been successfully created and saved.'),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 18),
                  Card(
                      child: ListTile(
                          title: Text(plan.name),
                          subtitle: Text(AppLocalizations.of(context).inlineText('${plan.layout.plantCount} positions · ${plan.areaSquareMeters.toStringAsFixed(1)} m² · Rs. ${plan.budgetLkr.toStringAsFixed(0)}')))),
                  const SizedBox(height: 18),
                  FilledButton(
                      onPressed: onDetails,
                      child: Text(AppLocalizations.of(context).inlineText('View Plan Details'))),
                  TextButton(
                      onPressed: onAnother,
                      child: Text(AppLocalizations.of(context).inlineText('Create Another Plan'))),
                ]))),
      );
}
