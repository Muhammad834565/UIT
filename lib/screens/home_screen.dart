import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import '../services/auth_service.dart';
import '../services/favorites_service.dart';
import '../services/theme_service.dart';
import 'detail_screen.dart';

// ─────────────────────────────────────────────────────────────
// HOME SCREEN
// ─────────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List _meals = [];
  List _filtered = [];
  bool _loading = true;
  int _catIndex = 0;
  final _searchCtrl = TextEditingController();

  static const _categories = [
    {'label': 'All',        'icon': Icons.grid_view_rounded},
    {'label': 'Chicken',    'icon': Icons.set_meal_rounded},
    {'label': 'Beef',       'icon': Icons.lunch_dining_rounded},
    {'label': 'Pasta',      'icon': Icons.ramen_dining_rounded},
    {'label': 'Dessert',    'icon': Icons.icecream_rounded},
    {'label': 'Vegetarian', 'icon': Icons.eco_rounded},
    {'label': 'Seafood',    'icon': Icons.water_outlined},
    {'label': 'Lamb',       'icon': Icons.restaurant_rounded},
  ];

  // ── Theme helpers ───────────────────────────────────────────
  bool get _dark => Theme.of(context).brightness == Brightness.dark;

  Color get _bg      => _dark ? const Color(0xFF0F1117) : const Color(0xFFF4F6FB);
  Color get _cardBg  => _dark ? const Color(0xFF1A1A2E) : Colors.white;
  Color get _text    => _dark ? Colors.white : const Color(0xFF1A1A2E);
  Color get _subtext => _dark ? Colors.white54 : Colors.black45;
  Color get _border  => _dark
      ? Colors.white.withValues(alpha: 0.09)
      : Colors.black.withValues(alpha: 0.07);
  Color get _fieldFill => _dark
      ? Colors.white.withValues(alpha: 0.07)
      : Colors.white;

  // ── Data ────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _fetchAll();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchAll() async {
    final letters = 'abcdefghijklmnopqrstuvwxyz'.split('');
    final all = <dynamic>[];
    try {
      for (final l in letters) {
        final res = await http.get(Uri.parse(
            'https://www.themealdb.com/api/json/v1/1/search.php?f=$l'));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          if (data['meals'] != null) all.addAll(data['meals']);
        }
      }
      if (mounted) {
        setState(() {
          _meals = all;
          _filtered = all;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSearch(String q) => _applyFilters(q, _catIndex);
  void _onCategory(int i) => _applyFilters(_searchCtrl.text, i);

  void _applyFilters(String q, int catIdx) {
    setState(() {
      _catIndex = catIdx;
      _filtered = _meals.where((m) {
        final matchSearch =
            m['strMeal'].toLowerCase().contains(q.toLowerCase());
        final matchCat = catIdx == 0 ||
            (m['strCategory'] ?? '')
                .toLowerCase()
                .contains(_categories[catIdx]['label']
                    .toString()
                    .toLowerCase());
        return matchSearch && matchCat;
      }).toList();
    });
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // ── Favorites ────────────────────────────────────────────────

  void _handleHeart(BuildContext ctx, dynamic meal) async {
    final user = AuthService.currentUser;
    if (user == null) {
      _showSignInPrompt(ctx);
      return;
    }
    try {
      await FavoritesService.toggleFavorite(
          user.email, Map<String, dynamic>.from(meal));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          content: Text('Could not update favorites: $e',
              style: GoogleFonts.poppins(fontSize: 13)),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      }
    }
  }

  // ── Modals ───────────────────────────────────────────────────

  void _showSignInPrompt(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      backgroundColor: _cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(28, 12, 28, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // handle
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: _dark ? Colors.white24 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // icon
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite_rounded,
                  color: Colors.white, size: 32),
            ),
            const SizedBox(height: 18),
            Text(
              'Save Your Favourites',
              style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w700, color: _text),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to save recipes and access them from anywhere, any time.',
              textAlign: TextAlign.center,
              style:
                  GoogleFonts.poppins(fontSize: 14, color: _subtext, height: 1.5),
            ),
            const SizedBox(height: 28),
            // Sign In button
            GestureDetector(
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(ctx, '/login');
              },
              child: Container(
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B6B), Color(0xFFFF8E53)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF6B6B).withValues(alpha: 0.32),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: Text('Sign In',
                      style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Maybe Later',
                  style: GoogleFonts.poppins(
                      fontSize: 14, color: _subtext)),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileMenu(BuildContext ctx) {
    final user = AuthService.currentUser;

    showModalBottomSheet(
      context: ctx,
      backgroundColor: _cardBg,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // handle
            Container(
              width: 40, height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: _dark ? Colors.white24 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Avatar
            CircleAvatar(
              radius: 38,
              backgroundColor: const Color(0xFFFF6B6B),
              child: Text(
                (user?.name.isNotEmpty == true)
                    ? user!.name[0].toUpperCase()
                    : 'G',
                style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              user?.name ?? 'Guest User',
              style: GoogleFonts.poppins(
                  color: _text, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              user?.email ?? 'Not signed in',
              style: GoogleFonts.poppins(color: _subtext, fontSize: 13),
            ),
            const SizedBox(height: 22),

            // ── Theme Toggle ────────────────────────────────
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                color: _dark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _border),
              ),
              child: Row(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Icon(
                      _dark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      key: ValueKey(_dark),
                      color: const Color(0xFFFF8E53),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _dark ? 'Dark Mode' : 'Light Mode',
                      style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: _text),
                    ),
                  ),
                  // ValueListenableBuilder keeps the switch in sync
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: ThemeService.themeNotifier,
                    builder: (_, mode, __) => Switch.adaptive(
                      value: mode == ThemeMode.dark,
                      onChanged: (_) {
                        Navigator.pop(ctx); // close sheet first
                        ThemeService.toggleTheme();
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // ── Sign In / Sign Out ──────────────────────────
            if (user != null) ...[
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                leading:
                    const Icon(Icons.logout_rounded, color: Colors.redAccent),
                title: Text('Sign Out',
                    style: GoogleFonts.poppins(color: _text, fontSize: 15)),
                onTap: () {
                  AuthService.signOut();
                  Navigator.pop(ctx);
                  Navigator.pushReplacementNamed(ctx, '/');
                },
              ),
            ] else ...[
              ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                leading: const Icon(Icons.login_rounded,
                    color: Color(0xFFFF6B6B)),
                title: Text('Sign In',
                    style: GoogleFonts.poppins(color: _text, fontSize: 15)),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.pushNamed(ctx, '/login');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Build ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    return StreamBuilder<Set<String>>(
      // If logged in, subscribe to real-time Firestore favorites.
      // If guest, emit an empty set so the grid still renders.
      stream: user != null
          ? FavoritesService.watchFavoriteIds(user.email)
          : Stream.value(<String>{}),
      builder: (ctx, favSnap) {
        final favIds = favSnap.data ?? {};

        return Scaffold(
          backgroundColor: _bg,
          body: CustomScrollView(
            slivers: [
              // ─── App Bar ─────────────────────────────────
              SliverAppBar(
                expandedHeight: 145,
                pinned: true,
                backgroundColor: _bg,
                elevation: 0,
                shadowColor: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: Container(
                    decoration: BoxDecoration(
                      color: _cardBg,
                      border: Border(
                        bottom: BorderSide(color: _border, width: 1),
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Row: greeting + icons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$_greeting,',
                                      style: GoogleFonts.poppins(
                                          color: _subtext, fontSize: 14),
                                    ),
                                    Text(
                                      user?.name ?? 'Guest',
                                      style: GoogleFonts.poppins(
                                        color: _text,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    // Favorites Icon
                                    GestureDetector(
                                      onTap: () {
                                        if (user == null) {
                                          _showSignInPrompt(context);
                                        } else {
                                          Navigator.pushNamed(context, '/favorites');
                                        }
                                      },
                                      child: _AppBarBtn(
                                        icon: Icons.favorite_border_rounded,
                                        dark: _dark,
                                        iconColor: const Color(0xFFFF6B6B),
                                        border: _border,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    // Profile avatar
                                    GestureDetector(
                                      onTap: () => _showProfileMenu(context),
                                      child: Container(
                                        width: 44,
                                        height: 44,
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(colors: [
                                            Color(0xFFFF6B6B),
                                            Color(0xFFFF8E53),
                                          ]),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            (user?.name.isNotEmpty == true)
                                                ? user!.name[0].toUpperCase()
                                                : 'G',
                                            style: GoogleFonts.poppins(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Search field
                            Container(
                              height: 50,
                              decoration: BoxDecoration(
                                color: _fieldFill,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: _border),
                                boxShadow: _dark
                                    ? null
                                    : [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.05),
                                          blurRadius: 8,
                                        )
                                      ],
                              ),
                              child: TextField(
                                controller: _searchCtrl,
                                onChanged: _onSearch,
                                style: GoogleFonts.poppins(
                                    color: _text, fontSize: 14),
                                decoration: InputDecoration(
                                  hintText: 'Search for a recipe…',
                                  hintStyle: GoogleFonts.poppins(
                                      color: _dark
                                          ? Colors.white30
                                          : Colors.black38,
                                      fontSize: 14),
                                  prefixIcon: Icon(Icons.search_rounded,
                                      color: _dark
                                          ? Colors.white38
                                          : Colors.black38,
                                      size: 22),
                                  border: InputBorder.none,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ─── Category chips ───────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: SizedBox(
                    height: 44,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _categories.length,
                      itemBuilder: (_, i) {
                        final sel = _catIndex == i;
                        return GestureDetector(
                          onTap: () => _onCategory(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 10),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: sel
                                  ? const LinearGradient(colors: [
                                      Color(0xFFFF6B6B),
                                      Color(0xFFFF8E53),
                                    ])
                                  : null,
                              color: sel
                                  ? null
                                  : (_dark
                                      ? Colors.white.withValues(alpha: 0.07)
                                      : Colors.white),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: sel ? Colors.transparent : _border,
                              ),
                              boxShadow: (!_dark && !sel)
                                  ? [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.04),
                                        blurRadius: 4,
                                      )
                                    ]
                                  : null,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _categories[i]['icon'] as IconData,
                                  color: sel ? Colors.white : _subtext,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _categories[i]['label'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    fontWeight: sel
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: sel ? Colors.white : _subtext,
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
              ),

              // ─── Section header ───────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _loading
                            ? 'Loading recipes…'
                            : '${_filtered.length} Recipes Found',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _text,
                        ),
                      ),
                      Text(
                        'See all',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: const Color(0xFFFF8E53),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Grid / Loading / Empty ───────────────────
              if (_loading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFFFF6B6B)),
                  ),
                )
              else if (_filtered.isEmpty)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded,
                            color: _subtext, size: 60),
                        const SizedBox(height: 12),
                        Text('No recipes found',
                            style: GoogleFonts.poppins(
                                color: _subtext, fontSize: 16)),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (_, idx) {
                        final meal = _filtered[idx];
                        final mealId = meal['idMeal']?.toString() ?? '';
                        return _RecipeCard(
                          meal: meal,
                          isFavorited: favIds.contains(mealId),
                          onHeartTap: () =>
                              _handleHeart(context, meal),
                        );
                      },
                      childCount: _filtered.length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HELPER WIDGET — AppBar icon button
// ─────────────────────────────────────────────────────────────

class _AppBarBtn extends StatelessWidget {
  final IconData icon;
  final bool dark;
  final Color iconColor;
  final Color border;

  const _AppBarBtn({
    required this.icon,
    required this.dark,
    required this.iconColor,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: dark
            ? Colors.white.withValues(alpha: 0.07)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Icon(icon, color: iconColor, size: 22),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// RECIPE CARD
// ─────────────────────────────────────────────────────────────

class _RecipeCard extends StatefulWidget {
  final dynamic meal;
  final bool isFavorited;
  final VoidCallback onHeartTap;

  const _RecipeCard({
    required this.meal,
    required this.isFavorited,
    required this.onHeartTap,
  });

  @override
  State<_RecipeCard> createState() => _RecipeCardState();
}

class _RecipeCardState extends State<_RecipeCard>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;
  late AnimationController _heartCtrl;
  late Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _heartCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      lowerBound: 0.8,
      upperBound: 1.0,
      value: 1.0,
    );
    _heartScale = _heartCtrl;
  }

  @override
  void didUpdateWidget(_RecipeCard old) {
    super.didUpdateWidget(old);
    if (old.isFavorited != widget.isFavorited) {
      // Pulse animation on toggle
      _heartCtrl.reverse().then((_) => _heartCtrl.forward());
    }
  }

  @override
  void dispose() {
    _heartCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => DetailScreen(
                  meal: widget.meal,
                  isFavorited: widget.isFavorited,
                  onHeartTap: widget.onHeartTap,
                )),
      ),
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                // ── Background image ──────────────────────
                Positioned.fill(
                  child: Image.network(
                    widget.meal['strMealThumb'],
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, prog) {
                      if (prog == null) return child;
                      return Container(
                        color: const Color(0xFF1A1A2E),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFFF6B6B),
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ── Dark gradient overlay ─────────────────
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Color(0xD9000000),
                        ],
                        stops: [0.35, 1.0],
                      ),
                    ),
                  ),
                ),

                // ── Category badge ────────────────────────
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color:
                          const Color(0xFFFF6B6B).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.meal['strCategory'] ?? '',
                      style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white),
                    ),
                  ),
                ),

                // ── Heart button ──────────────────────────
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: widget.onHeartTap,
                    child: ScaleTransition(
                      scale: _heartScale,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.isFavorited
                              ? const Color(0xFFFF6B6B)
                              : Colors.black.withValues(alpha: 0.45),
                          border: Border.all(
                            color: widget.isFavorited
                                ? const Color(0xFFFF6B6B)
                                : Colors.white.withValues(alpha: 0.3),
                            width: 1.2,
                          ),
                          boxShadow: widget.isFavorited
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFFFF6B6B)
                                        .withValues(alpha: 0.5),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  )
                                ]
                              : null,
                        ),
                        child: Icon(
                          widget.isFavorited
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: Colors.white,
                          size: 17,
                        ),
                      ),
                    ),
                  ),
                ),

                // ── Name + area ───────────────────────────
                Positioned(
                  bottom: 12,
                  left: 12,
                  right: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.meal['strMeal'],
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.public_rounded,
                              color: Colors.white54, size: 12),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              widget.meal['strArea'] ?? 'World',
                              style: GoogleFonts.poppins(
                                  color: Colors.white54, fontSize: 11),
                              overflow: TextOverflow.ellipsis,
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
        ),
      ),
    );
  }
}
