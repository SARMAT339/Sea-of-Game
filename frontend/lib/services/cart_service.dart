
import 'package:flutter/foundation.dart';
import '../models/game.dart';

class CartItem {
  final Game game;
  int quantity;

  CartItem({
    required this.game,
    this.quantity = 1,
  });
}

class CartService extends ChangeNotifier {
  CartService._();

  static final CartService instance = CartService._();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalItems {
    return _items.fold(
      0,
      (sum, item) => sum + item.quantity,
    );
  }

  double get totalPrice {
    return _items.fold(
      0,
      (sum, item) => sum + item.game.price * item.quantity,
    );
  }

  void add(Game game) {
    final index = _items.indexWhere(
      (item) => item.game.id == game.id,
    );

    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(game: game));
    }

    notifyListeners();
  }

  void increase(Game game) {
    final item = _findItem(game);

    if (item != null) {
      item.quantity++;
      notifyListeners();
    }
  }

  void decrease(Game game) {
    final item = _findItem(game);

    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(item);
    }

    notifyListeners();
  }

  void remove(Game game) {
    _items.removeWhere(
      (item) => item.game.id == game.id,
    );

    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  CartItem? _findItem(Game game) {
    try {
      return _items.firstWhere(
        (item) => item.game.id == game.id,
      );
    } catch (_) {
      return null;
    }
  }
}
