class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String avatarUrl;
  final bool isEnterprise;
  final String? gstNumber;
  final String? companyName;
  final double walletBalance;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    this.isEnterprise = false,
    this.gstNumber,
    this.companyName,
    this.walletBalance = 0.0,
  });

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? avatarUrl,
    bool? isEnterprise,
    String? gstNumber,
    String? companyName,
    double? walletBalance,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isEnterprise: isEnterprise ?? this.isEnterprise,
      gstNumber: gstNumber ?? this.gstNumber,
      companyName: companyName ?? this.companyName,
      walletBalance: walletBalance ?? this.walletBalance,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'avatarUrl': avatarUrl,
      'isEnterprise': isEnterprise,
      'gstNumber': gstNumber,
      'companyName': companyName,
      'walletBalance': walletBalance,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      avatarUrl: json['avatarUrl'] ?? '',
      isEnterprise: json['isEnterprise'] ?? false,
      gstNumber: json['gstNumber'],
      companyName: json['companyName'],
      walletBalance: (json['walletBalance'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
