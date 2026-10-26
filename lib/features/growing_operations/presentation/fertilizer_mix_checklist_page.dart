import 'package:flutter/material.dart';

import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';

/// A user-controlled checklist; it deliberately has no timer or inventory action.
class FertilizerMixChecklistPage extends StatefulWidget {
  const FertilizerMixChecklistPage({
    required this.product,
    required this.calculation,
    this.isDevelopmentPreview = false,
    super.key,
  });

  final FertilizerProduct product;
  final FertilizerMixCalculation calculation;
  final bool isDevelopmentPreview;

  @override
  State<FertilizerMixChecklistPage> createState() =>
      _FertilizerMixChecklistPageState();
}

class _FertilizerMixChecklistPageState
    extends State<FertilizerMixChecklistPage> {
  final Set<int> _completedSteps = {};

  @override
  Widget build(BuildContext context) {
    final steps = [
      'Read the ${widget.product.displayName} product label and confirm the rate.',
      'Measure ${widget.calculation.fertilizerGrams.toStringAsFixed(2)} g of product.',
      'Prepare ${widget.calculation.waterLitres.toStringAsFixed(2)} L across '
          '${widget.calculation.totalBatches} ${widget.calculation.totalBatches == 1 ? 'batch' : 'batches'}.',
      'Mix and apply according to the product label and your established schedule.',
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      appBar: AppBar(
        title: const Text('Mixing checklist'),
        backgroundColor: const Color(0xFFF1F8E9),
        foregroundColor: const Color(0xFF1B5E20),
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (widget.isDevelopmentPreview)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text('DEVELOPMENT PREVIEW · no inventory changes'),
                  ),
                Text(
                  'Use the product label for handling and application guidance. '
                  'This checklist does not run a timer.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 18),
                for (var index = 0; index < steps.length; index++)
                  CheckboxListTile(
                    key: Key('checklist-step-$index'),
                    value: _completedSteps.contains(index),
                    activeColor: const Color(0xFF2E7D32),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(steps[index]),
                    onChanged: (checked) => setState(() {
                      if (checked ?? false) {
                        _completedSteps.add(index);
                      } else {
                        _completedSteps.remove(index);
                      }
                    }),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
