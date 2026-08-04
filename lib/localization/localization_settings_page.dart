import 'package:flutter/material.dart';

import 'localization_model.dart';
import 'localization_service.dart';

class LocalizationSettingsPage extends StatefulWidget {
  const LocalizationSettingsPage({super.key});

  @override
  State<LocalizationSettingsPage> createState() =>
      _LocalizationSettingsPageState();
}

class _LocalizationSettingsPageState extends State<LocalizationSettingsPage> {
  final service = AppLocalizationService.instance;
  CountryLocalization? country;
  String? timezone;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    service.loadOptions().then((_) {
      if (!mounted) return;
      setState(() {
        country = service.countries.cast<CountryLocalization?>().firstWhere(
          (e) => e?.iso2 == service.countryIso,
          orElse: () =>
              service.countries.isEmpty ? null : service.countries.first,
        );
        timezone = service.timezone;
      });
    });
  }

  Future<void> save() async {
    if (country == null || timezone == null) return;
    setState(() => saving = true);
    try {
      await service.update(country: country!, selectedTimezone: timezone!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Country, currency and timezone updated'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Unable to save: $e')));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final countries = service.countries;
    final zones = service.timezones;

    return Scaffold(
      appBar: AppBar(title: const Text('Country, Currency & Timezone')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Prices and dates are shown using these preferences. Database timestamps remain in UTC.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<CountryLocalization>(
            value: country,
            decoration: const InputDecoration(
              labelText: 'Country',
              border: OutlineInputBorder(),
            ),
            items: countries
                .map(
                  (c) => DropdownMenuItem(
                    value: c,
                    child: Text(
                      '${c.countryName} · ${c.currencyCode} ${c.currencySymbol}',
                    ),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() {
              country = value;
              timezone = value?.timezone ?? timezone;
            }),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: zones.contains(timezone) ? timezone : null,
            decoration: const InputDecoration(
              labelText: 'Timezone',
              border: OutlineInputBorder(),
            ),
            items: zones
                .map((z) => DropdownMenuItem(value: z, child: Text(z)))
                .toList(),
            onChanged: (value) => setState(() => timezone = value),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Display currency'),
            subtitle: Text(
              country == null
                  ? service.currencyCode
                  : '${country!.currencyCode} (${country!.currencySymbol})',
            ),
            trailing: const Icon(Icons.payments_outlined),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: saving ? null : save,
            icon: saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: const Text('Save Preferences'),
          ),
        ],
      ),
    );
  }
}
