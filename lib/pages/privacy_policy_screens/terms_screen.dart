import 'package:flutter/material.dart';
import '../../utils/color.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Terms of Use'),
        backgroundColor: colorPrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSection(
                      title: '1. Acceptance of Terms',
                      content:
                          'By using this app, you agree to these Terms of Use. If you do not agree, do not use the app. We may update these terms from time to time, and your continued use constitutes acceptance of the changes.',
                    ),
                    _buildSection(
                      title: '2. User Accounts',
                      content:
                          'You are responsible for maintaining the confidentiality of your account credentials. You must provide accurate and complete information when creating an account. You are solely responsible for all activities that occur under your account.',
                    ),
                    _buildSection(
                      title: '3. User‑Generated Content',
                      content:
                          'The app allows you to post, upload, share, and interact with content such as photos, videos, comments, stories, and live streams (collectively, "User Content"). You retain ownership of your content, but you grant us a worldwide, royalty‑free license to display, distribute, and promote it within the app.',
                    ),
                    _buildSection(
                      title: '4. Prohibited Content and Behavior',
                      content:
                          'You agree not to post, share, or engage in any content or behavior that:\n\n'
                          '• Is unlawful, defamatory, harassing, abusive, threatening, or discriminatory.\n'
                          '• Contains nudity, explicit sexual content, or violence.\n'
                          '• Promotes hate speech, terrorism, or illegal activities.\n'
                          '• Infringes on intellectual property rights.\n'
                          '• Spreads malware, spam, or phishing attempts.\n'
                          '• Impersonates another person or entity.\n'
                          '• Violates any applicable local, state, national, or international law.\n\n'
                          'We reserve the right to remove any content that violates these rules and to terminate accounts of repeat offenders.',
                    ),
                    _buildSection(
                      title: '5. Reporting Objectionable Content',
                      content:
                          'We take your safety seriously. If you encounter content that violates these terms, you can report it by tapping the "Report" button on the content. We will review reports and take appropriate action, including removal of content and permanent banning of abusive users.',
                    ),
                    _buildSection(
                      title: '6. Blocking Users',
                      content:
                          'You have the ability to block other users. When you block a user, you will no longer see their content, and they will not be able to interact with you. Blocked users are not notified of the block. You can unblock them at any time from your settings.',
                    ),
                    _buildSection(
                      title: '7. Moderation and Enforcement',
                      content:
                          'We actively monitor content for violations. We may suspend or terminate your account without prior notice if you engage in prohibited behavior. We also reserve the right to cooperate with law enforcement when required.',
                    ),
                    _buildSection(
                      title: '8. Privacy',
                      content:
                          'Your privacy is important to us. Please review our Privacy Policy to understand how we collect, use, and protect your personal information.',
                    ),
                    _buildSection(
                      title: '9. Termination',
                      content:
                          'You may delete your account at any time. We reserve the right to terminate or suspend your account if you violate these terms, with or without notice.',
                    ),
                    _buildSection(
                      title: '10. Disclaimer of Warranties',
                      content:
                          'The app is provided "as is" without any warranties. We do not guarantee that the app will be error‑free, secure, or uninterrupted. Your use of the app is at your own risk.',
                    ),
                    _buildSection(
                      title: '11. Limitation of Liability',
                      content:
                          'To the fullest extent permitted by law, we are not liable for any indirect, incidental, or consequential damages arising from your use of the app, including loss of data or profits.',
                    ),
                    _buildSection(
                      title: '12. Governing Law',
                      content:
                          'These terms are governed by the laws of your jurisdiction. Any disputes will be resolved in the competent courts of that jurisdiction.',
                    ),
                    _buildSection(
                      title: '13. Contact Information',
                      content:
                          'If you have any questions or concerns about these terms, please contact us at support@yourapp.com.',
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorPrimary,
          ),
        ),
        SizedBox(height: 4),
        Text(content, style: TextStyle(fontSize: 14, height: 1.5)),
        SizedBox(height: 16),
      ],
    );
  }
}
