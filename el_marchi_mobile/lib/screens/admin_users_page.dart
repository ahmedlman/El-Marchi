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
  static const _pageSize = 50;

  List<Map<String, dynamic>> _pendingWholesalers = [];
  final ScrollController _scrollController = ScrollController();
  final Set<int> _approvingUserIds = {};
  int? _cursor;
  int _requestGeneration = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _errorMessage;
  String? _loadMoreError;

  AppLocalizations get _strings => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadPendingWholesalers();
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> _loadPendingWholesalers({bool reset = true}) async {
    if (!reset && (_isLoading || _isLoadingMore || !_hasMore)) return;
    final generation = reset ? ++_requestGeneration : _requestGeneration;
    final beforeId = reset ? null : _cursor;
    setState(() {
      if (reset) {
        _pendingWholesalers = [];
        _cursor = null;
        _isLoading = true;
        _errorMessage = null;
        _loadMoreError = null;
        _hasMore = true;
      } else {
        _isLoadingMore = true;
        _loadMoreError = null;
      }
    });

    try {
      final users = await ApiService.getPendingWholesalers(beforeId: beforeId);
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _pendingWholesalers.addAll(users);
        if (users.isNotEmpty) {
          _cursor = int.tryParse(users.last['id'].toString());
        }
        _hasMore = users.length == _pageSize;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (error) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        final message = error.toString().replaceFirst('Exception: ', '');
        if (reset) {
          _errorMessage =
              '${_strings.loadingPendingWholesalersFailed}\n$message';
        } else {
          _loadMoreError = message;
        }
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.extentAfter < 400) {
      _loadPendingWholesalers(reset: false);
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
            onPressed: _isLoading ? null : () => _loadPendingWholesalers(),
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
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount:
            _pendingWholesalers.length +
            (_hasMore || _loadMoreError != null ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          if (index == _pendingWholesalers.length) {
            if (_isLoadingMore) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return Center(
              child: TextButton(
                onPressed: () => _loadPendingWholesalers(reset: false),
                child: Text(
                  _loadMoreError == null ? strings.loadMore : strings.retry,
                ),
              ),
            );
          }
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
