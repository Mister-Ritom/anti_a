
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../services/firestore_service.dart';

import '../theme/app_theme.dart';
import '../utils/icon_helper.dart';

class TransactionTile extends StatefulWidget {
  final Map<String, dynamic> data;
  final String id;
  final String currency;
  final AppColorsExtension themeColors;

  const TransactionTile({
    super.key,
    required this.data,
    required this.id,
    required this.currency,
    required this.themeColors,
  });

  @override
  State<TransactionTile> createState() => _TransactionTileState();
}

class _TransactionTileState extends State<TransactionTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final bool isIncome = widget.data['isIncome'] ?? false;
    final bool isImpulse = widget.data['isImpulseSave'] ?? false;
    final String category = widget.data['category'] ?? 'General';
    final String subCategory = widget.data['subCategory'] ?? category;
    final double amount = (widget.data['amount'] as num).toDouble();
    final String desc = widget.data['description'] ?? '';
    final DateTime date = (widget.data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now();

    Color amountColor;
    String prefix;

    if (isIncome) {
      amountColor = Colors.greenAccent;
      prefix = '+';
    } else if (isImpulse) {
      amountColor = widget.themeColors.accentColor;
      prefix = '';
    } else {
      amountColor = Colors.white;
      prefix = '-';
    }

    return Dismissible(
      key: Key(widget.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
         Provider.of<FirestoreService>(context, listen: false).deleteTransaction(widget.id);
      },
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.themeColors.subtleCardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isExpanded ? widget.themeColors.accentColor.withValues(alpha: 0.5) : widget.themeColors.glassBorder
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconHelper.getIcon(subCategory),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          desc.isNotEmpty ? desc : category,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          DateFormat('MMM d, h:mm a').format(date),
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$prefix${widget.currency}${amount.toStringAsFixed(2)}',
                          style: TextStyle(color: amountColor, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      if (isImpulse) 
                         Text('Resisted!', style: TextStyle(color: widget.themeColors.accentColor, fontSize: 10, fontStyle: FontStyle.italic)),
                    ],
                  ),
                ],
              ),
              
              // Expanded Info
              AnimatedCrossFade(
                firstChild: const SizedBox(height: 0, width: double.infinity),
                secondChild: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white10),
                    const SizedBox(height: 8),
                    _buildDetailRow('Category', category),
                    if (subCategory != category)
                      _buildDetailRow('Item', subCategory),
                    if (desc.isNotEmpty)
                      _buildDetailRow('Description', desc),
                    _buildDetailRow('Type', isIncome ? 'Income' : (isImpulse ? 'Impulse Save' : 'Expense')),
                  ],
                ),
                crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 300),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value, 
              textAlign: TextAlign.end,
              style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
