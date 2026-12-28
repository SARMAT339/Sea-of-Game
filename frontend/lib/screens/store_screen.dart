
import 'package:flutter/material.dart';

import '../models/game.dart';
import '../services/game_service.dart';
import 'game_details_screen.dart';

import '../services/cart_service.dart';
import 'cart_screen.dart';

import 'profile_screen.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  late Future<List<Game>> gamesFuture;

  final TextEditingController searchController =
      TextEditingController();

  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    gamesFuture = GameService.getGames();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void refreshGames() {
    setState(() {
      gamesFuture = GameService.getGames();
    });
  }

  void clearSearch() {
    searchController.clear();

    setState(() {
      searchQuery = '';
    });
  }

  List<Game> filterGames(List<Game> games) {
    if (searchQuery.trim().isEmpty) {
      return games;
    }

    final query = searchQuery.toLowerCase().trim();

    return games.where((game) {
      return game.title.toLowerCase().contains(query) ||
          game.developer.toLowerCase().contains(query);
    }).toList();
  }

  void openGame(Game game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameDetailsScreen(game: game),
      ),
    );
  }

  void showPurchaseMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Покупка будет доступна на следующем этапе.',
        ),
      ),
    );
  }

  void addToCart(Game game) {
  CartService.instance.add(game);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('${game.title} добавлена в корзину'),
      duration: const Duration(seconds: 2),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildNavigation(),
            Expanded(
              child: FutureBuilder<List<Game>>(
                future: gamesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFB52B32),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildError();
                  }

                  final games = snapshot.data ?? [];

                  if (games.isEmpty) {
                    return const Center(
                      child: Text(
                        'В магазине пока нет игр',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                        ),
                      ),
                    );
                  }

                  final filteredGames = filterGames(games);

                  return _buildStoreContent(filteredGames);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 28,
        vertical: 20,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.sports_esports,
            color: Color(0xFFB52B32),
            size: 34,
          ),
          const SizedBox(width: 12),
          const Text(
            'SEA OF GAMES',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const Spacer(),
          IconButton(
            tooltip: 'Обновить каталог',
            onPressed: refreshGames,
            icon: const Icon(
              Icons.refresh,
              color: Colors.white70,
            ),
          ),
          const SizedBox(width: 8),
          const SizedBox(width: 8),
          AnimatedBuilder(
            animation: CartService.instance,
            builder: (context, child) {
              final count = CartService.instance.totalItems;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    tooltip: 'Корзина',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CartScreen(),
                        ),
                      );
                    },
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      color: Colors.white70,
                    ),
                  ),

                  if (count > 0)
                    Positioned(
                      right: 2,
                      top: 2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFB52B32),
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          '$count',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),

          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Профиль',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );

              if (mounted) {
                setState(() {});
              }
            },
            icon: const Icon(
              Icons.account_circle_outlined,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigation() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF343434),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 28,
        ),
        child: Row(
          children: [
            _navigationItem('Магазин', true),
            _navigationItem('Библиотека', false),
            _navigationItem('Категории', false),
            _navigationItem('Новинки', false),
          ],
        ),
      ),
    );
  }

  Widget _navigationItem(String title, bool selected) {
    return Padding(
      padding: const EdgeInsets.only(right: 28),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : Colors.white54,
                fontWeight:
                    selected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ),
          Container(
            height: 3,
            width: 45,
            decoration: BoxDecoration(
              color: selected
                  ? const Color(0xFFB52B32)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: searchController,
      onChanged: (value) {
        setState(() {
          searchQuery = value;
        });
      },
      style: const TextStyle(
        color: Colors.white,
        fontSize: 15,
      ),
      decoration: InputDecoration(
        hintText: 'Поиск игр и разработчиков...',
        hintStyle: const TextStyle(
          color: Colors.white38,
        ),
        prefixIcon: const Icon(
          Icons.search,
          color: Colors.white54,
        ),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                onPressed: clearSearch,
                icon: const Icon(
                  Icons.close,
                  color: Colors.white54,
                ),
              )
            : null,
        filled: true,
        fillColor: const Color(0xFF242424),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(
            color: Color(0xFF343434),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(
            color: Color(0xFFB52B32),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildStoreContent(List<Game> games) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        int columns = 2;

        if (width >= 1200) {
          columns = 4;
        } else if (width >= 850) {
          columns = 3;
        } else if (width < 480) {
          columns = 1;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1500,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Магазин',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Открывай новые миры и находи любимые игры.',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Поиск
                  _buildSearchField(),

                  const SizedBox(height: 30),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Все игры',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Найдено: ${games.length}',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  if (games.isEmpty)
                    _buildEmptySearch()
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      itemCount: games.length,
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 20,
                        mainAxisSpacing: 22,
                        mainAxisExtent: 355,
                      ),
                      itemBuilder: (context, index) {
                        return _buildGameCard(games[index]);
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptySearch() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 65),
      child: Column(
        children: [
          const Icon(
            Icons.search_off,
            size: 65,
            color: Colors.white24,
          ),
          const SizedBox(height: 18),
          const Text(
            'Ничего не найдено',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Попробуй изменить поисковый запрос.',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 18),
          TextButton(
            onPressed: clearSearch,
            child: const Text(
              'Сбросить поиск',
              style: TextStyle(
                color: Color(0xFFB52B32),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(Game game) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openGame(game),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (game.coverUrl != null &&
                      game.coverUrl!.isNotEmpty)
                    Image.network(
                      game.coverUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildImagePlaceholder();
                      },
                    )
                  else
                    _buildImagePlaceholder(),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'ИГРА',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    game.developer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(
                    color: Color(0xFF414141),
                    height: 1,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${game.price.toStringAsFixed(0)} ₽',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => addToCart(game),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              const Color(0xFFB52B32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(7),
                          ),
                        ),
                        child: const Text(
                          'В корзину',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: const Color(0xFF343434),
      child: const Center(
        child: Icon(
          Icons.videogame_asset,
          color: Colors.white24,
          size: 55,
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off,
              color: Color(0xFFB52B32),
              size: 55,
            ),
            const SizedBox(height: 16),
            const Text(
              'Не удалось загрузить каталог',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Проверь подключение к серверу.',
              style: TextStyle(
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: refreshGames,
              child: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }
}
