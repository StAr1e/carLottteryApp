import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class GoLivePage extends StatelessWidget {
  const GoLivePage({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  void _shareToFacebook() {
    _launchURL('https://www.facebook.com/sharer/sharer.php?u=https://baluchdev.com');
  }

  void _shareToInstagram() {
    _launchURL('https://www.instagram.com/');
  }

  void _shareToTikTok() {
    _launchURL('https://www.tiktok.com/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'GO LIVE',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).primaryColor),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.live_tv,
              size: 80,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(height: 24),
            Text(
              'Share Your Lottery',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 28),
            ),
            const SizedBox(height: 12),
            Text(
              'Go live and share your lottery draw on social media',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 48),
            _buildSocialButton(
              context,
              icon: Icons.facebook,
              label: 'Share on Facebook',
              color: const Color(0xFF1877F2),
              onTap: _shareToFacebook,
            ),
            const SizedBox(height: 16),
            _buildSocialButton(
              context,
              icon: Icons.camera_alt,
              label: 'Share on Instagram',
              color: const Color(0xFFE4405F),
              onTap: _shareToInstagram,
            ),
            const SizedBox(height: 16),
            _buildSocialButton(
              context,
              icon: Icons.music_note,
              label: 'Share on TikTok',
              color: Colors.black,
              onTap: _shareToTikTok,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Share your lottery to reach more participants and increase excitement!',
                      style: Theme.of(context).textTheme.bodySmall,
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

  Widget _buildSocialButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }
}
