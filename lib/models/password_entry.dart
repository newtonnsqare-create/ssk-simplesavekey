class PasswordEntry {
  String id;
  String title;
  String username;
  String password;
  String website;
  String notes;

  PasswordEntry({
    required this.id,
    required this.title,
    required this.username,
    required this.password,
    this.website = '',
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'username': username,
    'password': password,
    'website': website,
    'notes': notes,
  };

  factory PasswordEntry.fromJson(Map<String, dynamic> json) => PasswordEntry(
    id: json['id'],
    title: json['title'],
    username: json['username'],
    password: json['password'],
    website: json['website'] ?? '',
    notes: json['notes'] ?? '',
  );
}