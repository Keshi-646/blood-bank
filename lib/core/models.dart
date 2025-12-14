import 'dart:typed_data';

/// Supported blood groups
enum BloodGroup { Apos, Aneg, Bpos, Bneg, ABpos, ABneg, Opos, Oneg }

String bgToText(BloodGroup bg) {
  switch (bg) {
    case BloodGroup.Apos: return 'A+';
    case BloodGroup.Aneg: return 'A-';
    case BloodGroup.Bpos: return 'B+';
    case BloodGroup.Bneg: return 'B-';
    case BloodGroup.ABpos: return 'AB+';
    case BloodGroup.ABneg: return 'AB-';
    case BloodGroup.Opos: return 'O+';
    case BloodGroup.Oneg: return 'O-';
  }
}

/// Logged-in user’s profile (avatar kept because profile.dart uses it)
class UserProfile {
  String id, name, phone, city;
  BloodGroup bloodGroup;
  Uint8List? avatar;

  UserProfile({
    required this.id,
    required this.name,
    required this.phone,
    required this.city,
    required this.bloodGroup,
    this.avatar,
  });
}

/// Simple account container (demo only; passwords are plain here)
class Account {
  final String email;
  final String password;
  final UserProfile profile;

  Account({
    required this.email,
    required this.password,
    required this.profile,
  });
}

/// Donor record (now uses age + weight for eligibility)
class Donor {
  String id, name, city;
  BloodGroup bloodGroup;
  bool available;

  String? phone;
  int? ageYears;       // eligibility: 18–65
  double? weightKg;    // eligibility: ≥ 50
  bool medicalOk;      // left as a flag if you need later
  String? medicalFileName;

  Donor({
    required this.id,
    required this.name,
    required this.city,
    required this.bloodGroup,
    this.available = true,
    this.phone,
    this.ageYears,
    this.weightKg,
    this.medicalOk = true,
    this.medicalFileName,
  });
}

/// Blood request created by hospitals/patients
class BloodRequest {
  String id, patientName, hospital, city, contact;
  BloodGroup needed;
  DateTime neededOn;

  BloodRequest({
    required this.id,
    required this.needed,
    required this.patientName,
    required this.hospital,
    required this.city,
    required this.neededOn,
    required this.contact,
  });
}

/// Generic log item we reuse (e.g., notifications)
class Appointment {
  String id, center, note;
  DateTime dateTime;

  Appointment({
    required this.id,
    required this.dateTime,
    required this.center,
    required this.note,
  });
}
