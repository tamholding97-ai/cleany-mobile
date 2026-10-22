/// Request payload for [POST auth/create-account] (multipart form-data).
class CreateAccountParams {
  const CreateAccountParams({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    this.profilePhotoPath,
  });

  final String name;
  final String email;
  final String password;
  final String phone;
  /// When null or empty, `profile_photo` is omitted from the request.
  final String? profilePhotoPath;
}
