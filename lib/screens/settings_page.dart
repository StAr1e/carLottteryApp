import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; 
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/lottery_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  final Color _softGold = const Color(0xFFE5B951);
  final Color _darkBackground = const Color(0xFF121212); 

  // Placeholder function for launching URLs (requires url_launcher package)
  void _launchURL(String url) async {
    // Implement actual URL launching logic here using 'package:url_launcher/url_launcher.dart'
    debugPrint('Attempting to launch URL: $url');
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryBgColor = isDarkMode ? _darkBackground : const Color(0xFFFBFBFB);
    final cardSurfaceColor = isDarkMode ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF);
    final onSurfaceColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: primaryBgColor, 
      appBar: AppBar(
        backgroundColor: Colors.transparent, 
        elevation: 0,
        leading: BackButton(color: onSurfaceColor.withOpacity(0.7)), 
        title: Text(
          'SETTINGS',
          style: GoogleFonts.poppins( 
            color: _softGold,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionHeader(context, 'APPEARANCE', onSurfaceColor), 
          AnimatedBuilder(
            animation: themeProvider,
            builder: (context, _) {
              return SwitchListTile(
                title: Text('Dark Mode', style: TextStyle(color: onSurfaceColor)),
                subtitle: Text('Toggle luxury dark theme', style: TextStyle(color: onSurfaceColor.withOpacity(0.7))),
                value: themeProvider.themeMode == ThemeMode.dark,
                activeColor: _softGold, 
                onChanged: (value) => themeProvider.toggleTheme(value),
                secondary: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode, color: onSurfaceColor.withOpacity(0.7)),
              );
            },
          ),
          Divider(height: 40, color: onSurfaceColor.withOpacity(0.1)), 
          _buildSectionHeader(context, 'LEGAL', onSurfaceColor),
          ListTile(
            leading: Icon(Icons.privacy_tip_outlined, color: onSurfaceColor.withOpacity(0.7)),
            title: Text('Privacy Policy', style: TextStyle(color: onSurfaceColor)),
            trailing: Icon(Icons.arrow_forward_ios, size: 16, color: onSurfaceColor.withOpacity(0.5)),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.description_outlined, color: onSurfaceColor.withOpacity(0.7)),
            title: Text('Terms of Service', style: TextStyle(color: onSurfaceColor)),
            trailing: Icon(Icons.arrow_forward_ios, size: 16, color: onSurfaceColor.withOpacity(0.5)),
            onTap: () {},
          ),
          Divider(height: 40, color: onSurfaceColor.withOpacity(0.1)),
          _buildSectionHeader(context, 'DEVELOPER', onSurfaceColor),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardSurfaceColor, 
              borderRadius: BorderRadius.circular(16), 
              boxShadow: [ 
                BoxShadow(
                  color: Colors.black.withOpacity(isDarkMode ? 0.2 : 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(color: onSurfaceColor.withOpacity(0.05)), 
            ),
            child: Column(
              children: [
                // 1. Fixed: Developer Logo in Circle Shape (Only using AssetImage)
                CircleAvatar(
                  radius: 40, 
                  backgroundColor: _softGold.withOpacity(0.2), 
                  backgroundImage: const AssetImage(
                    'assets/logo.jpg', // Use your main logo path
                  ),
                  onBackgroundImageError: (exception, stackTrace) {
                    debugPrint('Developer image failed to load: $exception');
                  },
                 
                ),
                // End Fix
                
                const SizedBox(height: 16),
                Text(
                  'StAr1e',
                  style: GoogleFonts.poppins( 
                    fontSize: 22, 
                    fontWeight: FontWeight.bold,
                    color: onSurfaceColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Version 2.0.1', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: onSurfaceColor.withOpacity(0.6))),
                const SizedBox(height: 16),
                
                // 2. Updated: GitHub and LinkedIn Asset Icons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // GitHub Icon
                    _buildSocialMediaIcon(
                      context: context,
                      imageAssetPath: 'assets/git.jpg', // <<< USING ASSET
                      url: 'https://github.com/BaluchDevPlaceholder',
                      tooltip: 'GitHub',
                      isDarkMode: isDarkMode,
                    ),
                    const SizedBox(width: 24),
                    // LinkedIn Icon
                    _buildSocialMediaIcon(
                      context: context,
                      imageAssetPath: 'assets/link.jpg', // <<< USING ASSET
                      url: 'https://linkedin.com/in/BaluchDevPlaceholder',
                      tooltip: 'LinkedIn',
                      isDarkMode: isDarkMode,
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                Text(
                  'Crafting premium digital experiences.', 
                  textAlign: TextAlign.center,
                  style: TextStyle(color: onSurfaceColor.withOpacity(0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper function to build a circular social media icon from a local Asset
  Widget _buildSocialMediaIcon({
    required BuildContext context,
    required String imageAssetPath,
    required String url,
    required String tooltip,
    required bool isDarkMode,
  }) {
    return GestureDetector(
      onTap: () => _launchURL(url),
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDarkMode ? Colors.white : Theme.of(context).colorScheme.surface, // Background for the logo
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset( // Changed to Image.asset
              imageAssetPath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to a generic icon if the local asset is missing
                return Icon(
                  Icons.link,
                  color: _softGold,
                  size: 20,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, Color onSurfaceColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 16),
      child: Text(
        title,
        style: GoogleFonts.lato( 
          color: onSurfaceColor.withOpacity(0.8),
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}