import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/analytics_service.dart';
import '../services/firestore_service.dart';
import '../services/preferences_service.dart';
import '../widgets/neon_card.dart';

class AddTransactionScreen extends StatefulWidget {
  final bool initialIsImpulse;

  const AddTransactionScreen({super.key, required this.initialIsImpulse});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late bool _isImpulse;
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'Food';
  bool _isLoading = false;
  String? _selectedSubCategory;

  final Map<String, List<String>> _categories = {
    'Food': ['Pizza', 'Burger', 'Rice', 'Coffee', 'Groceries', 'Snacks', 'Restaurant', 'Other'],
    'Tech': ['Gadgets', 'Software', 'Accessories', 'Phone', 'Laptop', 'Camera', 'Other'],
    'Travel': ['Flight', 'Uber', 'Train', 'Hotel', 'Fuel', 'Bus', 'Rental', 'Other'],
    'Entertainment': ['Movies', 'Games', 'Concert', 'Events', 'Streaming', 'Other'],
    'Bills': ['Electricity', 'Water', 'Internet', 'Rent', 'Phone Bill', 'Insurance', 'Other'],
    'Shopping': ['Clothes', 'Shoes', 'Home', 'Beauty', 'Furniture', 'Electronics', 'Other'],
    'Health': ['Medicine', 'Doctor', 'Gym', 'Therapy', 'Dental', 'Insurance', 'Other'],
    'Education': ['Books', 'Course', 'Tuition', 'Stationery', 'Other'],
    'Gifts': ['Birthday', 'Wedding', 'Charity', 'Donation', 'Other'],
    'Subscriptions': ['Netflix', 'YouTube', 'Spotify', 'Amazon', 'Apple', 'Gym', 'Other'],
    'Other': ['Tax', 'Fine', 'Service', 'Other'],
  };

  @override
  void initState() {
    super.initState();
    _isImpulse = widget.initialIsImpulse;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amountText = _amountController.text;
    final description = _descriptionController.text;

    if (amountText.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid amount')),
      );
      return;
    }

    setState(() => _isLoading = true);
    
    // Capture services before async gap
    final firestoreService = context.read<FirestoreService>();
    final analytics = context.read<AnalyticsService>();

    try {
      await firestoreService.addTransaction(
            amount: amount,
            category: _selectedCategory,
            subCategory: _selectedSubCategory,
            isImpulseSave: _isImpulse,
            description: description.isNotEmpty ? description : (_selectedSubCategory ?? ''),
          );

      // Log Analytics
      if (_isImpulse) {
        analytics.logImpulse(amount: amount, category: _selectedCategory);
      } else {
        analytics.logExpense(amount: amount, category: _selectedCategory);
      }
      
      if (mounted) Navigator.pop(context, _isImpulse);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = _isImpulse
        ? theme.colorScheme.primary
        : theme.colorScheme.tertiary;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isImpulse ? 'Log Impulse Save' : 'Log Expense'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toggle
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isImpulse = false),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: !_isImpulse
                            ? theme.colorScheme.tertiary.withValues(alpha: 0.2)
                            : Colors.transparent,
                        border: Border.all(
                          color: !_isImpulse
                              ? theme.colorScheme.tertiary
                              : Colors.grey.withValues(alpha: 0.3),
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Text(
                          'Spent',
                          style: TextStyle(
                            color: !_isImpulse
                                ? theme.colorScheme.tertiary
                                : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _isImpulse = true),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: _isImpulse
                            ? theme.colorScheme.primary.withValues(alpha: 0.2)
                            : Colors.transparent,
                        border: Border.all(
                          color: _isImpulse
                              ? theme.colorScheme.primary
                              : Colors.grey.withValues(alpha: 0.3),
                        ),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Center(
                        child: Text(
                          'Resisted',
                          style: TextStyle(
                            color: _isImpulse
                                ? theme.colorScheme.primary
                                : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            NeonCard(
              borderColor: primaryColor,
              child: Column(
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      labelStyle: TextStyle(color: primaryColor),
                      prefixText: context.watch<PreferencesService>().currency,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const Divider(color: Colors.white24),
                  TextField(
                    controller: _descriptionController,
                    maxLength: 30,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      labelStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      counterStyle: TextStyle(color: Colors.white54, fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Category Dropdown
            Text('Category', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
            const SizedBox(height: 8),
            NeonCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              borderColor: Colors.white10,
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCategory,
                  isExpanded: true,
                  dropdownColor: const Color(0xFF1E2235), // Lighter card color
                  borderRadius: BorderRadius.circular(20), // Rounded corners
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                  menuMaxHeight: 400,
                  underline: const SizedBox(), // Hide default underline
                  items: _categories.keys.map((String category) {
                    return DropdownMenuItem<String>(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedCategory = newValue!;
                      _selectedSubCategory = null; // Reset sub-category
                    });
                  },
                ),
              ),
            ),
            
            if (_categories[_selectedCategory] != null && _categories[_selectedCategory]!.isNotEmpty) ...[
               const SizedBox(height: 20),
               Text('Item', style: TextStyle(color: Colors.grey[400], fontSize: 14)),
               const SizedBox(height: 8),
               NeonCard(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                 borderColor: Colors.white10,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedSubCategory,
                    hint: const Text('Select Specific Item', style: TextStyle(color: Colors.grey)),
                    isExpanded: true,
                    dropdownColor: const Color(0xFF1E2235),
                    borderRadius: BorderRadius.circular(20),
                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white54),
                    style: const TextStyle(color: Colors.white70, fontSize: 16),
                    menuMaxHeight: 400,
                    underline: const SizedBox(),
                    items: _categories[_selectedCategory]!.map((String sub) {
                      return DropdownMenuItem<String>(
                        value: sub,
                        child: Text(sub),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        _selectedSubCategory = newValue;
                      });
                    },
                  ),
                ),
              ),
            ],

            const SizedBox(height: 40),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.black)
                    : Text(
                        _isImpulse ? 'ADD TO VAULT' : 'LOG EXPENSE',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
