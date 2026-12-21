import 'package:flutter/material.dart';

import '../models/asset.dart';

class AssetViewModel extends ChangeNotifier {
  List<Asset> _allAssets = [];
  String _selectedCategory = 'الكل';
  String _searchQuery = '';
  bool _isLoading = false;

  AssetViewModel() {
    _loadAssets();
  }

  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;

  List<String> get categories {
    final cats = _allAssets.map((a) => a.category).toSet().toList();
    return ['الكل', ...cats];
  }

  List<Asset> get filteredAssets {
    return _allAssets.where((asset) {
      final matchesCategory =
          _selectedCategory == 'الكل' || asset.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          asset.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<Asset> get allAssets => _allAssets;

  int get availableCount =>
      _allAssets.where((a) => a.status == AssetStatus.available).length;

  Future<void> _loadAssets() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 400));
    _allAssets = Asset.mockAssets();

    _isLoading = false;
    notifyListeners();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  static const String currentUser = 'أنت';

  void borrowAsset(
      String assetId, String studentName, DateTime bookingDateTime) {
    final index = _allAssets.indexWhere((a) => a.id == assetId);
    if (index == -1) return;

    final asset = _allAssets[index];
    if (asset.status != AssetStatus.available) return;

    _allAssets[index] = asset.copyWith(
      status: AssetStatus.borrowed,
      borrowedBy: studentName,
      bookingDateTime: bookingDateTime,
    );
    notifyListeners();
  }

  void cancelBooking(String assetId) {
    final index = _allAssets.indexWhere((a) => a.id == assetId);
    if (index == -1) return;

    final asset = _allAssets[index];
    _allAssets[index] = Asset(
      id: asset.id,
      name: asset.name,
      description: asset.description,
      category: asset.category,
      imageUrl: asset.imageUrl,
      location: asset.location,
      status: AssetStatus.available,
    );
    notifyListeners();
  }

  void returnAsset(String assetId) {
    final index = _allAssets.indexWhere((a) => a.id == assetId);
    if (index == -1) return;

    final asset = _allAssets[index];
    _allAssets[index] = Asset(
      id: asset.id,
      name: asset.name,
      description: asset.description,
      category: asset.category,
      imageUrl: asset.imageUrl,
      location: asset.location,
      status: AssetStatus.available,
    );
    notifyListeners();
  }

  Future<void> refresh() => _loadAssets();

  void addAsset({
    required String name,
    required String description,
    required String category,
    required String location,
  }) {
    final newAsset = Asset(
      id: 'a${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      description: description,
      category: category,
      imageUrl: 'assets/images/placeholder_asset.png',
      status: AssetStatus.available,
      location: location,
    );
    _allAssets.insert(0, newAsset);
    notifyListeners();
  }

  void deleteAsset(String assetId) {
    _allAssets.removeWhere((a) => a.id == assetId);
    notifyListeners();
  }
}
