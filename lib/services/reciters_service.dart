import 'package:flutter/foundation.dart';
import '../models/mp3quran_reciter.dart';
import '../models/mp3quran_riwaya.dart';
import 'mp3quran_api_service.dart';

class RecitersService extends ChangeNotifier {
  final Mp3QuranApiService _api;

  RecitersService({Mp3QuranApiService? api})
    : _api = api ?? Mp3QuranApiService() {
    _load();
  }

  bool _isLoading = false;
  String? _error;

  List<Mp3QuranReciter> _reciters = [];
  int? _selectedReciterId;
  int? _selectedMoshafId;

  List<Mp3QuranRiwaya> _riwayat = [];
  int? _selectedRiwayaId;

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Mp3QuranReciter> get reciters => _reciters;
  int? get selectedReciterId => _selectedReciterId;
  int? get selectedMoshafId => _selectedMoshafId;

  List<Mp3QuranRiwaya> get riwayat => _riwayat;
  int? get selectedRiwayaId => _selectedRiwayaId;

  Mp3QuranRiwaya? get selectedRiwaya {
    if (_selectedRiwayaId == null) return null;
    return _riwayat.cast<Mp3QuranRiwaya?>().firstWhere(
      (r) => r?.id == _selectedRiwayaId,
      orElse: () => null,
    );
  }

  Mp3QuranReciter? get selectedReciter {
    if (_selectedReciterId == null) return null;
    return _reciters.cast<Mp3QuranReciter?>().firstWhere(
      (r) => r?.id == _selectedReciterId,
      orElse: () => null,
    );
  }

  Mp3QuranMoshaf? get selectedMoshaf {
    final reciter = selectedReciter;
    if (reciter == null) return null;

    final availableMoshaf = _getAvailableMoshafForReciter(reciter);
    if (availableMoshaf.isEmpty) return null;

    if (_selectedMoshafId != null) {
      final found = availableMoshaf.cast<Mp3QuranMoshaf?>().firstWhere(
        (m) => m?.id == _selectedMoshafId,
        orElse: () => null,
      );
      if (found != null) return found;
    }

    return availableMoshaf.first;
  }

  List<Mp3QuranMoshaf> get availableMoshaf {
    final reciter = selectedReciter;
    if (reciter == null) return [];
    return _getAvailableMoshafForReciter(reciter);
  }

  List<Mp3QuranRiwaya> get availableRiwayat {
    final reciter = selectedReciter;
    if (reciter == null) return [];

    final byType = <int, String>{};
    for (final m in reciter.moshaf) {
      if (byType.containsKey(m.moshafType)) continue;
      byType[m.moshafType] = _extractRiwayaLabel(m.name, m.moshafType);
    }

    return byType.entries
        .map((e) => Mp3QuranRiwaya(id: e.key, name: e.value))
        .toList();
  }

  int? _defaultRiwayaIdForReciter(Mp3QuranReciter reciter) {
    // Pour Al-Hussary (id 118), on veut Hafs par défaut si disponible.
    if (reciter.id == 118) {
      final hafs = availableRiwayat.cast<Mp3QuranRiwaya?>().firstWhere(
        (r) => (r?.name ?? '').toLowerCase().contains('hafs'),
        orElse: () => null,
      );
      if (hafs?.id != null) return hafs!.id;

      final hafsFromMoshaf = reciter.moshaf.cast<Mp3QuranMoshaf?>().firstWhere(
        (m) => (m?.name ?? '').toLowerCase().contains('hafs'),
        orElse: () => null,
      );
      if (hafsFromMoshaf?.moshafType != null) {
        return hafsFromMoshaf!.moshafType;
      }
    }

    return reciter.moshaf.isNotEmpty ? reciter.moshaf.first.moshafType : null;
  }

  String _extractRiwayaLabel(String moshafName, int moshafType) {
    final name = moshafName.trim();
    if (name.isEmpty) return 'Riwaya $moshafType';

    final parts = name.split(' - ');
    final label = (parts.isNotEmpty ? parts.first : name).trim();
    return label.isNotEmpty ? label : 'Riwaya $moshafType';
  }

  List<Mp3QuranMoshaf> _getAvailableMoshafForReciter(Mp3QuranReciter reciter) {
    final riwayaId = _selectedRiwayaId;
    if (riwayaId == null) return reciter.moshaf;
    return reciter.moshaf.where((m) => m.moshafType == riwayaId).toList();
  }

  String? get selectedServer {
    final server = selectedMoshaf?.server;
    if (server == null || server.isEmpty) return null;
    return server.endsWith('/') ? server : '$server/';
  }

  Future<void> _load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final reciters = await _api.getReciters(language: 'fr');
      _reciters = reciters.where((r) => r.moshaf.isNotEmpty).toList();

      if (_reciters.isNotEmpty) {
        if (_selectedReciterId == null) {
          final hussary = _reciters.cast<Mp3QuranReciter?>().firstWhere(
            (r) => r?.id == 118,
            orElse: () => null,
          );
          _selectedReciterId = hussary?.id ?? _reciters.first.id;
        }

        final reciter = selectedReciter;
        if (_selectedRiwayaId == null && reciter != null) {
          _selectedRiwayaId = _defaultRiwayaIdForReciter(reciter);
        }

        final available = reciter != null
            ? _getAvailableMoshafForReciter(reciter)
            : const <Mp3QuranMoshaf>[];
        _selectedMoshafId ??= available.isNotEmpty ? available.first.id : null;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectReciter(int reciterId) {
    if (_selectedReciterId == reciterId) return;

    _selectedReciterId = reciterId;
    final reciter = selectedReciter;

    _selectedRiwayaId = reciter != null
        ? _defaultRiwayaIdForReciter(reciter)
        : null;

    final available = reciter != null
        ? _getAvailableMoshafForReciter(reciter)
        : const <Mp3QuranMoshaf>[];
    _selectedMoshafId = available.isNotEmpty ? available.first.id : null;
    notifyListeners();
  }

  void selectRiwaya(int riwayaId) {
    if (_selectedRiwayaId == riwayaId) return;
    final allowed =
        selectedReciter == null ||
        selectedReciter!.moshaf.any((m) => m.moshafType == riwayaId);
    if (!allowed) return;
    _selectedRiwayaId = riwayaId;

    final reciter = selectedReciter;
    if (reciter != null) {
      final available = _getAvailableMoshafForReciter(reciter);
      _selectedMoshafId = available.isNotEmpty ? available.first.id : null;
    } else {
      _selectedMoshafId = null;
    }

    notifyListeners();
  }

  void selectMoshaf(int moshafId) {
    if (_selectedMoshafId == moshafId) return;
    _selectedMoshafId = moshafId;
    notifyListeners();
  }

  Future<void> reload() => _load();
}
