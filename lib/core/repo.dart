import 'dart:math';
import 'models.dart';

/// Super simple in-memory store (replace with Firebase/MySQL later)
class AppRepo {
  static final AppRepo I = AppRepo._();
  AppRepo._();

  // ----------------- Session -----------------
  UserProfile? currentUser;
  String? _currentEmail; // who is logged in now

  // ----------------- Storage -----------------
  final Map<String, Account> _accounts = {};

  final List<Donor> _donors = [
    Donor(
      id: "d1",
      name: "Arun",
      city: "Chennai",
      bloodGroup: BloodGroup.Opos,
      phone: "9876543210",
      ageYears: 26,
      weightKg: 72,
      available: true,
    ),
    Donor(
      id: "d2",
      name: "Divya",
      city: "Coimbatore",
      bloodGroup: BloodGroup.ABneg,
      phone: "9876501234",
      ageYears: 31,
      weightKg: 60,
      available: true,
    ),
    Donor(
      id: "d3",
      name: "Keshiya",
      city: "Madurai",
      bloodGroup: BloodGroup.Bpos,
      phone: "9876512345",
      ageYears: 22,
      weightKg: 55,
      available: true,
    ),
  ];

  final List<BloodRequest> _requests = [];
  final List<Appointment> _appointments = [];

  // ----------------- Accounts -----------------
  bool emailExists(String email) => _accounts.containsKey(email.toLowerCase());

  /// Register a new account. (Register page remains simple: NO age/weight here)
  String? registerAccount({
    required String name,
    required String email,
    required String phone,
    required String city,
    required BloodGroup bloodGroup,
    required String password,
  }) {
    final key = email.toLowerCase();
    if (_accounts.containsKey(key)) return "Email already registered";

    final profile = UserProfile(
      id: newid(),
      name: name,
      phone: phone,
      city: city,
      bloodGroup: bloodGroup,
    );

    final acc = Account(email: key, password: password, profile: profile);
    _accounts[key] = acc;

    // Add donor shell (age/weight to be filled later from Donors page)
    _donors.add(Donor(
      id: profile.id,
      name: profile.name,
      city: profile.city,
      bloodGroup: profile.bloodGroup,
      phone: profile.phone,
      available: true,
    ));

    currentUser = profile;
    _currentEmail = key;
    return null;
  }

  /// Login; also verify the provided name matches the registered name.
  String? login({
    required String name,
    required String email,
    required String password,
  }) {
    final key = email.toLowerCase();
    final acc = _accounts[key];
    if (acc == null) return "No account found for this email";
    if (acc.password != password) return "Invalid password";
    if (acc.profile.name.trim().toLowerCase() != name.trim().toLowerCase()) {
      return "Name and email do not match";
    }

    currentUser = acc.profile;
    _currentEmail = key;
    return null;
  }

  void logout() {
    currentUser = null;
    _currentEmail = null;
  }

  /// Update profile of the current user (mirror to account + donor basic)
  void updateCurrentUser(UserProfile updated) {
    currentUser = updated;

    if (_currentEmail != null && _accounts.containsKey(_currentEmail!)) {
      final acc = _accounts[_currentEmail!]!;
      _accounts[_currentEmail!] = Account(
        email: acc.email,
        password: acc.password,
        profile: updated,
      );
    }

    final di = _donors.indexWhere((d) => d.id == updated.id);
    if (di >= 0) {
      final old = _donors[di];
      _donors[di] = Donor(
        id: updated.id,
        name: updated.name,
        city: updated.city,
        bloodGroup: updated.bloodGroup,
        phone: updated.phone,
        ageYears: old.ageYears,
        weightKg: old.weightKg,
        available: old.available,
        medicalOk: old.medicalOk,
        medicalFileName: old.medicalFileName,
      );
    }
  }

  // ----------------- Donors -----------------
  List<Donor> donors({BloodGroup? bg, String? city}) {
    return _donors.where((d) {
      final okBg = (bg == null) || d.bloodGroup == bg;
      final okCity = (city == null || city.isEmpty)
          || d.city.toLowerCase().contains(city.toLowerCase());
      return okBg && okCity;
    }).toList();
  }

  void addDonor(Donor d) => _donors.add(d);

  /// Upsert the current user as a donor AFTER eligibility check.
  void upsertCurrentUserAsDonor({
    required int ageYears,
    required double weightKg,
    bool available = true,
  }) {
    if (currentUser == null) {
      throw Exception('Please login to become a donor');
    }
    if (ageYears < 18 || ageYears > 65 || weightKg < 50) {
      throw Exception('Not eligible: Age must be 18–65 and weight ≥ 50 kg');
    }

    final u = currentUser!;
    final idx = _donors.indexWhere((d) => d.id == u.id);

    final donor = Donor(
      id: u.id,
      name: u.name,
      city: u.city,
      bloodGroup: u.bloodGroup,
      phone: u.phone,
      ageYears: ageYears,
      weightKg: weightKg,
      available: available,
      medicalOk: true,
    );

    if (idx >= 0) {
      _donors[idx] = donor;
    } else {
      _donors.add(donor);
    }
  }

  // ----------------- Requests / Appointments -----------------
  List<BloodRequest> requests() => List.unmodifiable(_requests);
  void addRequest(BloodRequest r) => _requests.insert(0, r); // newest first

  List<Appointment> appointments() => List.unmodifiable(_appointments);
  void addAppointment(Appointment a) => _appointments.add(a);

  /// Simple "notify donor" simulation (replace with SMS/email/push later)
  void notifyDonor(Donor d, BloodRequest r) {
    _appointments.add(Appointment(
      id: newid(),
      dateTime: DateTime.now(),
      center: 'Notification',
      note:
          'Notified ${d.name} (${d.phone ?? 'no phone'}) for ${bgToText(r.needed)} on ${r.neededOn}',
    ));
  }

  // ----------------- IDs -----------------
  String newid() => Random().nextInt(1 << 30).toString();
}
