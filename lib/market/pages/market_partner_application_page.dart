import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/market_api_service.dart';

const _green = Color(0xFF08A85A);

class MarketPartnerApplicationPage extends StatefulWidget {
  const MarketPartnerApplicationPage({super.key});

  @override
  State<MarketPartnerApplicationPage> createState() =>
      _MarketPartnerApplicationPageState();
}

class _MarketPartnerApplicationPageState
    extends State<MarketPartnerApplicationPage> {
  final _api = MarketApiService();
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _business = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();

  String _type = 'vendor';
  String _service = 'ecommerce';
  bool _loading = false;
  bool _loadingRequirements = true;

  List<Map<String, dynamic>> _requirements = [];
  final Map<String, PlatformFile> _files = {};

  static const types = {
    'vendor': 'Vendor / business',
    'driver': 'Ride-sharing driver',
    'deliveryman': 'Delivery person',
    'advertisement': 'Advertise with us',
  };

  static const services = {
    'ecommerce': 'E-commerce shop',
    'food': 'Food / restaurant',
    'delivery_business': 'Delivery business',
    'car_rental': 'Car rental company',
    'bus_business': 'Bus business',
  };

  @override
  void initState() {
    super.initState();
    _loadRequirements();
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _business,
      _phone,
      _email,
      _address,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadRequirements() async {
    setState(() {
      _loadingRequirements = true;
      _files.clear();
    });

    try {
      final requirements = await _api.applicationRequirements(
        applicationType: _type,
        serviceType: _type == 'vendor' ? _service : null,
      );

      if (!mounted) {
        return;
      }

      setState(() => _requirements = requirements);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to load document list: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _loadingRequirements = false);
      }
    }
  }

  Future<void> _pick(String key) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (!mounted || result == null || result.files.isEmpty) {
      return;
    }

    final selectedFile = result.files.first;

    if (selectedFile.size > 10 * 1024 * 1024) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The selected document must not exceed 10 MB.'),
        ),
      );
      return;
    }

    setState(() => _files[key] = selectedFile);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final missingDocuments = _requirements
        .where((requirement) => !_files.containsKey('${requirement['key']}'))
        .toList();

    if (missingDocuments.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please attach every required document.'),
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final documentKeys = <String>[];
      final documents = <MultipartFile>[];

      for (final requirement in _requirements) {
        final key = '${requirement['key']}';
        final file = _files[key]!;
        final bytes = await file.readAsBytes();

        documentKeys.add(key);
        documents.add(
          MultipartFile.fromBytes(
            bytes,
            filename: file.name,
          ),
        );
      }

      final form = FormData.fromMap({
        'application_type': _type,
        'service_type': _selectedServiceType,
        'applicant_name': _name.text.trim(),
        'business_name': _business.text.trim(),
        'phone': _phone.text.trim(),
        'email': _email.text.trim(),
        'address': _address.text.trim(),
        'details': jsonEncode({'source': 'flutter_homepage'}),
        'document_keys[]': documentKeys,
        'documents[]': documents,
      });

      await _api.submitPartnerApplication(form);

      if (!mounted) {
        return;
      }

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle,
            color: _green,
            size: 56,
          ),
          title: const Text('Application submitted'),
          content: const Text(
            'Your documents were sent to the admin for review. '
            'You will see the approval decision in your application status.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Done'),
            ),
          ],
        ),
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submission failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String get _selectedServiceType {
    if (_type == 'vendor') {
      return _service;
    }
    if (_type == 'driver') {
      return 'ride_sharing';
    }
    if (_type == 'deliveryman') {
      return 'parcel_delivery';
    }
    return 'advertisement';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: const Text('Join SYF Market'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Choose how you want to work with us',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text(
              'Complete the form and submit the documents required for the '
              'selected service.',
              style: TextStyle(color: Colors.black54, height: 1.4),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: _dec('Application type', Icons.badge_outlined),
              items: types.entries
                  .map(
                    (entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() => _type = value);
                _loadRequirements();
              },
            ),
            if (_type == 'vendor') ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _service,
                decoration: _dec('Vendor service', Icons.storefront_outlined),
                items: services.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() => _service = value);
                  _loadRequirements();
                },
              ),
            ],
            const SizedBox(height: 18),
            _field(
              _name,
              'Full name',
              Icons.person_outline,
              required: true,
            ),
            _field(
              _business,
              _type == 'vendor' || _type == 'advertisement'
                  ? 'Business/company name'
                  : 'Business name (optional)',
              Icons.business_outlined,
              required: _type == 'vendor' || _type == 'advertisement',
            ),
            _field(
              _phone,
              'Phone number',
              Icons.phone_outlined,
              required: true,
              keyboard: TextInputType.phone,
            ),
            _field(
              _email,
              'Email address',
              Icons.email_outlined,
              keyboard: TextInputType.emailAddress,
            ),
            _field(
              _address,
              'Physical address',
              Icons.location_on_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            const Text(
              'Required documents',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 5),
            const Text(
              'PDF, JPG or PNG. Maximum 10 MB per document.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            if (_loadingRequirements)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(25),
                  child: CircularProgressIndicator(color: _green),
                ),
              )
            else
              ..._requirements.map(
                (requirement) => _documentTile(
                  '${requirement['key']}',
                  '${requirement['label']}',
                ),
              ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _green,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _loading ? null : _submit,
              icon: _loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send_rounded),
              label: Text(
                _loading ? 'Submitting...' : 'Submit for approval',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: _green),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool required = false,
    TextInputType? keyboard,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return '$label is required';
          }
          return null;
        },
        decoration: _dec(label, icon),
      ),
    );
  }

  Widget _documentTile(String key, String label) {
    final file = _files[key];

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE5F7EC),
          child: Icon(
            file == null ? Icons.upload_file_rounded : Icons.check_rounded,
            color: _green,
          ),
        ),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          file?.name ?? 'Tap to select document',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _pick(key),
      ),
    );
  }
}
