import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SocialMediaScreen extends StatelessWidget {
  const SocialMediaScreen({super.key});

  final List<_SocialMediaLink> socialLinks = const [
    _SocialMediaLink(
      name: 'Facebook',
      url: 'https://facebook.com/yourpage',
      icon: FontAwesomeIcons.facebook,
      color: Color(0xFF1877F2),
    ),
    _SocialMediaLink(
      name: 'Instagram',
      url: 'https://instagram.com/yourprofile',
      icon: FontAwesomeIcons.instagram,
      color: Color(0xFFC13584),
    ),
    _SocialMediaLink(
      name: 'WhatsApp',
      url: 'https://wa.me/1234567890',
      icon: FontAwesomeIcons.whatsapp,
      color: Color(0xFF25D366),
    ),
    _SocialMediaLink(
      name: 'Twitter / X',
      url: 'https://twitter.com/yourhandle',
      icon: FontAwesomeIcons.xTwitter,
      color: Colors.black,
    ),
    _SocialMediaLink(
      name: 'YouTube',
      url: 'https://youtube.com/yourchannel',
      icon: FontAwesomeIcons.youtube,
      color: Color(0xFFFF0000),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          itemCount: socialLinks.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 4 / 3,
          ),
          itemBuilder: (context, index) {
            final link = socialLinks[index];
            return GestureDetector(
              onTap: () => _launchURL(link.url),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: link.color.withOpacity(0.1),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FaIcon(link.icon, size: 36, color: link.color),
                      const SizedBox(height: 12),
                      Text(
                        link.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: link.color,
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
    );
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _SocialMediaLink {
  final String name;
  final String url;
  final IconData icon;
  final Color color;

  const _SocialMediaLink({
    required this.name,
    required this.url,
    required this.icon,
    required this.color,
  });
}
