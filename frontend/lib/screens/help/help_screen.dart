import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = [
    {
      'q': 'How long does delivery take?',
      'a':
          'Standard delivery takes 3–5 business days. Express delivery (1–2 days) is available at checkout for an additional fee.'
    },
    {
      'q': 'Can I return a product?',
      'a':
          'Yes! We accept returns within 7 days of delivery. Products must be unused and in original packaging. Contact us to initiate a return.'
    },
    {
      'q': 'Which payment methods are accepted?',
      'a':
          'We accept Cash on Delivery (COD), Credit/Debit cards, JazzCash, and EasyPaisa.'
    },
    {
      'q': 'How do I track my order?',
      'a':
          'Go to Profile → My Orders to see your full order history with real-time status updates.'
    },
    {
      'q': 'Are the products authentic?',
      'a':
          'Absolutely. GlowCart only sources from verified, authorised distributors. Every product comes with a brand guarantee.'
    },
    {
      'q': 'How do I use the wishlist?',
      'a':
          'Tap the heart icon on any product to save it. Access your wishlist from the ♥ tab at the bottom of the screen.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Help & Support',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.support_agent, color: Colors.white, size: 42),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('How can we help?',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Browse FAQs or reach out to us directly',
                          style: TextStyle(
                              color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Frequently Asked Questions',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: AppColors.textDark)),
          const SizedBox(height: 12),
          // FAQ accordion
          ...List.generate(
            _faqs.length,
            (i) => _FaqItem(
              question: _faqs[i]['q']!,
              answer: _faqs[i]['a']!,
            ),
          ),
          const SizedBox(height: 24),
          // Contact card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Still need help?',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.textDark)),
                const SizedBox(height: 14),
                _ContactRow(
                  icon: Icons.email_outlined,
                  label: 'Email Support',
                  value: 'support@glowcart.pk',
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                _ContactRow(
                  icon: Icons.chat_outlined,
                  label: 'WhatsApp',
                  value: '+92 300 0000000',
                  color: const Color(0xFF25D366),
                ),
                const SizedBox(height: 12),
                _ContactRow(
                  icon: Icons.access_time_outlined,
                  label: 'Support Hours',
                  value: 'Mon–Sat, 9 AM – 9 PM',
                  color: Colors.orange,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _FaqItem extends StatefulWidget {
  final String question;
  final String answer;
  const _FaqItem({required this.question, required this.answer});

  @override
  State<_FaqItem> createState() => _FaqItemState();
}

class _FaqItemState extends State<_FaqItem> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ExpansionTile(
          onExpansionChanged: (v) => setState(() => _expanded = v),
          tilePadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding:
              const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.help_outline,
                size: 18, color: AppColors.primary),
          ),
          title: Text(widget.question,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: _expanded
                      ? AppColors.primary
                      : AppColors.textDark)),
          trailing: AnimatedRotation(
            turns: _expanded ? 0.5 : 0,
            duration: const Duration(milliseconds: 200),
            child: const Icon(Icons.keyboard_arrow_down,
                color: AppColors.primary),
          ),
          children: [
            Text(widget.answer,
                style: const TextStyle(
                    color: AppColors.textMid,
                    fontSize: 13,
                    height: 1.6)),
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _ContactRow(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textMid, fontSize: 11)),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.textDark)),
          ],
        ),
      ],
    );
  }
}
