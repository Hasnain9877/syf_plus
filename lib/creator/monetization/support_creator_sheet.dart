import 'package:flutter/material.dart';

import 'creator_monetization_service.dart';

class SupportCreatorSheet extends StatefulWidget {
  const SupportCreatorSheet({
    super.key,
    required this.creatorId,
    required this.creatorName,
  });

  final String creatorId;
  final String creatorName;

  static Future<void> show(
    BuildContext context, {
    required String creatorId,
    required String creatorName,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          SupportCreatorSheet(creatorId: creatorId, creatorName: creatorName),
    );
  }

  @override
  State<SupportCreatorSheet> createState() => _SupportCreatorSheetState();
}

class _SupportCreatorSheetState extends State<SupportCreatorSheet> {
  final _message = TextEditingController();
  final _customAmount = TextEditingController();
  final _service = CreatorMonetizationService();
  double _amount = 5;
  String _type = 'tip';
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    _customAmount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final custom = double.tryParse(_customAmount.text.trim());
    final amount = custom != null && custom > 0 ? custom : _amount;
    if (amount <= 0) return;

    setState(() => _sending = true);
    try {
      await _service.sendSupport(
        creatorId: widget.creatorId,
        amount: amount,
        type: _type,
        message: _message.text.trim(),
      );
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _type == 'tip'
                ? 'Tip sent to ${widget.creatorName}.'
                : 'Donation sent to ${widget.creatorName}.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Payment could not be completed. Check the monetization API.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 18, 20, 20 + bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Support ${widget.creatorName}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 5),
            const Text(
              'Send a tip or donation. The creator receives 55% after the 45% SYF Plus platform commission.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 18),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'tip',
                  label: Text('Tip'),
                  icon: Icon(Icons.bolt_rounded),
                ),
                ButtonSegment(
                  value: 'donation',
                  label: Text('Donation'),
                  icon: Icon(Icons.volunteer_activism_rounded),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (value) =>
                  setState(() => _type = value.first),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [2, 5, 10, 20, 50]
                  .map(
                    (value) => ChoiceChip(
                      label: Text('\$$value'),
                      selected: _amount == value && _customAmount.text.isEmpty,
                      onSelected: (_) => setState(() {
                        _amount = value.toDouble();
                        _customAmount.clear();
                      }),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _customAmount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Custom amount',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _message,
              maxLength: 160,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Message (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _sending ? null : _submit,
                icon: _sending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.favorite_rounded),
                label: Text(_sending ? 'Processing…' : 'Continue to payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
