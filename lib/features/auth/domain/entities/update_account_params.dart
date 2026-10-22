/// Request for [POST auth/update-account] (multipart form-data).
class UpdateAccountParams {
  const UpdateAccountParams({
    required this.name,
    required this.email,
    required this.phone,
    this.password,
    this.profilePhotoPath,
  });

  final String name;
  final String email;
  final String phone;
  /// When null or empty, password field is omitted (keep current password).
  final String? password;
  /// Local file path for `profile_photo` (omit when unchanged).
  final String? profilePhotoPath;
}
