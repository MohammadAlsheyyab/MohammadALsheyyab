import 'package:flutter/material.dart';

import '../models/major.dart';
import '../models/subject.dart';
import '../models/educational_resource.dart';

class EducationViewModel extends ChangeNotifier {
  final List<Major> _majors = [];
  final List<Subject> _subjects = [];
  final List<EducationalResource> _resources = [];

  EducationViewModel() {
    _seedMockData();
  }

  List<Major> get majors => List.unmodifiable(_majors);

  List<Subject> subjectsForMajor(String majorId) =>
      _subjects.where((s) => s.majorId == majorId).toList();

  List<EducationalResource> resourcesForSubject(String subjectId) =>
      _resources.where((r) => r.subjectId == subjectId).toList();

  void addMajor(String name) {
    if (name.trim().isEmpty) return;
    _majors.add(Major(
      id: 'maj_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
    ));
    notifyListeners();
  }

  void addSubject(String majorId, String name) {
    if (name.trim().isEmpty) return;
    _subjects.add(Subject(
      id: 'sub_${DateTime.now().microsecondsSinceEpoch}',
      majorId: majorId,
      name: name.trim(),
    ));
    notifyListeners();
  }

  void addResource(String subjectId, String name, String driveLink) {
    if (name.trim().isEmpty || driveLink.trim().isEmpty) return;
    _resources.add(EducationalResource(
      id: 'res_${DateTime.now().microsecondsSinceEpoch}',
      subjectId: subjectId,
      name: name.trim(),
      driveLink: driveLink.trim(),
    ));
    notifyListeners();
  }

  void deleteMajor(String majorId) {
    final subjectIds =
        _subjects.where((s) => s.majorId == majorId).map((s) => s.id).toList();
    _resources.removeWhere((r) => subjectIds.contains(r.subjectId));
    _subjects.removeWhere((s) => s.majorId == majorId);
    _majors.removeWhere((m) => m.id == majorId);
    notifyListeners();
  }

  void deleteSubject(String subjectId) {
    _resources.removeWhere((r) => r.subjectId == subjectId);
    _subjects.removeWhere((s) => s.id == subjectId);
    notifyListeners();
  }

  void deleteResource(String resourceId) {
    _resources.removeWhere((r) => r.id == resourceId);
    notifyListeners();
  }

  void _seedMockData() {
    _majors.addAll(const [
      Major(id: 'maj_cs', name: 'علم الحاسوب'),
      Major(id: 'maj_se', name: 'هندسة البرمجيات'),
      Major(id: 'maj_it', name: 'تكنولوجيا المعلومات'),
      Major(id: 'maj_ce', name: 'هندسة الحاسوب'),
      Major(id: 'maj_cyber', name: 'الأمن السيبراني'),
      Major(id: 'maj_ai', name: 'الذكاء الاصطناعي'),
    ]);

    _subjects.addAll(const [
      Subject(id: 'sub_ds', majorId: 'maj_cs', name: 'هياكل البيانات'),
      Subject(
          id: 'sub_algo', majorId: 'maj_cs', name: 'تصميم وتحليل الخوارزميات'),
      Subject(id: 'sub_db', majorId: 'maj_it', name: 'قواعد البيانات'),
    ]);

    _resources.addAll(const [
      EducationalResource(
        id: 'res_1',
        subjectId: 'sub_ds',
        name: 'شرح هياكل البيانات - محاضرة 1 (Stack & Queue)',
        driveLink: 'https://drive.google.com/drive/folders/example1',
      ),
      EducationalResource(
        id: 'res_2',
        subjectId: 'sub_ds',
        name: 'ملخص شامل + حلول أسئلة سابقة',
        driveLink: 'https://drive.google.com/drive/folders/example2',
      ),
    ]);
  }
}
