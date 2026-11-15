import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/fertilizer_inventory.dart';
import 'fertilizer_ui_components.dart';

Future<String?> showInventoryBarcodeScanner(BuildContext context) =>
    Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const InventoryBarcodeScanner(),
      ),
    );

class InventoryBarcodeScanner extends StatefulWidget {
  const InventoryBarcodeScanner({super.key});
  @override
  State<InventoryBarcodeScanner> createState() =>
      _InventoryBarcodeScannerState();
}

class _InventoryBarcodeScannerState extends State<InventoryBarcodeScanner> {
  final _text = TextEditingController();
  final _form = GlobalKey<FormState>();
  MobileScannerController? _camera;
  bool _cameraVisible = false;
  bool _finished = false;

  bool get _supportsCamera =>
      kIsWeb ||
      [TargetPlatform.android, TargetPlatform.iOS, TargetPlatform.macOS]
          .contains(defaultTargetPlatform);

  void _finish(String raw) {
    if (_finished) return;
    String code;
    try {
      code = normalizeInventoryBarcode(raw);
    } on FormatException {
      return;
    }
    _finished = true;
    Navigator.pop(context, code);
  }

  void _openCamera() {
    _camera ??=
        MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
    setState(() => _cameraVisible = true);
  }

  @override
  void dispose() {
    _text.dispose();
    final camera = _camera;
    if (camera != null) unawaited(camera.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.text('inventoryScanTitle')),
        backgroundColor: FertilizerUiTheme.darkGreen,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(l.text('inventoryScanHelp')),
                const SizedBox(height: 18),
                if (_cameraVisible)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: SizedBox(
                      height: 300,
                      child: MobileScanner(
                        controller: _camera,
                        onDetect: (capture) {
                          for (final barcode in capture.barcodes) {
                            if (barcode.rawValue != null) {
                              _finish(barcode.rawValue!);
                              if (_finished) break;
                            }
                          }
                        },
                        errorBuilder: (context, error) => Container(
                          color: const Color(0xFFEDF4ED),
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              l.text('inventoryCameraError'),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (_supportsCamera && !_cameraVisible)
                  FilledButton.icon(
                    onPressed: _openCamera,
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: Text(l.text('inventoryOpenCamera')),
                  ),
                const SizedBox(height: 20),
                Form(
                  key: _form,
                  child: TextFormField(
                    key: const Key('inventory-barcode-input'),
                    controller: _text,
                    autocorrect: false,
                    enableSuggestions: false,
                    maxLength: 128,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l.text('inventoryBarcodeLabel'),
                      helperText: l.text('inventoryManualHelp'),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      try {
                        normalizeInventoryBarcode(value ?? '');
                        return null;
                      } on FormatException {
                        return l.text('inventoryBarcodeInvalid');
                      }
                    },
                    onFieldSubmitted: (_) {
                      if (_form.currentState!.validate()) _finish(_text.text);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    if (_form.currentState!.validate()) _finish(_text.text);
                  },
                  child: Text(l.text('inventoryUseBarcode')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
