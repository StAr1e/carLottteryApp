import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/lottery_service.dart';
import '../models/car.dart';
import '../widgets/car_card.dart'; // CarCard now internally uses CarImageHoverZoom
import 'winners_page.dart';
import 'profile_page.dart';
import 'settings_page.dart';
import 'create_lottery_page.dart';
import 'go_live_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  // Helper for soft gold color
  final Color _softGold = const Color(0xFFE5B951);
  final Color _darkBackground = const Color(0xFF121212); 

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {}); // Forces a rebuild to show/hide the clear button
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // --- Widget Builders for Home Content ---

  Widget _buildHomeContent(BuildContext context, LotteryService service, Color onSurfaceColor, Color cardSurfaceColor, bool isDarkMode) {
    return CustomScrollView(
      slivers: [
        // 1. Search Bar Sliver
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                boxShadow: isDarkMode 
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (query) => service.searchCars(query),
                style: TextStyle(color: onSurfaceColor),
                decoration: InputDecoration(
                  hintText: 'Search luxury cars...',
                  hintStyle: TextStyle(
                    color: onSurfaceColor.withOpacity(0.5),
                  ),
                  prefixIcon: Icon(Icons.search, color: _softGold),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: onSurfaceColor.withOpacity(0.6)),
                          onPressed: () {
                            _searchController.clear();
                            service.searchCars('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: cardSurfaceColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                ),
              ),
            ),
          ),
        ),

        // 2. Car List/Empty State Sliver
        if (service.cars.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off,
                      size: 80,
                      color: onSurfaceColor.withOpacity(0.15)),
                  const SizedBox(height: 24),
                  Text(
                    'No cars found',
                    style: GoogleFonts.lato(
                      color: onSurfaceColor,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try adjusting your search',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: onSurfaceColor.withOpacity(0.7)
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final car = service.cars[index];
                return Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16, top: 0, bottom: 16),
                  child: CarCard(car: car), // CarCard is now responsible for the zoom effect
                );
              },
              childCount: service.cars.length,
            ),
          ),
      ],
    );
  }

  // --- Main Build Method ---

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryBgColor = isDarkMode ? _darkBackground : const Color(0xFFFBFBFB);
    final cardSurfaceColor = isDarkMode ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF);
    final onSurfaceColor = isDarkMode ? Colors.white : Colors.black87;

    final List<Widget> pages = [
      Consumer<LotteryService>(
        builder: (context, service, child) => Scaffold(
          backgroundColor: primaryBgColor,
          appBar: AppBar(
            backgroundColor: primaryBgColor,
            elevation: 0,
            centerTitle: true,
            title: Text(
              'COLLECTION',
              style: GoogleFonts.poppins(
                color: _softGold,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.settings_outlined, color: onSurfaceColor.withOpacity(0.7)),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const SettingsPage())),
              ),
              const SizedBox(width: 8),
            ],
          ),
          
          floatingActionButton: Container(
            decoration: BoxDecoration(
              color: _softGold,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _softGold.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const CreateLotteryPage())),
              backgroundColor: Colors.transparent,
              elevation: 0,
              extendedPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              foregroundColor: Colors.black, 
              icon: const Icon(Icons.add_circle_outline, size: 24),
              label: Text(
                'NEW DRAW',
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          
          body: _buildHomeContent(context, service, onSurfaceColor, cardSurfaceColor, isDarkMode),
        ),
      ),
      const GoLivePage(),
      const WinnersPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cardSurfaceColor.withOpacity(0.98),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.1),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: _softGold,
          unselectedItemColor: onSurfaceColor.withOpacity(0.6),
          selectedLabelStyle:
              GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: GoogleFonts.lato(fontSize: 11),
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.car_rental),
                activeIcon: Icon(Icons.car_rental),
                label: 'Collection'),
            BottomNavigationBarItem(
                icon: Icon(Icons.live_tv_outlined),
                activeIcon: Icon(Icons.live_tv),
                label: 'Go Live'),
            BottomNavigationBarItem(
                icon: Icon(Icons.emoji_events_outlined),
                activeIcon: Icon(Icons.emoji_events),
                label: 'Winners'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile'),
          ],
        ),
      ),
    );
  }
}