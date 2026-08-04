import 'package:flutter/material.dart';
import '../../utils/color.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Privacy Policy'),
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
                      title: '1. Introduction',
                      content:
                          'SYF Plus respects your privacy and is committed to protecting your personal information. This Privacy Policy explains how we collect, use, store, and protect your information when you use the SYF Plus platform.',
                    ),
                    _buildSection(
                      title: '2. Information We Collect',
                      content:
                          '**Personal Information**\n'
                          '• Full name\n'
                          '• Email address\n'
                          '• Phone number\n'
                          '• Date of birth\n'
                          '• Profile information\n'
                          '• Identity verification information (when required)\n\n'
                          '**Usage Information**\n'
                          '• Device information\n'
                          '• IP address\n'
                          '• Browser type\n'
                          '• App usage data\n'
                          '• Login history\n'
                          '• Content interactions\n\n'
                          '**Financial Information**\n'
                          '• Payment methods\n'
                          '• Gift purchases\n'
                          '• Creator earnings\n'
                          '• Withdrawal information',
                    ),
                    _buildSection(
                      title: '3. How We Use Information',
                      content:
                          'SYF Plus may use your information to:\n\n'
                          '• Create and manage your account\n'
                          '• Provide platform services\n'
                          '• Process payments and withdrawals\n'
                          '• Improve user experience\n'
                          '• Prevent fraud and abuse\n'
                          '• Provide customer support\n'
                          '• Send important notifications\n'
                          '• Comply with legal requirements',
                    ),
                    _buildSection(
                      title: '4. Content and Public Information',
                      content:
                          'Content you post on SYF Plus, including videos, comments, live streams, profile information, and public interactions, may be visible to other users.',
                    ),
                    _buildSection(
                      title: '5. Sharing Information',
                      content:
                          'SYF Plus does not sell personal information. Information may be shared with:\n\n'
                          '• Payment processors\n'
                          '• Service providers\n'
                          '• Legal authorities when required by law\n'
                          '• Business partners necessary to operate the platform',
                    ),
                    _buildSection(
                      title: '6. Data Security',
                      content:
                          'SYF Plus uses reasonable security measures to protect user information from unauthorized access, disclosure, alteration, or destruction.',
                    ),
                    _buildSection(
                      title: '7. Creator Monetization',
                      content:
                          'Creators who participate in monetization programs may be required to:\n\n'
                          '• Verify identity\n'
                          '• Provide payment information\n'
                          '• Comply with tax requirements\n'
                          '• Follow all monetization policies',
                    ),
                    _buildSection(
                      title: '8. Children\'s Privacy',
                      content:
                          'SYF Plus is intended for users 18 years of age or older. We do not knowingly collect information from children under 18.',
                    ),
                    _buildSection(
                      title: '9. User Rights',
                      content:
                          'Users may:\n\n'
                          '• Access their personal information\n'
                          '• Request correction of inaccurate information\n'
                          '• Request deletion of eligible information\n'
                          '• Close their account subject to legal and business requirements',
                    ),
                    _buildSection(
                      title: '10. Cookies and Similar Technologies',
                      content:
                          'SYF Plus may use cookies and similar technologies to:\n\n'
                          '• Improve platform performance\n'
                          '• Remember user preferences\n'
                          '• Analyze traffic and engagement\n'
                          '• Enhance security',
                    ),
                    _buildSection(
                      title: '11. International Users',
                      content:
                          'Users accessing SYF Plus from outside the United States understand that information may be transferred and processed in countries where SYF Plus operates.',
                    ),
                    _buildSection(
                      title: '12. Changes to This Policy',
                      content:
                          'SYF Plus may update this Privacy Policy at any time. Updates will be posted within the application and on the website.',
                    ),
                    _buildSection(
                      title: '13. Contact Information',
                      content:
                          'SYF Plus Support\nEmail: support@syfplus.com\n\nBy using SYF Plus, you agree to this Privacy Policy.',
                    ),
                    SizedBox(height: 20),
                    Center(
                      child: Text(
                        'Effective Date: June 20, 2026',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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
        Text(content, style: TextStyle(fontSize: 14, height: 1.6)),
        SizedBox(height: 16),
      ],
    );
  }
}
