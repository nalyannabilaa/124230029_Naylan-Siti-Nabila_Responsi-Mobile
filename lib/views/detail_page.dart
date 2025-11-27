import 'package:flutter/material.dart';
import '../service/api_service.dart';
import '../service/favorite_service.dart';
import '../model/favorite_model.dart';

class DetailPage extends StatefulWidget {
  final String id;
  final String name;

  const DetailPage({super.key, required this.id, required this.name});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Map<String, dynamic>? detail;
  bool isLoading = true;
  String errorMessage = '';
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    loadDetail();
    checkFavoriteStatus();
  }

  Future<void> loadDetail() async {
    try {
      final data = await ApiService.getDetail(widget.id);
      setState(() {
        detail = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> checkFavoriteStatus() async {
    final fav = await FavoriteService.isFavorite(widget.id, 'articles');
    if (mounted) setState(() => isFavorite = fav);
  }

  Future<void> toggleFavorite() async {
    try {
      if (isFavorite) {
        await FavoriteService.removeFavorite(widget.id, 'articles');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dihapus dari favorit'),
            duration: Duration(seconds: 1),
          ),
        );
      } else {
        final favoriteItem = FavoriteItem.fromJson(detail!, 'articles');
        await FavoriteService.addFavorite(favoriteItem);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ditambahkan ke favorit'),
            duration: Duration(seconds: 1),
          ),
        );
      }
      setState(() => isFavorite = !isFavorite);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255,119,69,7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.name,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.white,
              size: 30,
            ),
            onPressed: toggleFavorite,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 119, 69, 7),
              Color.fromARGB(255, 255, 227, 189),
            ],
          ),
        ),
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
            : detail == null
            ? const Center(
                child: Text(
                  'Data tidak ditemukan',
                  style: TextStyle(color: Colors.white),
                ),
              )
            : SingleChildScrollView(
                child: Column(
                  children: [
                    // Gambar besar
                    if (detail!['pictureId'] != null)
                      Container(
                        height: 320,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(
                              'https://restaurant-api.dicoding.dev/images/large/${detail!['pictureId']}',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),

                    // Card utama dengan rounded corner besar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Nama restoran
                            Text(
                              detail!['name'],
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 119, 69, 7),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Rating & Lokasi
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 24,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${detail!['rating']}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Icon(
                                  Icons.location_on,
                                  color: Colors.grey[600],
                                  size: 20,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    detail!['city'],
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              detail!['address'],
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 30),

                            // Deskripsi
                            Text(
                              detail!['description'],
                              style: const TextStyle(
                                fontSize: 15,
                                height: 1.7,
                                color: Colors.black87,
                              ),
                              textAlign: TextAlign.justify,
                            ),
                            const SizedBox(height: 30),

                            // Menu Makanan
                            const Text(
                              'Menu Makanan:',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children:
                                  (detail!['menus']['foods'] as List<dynamic>)
                                      .map(
                                        (food) => Chip(
                                          label: Text(
                                            food['name'],
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                          backgroundColor: const Color(
                                            0xFFFFF3E0,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                          shape: const StadiumBorder(
                                            side: BorderSide(
                                              color: Color(0xFFFFCC80),
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                            ),

                            const SizedBox(height: 30),

                            // Menu Minuman
                            const Text(
                              'Menu Minuman:',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children:
                                  (detail!['menus']['drinks'] as List<dynamic>)
                                      .map(
                                        (drink) => Chip(
                                          label: Text(
                                            drink['name'],
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                          backgroundColor: const Color(
                                            0xFFE3F2FD,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                          shape: const StadiumBorder(
                                            side: BorderSide(
                                              color: Color(0xFF90CAF9),
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                            ),

                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
      ),
    );
  }
}
