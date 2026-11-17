import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  List<Map<String, dynamic>> _pendingWholesalers = [];
  final Set<int> _approvingUserIds = {};
  bool _isLoading = true;
  String? _errorMessage;

  AppLocalizations get _strings => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _loadPendingWholesalers();
  }

  Future<void> _loadPendingWholesalers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final users = await ApiService.getPendingWholesalers();
      if (!mounted) return;
      setState(() {
        _pendingWholesalers = users;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            '${_strings.loadingPendingWholesalersFailed}\n'
            '${error.toString().replaceFirst('Exception: ', '')}';
        _isLoading = false;
      });
    }
  }

  Future<void> _approveWholesaler(int userId) async {
    setState(() => _approvingUserIds.add(userId));
    try {
      await ApiService.approveWholesaler(userId);
      if (!mounted) return;
      setState(() {
        _pendingWholesalers.removeWhere((user) => user['id'] == userId);
        _approvingUserIds.remove(userId);
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_strings.wholesalerApproved)));
    } catch (error) {
      if (!mounted) return;
      setState(() => _approvingUserIds.remove(userId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = _strings;
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.pendingWholesalersTitle),
        actions: [
          IconButton(
            tooltip: strings.retry,
            onPressed: _isLoading ? null : _loadPendingWholesalers,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(strings),
    );
  }

  Widget _buildBody(AppLocalizations strings) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _loadPendingWholesalers,
                child: Text(strings.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (_pendingWholesalers.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadPendingWholesalers,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.55,
              child: Center(
                child: Text(
                  strings.noPendingWholesalers,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.mute),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPendingWholesalers,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _pendingWholesalers.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final user = _pendingWholesalers[index];
          final userId = int.tryParse(user['id'].toString());
          final name = user['full_name']?.toString() ?? strings.notProvided;
          final phone = user['phone']?.toString() ?? strings.notProvided;
          final isApproving =
              userId != null && _approvingUserIds.contains(userId);

          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.card2,
                child: Icon(Icons.storefront_outlined, color: AppColors.leaf),
              ),
              title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(phone),
              trailing: userId == null
                  ? null
                  : isApproving
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : IconButton(
                      tooltip: strings.approveWholesaler,
                      onPressed: () => _approveWholesaler(userId),
                      icon: const Icon(
                        Icons.check_circle_outline,
                        color: AppColors.leaf,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
