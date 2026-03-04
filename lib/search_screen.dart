import 'package:flutter/material.dart';
import 'home_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final Color _primaryRed = const Color(0xFFB70D0D);
  final Color _inactiveGray = const Color(0xFF777777);
  final Color _lightGrayText = const Color(0xFFC4C4C4);
  final TextEditingController _searchController = TextEditingController();

  final List<String> _suggestions = [
    "lightning",
    "Aesthetic",
    "Nature",
    "Mood",
    "House",
    "Sky",
    "City",
    "Travel",
    "Road",
    "Animals"
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Search Bar Input
                  Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: _primaryRed,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.white, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            autofocus: true,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (value) {
                              if (value.trim().isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        HomeScreen(searchQuery: value.trim()),
                                  ),
                                );
                              }
                            },
                            style: const TextStyle(
                                color: Colors.white, fontSize: 18),
                            cursorColor: Colors.white,
                            decoration: const InputDecoration(
                              hintText: "Search....",
                              hintStyle: TextStyle(
                                  color: Colors.white70, fontSize: 18),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close,
                              color: Colors.white, size: 28),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Suggestions List
                  Expanded(
                    child: ListView.builder(
                      // Removed the +1 so it only shows the suggestions
                      itemCount: _suggestions.length,
                      itemBuilder: (context, index) {
                        // Removed the "Clear" logic block from here

                        final isDarkText = index < 7;
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => HomeScreen(
                                    searchQuery: _suggestions[index]),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12.0),
                            child: Text(
                              _suggestions[index],
                              style: TextStyle(
                                  fontSize: 18,
                                  color: isDarkText
                                      ? Colors.black87
                                      : _lightGrayText),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
