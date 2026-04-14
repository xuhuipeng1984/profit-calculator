import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ProfitCalculatorApp());
}

class ProfitCalculatorApp extends StatelessWidget {
  const ProfitCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Commerce Profit Calculator',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const ProfitCalculatorScreen(),
    );
  }
}

class FeedbackForm extends StatefulWidget {
  const FeedbackForm({super.key});

  @override
  State<FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<FeedbackForm> {
  final _feedbackController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isSubmitting = false;
  bool _submitted = false;
  
  Future<void> _submitFeedback() async {
    if (_feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your feedback')),
      );
      return;
    }
    
    setState(() => _isSubmitting = true);
    
    // Simulate sending feedback (in production, this would send to your backend)
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() {
      _isSubmitting = false;
      _submitted = true;
    });
  }
  
  @override
  void dispose() {
    _feedbackController.dispose();
    _emailController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    if (_submitted) {
      return AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Thank You!'),
          ],
        ),
        content: const Text(
          'Your feedback has been submitted successfully.\n\n'
          'We read every submission and use it to improve the app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      );
    }
    
    return AlertDialog(
      title: const Text('Send Feedback'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Help us improve! Tell us what you think.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email (optional)',
                hintText: 'your@email.com',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _feedbackController,
              decoration: const InputDecoration(
                labelText: 'Your feedback *',
                hintText: 'What features do you want? Any bugs?',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
              maxLength: 500,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submitFeedback,
          child: _isSubmitting 
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Text('Submit'),
        ),
      ],
    );
  }
}

class ProfitCalculatorScreen extends StatefulWidget {
  const ProfitCalculatorScreen({super.key});

  @override
  State<ProfitCalculatorScreen> createState() => _ProfitCalculatorScreenState();
}

class _ProfitCalculatorScreenState extends State<ProfitCalculatorScreen> {
  // Platform selection
  String _platform = 'eBay';
  
  // Input controllers
  final _purchasePriceController = TextEditingController();
  final _shippingController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _itemCostController = TextEditingController();
  
  // Platform fee rates (percentage)
  final Map<String, double> _platformFees = {
    'eBay': 12.9,    // eBay final value fee + PayPal
    'Amazon': 15.0,   // Referral fee + FBA
    'Shopify': 2.9,   // Transaction fee
    'Etsy': 6.5,     // Transaction fee
  };
  
  // Results
  double _profit = 0;
  double _profitMargin = 0;
  double _totalCost = 0;
  double _platformFee = 0;
  
  @override
  void dispose() {
    _purchasePriceController.dispose();
    _shippingController.dispose();
    _sellingPriceController.dispose();
    _itemCostController.dispose();
    super.dispose();
  }
  
  void _calculate() {
    final purchasePrice = double.tryParse(_purchasePriceController.text) ?? 0;
    final shipping = double.tryParse(_shippingController.text) ?? 0;
    final sellingPrice = double.tryParse(_sellingPriceController.text) ?? 0;
    final itemCost = double.tryParse(_itemCostController.text) ?? 0;
    
    setState(() {
      _totalCost = purchasePrice + shipping + itemCost;
      _platformFee = sellingPrice * (_platformFees[_platform]! / 100);
      _profit = sellingPrice - _totalCost - _platformFee;
      _profitMargin = sellingPrice > 0 ? (_profit / sellingPrice) * 100 : 0;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Commerce Profit Calculator'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.feedback),
            tooltip: 'Send Feedback',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const FeedbackForm(),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Platform selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Platform', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _platformFees.keys.map((platform) {
                        return ChoiceChip(
                          label: Text(platform),
                          selected: _platform == platform,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _platform = platform);
                              _calculate();
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Input fields
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildTextField('Purchase Price (\$)', _purchasePriceController),
                    const SizedBox(height: 12),
                    _buildTextField('Shipping Cost (\$)', _shippingController),
                    const SizedBox(height: 12),
                    _buildTextField('Item Cost (\$)', _itemCostController),
                    const SizedBox(height: 12),
                    _buildTextField('Selling Price (\$)', _sellingPriceController),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _calculate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('Calculate Profit', style: TextStyle(fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Results
            Card(
              color: _profit >= 0 ? Colors.green.shade50 : Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      _profit >= 0 ? 'PROFIT' : 'LOSS',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _profit >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${_profit.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: _profit >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    _buildResultRow('Total Cost', '\$${_totalCost.toStringAsFixed(2)}'),
                    _buildResultRow('${_platform} Fee (${_platformFees[_platform]}%)', '\$${_platformFee.toStringAsFixed(2)}'),
                    _buildResultRow('Profit Margin', '${_profitMargin.toStringAsFixed(1)}%'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Help text
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Fee Breakdown', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildHelpRow('eBay', '12.9% (10% + 2.9%)'),
                    _buildHelpRow('Amazon', '15% (varies by category)'),
                    _buildHelpRow('Shopify', '2.9% + 30¢'),
                    _buildHelpRow('Etsy', '6.5% + 25¢'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTextField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixText: '\$ ',
      ),
      onChanged: (_) => _calculate(),
    );
  }
  
  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
  
  Widget _buildHelpRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(value, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        ],
      ),
    );
  }
}