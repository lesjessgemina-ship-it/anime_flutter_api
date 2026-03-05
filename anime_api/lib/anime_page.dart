import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AnimePage extends StatefulWidget {
  const AnimePage({super.key});

  @override
  State<AnimePage> createState() => _AnimePageState();
}

class _AnimePageState extends State<AnimePage> {
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> popularList = [];
  List<dynamic> searchResults = [];
  List<dynamic> genresList = [];
  List<Map<String, dynamic>> myList = [];

  bool loadingPopular = false;
  bool loadingSearch = false;
  bool loadingGenres = false;

  String? errorPopular;
  String? errorSearch;

  String selectedType = 'anime';
  String? selectedGenreName;
  int? selectedGenreId;

  int currentIndex = 0;
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    fetchGenres();
    fetchPopular();
  }

  void _onSearchChanged() {
    fetchAnime(query: _searchController.text.trim());
  }

  Future<void> fetchGenres() async {
    setState(() => loadingGenres = true);

    try {
      final endpoint = selectedType == 'manga' || selectedType == 'manhwa'
          ? 'manga'
          : 'anime';

      final res = await http.get(
        Uri.parse('https://api.jikan.moe/v4/genres/$endpoint'),
      );

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        genresList = data['data'] ?? [];
      }
    } catch (_) {}

    setState(() => loadingGenres = false);
  }

  Future<void> fetchPopular() async {
    setState(() {
      loadingPopular = true;
      errorPopular = null;
    });

    try {
      final endpoint = selectedType == 'manga' || selectedType == 'manhwa'
          ? 'manga'
          : 'anime';

      var uri = Uri.parse('https://api.jikan.moe/v4/$endpoint').replace(
        queryParameters: {
          'order_by': 'popularity',
          'sort': 'desc',
          'limit': '25',
          if (selectedGenreId != null) 'genres': selectedGenreId.toString(),
          if (selectedType == 'manhwa') 'type': 'manhwa',
        },
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        popularList = data['data'] ?? [];
      } else {
        errorPopular = 'Failed to load popular.';
      }
    } catch (e) {
      errorPopular = e.toString();
    }

    setState(() => loadingPopular = false);
  }

  Future<void> fetchAnime({String? query}) async {
    setState(() {
      loadingSearch = true;
      errorSearch = null;
    });

    try {
      final endpoint = selectedType == 'manga' || selectedType == 'manhwa'
          ? 'manga'
          : 'anime';

      var params = {
        if (query != null && query.isNotEmpty) 'q': query,
        if (selectedGenreId != null) 'genres': selectedGenreId.toString(),
        if (selectedType == 'manhwa') 'type': 'manhwa',
      };

      final uri = Uri.parse(
        'https://api.jikan.moe/v4/$endpoint',
      ).replace(queryParameters: params);

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        searchResults = data['data'] ?? [];
      } else {
        errorSearch = 'Search failed.';
      }
    } catch (e) {
      errorSearch = e.toString();
    }

    setState(() => loadingSearch = false);
  }

  void addToList(dynamic item) {
    final genres = item['genres'] as List<dynamic>?;
    final genreList = genres?.map((g) => g['name']).join(', ') ?? 'N/A';

    final newItem = {
      'title': item['title'] ?? '',
      'imageUrl': item['images']?['jpg']?['image_url'] ?? '',
      'genres': genreList,
    };

    setState(() => myList.add(newItem));

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${item['title']} added!')));
  }

  void _showDetails(dynamic item) {
    final title = item['title'] ?? '';
    final imageUrl = item['images']?['jpg']?['image_url'] ?? '';
    final synopsis = item['synopsis'] ?? 'No description available.';
    final score = item['score']?.toString() ?? 'N/A';
    final type = item['type'] ?? '';
    final episodes = item['episodes']?.toString() ?? 'N/A';
    final genres = item['genres'] as List<dynamic>?;
    final genreText = genres?.map((g) => g['name']).join(', ') ?? 'N/A';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          minChildSize: 0.3,
          maxChildSize: 0.95,
          builder: (context, controller) {
            return Container(
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF121212) : Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                controller: controller,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (imageUrl.isNotEmpty)
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(imageUrl, height: 180),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Type: $type',
                          style: TextStyle(
                            color: isDarkMode ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Score: $score',
                          style: TextStyle(
                            color: isDarkMode ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Episodes: $episodes',
                          style: TextStyle(
                            color: isDarkMode ? Colors.white70 : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Genres',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      genreText,
                      style: TextStyle(
                        color: isDarkMode ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Synopsis',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      synopsis,
                      style: TextStyle(
                        color: isDarkMode ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF121212)
          : const Color(0xFFF3E8FF),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Anime Explorer",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ).copyWith(color: Colors.white),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => setState(() => isDarkMode = !isDarkMode),
          ),
        ],
      ),
      body: currentIndex == 0 ? _buildHome() : _buildMyList(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        backgroundColor: const Color(0xFF7C3AED),
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        onTap: (i) => setState(() => currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "My List"),
        ],
      ),
    );
  }

  Widget _buildHome() {
    final query = _searchController.text.trim();
    final list = query.isNotEmpty ? searchResults : popularList;

    return Column(
      children: [
        const SizedBox(height: 16),

        // Search Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.grey[900] : Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15),
              ],
            ),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              decoration: InputDecoration(
                hintText: "Search anime, manga...",
                hintStyle: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.black45,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: isDarkMode ? Colors.white70 : Colors.black45,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Type Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: ['anime', 'manga', 'manhwa'].map((type) {
              final selected = selectedType == type;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(type.toUpperCase()),
                  selected: selected,
                  selectedColor: const Color(0xFF7C3AED),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.grey,
                  ),
                  onSelected: (_) {
                    setState(() {
                      selectedType = type;
                      selectedGenreName = null;
                      selectedGenreId = null;
                    });
                    fetchGenres();
                    fetchPopular();
                  },
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 12),

        // Genre Dropdown
        if (!loadingGenres)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String?>(
              value: selectedGenreName,
              decoration: InputDecoration(
                filled: true,
                fillColor: isDarkMode ? Colors.grey[900] : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              hint: Text(
                "Select Genre",
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.black87,
                ),
              ),
              items: [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(
                    "All Genres",
                    style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                ...genresList.map<DropdownMenuItem<String?>>((genre) {
                  return DropdownMenuItem<String?>(
                    value: genre['name'] as String?,
                    child: Text(
                      genre['name'] ?? '',
                      style: TextStyle(
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                  );
                }).toList(),
              ],
              onChanged: (value) {
                setState(() {
                  selectedGenreName = value;

                  if (value == null) {
                    selectedGenreId = null;
                  } else {
                    final match = genresList.firstWhere(
                      (g) => g['name'] == value,
                    );
                    selectedGenreId = match['mal_id'];
                  }
                });

                fetchPopular();
                fetchAnime(query: _searchController.text.trim());
              },
            ),
          ),

        const SizedBox(height: 16),

        Expanded(
          child: loadingPopular || loadingSearch
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final item = list[index];
                    final imageUrl = item['images']?['jpg']?['image_url'] ?? '';
                    final title = item['title'] ?? '';

                    return GestureDetector(
                      onTap: () => _showDetails(item),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            children: [
                              Image.network(
                                imageUrl,
                                height: 220,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                              Container(
                                height: 220,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withOpacity(0.8),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 16,
                                left: 16,
                                right: 16,
                                child: Text(
                                  title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 16,
                                right: 16,
                                child: GestureDetector(
                                  onTap: () => addToList(item),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF7C3AED),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.add,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMyList() {
    return myList.isEmpty
        ? Center(
            child: Text(
              "Your list is empty",
              style: TextStyle(
                fontSize: 18,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: myList.length,
            itemBuilder: (context, index) {
              final item = myList[index];

              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    item['imageUrl'],
                    width: 60,
                    fit: BoxFit.cover,
                  ),
                ),
                title: Text(
                  item['title'],
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                subtitle: Text(
                  item['genres'],
                  style: TextStyle(
                    color: isDarkMode ? Colors.white70 : Colors.black87,
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => setState(() => myList.removeAt(index)),
                ),
              );
            },
          );
  }
}
