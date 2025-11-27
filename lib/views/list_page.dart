import 'package:flutter/material.dart';
import '../service/api_service.dart';
import '../service/favorite_service.dart';
import '../model/favorite_model.dart';
import '../service/session_manager.dart';
import 'detail_page.dart';
import 'favorite_page.dart';

class ListPage extends StatefulWidget {
  final String username;
  const ListPage({super.key, required this.username});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  List<dynamic> items = [];
  List<dynamic> filteredItems = [];
  bool isLoading = true;
  String errorMessage = '';
  Set<String> favoriteIds = {};

  // Kategori sesuai gambar yang kamu kirim
  final List<Map<String, String>> filterChips = [
    {'name': 'Semua', 'query': ''},
    {'name': 'Italia', 'query': 'Italia'},
    {'name': 'Modern', 'query': 'Modern'},
    {'name': 'Sunda', 'query': 'Sunda'},
    {'name': 'Jawa', 'query': 'Jawa'},
    {'name': 'Bali', 'query': 'Bali'},
  ];

  int selectedIndex = 0; // 0 = Semua

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.wait([_loadRestaurants(), _loadFavorites()]);
  }

  Future<void> _loadFavorites() async {
    try {
      final favorites = await FavoriteService.getFavoritesByType('articles');
      if (mounted) {
        setState(() {
          favoriteIds = favorites.map((e) => e.id).toSet();
        });
      }
    } catch (e) {
      debugPrint('Load favorites error: $e');
    }
  }

  Future<void> _loadRestaurants({String query = ''}) async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      final data = query.isEmpty
          ? await ApiService.getList()
          : await ApiService.searchRestaurants(query);

      if (mounted) {
        setState(() {
          items = data;
          filteredItems = data;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
          isLoading = false;
        });
      }
    }
  }

  void _onChipTapped(int index) async {
    if (selectedIndex == index) return;

    setState(() {
      selectedIndex = index;
      isLoading = true;
    });

    final query = filterChips[index]['query']!;
    await _loadRestaurants(query: query);
  }

  Future<void> toggleFavorite(Map<String, dynamic> item) async {
    try {
      final id = item['id'].toString();
      final isFav = await FavoriteService.isFavorite(id, 'articles');

      if (isFav) {
        await FavoriteService.removeFavorite(id, 'articles');
        setState(() => favoriteIds.remove(id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dihapus dari favorit'),
            duration: Duration(seconds: 1),
          ),
        );
      } else {
        final fav = FavoriteItem.fromJson(item, 'articles');
        await FavoriteService.addFavorite(fav);
        setState(() => favoriteIds.add(id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ditambahkan ke favorit'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await SessionManager.clearSession();
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor:  Color.fromARGB(255, 119, 69, 7),
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Hai, ${widget.username}!',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border, size: 28),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const FavoritePage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, size: 28),
            onPressed: () => _handleLogout(context),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 131, 75, 10),
              Color.fromARGB(255, 255, 227, 189),
            ],
          ),
        ),
        child: Column(
          children: [
            // CHIP FILTER HORIZONTAL
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: filterChips.asMap().entries.map((entry) {
                    int idx = entry.key;
                    String name = entry.value['name']!;
                    bool isSelected = selectedIndex == idx;

                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: FilterChip(
                        label: Text(
                          isSelected && idx == 0 ? ' Semua' : ' $name',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                        selected: isSelected,
                        showCheckmark:
                            isSelected && idx == 0, // centang hanya di "Semua"
                        checkmarkColor: Colors.white,
                        selectedColor: const Color(0xFFFF9800), // oranye aktif
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFFFF9800)
                                : Colors.grey.shade300,
                            width: 1.5,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        onSelected: (_) => _onChipTapped(idx),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Jumlah hasil
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${filteredItems.length} restoran ditemukan',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Daftar Restoran
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : errorMessage.isNotEmpty
                  ? Center(
                      child: Text(
                        errorMessage,
                        style: const TextStyle(color: Colors.white),
                      ),
                    )
                  : filteredItems.isEmpty
                  ? const Center(
                      child: Text(
                        'Tidak ada restoran di kategori ini',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () => _loadRestaurants(),
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final item = filteredItems[index];
                          final itemId = item['id'].toString();

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            color: Colors.white.withOpacity(0.75),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailPage(
                                      id: itemId,
                                      name: item['name'],
                                    ),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (item['pictureId'] != null)
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(16),
                                      ),
                                      child: Image.network(
                                        'https://restaurant-api.dicoding.dev/images/medium/${item['pictureId']}',
                                        height: 200,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          height: 200,
                                          color: Colors.grey[300],
                                          child: const Icon(
                                            Icons.broken_image,
                                            size: 60,
                                          ),
                                        ),
                                      ),
                                    ),
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item['name'] ?? 'Unknown',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: Color.fromARGB(255,119,69,7),
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.location_on,
                                              size: 14,
                                              color: Colors.grey[600],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              item['city'] ?? '-',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.star,
                                              size: 14,
                                              color: const Color.fromARGB(
                                                255,
                                                200,
                                                200,
                                                14,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${item['rating'] ?? '-'}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            const Spacer(),
                                            IconButton(
                                              icon: Icon(
                                                favoriteIds.contains(itemId)
                                                    ? Icons.favorite
                                                    : Icons.favorite_border,
                                                color:
                                                    favoriteIds.contains(itemId)
                                                    ? Colors.red
                                                    : Colors.grey[600],
                                              ),
                                              onPressed: () =>
                                                  toggleFavorite(item),
                                            ),
                                            const Icon(
                                              Icons.arrow_forward_ios,
                                              size: 16,
                                              color: Color(0xFF2E7D32),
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
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
