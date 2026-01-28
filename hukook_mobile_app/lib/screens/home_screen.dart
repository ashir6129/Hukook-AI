import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:hukook_mobile_app/screens/chat_screen.dart';
import 'package:hukook_mobile_app/screens/vision_screen.dart';
import 'package:hukook_mobile_app/screens/rights_detail_screen.dart';
import 'package:hukook_mobile_app/models/fundamental_right.dart';
import 'package:hukook_mobile_app/theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('HUKOOK AI 🛡️'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FadeInDown(
              child: const Text(
                'Assalam-o-Alaikum,',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.normal, color: Colors.black87),
              ),
            ),
            FadeInDown(
              delay: const Duration(milliseconds: 200),
              child: const Text(
                'Know Your Rights 🇵🇰',
                style: TextStyle(
                  fontSize: 28, 
                  fontWeight: FontWeight.bold,
                  color: HukookTheme.emeraldGreen,
                ),
              ),
            ),
            const SizedBox(height: 30),
            
            // AI Action Cards
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 15,
              crossAxisSpacing: 15,
              children: [
                _ActionCard(
                  title: 'Chat with AI',
                  subtitle: 'Legal Consultant',
                  icon: Icons.chat_bubble_outline,
                  color: HukookTheme.emeraldGreen,
                  onTap: () => Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => const ChatScreen()),
                  ),
                ),
                _ActionCard(
                  title: 'Vision Scan',
                  subtitle: 'Scan Documents',
                  icon: Icons.document_scanner_outlined,
                  color: HukookTheme.lighterGreen,
                  onTap: () => Navigator.push(
                    context, 
                    MaterialPageRoute(builder: (_) => const VisionScreen()),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 40),
            const Text(
              'Fundamental Rights Library',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            
            // Rights List
            _RightsListItem(
              right: FundamentalRight(
                article: 'Article 25',
                title: 'Equality of Citizens',
                description: 'All citizens are equal before law and are entitled to equal protection of law.',
                detailedExplanation: 'This means the state cannot discriminate against you based on your gender, religion, or background. Everyone has the same legal weight when standing in court.',
                icon: Icons.balance,
                examples: [
                  'Equal job opportunities for men and women.',
                  'No one is above the law, regardless of status.',
                  'Protection against discriminatory laws.'
                ],
              ),
            ),
            _RightsListItem(
              right: FundamentalRight(
                article: 'Article 25A',
                title: 'Right to Education',
                description: 'The State shall provide free and compulsory education to all children of the age of five to sixteen years.',
                detailedExplanation: 'Education is now a basic right in Pakistan. The government is legally bound to ensure every child between 5 and 16 is in school without cost.',
                icon: Icons.school_outlined,
                examples: [
                  'Government schools must be accessible.',
                  'Books and basic materials should be provided.',
                  'Parental right to demand schooling.'
                ],
              ),
            ),
            _RightsListItem(
              right: FundamentalRight(
                article: 'Article 19',
                title: 'Freedom of Speech',
                description: 'Every citizen shall have the right to freedom of speech and expression...',
                detailedExplanation: 'You have the right to voice your opinion and share information. However, this must be done responsibly without harming the glory of Islam or national security.',
                icon: Icons.record_voice_over_outlined,
                examples: [
                  'Right to peaceful protest.',
                  'Freedom of the press and journalism.',
                  'Expressing dissent against policies.'
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FadeInUp(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RightsListItem extends StatelessWidget {
  final FundamentalRight right;

  const _RightsListItem({
    required this.right,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => RightsDetailScreen(right: right)),
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: HukookTheme.emeraldGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(right.icon, color: HukookTheme.emeraldGreen),
        ),
        title: Text('${right.article}: ${right.title}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black)),
        subtitle: Text(right.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: HukookTheme.emeraldGreen),
      ),
    );
  }
}
