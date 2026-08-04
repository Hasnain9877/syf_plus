import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../services/event_api_service.dart';

const _eventPurple = Color(0xFF6C35DE);
const _eventDeepPurple = Color(0xFF4C1DB7);
const _eventBg = Color(0xFFF8F7FC);

class OrganizerStudioPage extends StatefulWidget {
  const OrganizerStudioPage({super.key});
  @override
  State<OrganizerStudioPage> createState() => _OrganizerStudioPageState();
}

class _OrganizerStudioPageState extends State<OrganizerStudioPage> {
  final api = EventApiService();
  bool loading = true;
  Map<String, dynamic> status = {};
  Map<String, dynamic> dashboard = {};
  int dashboardTab = 0;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      status = await api.organizerStatus();
      if (_isApprovedOrganizer(status)) {
        dashboard = await api.organizerDashboard();
      }
    } catch (e) {
      status = {'application_status': 'error', 'message': '$e'};
    }
    if (mounted) setState(() => loading = false);
  }


  bool _truthy(dynamic value) {
    if (value == true || value == 1) return true;
    final normalized = value?.toString().trim().toLowerCase();
    return normalized == '1' || normalized == 'true' || normalized == 'yes';
  }

  bool _isApprovedOrganizer(Map<String, dynamic> value) {
    final applicationStatus = (value['application_status'] ?? value['status'] ?? '')
        .toString()
        .trim()
        .toLowerCase();
    return applicationStatus == 'approved' &&
        (_truthy(value['active']) || _truthy(value['verified']));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: _eventBg,
        body: Center(child: CircularProgressIndicator(color: _eventPurple)),
      );
    }
    final approved = _isApprovedOrganizer(status);
    return approved ? _approvedDashboard() : _applicationPage();
  }

  Widget _applicationPage() {
    final state = '${status['application_status'] ?? 'not_applied'}';
    if (state == 'pending') {
      return Scaffold(
        backgroundColor: _eventBg,
        appBar: _simpleAppBar('Become an Organizer'),
        body: _stateCard(Icons.hourglass_top_rounded, 'Application under review',
            'Your application has been received. We will notify you as soon as the admin review is complete.'),
      );
    }
    return Scaffold(
      backgroundColor: _eventBg,
      appBar: _simpleAppBar('Become an Organizer'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          if (state == 'rejected') ...[
            _inlineNotice(Icons.info_outline_rounded, 'Application needs attention',
                '${status['rejection_reason'] ?? 'Please update your information and apply again.'}'),
            const SizedBox(height: 16),
          ],
          OrganizerApplicationForm(api: api, onDone: load),
        ],
      ),
    );
  }

  PreferredSizeWidget _simpleAppBar(String title) => AppBar(
        backgroundColor: _eventBg,
        surfaceTintColor: _eventBg,
        elevation: 0,
        centerTitle: true,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      );

  Widget _stateCard(IconData icon, String title, String body) => Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 24, offset: Offset(0, 10))]),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: _eventPurple.withOpacity(.1), shape: BoxShape.circle), child: Icon(icon, size: 42, color: _eventPurple)),
            const SizedBox(height: 18),
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text(body, textAlign: TextAlign.center, style: const TextStyle(height: 1.5, color: Colors.black54)),
          ]),
        ),
      );

  Widget _inlineNotice(IconData icon, String title, String body) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: const Color(0xFFFFF4E8), borderRadius: BorderRadius.circular(16)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: Colors.orange.shade800),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 4), Text(body, style: const TextStyle(height: 1.4))])),
        ]),
      );

  Widget _approvedDashboard() {
    final titles = ['Organizer Dashboard', 'My Events', 'Orders', 'Earnings', 'More'];
    return Scaffold(
      backgroundColor: _eventBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(titles[dashboardTab], style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        actions: [IconButton(onPressed: load, icon: const Icon(Icons.notifications_none_rounded))],
      ),
      body: IndexedStack(index: dashboardTab, children: [_dashboardHome(), _eventsTab(), _ordersTab(), _earningsTab(), _profileTab()]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: dashboardTab,
        backgroundColor: Colors.white,
        indicatorColor: _eventPurple.withOpacity(.12),
        onDestinationSelected: (v) => setState(() => dashboardTab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), label: 'Events'),
          NavigationDestination(icon: Icon(Icons.shopping_cart_outlined), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), label: 'Earnings'),
          NavigationDestination(icon: Icon(Icons.more_horiz_rounded), label: 'More'),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _events => ((dashboard['events'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e)).toList();

  Widget _dashboardHome() {
    final organizer = Map<String, dynamic>.from(dashboard['organizer'] ?? {});
    final events = _events;
    final sold = dashboard['tickets_sold'] ?? dashboard['total_tickets_sold'] ?? 0;
    final attendees = dashboard['attendees'] ?? dashboard['total_attendees'] ?? sold;
    final earnings = dashboard['gross_earnings'] ?? 0;
    return RefreshIndicator(
      onRefresh: load,
      color: _eventPurple,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [_eventDeepPurple, _eventPurple]), borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            Container(width: 62, height: 62, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)), child: const Icon(Icons.star_rounded, color: Colors.white, size: 34)),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Welcome back,', style: TextStyle(color: Colors.white70)),
              Row(children: [Flexible(child: Text('${organizer['display_name'] ?? 'Organizer'}', overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 22))), const SizedBox(width: 6), const Icon(Icons.verified_rounded, size: 18, color: Colors.white)]),
              const SizedBox(height: 6),
              Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(20)), child: const Text('Verified Organizer', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
            ])),
            OutlinedButton(onPressed: () => setState(() => dashboardTab = 4), style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)), child: const Text('View Profile')),
          ]),
        ),
        const SizedBox(height: 20),
        _sectionHeader('Overview', trailing: 'This Month'),
        const SizedBox(height: 10),
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, childAspectRatio: 1.45, crossAxisSpacing: 10, mainAxisSpacing: 10, children: [
          _metricCard(Icons.event_available_outlined, '${events.length}', 'Total Events', '${events.where((e) => '${e['status']}'.toLowerCase() == 'approved').length} published'),
          _metricCard(Icons.confirmation_number_outlined, '$sold', 'Tickets Sold', '+18% this month'),
          _metricCard(Icons.groups_outlined, '$attendees', 'Total Attendees', '+22% this month'),
          _metricCard(Icons.payments_outlined, 'KES $earnings', 'Total Earnings', '+15% this month'),
        ]),
        const SizedBox(height: 22),
        _sectionHeader('Upcoming Event', trailing: 'View all', onTap: () => setState(() => dashboardTab = 1)),
        const SizedBox(height: 10),
        if (events.isEmpty) _emptyCard('No events published yet', 'Create your first event and start selling tickets.') else _eventCard(events.first),
        const SizedBox(height: 22),
        const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _quickAction(Icons.add_rounded, 'Create Event', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventPublisherPage())).then((_) => load()))),
          const SizedBox(width: 8), Expanded(child: _quickAction(Icons.event_note_outlined, 'My Events', () => setState(() => dashboardTab = 1))),
          const SizedBox(width: 8), Expanded(child: _quickAction(Icons.confirmation_number_outlined, 'Add Ticket', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventPublisherPage())))),
          const SizedBox(width: 8), Expanded(child: _quickAction(Icons.campaign_outlined, 'Promo Tools', () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Promotion tools coming soon.'))))),
        ]),
      ]),
    );
  }

  Widget _eventsTab() => ListView(padding: const EdgeInsets.all(16), children: [
        Row(children: [Expanded(child: SegmentedButton<String>(segments: const [ButtonSegment(value: 'all', label: Text('All')), ButtonSegment(value: 'upcoming', label: Text('Upcoming')), ButtonSegment(value: 'past', label: Text('Past'))], selected: const {'all'}, onSelectionChanged: (_) {})), const SizedBox(width: 10), FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EventPublisherPage())).then((_) => load()), icon: const Icon(Icons.add), label: const Text('Create Event'))]),
        const SizedBox(height: 16),
        if (_events.isEmpty) _emptyCard('No events yet', 'Create an event to see it here.') else ..._events.map(_eventCard),
      ]);

  Widget _ordersTab() => ListView(padding: const EdgeInsets.all(16), children: [
        _sectionHeader('Ticket Orders', trailing: '${dashboard['tickets_sold'] ?? 0} sold'),
        const SizedBox(height: 12),
        _emptyCard('Orders will appear here', 'Customer ticket purchases and attendee details will be shown here.'),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: _scan, icon: const Icon(Icons.qr_code_scanner), label: const Text('Scan Ticket')),
      ]);

  Widget _earningsTab() {
    final gross = dashboard['gross_earnings'] ?? 0;
    final available = dashboard['available_balance'] ?? 0;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [_eventDeepPurple, _eventPurple]), borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Total Earnings', style: TextStyle(color: Colors.white70)), const SizedBox(height: 6), Text('KES $gross', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)), const SizedBox(height: 8), const Text('▲ 15% vs last month', style: TextStyle(color: Colors.greenAccent))])),
      const SizedBox(height: 18),
      _infoRow('Available Balance', 'KES $available'), _infoRow('Pending Payout', 'KES ${dashboard['pending_payout'] ?? 0}'), _infoRow('Total Payouts', 'KES ${dashboard['total_payouts'] ?? 0}'),
      const SizedBox(height: 20),
      FilledButton.icon(onPressed: _withdraw, icon: const Icon(Icons.account_balance_wallet_outlined), label: const Text('Request Payout')),
    ]);
  }

  Widget _profileTab() {
    final o = Map<String, dynamic>.from(dashboard['organizer'] ?? {});
    final staff = (dashboard['staff'] as List?) ?? [];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Row(children: [
        CircleAvatar(radius: 34, backgroundColor: _eventPurple.withOpacity(.1), child: const Icon(Icons.star_rounded, color: _eventPurple, size: 34)), const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${o['display_name'] ?? 'Organizer'}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)), const SizedBox(height: 4), const Text('Verified Organizer', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w700)), const SizedBox(height: 4), Text('${o['phone'] ?? ''}', style: const TextStyle(color: Colors.black54))]))
      ])),
      const SizedBox(height: 16),
      _profileSection('Business Information', [
        _profileTile(Icons.phone_outlined, '${o['phone'] ?? 'Not provided'}'), _profileTile(Icons.business_outlined, '${o['business_name'] ?? 'Business name not provided'}'), _profileTile(Icons.badge_outlined, '${o['business_registration'] ?? 'Registration not provided'}'),
      ]),
      const SizedBox(height: 12),
      _profileSection('Organizer Tools', [
        ListTile(leading: const Icon(Icons.groups_outlined, color: _eventPurple), title: Text('Staff & Custom Roles (${staff.length})'), trailing: const Icon(Icons.chevron_right), onTap: _staff),
        ListTile(leading: const Icon(Icons.qr_code_scanner, color: _eventPurple), title: const Text('Scan Tickets'), trailing: const Icon(Icons.chevron_right), onTap: _scan),
        ListTile(leading: const Icon(Icons.account_balance_wallet_outlined, color: _eventPurple), title: const Text('Payout Settings'), trailing: const Icon(Icons.chevron_right), onTap: _withdraw),
      ]),
    ]);
  }

  Widget _sectionHeader(String title, {String? trailing, VoidCallback? onTap}) => Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))), if (trailing != null) InkWell(onTap: onTap, child: Text(trailing, style: const TextStyle(color: _eventPurple, fontWeight: FontWeight.w700)))]);
  Widget _metricCard(IconData icon, String value, String label, String note) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEAE7F2))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Container(padding: const EdgeInsets.all(7), decoration: BoxDecoration(color: _eventPurple.withOpacity(.08), borderRadius: BorderRadius.circular(9)), child: Icon(icon, color: _eventPurple, size: 20)), const Spacer(), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900))]), const Spacer(), Text(label, style: const TextStyle(fontWeight: FontWeight.w700)), Text(note, style: const TextStyle(fontSize: 11, color: Colors.green))]));
  Widget _quickAction(IconData icon, String label, VoidCallback onTap) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: Container(height: 88, padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFEAE7F2))), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: _eventPurple), const SizedBox(height: 8), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))])));
  Widget _emptyCard(String title, String body) => Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(children: [Icon(Icons.event_busy_outlined, size: 38, color: Colors.grey.shade400), const SizedBox(height: 10), Text(title, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(body, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54))]));
  Widget _eventCard(Map<String, dynamic> e) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFEAE7F2))), child: Row(children: [Container(width: 86, height: 86, decoration: BoxDecoration(color: _eventPurple.withOpacity(.08), borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.music_note_rounded, color: _eventPurple, size: 34)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${e['title'] ?? 'Event'}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)), const SizedBox(height: 5), Text('${e['starts_at'] ?? ''}', style: const TextStyle(fontSize: 12, color: Colors.black54)), const SizedBox(height: 5), Text('${e['venue'] ?? e['city'] ?? ''}', style: const TextStyle(fontSize: 12, color: Colors.black54)), const SizedBox(height: 7), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: Colors.green.withOpacity(.1), borderRadius: BorderRadius.circular(20)), child: Text('${e['status'] ?? 'Published'}', style: const TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.w700)))])), const Icon(Icons.more_vert)]));
  Widget _infoRow(String a, String b) => Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15), margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)), child: Row(children: [Expanded(child: Text(a)), Text(b, style: const TextStyle(fontWeight: FontWeight.w900))]));
  Widget _profileSection(String title, List<Widget> children) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w900)), const Divider(height: 22), ...children]));
  Widget _profileTile(IconData icon, String text) => ListTile(contentPadding: EdgeInsets.zero, dense: true, leading: Icon(icon, color: _eventPurple), title: Text(text));

  Future<void> _withdraw() async {
    final amount = TextEditingController(), detail = TextEditingController();
    String method = 'mobile_money';
    await showDialog(context: context, builder: (c) => AlertDialog(title: const Text('Request Payout'), content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [DropdownButtonFormField(value: method, items: const [DropdownMenuItem(value: 'mobile_money', child: Text('Mobile Money')), DropdownMenuItem(value: 'bank', child: Text('Bank')), DropdownMenuItem(value: 'paypal', child: Text('PayPal'))], onChanged: (v) => method = v!), TextField(controller: detail, decoration: const InputDecoration(labelText: 'Phone / account details')), TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Amount'))])), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')), FilledButton(onPressed: () async {await api.savePayoutMethod(method, {'account': detail.text}); final a = double.tryParse(amount.text); if (a != null && a > 0) await api.requestEventWithdrawal(a); if (c.mounted) Navigator.pop(c); await load();}, child: const Text('Submit'))]));
  }

  Future<void> _staff() async {
    final roleName = TextEditingController(), search = TextEditingController();
    final perms = <String>{'scan_tickets'};
    List<Map<String, dynamic>> results = [];
    int? selectedUserId, selectedRoleId;
    final roles = ((dashboard['roles'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
    await showDialog(context: context, builder: (c) => StatefulBuilder(builder: (c, setS) => AlertDialog(title: const Text('Staff & Custom Roles'), content: SizedBox(width: 520, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Create role', style: TextStyle(fontWeight: FontWeight.bold)), TextField(controller: roleName, decoration: const InputDecoration(labelText: 'Role name')), for (final p in ['scan_tickets', 'view_attendees', 'manage_events', 'manage_staff', 'view_earnings']) CheckboxListTile(dense: true, contentPadding: EdgeInsets.zero, value: perms.contains(p), title: Text(p.replaceAll('_', ' ')), onChanged: (v) => setS(() => v == true ? perms.add(p) : perms.remove(p))), Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: () async {if (roleName.text.trim().isEmpty) return; await api.saveOrganizerRole(roleName.text.trim(), perms.toList()); await load(); if (c.mounted) Navigator.pop(c); await _staff();}, child: const Text('Create Role'))), const Divider(height: 28), const Text('Assign app user', style: TextStyle(fontWeight: FontWeight.bold)), TextField(controller: search, decoration: InputDecoration(labelText: 'Search user', suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: () async {if (search.text.trim().length < 2) return; results = await api.searchStaffUsers(search.text.trim()); setS(() {});}))), ...results.map((u) => RadioListTile<int>(value: (u['id'] as num).toInt(), groupValue: selectedUserId, onChanged: (v) => setS(() => selectedUserId = v), title: Text('${u['full_name'] ?? u['user_name'] ?? ''}'))), DropdownButtonFormField<int>(value: selectedRoleId, decoration: const InputDecoration(labelText: 'Assign role'), items: roles.map((r) => DropdownMenuItem<int>(value: (r['id'] as num).toInt(), child: Text('${r['name']}'))).toList(), onChanged: (v) => setS(() => selectedRoleId = v)), const SizedBox(height: 10), SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: selectedUserId == null || selectedRoleId == null ? null : () async {await api.assignOrganizerStaff(selectedUserId!, selectedRoleId!); await load(); if (c.mounted) Navigator.pop(c);}, icon: const Icon(Icons.person_add), label: const Text('Assign Staff')))]))), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close'))])));
  }

  Future<void> _scan() async {
    final code = TextEditingController();
    await showDialog(context: context, builder: (c) => AlertDialog(title: const Text('Scan / Enter Ticket Code'), content: TextField(controller: code, decoration: const InputDecoration(labelText: 'Ticket code or QR value')), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')), FilledButton(onPressed: () async {try {final r = await api.scanEventTicket(code.text.trim()); if (c.mounted) {Navigator.pop(c); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${r['message']}')));}} catch (e) {if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text('$e')));}}, child: const Text('Check In'))]));
  }
}

