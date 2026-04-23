class AccountProfile {
  const AccountProfile({
    required this.employeeId,
    required this.employeeCode,
    required this.name,
    this.jobTitle,
    this.department,
    this.status,
    this.mobile,
    this.mobilePersonal,
    this.email,
    this.residenceDetails,
    this.residenceLocationUrl,
    this.residenceExpiryDate,
    this.licenseExpiryDate,
    this.personalImageUrl,
    this.passportImageUrl,
    this.identityImageUrl,
    this.licenseImageUrl,
    required this.housingImageUrls,
    this.updatedAt,
  });

  final int employeeId;
  final String employeeCode;
  final String name;
  final String? jobTitle;
  final String? department;
  final String? status;
  final String? mobile;
  final String? mobilePersonal;
  final String? email;
  final String? residenceDetails;
  final String? residenceLocationUrl;
  final DateTime? residenceExpiryDate;
  final DateTime? licenseExpiryDate;
  final String? personalImageUrl;
  final String? passportImageUrl;
  final String? identityImageUrl;
  final String? licenseImageUrl;
  final List<String> housingImageUrls;
  final DateTime? updatedAt;

  factory AccountProfile.fromJson(Map<String, dynamic> json) {
    final employee =
        (json['employee'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final contact =
        (json['contact'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final residence =
        (json['residence'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final documents =
        (json['documents'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final images =
        (json['images'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final meta =
        (json['meta'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};

    final rawHousing = images['housing'];
    final housing = rawHousing is List
        ? rawHousing
              .map((e) => e?.toString() ?? '')
              .where((e) => e.isNotEmpty)
              .toList()
        : <String>[];

    DateTime? parseDate(Object? value) {
      final text = (value ?? '').toString().trim();
      if (text.isEmpty) return null;
      return DateTime.tryParse(text);
    }

    final rawId = employee['id'];
    final parsedId = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;

    return AccountProfile(
      employeeId: parsedId,
      employeeCode: (employee['employee_id'] ?? '').toString(),
      name: (employee['name'] ?? '').toString(),
      jobTitle: employee['job_title']?.toString(),
      department: employee['department']?.toString(),
      status: employee['status']?.toString(),
      mobile: contact['mobile']?.toString(),
      mobilePersonal: contact['mobile_personal']?.toString(),
      email: contact['email']?.toString(),
      residenceDetails: residence['details']?.toString(),
      residenceLocationUrl: residence['location_url']?.toString(),
      residenceExpiryDate: parseDate(documents['residence_expiry_date']),
      licenseExpiryDate: parseDate(documents['license_expiry_date']),
      personalImageUrl: images['personal']?.toString(),
      passportImageUrl: images['passport']?.toString(),
      identityImageUrl: images['identity']?.toString(),
      licenseImageUrl: images['license']?.toString(),
      housingImageUrls: housing,
      updatedAt: parseDate(meta['updated_at']),
    );
  }
}
