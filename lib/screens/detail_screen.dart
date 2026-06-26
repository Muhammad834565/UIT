import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

class DetailScreen extends StatefulWidget {
  final dynamic meal;
  final bool isFavorited;
  final VoidCallback onHeartTap;

  const DetailScreen({
    super.key,
    required this.meal,
    this.isFavorited = false,
    required this.onHeartTap,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late bool _isFavorited;
  late Map<String, dynamic> _mealData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isFavorited = widget.isFavorited;
    _mealData = Map<String, dynamic>.from(widget.meal);
    
    // If the meal data doesn't have instructions, we probably only have minimal data.
    // Let's fetch the full details.
    if (_mealData['strInstructions'] == null || _mealData['strInstructions'].toString().isEmpty) {
      _fetchFullMealDetails();
    }
  }

  Future<void> _fetchFullMealDetails() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final id = _mealData['idMeal'];
      final response = await http.get(Uri.parse('https://www.themealdb.com/api/json/v1/1/lookup.php?i=$id'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['meals'] != null && data['meals'].isNotEmpty) {
          setState(() {
            _mealData = data['meals'][0];
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching meal details: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  List<String> getIngredients() {
    List<String> ingredients = [];
    for (int i = 1; i <= 20; i++) {
      final ingredient = _mealData["strIngredient$i"];
      final measure = _mealData["strMeasure$i"];
      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        ingredients.add("$ingredient - $measure");
      }
    }
    return ingredients;
  }

  void _handleHeartTap() {
    setState(() {
      _isFavorited = !_isFavorited;
    });
    widget.onHeartTap();
  }

  @override
  Widget build(BuildContext context) {
    final ingredients = getIngredients();
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor = isDark ? const Color(0xFF0F1117) : const Color(0xFFF4F6FB);
    final Color cardColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1A1A2E);
    final Color subTextColor = isDark ? Colors.white70 : Colors.black87;
    final Color borderColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Background image
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.45,
            child: Image.network(
              _mealData["strMealThumb"] ?? '',
              fit: BoxFit.cover,
            ),
          ),
          // Gradient overlay on image
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.45,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0x44000000),
                    bgColor,
                  ],
                  stops: const [0.3, 1.0],
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // App Bar (Back & Heart)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: const Icon(Icons.arrow_back_ios_new_rounded,
                                color: Colors.white, size: 18),
                          ),
                        ),
                        GestureDetector(
                          onTap: _handleHeartTap,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.white24),
                            ),
                            child: Icon(
                              _isFavorited ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              color: _isFavorited ? const Color(0xFFFF6B6B) : Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(
                      height: MediaQuery.of(context).size.height * 0.22),

                  // Content or Loader
                  if (_isLoading)
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 40),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: cardColor,
                          shape: BoxShape.circle,
                        ),
                        child: const CircularProgressIndicator(color: Color(0xFFFF6B6B)),
                      ),
                    )
                  else ...[
                    // Info Card
                    Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: borderColor),
                      boxShadow: isDark ? [] : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badges
                        Row(
                          children: [
                            if (_mealData["strCategory"] != null)
                              _Badge(
                                label: _mealData["strCategory"],
                                color: const Color(0xFFFF6B6B),
                              ),
                            if (_mealData["strCategory"] != null)
                              const SizedBox(width: 8),
                            if (_mealData["strArea"] != null)
                              _Badge(
                                label: _mealData["strArea"],
                                color: const Color(0xFF4E9CFF),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _mealData["strMeal"] ?? 'Recipe',
                          style: GoogleFonts.poppins(
                            color: textColor,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Ingredients Card
                  _SectionCard(
                    title: "🥗 Ingredients",
                    cardColor: cardColor,
                    borderColor: borderColor,
                    textColor: textColor,
                    child: Column(
                      children: ingredients
                          .map(
                            (ingredient) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0xFFFF6B6B),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      ingredient,
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: subTextColor,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Instructions Card
                  _SectionCard(
                    title: "👨‍🍳 Instructions",
                    cardColor: cardColor,
                    borderColor: borderColor,
                    textColor: textColor,
                    child: Text(
                      _mealData["strInstructions"] ?? "No instructions provided.",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: subTextColor,
                        height: 1.7,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ],
            ),
          ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Color cardColor;
  final Color borderColor;
  final Color textColor;

  const _SectionCard({
    required this.title,
    required this.child,
    required this.cardColor,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: Theme.of(context).brightness == Brightness.light ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ] : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
