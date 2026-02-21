import 'package:flutter/material.dart';
import '../models/reel_model.dart';
import '../services/firestore_service.dart';

class ReelProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<ReelModel> _reels = [];
  bool _isLoading = false;
  String? _error;

  List<ReelModel> get reels => _reels;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Subscribe to realtime reels stream
  void subscribeToReels() {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getReelsStream().listen(
      (reels) {
        _reels = reels;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Create a new reel
  Future<String?> createReel(ReelModel reel) async {
    try {
      final id = await _firestoreService.createReel(reel);
      return id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
}
