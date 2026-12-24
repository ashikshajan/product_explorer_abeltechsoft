import 'package:flutter/foundation.dart';

import 'owned_list_storage.dart';

/// A saved list per user. Used by cart and favourites.
abstract class OwnedListProvider<T> extends ChangeNotifier {
  OwnedListProvider({required this._storage});

  static const String guestOwner = 'guest';
  static String userOwner(String username) => 'user.$username';

  final OwnedListStorage<T> _storage;

  String? _owner;
  List<T> _items = const [];
  bool _isDisposed = false;

  /// Runs reads and writes one at a time.
  Future<void> _queue = Future.value();

  List<T> get items => _items;

  @protected
  List<T> merge(List<T> first, List<T> second);

  Future<void> setOwner(String? owner) {
    if (owner == _owner) return _queue;
    _owner = owner;
    _items = const [];
    notifyListeners();
    return owner == null ? _queue : _enqueue(() => _load(owner));
  }

  @protected
  void update(List<T> items) {
    final owner = _owner;
    if (owner == null) return;
    _items = List.unmodifiable(items);
    notifyListeners();
    _enqueue(() => _storage.save(owner, items));
  }

  Future<void> _load(String owner) async {
    var saved = await _storage.read(owner);
    if (owner != guestOwner) {
      // Move guest items over on sign in.
      final guestItems = await _storage.read(guestOwner);
      if (guestItems.isNotEmpty) {
        saved = merge(saved, guestItems);
        await _storage.save(owner, saved);
        await _storage.save(guestOwner, const []);
      }
    }
    // Owner may have changed while loading.
    if (_isDisposed || owner != _owner) return;
    if (_items.isEmpty) {
      _items = List.unmodifiable(saved);
      notifyListeners();
    } else {
      // Keep items added before loading finished.
      update(merge(saved, _items));
    }
  }

  Future<void> _enqueue(Future<void> Function() task) =>
      _queue = _queue.then((_) => task());

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
