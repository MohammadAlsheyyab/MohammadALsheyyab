import 'package:flutter/material.dart';

import '../models/bootcamp.dart';
import '../models/bootcamp_registrant.dart';

enum RegistrationResult {
  success,
  alreadyRegistered,
  bootcampFull,
  invalidFullName,
  invalidUniversityId,
  notFound,
}

class BootcampViewModel extends ChangeNotifier {
  List<Bootcamp> _allBootcamps = [];
  BootcampType? _selectedType;
  bool _isLoading = false;

  final Set<String> _registeredIds = {};

  final List<BootcampRegistrant> _registrants = [];

  BootcampViewModel() {
    _loadBootcamps();
  }

  bool get isLoading => _isLoading;
  BootcampType? get selectedType => _selectedType;

  List<Bootcamp> get allBootcamps => _allBootcamps;

  List<BootcampRegistrant> get allRegistrants => _registrants;

  List<Bootcamp> get filteredBootcamps {
    if (_selectedType == null) return _allBootcamps;
    return _allBootcamps.where((b) => b.type == _selectedType).toList();
  }

  List<Bootcamp> get upcomingHighlights {
    final sorted = [..._allBootcamps]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    return sorted.take(3).toList();
  }

  bool isRegistered(String bootcampId) => _registeredIds.contains(bootcampId);

  List<BootcampRegistrant> registrantsFor(String bootcampId) {
    return _registrants.where((r) => r.bootcampId == bootcampId).toList();
  }

  Future<void> _loadBootcamps() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));
    _allBootcamps = Bootcamp.mockBootcamps();

    _isLoading = false;
    notifyListeners();
  }

  void filterByType(BootcampType? type) {
    _selectedType = type;
    notifyListeners();
  }

  RegistrationResult registerToBootcamp({
    required String bootcampId,
    required String fullName,
    required String universityId,
  }) {
    final trimmedName = fullName.trim();
    final trimmedId = universityId.trim();

    final nameParts =
        trimmedName.split(RegExp(r'\s+')).where((p) => p.length >= 2).toList();
    if (nameParts.length < 3) {
      return RegistrationResult.invalidFullName;
    }

    if (!RegExp(r'^\d{6}$').hasMatch(trimmedId)) {
      return RegistrationResult.invalidUniversityId;
    }

    final index = _allBootcamps.indexWhere((b) => b.id == bootcampId);
    if (index == -1) return RegistrationResult.notFound;

    final bootcamp = _allBootcamps[index];
    if (_registeredIds.contains(bootcampId)) {
      return RegistrationResult.alreadyRegistered;
    }
    if (bootcamp.isFull) return RegistrationResult.bootcampFull;

    _allBootcamps[index] = Bootcamp(
      id: bootcamp.id,
      title: bootcamp.title,
      description: bootcamp.description,
      type: bootcamp.type,
      startDate: bootcamp.startDate,
      endDate: bootcamp.endDate,
      location: bootcamp.location,
      totalSeats: bootcamp.totalSeats,
      registeredCount: bootcamp.registeredCount + 1,
      imageUrl: bootcamp.imageUrl,
      tags: bootcamp.tags,
    );

    _registeredIds.add(bootcampId);
    _registrants.add(BootcampRegistrant(
      bootcampId: bootcampId,
      fullName: trimmedName,
      universityId: trimmedId,
      registeredAt: DateTime.now(),
    ));

    notifyListeners();
    return RegistrationResult.success;
  }

  Future<void> refresh() => _loadBootcamps();

  void addBootcamp({
    required String title,
    required String description,
    required BootcampType type,
    required DateTime startDate,
    required DateTime endDate,
    required String location,
    required int totalSeats,
  }) {
    final newBootcamp = Bootcamp(
      id: 'b${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      type: type,
      startDate: startDate,
      endDate: endDate,
      location: location,
      totalSeats: totalSeats,
      registeredCount: 0,
      imageUrl: 'assets/images/placeholder_bootcamp.png',
    );
    _allBootcamps.insert(0, newBootcamp);
    notifyListeners();
  }

  void deleteBootcamp(String bootcampId) {
    _allBootcamps.removeWhere((b) => b.id == bootcampId);
    _registeredIds.remove(bootcampId);
    _registrants.removeWhere((r) => r.bootcampId == bootcampId);
    notifyListeners();
  }
}
