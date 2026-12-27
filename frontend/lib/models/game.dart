
class Game {
  final String id;
  final String title;
  final String slug;
  final String description;
  final double price;
  final String? coverUrl;
  final String? bannerUrl;
  final String developer;

  const Game({
    required this.id,
    required this.title,
    required this.slug,
    required this.description,
    required this.price,
    this.coverUrl,
    this.bannerUrl,
    required this.developer,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0,
      coverUrl: json['cover_url'],
      bannerUrl: json['banner_url'],
      developer: json['developer'] ?? '',
    );
  }
}
