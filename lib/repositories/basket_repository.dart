import 'package:flutter/foundation.dart';
import 'package:southsea_cinema/models/movie.dart';

class BasketItem {
  final Movie movie;
  final int quantity;

  const BasketItem({required this.movie, required this.quantity});

  double get total => movie.ticketPrice * quantity;
}

class BasketRepository extends ChangeNotifier {
  static final shared = BasketRepository();

  final Map<String, BasketItem> _items = {};

  List<BasketItem> get items => List.unmodifiable(_items.values);

  double get total {
    return _items.values.fold<double>(0, (sum, item) => sum + item.total);
  }

  void addTickets(Movie movie, int quantity) {
    if (quantity <= 0) return;

    final currentQuantity = _items[movie.id]?.quantity ?? 0;
    _items[movie.id] = BasketItem(
      movie: movie,
      quantity: currentQuantity + quantity,
    );
    notifyListeners();
  }

  void removeTickets(String movieId, int quantity) {
    final item = _items[movieId];
    if (item == null || quantity <= 0) return;

    final remaining = item.quantity - quantity;
    if (remaining <= 0) {
      _items.remove(movieId);
    } else {
      _items[movieId] = BasketItem(movie: item.movie, quantity: remaining);
    }
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;

    _items.clear();
    notifyListeners();
  }
}
