import 'package:flutter/material.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class BasketView extends StatelessWidget {
  final BasketRepository? repository;

  const BasketView({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    final basket = repository ?? BasketRepository.shared;

    return Scaffold(
      appBar: AppBar(title: const Text('My Basket')),
      drawer: const NavDrawer(),
      body: ListenableBuilder(
        listenable: basket,
        builder: (context, child) {
          final items = basket.items;

          if (items.isEmpty) {
            return const Center(child: Text('Your basket is empty'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final item in items)
                ListTile(
                  title: Text(item.movie.title),
                  subtitle: Text(
                    '${item.quantity} × ${item.movie.formattedPrice}'
                    ' = £${item.total.toStringAsFixed(2)}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove one ticket for ${item.movie.title}',
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => basket.removeTickets(item.movie.id, 1),
                  ),
                ),
              const Divider(),
              Text('Total: £${basket.total.toStringAsFixed(2)}'),
              const SizedBox(height: 12),
              PrimaryButton(label: 'Clear basket', onPressed: basket.clear),
              const SizedBox(height: 8),
              PrimaryButton(
                label: 'Checkout',
                onPressed: () {
                  basket.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Checkout complete')),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
