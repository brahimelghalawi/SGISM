import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// Widget générique qui gère proprement les états
/// chargement / erreur / vide / données pour un [Future].
class AsyncView<T> extends StatelessWidget {
  final Future<T>? future;
  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data)? isEmpty;
  final Widget? emptyView;
  final VoidCallback? onRetry;
  final String? loadingMessage;

  const AsyncView({
    super.key,
    required this.future,
    required this.builder,
    this.isEmpty,
    this.emptyView,
    this.onRetry,
    this.loadingMessage,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return LoadingView(message: loadingMessage);
        }
        if (snapshot.hasError) {
          return ErrorView(error: snapshot.error!, onRetry: onRetry);
        }
        if (!snapshot.hasData) {
          return ErrorView(
            error: AppLocalizations.of(context).noDataReceived,
            onRetry: onRetry,
          );
        }
        final data = snapshot.data as T;
        if (isEmpty != null && isEmpty!(data) && emptyView != null) {
          return emptyView!;
        }
        return builder(context, data);
      },
    );
  }
}
