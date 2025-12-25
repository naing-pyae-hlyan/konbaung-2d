class ProfileRequest {
  final String? currentPassaword;
  final String? newPassword;
  final String? name;
  final String? photo;
  final String? language;

  ProfileRequest({
    this.currentPassaword,
    this.newPassword,
    this.name,
    this.photo,
    this.language,
  });

  Map<String, dynamic> toJson() => {
    if (currentPassaword?.isNotEmpty == true)
      "current_password": currentPassaword,
    if (newPassword?.isNotEmpty == true) "new_password": currentPassaword,
    if (name?.isNotEmpty == true) "name": currentPassaword,
    if (photo?.isNotEmpty == true) "photo": currentPassaword,
    if (language?.isNotEmpty == true) "language": currentPassaword,
    "status": "update",
  };

  ProfileRequest copyWith({
    String? currentPassaword,
    String? newPassword,
    String? name,
    String? photo,
    String? language,
  }) => ProfileRequest(
    currentPassaword: currentPassaword ?? this.currentPassaword,
    newPassword: newPassword ?? this.newPassword,
    name: name ?? this.name,
    photo: photo ?? this.photo,
    language: language ?? this.language,
  );
}
