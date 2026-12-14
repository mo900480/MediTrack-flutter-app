import 'dart:async';

import 'package:flutter/foundation.dart';
import '../models/drug_result.dart';
import '../services/medicine_api_service.dart';

class MediProvider extends ChangeNotifier {
  MediProvider({MedicineApiService? api})
      : _api = api ?? MedicineApiService();

  final MedicineApiService _api;
  bool isSearching = false;
  String? searchError;
  List<DrugResult> results = [];
  bool hasSearched = false;
  String _lastQuery = '';
  int _requestNumber = 0;

  Future<void> searchMedicines(String query) async {
    _lastQuery = query.trim();
    if (_lastQuery.isEmpty) {
      _requestNumber++;
      isSearching = false;
      results = [];
      searchError = null;
      hasSearched = false;
      notifyListeners();
      return;
    }
    final requestNumber = ++_requestNumber;
    isSearching = true;
    searchError = null;
    notifyListeners();
    try {
      final found = await _api.search(_lastQuery);
      if (requestNumber == _requestNumber) {
        results = found;
        hasSearched = true;
      }
    } on TimeoutException {
      if (requestNumber == _requestNumber) {
        searchError = 'The FDA request timed out. Check your connection and retry.';
      }
    } on MedicineApiException catch (error) {
      if (requestNumber == _requestNumber) searchError = error.message;
    } on FormatException {
      if (requestNumber == _requestNumber) {
        searchError = 'The FDA returned data that could not be read. Please retry.';
      }
    } catch (_) {
      if (requestNumber == _requestNumber) {
        searchError = 'Could not connect to the FDA service. Check your internet connection and retry.';
      }
    } finally {
      if (requestNumber == _requestNumber) {
        isSearching = false;
        notifyListeners();
      }
    }
  }

  Future<void> retrySearch() => searchMedicines(_lastQuery);

  @override
  void dispose() {
    _api.dispose();
    super.dispose();
  }
}
