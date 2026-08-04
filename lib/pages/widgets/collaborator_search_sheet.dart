import 'dart:async';
import 'package:flutter/material.dart';
import 'package:syfplus/widget/mynetworkimg.dart';
import 'package:syfplus/widget/mytext.dart';
import 'package:syfplus/webservice/apiservice.dart';

class CollaboratorSearchSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onSelect;
  const CollaboratorSearchSheet({super.key, required this.onSelect});

  @override
  State<CollaboratorSearchSheet> createState() =>
      _CollaboratorSearchSheetState();
}

class _CollaboratorSearchSheetState extends State<CollaboratorSearchSheet> {
  final TextEditingController searchCtrl = TextEditingController();
  List<Map<String, dynamic>> searchResults = [];
  bool isLoading = false;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    searchCtrl.removeListener(_onSearchChanged);
    searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch();
    });
  }

  Future<void> _performSearch() async {
    final query = searchCtrl.text.trim();
    if (query.isEmpty) {
      if (mounted) setState(() => searchResults = []);
      return;
    }
    if (mounted) setState(() => isLoading = true);
    try {
      final users = await ApiService().searchUsers(query, 50);
      if (mounted) setState(() => searchResults = users);
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1C1C1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: searchCtrl,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search by name or username",
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search, color: Colors.white),
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : searchResults.isEmpty
                  ? Center(
                      child: MyText(
                        text: "No users found",
                        color: Colors.white70,
                      ),
                    )
                  : ListView.separated(
                      controller: controller,
                      itemCount: searchResults.length,
                      separatorBuilder: (_, index) =>
                          Divider(color: Colors.grey[800]),
                      itemBuilder: (ctx, idx) {
                        final user = searchResults[idx];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: MyNetworkImage(
                              imagePath: user['image'] ?? '',
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: MyText(
                            text: user['full_name'] ?? user['user_name'] ?? '',
                            color: Colors.white,
                          ),
                          subtitle: MyText(
                            text: '${user['user_name']}',
                            color: Colors.white70,
                          ),
                          onTap: () {
                            widget.onSelect(user);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
