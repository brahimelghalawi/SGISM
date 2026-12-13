import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_shapes.dart';
import '../../l10n/app_localizations.dart';

/// Écran de scan QR / code-barres.
///
/// Renvoie via [Navigator.pop] la valeur lue (`rawValue`) ou la valeur saisie
/// manuellement (secours), ou `null` si l'utilisateur annule.
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    // Évite les lectures répétées du même code (un seul résultat par code).
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  /// Garde-fou : on ne renvoie qu'un seul résultat (évite les pops multiples).
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    String? code;
    for (final b in capture.barcodes) {
      final v = b.rawValue;
      if (v != null && v.isNotEmpty) {
        code = v;
        break;
      }
    }
    if (code == null) return;
    _handled = true;
    Navigator.of(context).pop(code);
  }

  Future<void> _manualEntry() async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.manualEntry),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: l.enterCodeManually,
            hintText: l.codeBarreHint,
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(l.validate),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (code != null && code.isNotEmpty) {
      Navigator.of(context).pop(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(l.scannerTitle),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              final on = state.torchState == TorchState.on;
              return IconButton(
                tooltip: l.toggleTorch,
                onPressed: () => _controller.toggleTorch(),
                icon: Icon(
                  on ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  color: on ? AppColors.warning : Colors.white,
                ),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _ScannerError(
              error: error,
              onManual: _manualEntry,
              onRetry: () => _controller.start(),
            ),
          ),
          // Cadre de visée (viewfinder).
          IgnorePointer(
            child: Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 3),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          // Aide + saisie manuelle de secours.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxl),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.7),
                  ],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l.scannerHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: _manualEntry,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    icon: const Icon(Icons.keyboard_rounded),
                    label: Text(l.manualEntry),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Vue affichée si la caméra ne peut pas démarrer (permission refusée ou erreur).
class _ScannerError extends StatelessWidget {
  final MobileScannerException error;
  final VoidCallback onManual;
  final Future<void> Function() onRetry;

  const _ScannerError({
    required this.error,
    required this.onManual,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final denied =
        error.errorCode == MobileScannerErrorCode.permissionDenied;
    final textTheme = Theme.of(context).textTheme;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                denied
                    ? Icons.no_photography_rounded
                    : Icons.videocam_off_rounded,
                color: Colors.white70,
                size: 44,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                denied ? l.cameraPermissionDenied : l.cameraError,
                textAlign: TextAlign.center,
                style: textTheme.titleSmall?.copyWith(color: Colors.white),
              ),
              if (denied) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l.cameraPermissionDeniedMessage,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.md,
                children: [
                  FilledButton.icon(
                    onPressed: onManual,
                    icon: const Icon(Icons.keyboard_rounded),
                    label: Text(l.manualEntry),
                  ),
                  if (denied)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                      ),
                      onPressed: () => openAppSettings(),
                      icon: const Icon(Icons.settings_rounded),
                      label: Text(l.openSettings),
                    )
                  else
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                      ),
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l.retry),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
