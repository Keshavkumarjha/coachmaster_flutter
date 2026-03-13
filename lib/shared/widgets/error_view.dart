// lib/shared/widgets/error_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_theme.dart';

/// Drop-in error state widget — detects network vs server errors
class ErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;
  final bool compact;

  const ErrorView(this.error, {super.key, this.onRetry, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final isNetwork = error is AppNetworkException &&
        (error as AppNetworkException).isNoConnection;
    final isTimeout = error is AppNetworkException &&
        (error as AppNetworkException).isTimeout;

    final icon = isNetwork
        ? Icons.wifi_off_rounded
        : isTimeout
            ? Icons.timer_off_outlined
            : Icons.error_outline_rounded;
    final color = isNetwork ? AppColors.warning : AppColors.danger;
    final title = isNetwork
        ? 'No Internet Connection'
        : isTimeout
            ? 'Connection Timed Out'
            : 'Something Went Wrong';
    final msg = error is AppNetworkException
        ? (error as AppNetworkException).message
        : error.toString().replaceAll('Exception: ', '');

    if (compact) {
      return Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(msg,
              style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500))),
          if (onRetry != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: color,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Retry',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ],
        ]),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: color),
          ),
          const SizedBox(height: 20),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Text(msg,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
          if (isNetwork) ...[
            const SizedBox(height: 8),
            const Text('Check your Wi-Fi or mobile data and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, color: AppColors.textHint, height: 1.4)),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ]),
      ),
    );
  }
}

/// Wraps an AsyncValue and renders loading / error / data correctly.
/// AsyncValue<T> is from package:flutter_riverpod
class AsyncStateView<T> extends StatelessWidget {
  final AsyncValue<T> state;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final Widget? loadingWidget;
  final bool compactError;

  const AsyncStateView({
    super.key,
    required this.state,
    required this.builder,
    this.onRetry,
    this.loadingWidget,
    this.compactError = false,
  });

  @override
  Widget build(BuildContext context) => state.when(
        loading: () =>
            loadingWidget ?? const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            ErrorView(e, onRetry: onRetry, compact: compactError),
        data: builder,
      );
}
