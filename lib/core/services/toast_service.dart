import '../widgets/toast.dart';

/// Injectable wrapper around [AppToast], so ViewModels depend on
/// `toastServiceProvider` (mockable in tests) instead of a static UI class.
class ToastService {
  void showSuccess(String message) => AppToast.success(message);
  void showError(String message) => AppToast.error(message);
  void showWarning(String message) => AppToast.warning(message);
  void showInfo(String message) => AppToast.info(message);
}
