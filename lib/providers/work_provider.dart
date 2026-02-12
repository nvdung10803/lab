import 'package:flutter/foundation.dart';

import '../models/work.dart';
import '../services/work_api.dart';

class WorkProvider extends ChangeNotifier {
  final WorkApi _api = WorkApi();

  List<Work> _works = [];
  bool _loading = false;
  String? _error;
  String _searchText = '';

  List<Work> get works => _works;
  bool get loading => _loading;
  String? get error => _error;
  String get searchText => _searchText;

  Future<void> fetchWorks({String? search}) async {
    _setLoading(true);
    _error = null;

    try {
      final result = await _api.getWorks(search: search);
      _works = result;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void setSearchText(String value) {
    _searchText = value;
    notifyListeners();
  }

  Future<void> search() async {
    await fetchWorks(search: _searchText);
  }

  Future<void> addWork(Work work) async {
    _setLoading(true);
    _error = null;
    try {
      final created = await _api.createWork(work);
      _works = [created, ..._works];
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> editWork(Work work) async {
    _setLoading(true);
    _error = null;
    try {
      final updated = await _api.updateWork(work);
      _works = _works.map((w) => w.id == updated.id ? updated : w).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> removeWork(int id) async {
    _setLoading(true);
    _error = null;
    try {
      await _api.deleteWork(id);
      _works = _works.where((w) => w.id != id).toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }
}