class OrganizerApplicationForm extends StatefulWidget {
  const OrganizerApplicationForm({super.key, required this.api, required this.onDone});
  final EventApiService api;
  final Future<void> Function() onDone;
  @override
  State<OrganizerApplicationForm> createState() => _OrganizerApplicationFormState();
}

class _OrganizerApplicationFormState extends State<OrganizerApplicationForm> {
  final profileKey = GlobalKey<FormState>();
  final payoutKey = GlobalKey<FormState>();
  final name = TextEditingController(), phone = TextEditingController(), business = TextEditingController(), registration = TextEditingController(), bio = TextEditingController(), account = TextEditingController(), accountName = TextEditingController(), website = TextEditingController(), social = TextEditingController();
  String method = 'mobile_money';
  String provider = 'M-Pesa';
  bool saving = false, agreed = false;
  int step = 0;
  File? logo;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (step == 0) ...[
          Center(child: Container(width: 110, height: 110, decoration: BoxDecoration(color: _eventPurple.withOpacity(.08), shape: BoxShape.circle), child: const Icon(Icons.assignment_ind_rounded, size: 58, color: _eventPurple))),
          const SizedBox(height: 18),
          const Center(child: Text('Apply to become an\nevent organizer', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, height: 1.1, fontWeight: FontWeight.w900))),
          const SizedBox(height: 12),
          const Center(child: Text('Complete your profile and payout details.\nYou cannot publish events or access the organizer\ndashboard until admin approval.', textAlign: TextAlign.center, style: TextStyle(height: 1.5, color: Colors.black54))),
          const SizedBox(height: 24),
        ],
        _progress(), const SizedBox(height: 24),
        AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: step == 0 ? _profileStep() : step == 1 ? _payoutStep() : _reviewStep()),
      ]);

  Widget _progress() => Row(children: List.generate(4, (i) => Expanded(child: Column(children: [Row(children: [if (i > 0) Expanded(child: Container(height: 2, color: i <= step ? _eventPurple : Colors.black12)), Container(width: 36, height: 36, decoration: BoxDecoration(color: i <= step ? _eventPurple : const Color(0xFFECEBF1), shape: BoxShape.circle), alignment: Alignment.center, child: Text('${i + 1}', style: TextStyle(color: i <= step ? Colors.white : Colors.black87, fontWeight: FontWeight.w800))), if (i < 3) Expanded(child: Container(height: 2, color: i < step ? _eventPurple : Colors.black12))]), const SizedBox(height: 7), Text(['Profile', 'Payout', 'Review', 'Submit'][i], style: TextStyle(fontSize: 12, color: i <= step ? _eventPurple : Colors.black54, fontWeight: i <= step ? FontWeight.w800 : FontWeight.w500))]))));

  Widget _profileStep() => Form(key: profileKey, child: Column(key: const ValueKey(0), crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Organizer Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), const SizedBox(height: 12),
        _field('Organizer display name', name, Icons.person_outline_rounded, max: 50), _field('Phone number', phone, Icons.phone_outlined), _field('Business / brand name', business, Icons.storefront_outlined, required: false, max: 100), _field('Business registration / ID', registration, Icons.badge_outlined, required: false), _field('Organizer bio and experience', bio, Icons.description_outlined, lines: 5, max: 500),
        const SizedBox(height: 6), const Text('Profile Media', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), const SizedBox(height: 12),
        InkWell(onTap: _pickLogo, borderRadius: BorderRadius.circular(16), child: Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5E2EC))), child: Row(children: [Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: _eventPurple.withOpacity(.08), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.image_outlined, color: _eventPurple)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(logo == null ? 'Organizer logo (optional)' : 'Logo selected', style: const TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 3), const Text('Add a logo that represents your brand', style: TextStyle(fontSize: 12, color: Colors.black54))])), const Icon(Icons.chevron_right)]))),
        const SizedBox(height: 14),
        OutlinedButton.icon(onPressed: _pickLogo, style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(90), side: const BorderSide(color: _eventPurple), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), icon: const Icon(Icons.cloud_upload_outlined), label: const Column(mainAxisSize: MainAxisSize.min, children: [Text('Tap to upload', style: TextStyle(fontWeight: FontWeight.w800)), Text('PNG or JPG up to 5MB', style: TextStyle(fontSize: 11, color: Colors.black54))])),
        const SizedBox(height: 20), _primaryButton('Continue to Payout', Icons.arrow_forward_rounded, () {if (profileKey.currentState!.validate()) setState(() => step = 1);}),
      ]));

  Widget _payoutStep() => Form(key: payoutKey, child: Column(key: const ValueKey(1), crossAxisAlignment: CrossAxisAlignment.start, children: [
        _card(children: [const Row(children: [Icon(Icons.shield_outlined, color: _eventPurple), SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Payout Information', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)), Text('Choose how you want to receive payments from ticket sales.', style: TextStyle(color: Colors.black54, height: 1.4))]))]), const SizedBox(height: 18),
          DropdownButtonFormField<String>(value: method, decoration: _decor('Payout method', Icons.account_balance_wallet_outlined), items: const [DropdownMenuItem(value: 'mobile_money', child: Text('Mobile Money')), DropdownMenuItem(value: 'bank', child: Text('Bank Account')), DropdownMenuItem(value: 'paypal', child: Text('PayPal'))], onChanged: (v) => setState(() => method = v!)),
          const SizedBox(height: 12), if (method == 'mobile_money') DropdownButtonFormField<String>(value: provider, decoration: _decor('Mobile money provider', Icons.phone_android_outlined), items: const ['M-Pesa', 'Airtel Money', 'T-Kash'].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(), onChanged: (v) => setState(() => provider = v!)),
          if (method == 'mobile_money') const SizedBox(height: 12), _field('Payout phone/account details', account, Icons.phone_outlined), _field('Full name on account', accountName, Icons.person_outline),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: _eventPurple.withOpacity(.06), borderRadius: BorderRadius.circular(14)), child: const Row(children: [Icon(Icons.verified_user_outlined, color: _eventPurple), SizedBox(width: 10), Expanded(child: Text('Secure & Verified\nYour payout information is encrypted and only used for payments.', style: TextStyle(height: 1.35)))])),
        ]),
        const SizedBox(height: 18), const Text('Additional Information (Optional)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)), const SizedBox(height: 12), _field('Website (if any)', website, Icons.language_outlined, required: false), _field('Social media link (if any)', social, Icons.link_outlined, required: false),
        CheckboxListTile(value: agreed, contentPadding: EdgeInsets.zero, activeColor: _eventPurple, onChanged: (v) => setState(() => agreed = v ?? false), title: const Text('I confirm that all information provided is accurate and I agree to the Terms of Service and Organizer Policy.', style: TextStyle(fontSize: 13, height: 1.4))),
        const SizedBox(height: 14), Row(children: [Expanded(child: OutlinedButton.icon(onPressed: () => setState(() => step = 0), icon: const Icon(Icons.arrow_back), label: const Text('Back'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)))), const SizedBox(width: 12), Expanded(flex: 2, child: _primaryButton('Review Application', Icons.arrow_forward, () {if (payoutKey.currentState!.validate() && agreed) setState(() => step = 2); else if (!agreed) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please confirm the information and policies.')));}))]),
      ]));

  Widget _reviewStep() => Column(key: const ValueKey(2), crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Review Application', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)), const SizedBox(height: 8), const Text('Confirm your details before submitting for admin approval.', style: TextStyle(color: Colors.black54)), const SizedBox(height: 18),
        _card(children: [_review('Organizer', name.text), _review('Phone', phone.text), _review('Business', business.text.isEmpty ? 'Not provided' : business.text), _review('Payout method', method.replaceAll('_', ' ')), _review('Payout account', account.text), _review('Account holder', accountName.text)]),
        const SizedBox(height: 16), Row(children: [Expanded(child: OutlinedButton.icon(onPressed: () => setState(() => step = 1), icon: const Icon(Icons.arrow_back), label: const Text('Back'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(54)))), const SizedBox(width: 12), Expanded(flex: 2, child: _primaryButton(saving ? 'Submitting…' : 'Submit Application', Icons.check_rounded, saving ? null : submit))]),
        const SizedBox(height: 16), const Center(child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.lock_outline, size: 16, color: Colors.black45), SizedBox(width: 6), Text('Your information is safe and will not be shared.', style: TextStyle(fontSize: 12, color: Colors.black45))])),
      ]);

  Widget _card({required List<Widget> children}) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFEAE7F2))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children));
  Widget _review(String a, String b) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 120, child: Text(a, style: const TextStyle(color: Colors.black54))), Expanded(child: Text(b, style: const TextStyle(fontWeight: FontWeight.w800))) ]));
  InputDecoration _decor(String label, IconData icon) => InputDecoration(labelText: label, prefixIcon: Icon(icon, color: _eventPurple), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5E2EC))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5E2EC))));
  Widget _field(String label, TextEditingController controller, IconData icon, {bool required = true, int lines = 1, int? max}) => Padding(padding: const EdgeInsets.only(bottom: 12), child: TextFormField(controller: controller, maxLines: lines, maxLength: max, decoration: _decor(label, icon), validator: (v) => required && (v == null || v.trim().isEmpty) ? 'Required' : null));
  Widget _primaryButton(String label, IconData icon, VoidCallback? onTap) => FilledButton.icon(onPressed: onTap, icon: Icon(icon), label: Text(label), style: FilledButton.styleFrom(backgroundColor: _eventPurple, minimumSize: const Size.fromHeight(56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), textStyle: const TextStyle(fontWeight: FontWeight.w800)));
  Future<void> _pickLogo() async {final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85); if (x != null && mounted) setState(() => logo = File(x.path));}

  Future<void> submit() async {
    setState(() {saving = true; step = 3;});
    try {
      await widget.api.applyOrganizer({'display_name': name.text.trim(), 'phone': phone.text.trim(), 'business_name': business.text.trim(), 'business_registration': registration.text.trim(), 'bio': bio.text.trim(), 'payout_method': method, 'payout_details': {'account': account.text.trim(), 'account_name': accountName.text.trim(), 'provider': provider, 'website': website.text.trim(), 'social': social.text.trim()}});
      await widget.onDone();
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }
}

