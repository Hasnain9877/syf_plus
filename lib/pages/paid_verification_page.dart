import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/color.dart';
import '../utils/utils.dart';
import '../webservice/apiservice.dart';

class PaidVerificationPage extends StatefulWidget {
  const PaidVerificationPage({super.key});

  @override
  State<PaidVerificationPage> createState() => _PaidVerificationPageState();
}

class _PaidVerificationPageState extends State<PaidVerificationPage> {
  final ApiService _api = ApiService();
  final TextEditingController _noteController = TextEditingController();

  bool _loading = true;
  bool _submitting = false;
  Map<String, dynamic>? _data;
  String _idType = 'national_id';
  File? _idFront;
  File? _idBack;
  File? _selfie;

  Map<String, dynamic>? get _request =>
      _data?['request'] is Map<String, dynamic>
      ? _data!['request'] as Map<String, dynamic>
      : null;

  String get _status => (_request?['status'] ?? 'not_started').toString();
  bool get _isPaid => (_request?['payment_status'] ?? '') == 'paid';
  bool get _isVerified => (_data?['is_verified'] ?? 0).toString() == '1';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final result = await _api.paidVerificationStatus();
      if (mounted) setState(() => _data = result);
    } catch (error) {
      if (mounted) {
        Utils.showSnackbar(context, 'Verification: ${error.toString()}', false);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pay() async {
    setState(() => _submitting = true);
    try {
      final result = await _api.createPaidVerificationCheckout();
      final checkoutUrl = result['checkout_url']?.toString();

      if (checkoutUrl == null || checkoutUrl.isEmpty) {
        final message =
            result['message']?.toString() ??
            'Credit/Debit Card checkout could not be created.';
        throw Exception(message);
      }

      final uri = Uri.parse(checkoutUrl);
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) throw Exception('Unable to open Credit/Debit Card checkout.');

      if (mounted) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Complete Credit/Debit Card payment'),
            content: const Text(
              'After payment, return to SYF Plus and tap Refresh payment status. '
              'Your ID upload will unlock only after the Credit/Debit Card payment is confirmed.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        Utils.showSnackbar(context, 'Credit/Debit Card: ${error.toString()}', false);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<File?> _pickFile({bool imagesOnly = false}) async {
    final result = await FilePicker.pickFiles(
      type: imagesOnly ? FileType.image : FileType.custom,
      allowedExtensions: imagesOnly
          ? null
          : const ['jpg', 'jpeg', 'png', 'webp', 'pdf'],
    );
    if (result == null || result.files.single.path == null) return null;
    return File(result.files.single.path!);
  }

  Future<void> _submitDocuments() async {
    if (_idFront == null) {
      Utils.showSnackbar(
        context,
        'Identity document: Please select the front of your ID.',
        false,
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final result = await _api.uploadPaidVerificationDocuments(
        idType: _idType,
        idFront: _idFront!,
        idBack: _idBack,
        selfie: _selfie,
        note: _noteController.text.trim(),
      );

      if ((result['status'] ?? 0).toString() == '200') {
        if (mounted) {
          Utils.showSnackbar(
            context,
            'Verification: ${result["message"]?.toString() ?? "Documents submitted for admin review."}',
            true,
          );
        }
        await _load();
      } else {
        throw Exception(
          result['message']?.toString() ??
              result['errors']?.toString() ??
              'Unable to submit documents.',
        );
      }
    } catch (error) {
      if (mounted) {
        Utils.showSnackbar(context, 'Verification: ${error.toString()}', false);
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
      case 'expired':
        return Colors.red;
      case 'documents_submitted':
        return Colors.blue;
      case 'paid':
        return Colors.teal;
      default:
        return Colors.orange;
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'not_started':
        return 'Not started';
      case 'awaiting_payment':
        return 'Awaiting payment';
      case 'paid':
        return 'Payment confirmed — upload ID';
      case 'documents_submitted':
        return 'Under admin review';
      case 'approved':
        return 'Verified';
      case 'rejected':
        return 'Rejected — update documents';
      case 'expired':
        return 'Payment session expired';
      default:
        return status.replaceAll('_', ' ');
    }
  }

  Widget _fileTile({
    required String title,
    required File? file,
    required VoidCallback onTap,
    bool required = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE8E5EC)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: colorPrimary.withValues(alpha: .10),
              child: Icon(Icons.badge_outlined, color: colorPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$title${required ? ' *' : ''}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    file?.path.split(Platform.pathSeparator).last ??
                        'Tap to select JPG, PNG, WEBP or PDF',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: file == null ? Colors.grey : Colors.black87,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              file == null ? Icons.upload_file : Icons.check_circle,
              color: file == null ? Colors.grey : Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final price = _data?['price']?.toString() ?? '2.00';
    final currency = _data?['currency']?.toString() ?? 'USD';
    final enabled = _data?['enabled'] != false;

    return Scaffold(
      backgroundColor: appbgcolor,
      appBar: AppBar(
        title: const Text('Blue Tick Verification'),
        backgroundColor: appbgcolor,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh status',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colorPrimary, colorPrimary.withValues(alpha: .72)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.verified,
                          size: 62,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isVerified
                              ? 'Your account is verified'
                              : 'Get the blue tick',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isVerified
                              ? 'Your identity was approved by SYF Plus admin.'
                              : 'Pay $price $currency with Credit/Debit Card, upload your ID, and wait for admin approval.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_isVerified)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE8E5EC)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: _statusColor(_status),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _statusLabel(_status),
                              style: TextStyle(
                                color: _statusColor(_status),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                  if (!enabled && !_isVerified)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Paid verification is temporarily disabled by admin.',
                        ),
                      ),
                    ),
                  if (!_isVerified &&
                      enabled &&
                      !_isPaid &&
                      _status != 'documents_submitted')
                    ElevatedButton.icon(
                      onPressed: _submitting ? null : _pay,
                      icon: const Icon(Icons.credit_card),
                      label: Text(
                        _submitting
                            ? 'Opening Credit/Debit Card payment...'
                            : 'Pay $price $currency with Credit/Debit Card',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  if (!_isVerified && !_isPaid)
                    TextButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.sync),
                      label: const Text('Refresh payment status'),
                    ),
                  if (!_isVerified &&
                      _isPaid &&
                      _status != 'documents_submitted') ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Submit identity documents',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Your payment is confirmed. The blue tick is granted only after an admin checks your identity.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _idType,
                      decoration: const InputDecoration(
                        labelText: 'ID type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'national_id',
                          child: Text('National ID'),
                        ),
                        DropdownMenuItem(
                          value: 'passport',
                          child: Text('Passport'),
                        ),
                        DropdownMenuItem(
                          value: 'drivers_license',
                          child: Text('Driver’s license'),
                        ),
                        DropdownMenuItem(
                          value: 'other',
                          child: Text('Other government ID'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _idType = value);
                      },
                    ),
                    const SizedBox(height: 14),
                    _fileTile(
                      title: 'ID front',
                      file: _idFront,
                      required: true,
                      onTap: () async {
                        final file = await _pickFile();
                        if (file != null) setState(() => _idFront = file);
                      },
                    ),
                    _fileTile(
                      title: 'ID back',
                      file: _idBack,
                      onTap: () async {
                        final file = await _pickFile();
                        if (file != null) setState(() => _idBack = file);
                      },
                    ),
                    _fileTile(
                      title: 'Selfie holding your ID',
                      file: _selfie,
                      onTap: () async {
                        final file = await _pickFile(imagesOnly: true);
                        if (file != null) setState(() => _selfie = file);
                      },
                    ),
                    TextField(
                      controller: _noteController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Note to reviewer (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: _submitting ? null : _submitDocuments,
                      icon: const Icon(Icons.verified_user_outlined),
                      label: Text(
                        _submitting
                            ? 'Submitting...'
                            : 'Submit ID for admin review',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ],
                  if (_status == 'documents_submitted')
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Icon(Icons.admin_panel_settings, size: 42),
                            SizedBox(height: 10),
                            Text(
                              'Your ID is under admin review',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'You will receive the blue tick after your identity is approved.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (_status == 'rejected' &&
                      (_request?['admin_note']?.toString().isNotEmpty ?? false))
                    Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Admin note: ${_request!['admin_note']}',
                          style: TextStyle(color: Colors.red.shade900),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Payment does not guarantee verification. Your account receives a blue tick only after the submitted government ID is reviewed and approved. Use your real identity and upload clear documents.',
                        style: TextStyle(height: 1.45),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
