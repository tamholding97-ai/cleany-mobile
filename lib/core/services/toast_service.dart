import '../theme/app_icons.dart';
import '../widgets/toast.dart';

/// Injectable wrapper around [AppToast], so ViewModels depend on
/// `toastServiceProvider` (mockable in tests) instead of a static UI class.
class ToastService {
  void showSuccess(String message) => AppToast.show(message);
  void showError(String message) =>
      AppToast.show(message, icon: AppIcon.warning);
  void showWarning(String message) =>
      AppToast.show(message, icon: AppIcon.alert);
  void showInfo(String message) => AppToast.show(message, icon: AppIcon.info);
}