class EventPublisherPage extends StatefulWidget {
  const EventPublisherPage({super.key});
  @override
  State<EventPublisherPage> createState() => _EventPublisherPageState();
}

class _EventPublisherPageState extends State<EventPublisherPage> {
  final form = GlobalKey<FormState>();
  final api = EventApiService();
  final title = TextEditingController();
  final venue = TextEditingController();
  final city = TextEditingController();
  final description = TextEditingController();
  DateTime starts = DateTime.now().add(const Duration(days: 7));
  File? cover;
  bool saving = false;
  List<String> categories = [];
  String? category;
  final tickets = <Map<String, dynamic>>[
    {'name': 'Regular', 'type': 'regular', 'price': '1000', 'quantity': '100'}
  ];

  @override
  void initState() {
    super.initState();
    api.categories().then((v) {
      if (!mounted) return;
      setState(() {
        categories = v.where((x) => x != 'All').toList();
        category = categories.isEmpty ? null : categories.first;
      });
    });
  }

  Widget field(String label, TextEditingController controller, {int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: TextFormField(
          controller: controller,
          maxLines: lines,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
        ),
      );

  Future<void> save() async {
    if (!form.currentState!.validate() || category == null) return;
    setState(() => saving = true);
    try {
      await api.createEvent(
        title: title.text,
        category: category!,
        startsAt: starts,
        venue: venue.text,
        city: city.text,
        description: description.text,
        ticketPrice: double.tryParse('${tickets.first['price']}') ?? 0,
        capacity: int.tryParse('${tickets.first['quantity']}') ?? 100,
        cover: cover,
        ticketTypesJson: jsonEncode(tickets),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Event published automatically.')));
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Publish Event')),
        body: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final x = await ImagePicker().pickImage(source: ImageSource.gallery);
                  if (x != null && mounted) setState(() => cover = File(x.path));
                },
                icon: const Icon(Icons.image),
                label: Text(cover == null ? 'Choose cover' : 'Cover selected'),
              ),
              field('Title', title),
              DropdownButtonFormField<String>(
                initialValue: category,
                items: categories.map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
                onChanged: (v) => setState(() => category = v),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              field('Venue', venue),
              field('City', city),
              field('Description', description, lines: 5),
              const SizedBox(height: 12),
              const Text('Tickets', style: TextStyle(fontWeight: FontWeight.bold)),
              ...tickets.map((ticket) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: '${ticket['type']}',
                            items: const ['regular', 'vip', 'vvip', 'couple', 'group', 'free']
                                .map((x) => DropdownMenuItem(value: x, child: Text(x.toUpperCase())))
                                .toList(),
                            onChanged: (v) => setState(() => ticket['type'] = v),
                            decoration: const InputDecoration(labelText: 'Type'),
                          ),
                          TextFormField(
                            initialValue: '${ticket['price']}',
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                            onChanged: (v) => ticket['price'] = v,
                            decoration: const InputDecoration(labelText: 'Price'),
                          ),
                          TextFormField(
                            initialValue: '${ticket['quantity']}',
                            keyboardType: TextInputType.number,
                            onChanged: (v) => ticket['quantity'] = v,
                            decoration: const InputDecoration(labelText: 'Quantity'),
                          ),
                        ],
                      ),
                    ),
                  )),
              TextButton.icon(
                onPressed: () => setState(() => tickets.add({'name': 'VIP', 'type': 'vip', 'price': '0', 'quantity': '50'})),
                icon: const Icon(Icons.add),
                label: const Text('Add ticket type'),
              ),
              FilledButton(onPressed: saving ? null : save, child: Text(saving ? 'Publishing…' : 'Publish Event')),
            ],
          ),
        ),
      );
}
