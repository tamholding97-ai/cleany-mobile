import 'dart:async';

import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/riverpod/async_action_mixin.dart';
import 'package:cleany/core/services/screen_loader_service.dart';
import 'package:cleany/core/services/toast_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/sample_config.dart';

class _MockToastService extends Mock implements ToastService {}

class _MockScreenLoaderService extends Mock implements ScreenLoaderService {}

class _TestNotifier extends AsyncNotifier<int> with AsyncActionMixin<int> {
  @override
  FutureOr<int> build() => 0;
}

final _testProvider = AsyncNotifierProvider<_TestNotifier, int>(
  _TestNotifier.new,
);

void main() {
  late _MockToastService toastService;
  late _MockScreenLoaderService screenLoaderService;
  late ProviderContainer container;

  setUp(() {
    toastService = _MockToastService();
    screenLoaderService = _MockScreenLoaderService();
    container = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        toastServiceProvider.overrideWithValue(toastService),
        screenLoaderServiceProvider.overrideWithValue(screenLoaderService),
      ],
      retry: (retryCount, error) => null,
    );
    addTearDown(container.dispose);
  });

  test('on success, sets AsyncData and does not toast by default', () async {
    await container.read(_testProvider.future); // settle build()
    await container
        .read(_testProvider.notifier)
        .runAction(() async => const ApiResult.success(42));

    expect(container.read(_testProvider).value, 42);
    verifyNever(() => toastService.showSuccess(any()));
  });

  test(
    'on error, sets AsyncError and shows an error toast by default',
    () async {
      await container.read(_testProvider.future);
      await container
          .read(_testProvider.notifier)
          .runAction(
            () async => const ApiResult.error(ServerException('down')),
          );

      expect(container.read(_testProvider).hasError, isTrue);
      verify(() => toastService.showError('down')).called(1);
    },
  );

  test('showErrorToast: false suppresses the error toast', () async {
    await container.read(_testProvider.future);
    await container
        .read(_testProvider.notifier)
        .runAction(
          () async => const ApiResult.error(ServerException('down')),
          showErrorToast: false,
        );

    verifyNever(() => toastService.showError(any()));
  });

  test(
    'showSuccessToast: true shows a success toast with the given message',
    () async {
      await container.read(_testProvider.future);
      await container
          .read(_testProvider.notifier)
          .runAction(
            () async => const ApiResult.success(1),
            showSuccessToast: true,
            successMessage: 'Saved!',
          );

      verify(() => toastService.showSuccess('Saved!')).called(1);
    },
  );

  test('onSuccess/onFailure callbacks fire with the right value', () async {
    await container.read(_testProvider.future);
    int? captured;
    await container
        .read(_testProvider.notifier)
        .runAction(
          () async => const ApiResult.success(7),
          onSuccess: (data) => captured = data,
        );
    expect(captured, 7);

    AppException? capturedError;
    await container
        .read(_testProvider.notifier)
        .runAction(
          () async => const ApiResult.error(NotFoundException()),
          onFailure: (e) => capturedError = e,
        );
    expect(capturedError, isA<NotFoundException>());
  });

  test(
    'showScreenLoader shows then hides the overlay around the call',
    () async {
      when(() => screenLoaderService.show()).thenReturn(null);
      when(() => screenLoaderService.hide()).thenReturn(null);

      await container.read(_testProvider.future);
      await container
          .read(_testProvider.notifier)
          .runAction(
            () async => const ApiResult.success(1),
            showScreenLoader: true,
          );

      verify(() => screenLoaderService.show()).called(1);
      verify(() => screenLoaderService.hide()).called(1);
    },
  );

  test('the screen loader is hidden even if the action throws', () async {
    when(() => screenLoaderService.show()).thenReturn(null);
    when(() => screenLoaderService.hide()).thenReturn(null);

    await container.read(_testProvider.future);
    await expectLater(
      container
          .read(_testProvider.notifier)
          .runAction(
            () async => throw Exception('boom'),
            showScreenLoader: true,
          ),
      throwsException,
    );

    verify(() => screenLoaderService.hide()).called(1);
  });
}
