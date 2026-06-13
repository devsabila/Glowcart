import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'COD';
  bool   _isProcessing   = false;

  final List<Map<String, dynamic>> _methods = [
    {'id': 'COD',       'label': 'Cash on Delivery', 'icon': Icons.money,            'desc': 'Pay when you receive'},
    {'id': 'CARD',      'label': 'Credit/Debit Card','icon': Icons.credit_card,      'desc': 'Visa, MasterCard, etc.'},
    {'id': 'JAZZCASH',  'label': 'JazzCash',         'icon': Icons.phone_android,    'desc': 'Pay via JazzCash wallet'},
    {'id': 'EASYPAISA', 'label': 'EasyPaisa',        'icon': Icons.account_balance_wallet, 'desc': 'Pay via EasyPaisa wallet'},
  ];

  Future<void> _placeOrder() async {
    setState(() => _isProcessing = true);

    final token = context.read<AuthProvider>().token;
    try {
      final res = await http.post(
        Uri.parse('${AppConstants.baseUrl}/payments/checkout'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({'payment_method': _selectedMethod}),
      );
      final data = jsonDecode(res.body);

      if (!mounted) return;
      setState(() => _isProcessing = false);

      if (res.statusCode == 201 && data['success']) {
        context.read<CartProvider>().resetCart();
        _showSuccessDialog(data['order']);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Order failed'),
              backgroundColor: AppColors.error),
        );
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Network error'), backgroundColor: AppColors.error),
      );
    }
  }

  void _showSuccessDialog(Map order) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 80),
            const SizedBox(height: 16),
            const Text('Order Placed! 🎉', style: TextStyle(fontSize: 20,
                fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Ref: ${order['transaction_ref']}',
                style: const TextStyle(color: AppColors.textMid, fontSize: 12)),
            const SizedBox(height: 4),
            Text('Total: PKR ${order['total']}',
                style: const TextStyle(color: AppColors.primary,
                    fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text('Method: ${order['payment_method']}',
                style: const TextStyle(color: AppColors.textMid)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
            child: const Text('Back to Home'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Payment'), backgroundColor: Colors.white),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Order summary card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Order Summary',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${cart.count} items'),
                          Text('PKR ${cart.total.toStringAsFixed(0)}',
                              style: const TextStyle(fontWeight: FontWeight.bold,
                                  color: AppColors.primary)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                const Text('Select Payment Method',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 12),

                ..._methods.map((m) => GestureDetector(
                      onTap: () => setState(() => _selectedMethod = m['id']),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _selectedMethod == m['id']
                                ? AppColors.primary
                                : AppColors.divider,
                            width: _selectedMethod == m['id'] ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(m['icon'] as IconData,
                                color: _selectedMethod == m['id']
                                    ? AppColors.primary
                                    : AppColors.textMid),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m['label'],
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: _selectedMethod == m['id']
                                              ? AppColors.primary
                                              : AppColors.textDark)),
                                  Text(m['desc'],
                                      style: const TextStyle(
                                          color: AppColors.textMid, fontSize: 12)),
                                ],
                              ),
                            ),
                            if (_selectedMethod == m['id'])
                              const Icon(Icons.check_circle, color: AppColors.primary),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
          ),
          // Place order button
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.white,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _placeOrder,
              child: _isProcessing
                  ? const SizedBox(height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text('Place Order • PKR ${cart.total.toStringAsFixed(0)}'),
            ),
          ),
        ],
      ),
    );
  }
}
