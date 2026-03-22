import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/api_service.dart';
import '../widgets/app_error_widget.dart';
import '../widgets/item_card.dart';
import '../widgets/skeleton_card.dart';
import 'create_edit_screen.dart';
import 'detail_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<User> _allUsers = [];
  List<User> _localCreatedUsers = [];
  Set<int> _deletedUserIds = {};

  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _query = _searchController.text.trim().toLowerCase();
      });
    });
    _fetchUsers();
  }

  Future<void> _fetchUsers({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _isRefreshing = true;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final users = await widget.apiService.getUsers();

      if (!mounted) return;
      setState(() {
        _allUsers = users;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
      });
    }
  }

  Future<void> _refresh() async {
    await _fetchUsers(refresh: true);
  }

  List<User> get _visibleUsers {
    final merged = [
      ..._localCreatedUsers,
      ..._allUsers.where((user) => !_deletedUserIds.contains(user.id)),
    ];

    if (_query.isEmpty) return merged;

    return merged
        .where((user) => user.name.toLowerCase().contains(_query))
        .toList();
  }

  Future<void> _openCreate() async {
    final result = await Navigator.push<User>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateEditScreen(apiService: widget.apiService),
      ),
    );

    if (result != null) {
      final localUser = result.copyWith(
        id: result.id ?? DateTime.now().millisecondsSinceEpoch,
      );

      setState(() {
        _localCreatedUsers.insert(0, localUser);
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Користувача створено')),
      );
    }
  }

  Future<void> _openEdit(User user) async {
    final result = await Navigator.push<User>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateEditScreen(
          apiService: widget.apiService,
          user: user,
        ),
      ),
    );

    if (result == null) return;

    setState(() {
      final localIndex = _localCreatedUsers.indexWhere((u) => u.id == user.id);
      if (localIndex != -1) {
        _localCreatedUsers[localIndex] = result;
      } else {
        _allUsers = _allUsers.map((u) => u.id == user.id ? result : u).toList();
      }
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Користувача оновлено')),
    );
  }

  Future<void> _openDetail(User user) async {
    if (user.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Неможливо відкрити деталі без ID')),
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          userId: user.id!,
          apiService: widget.apiService,
        ),
      ),
    );
  }

  Future<void> _deleteUser(User user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Підтвердження'),
        content: Text('Видалити користувача "${user.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    ) ??
        false;

    if (!confirmed) return;

    try {
      if (user.id != null) {
        await widget.apiService.deleteUser(user.id!);
      }

      setState(() {
        _localCreatedUsers.removeWhere((u) => u.id == user.id);
        if (user.id != null) {
          _deletedUserIds.add(user.id!);
        }
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Користувача видалено')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleUsers = _visibleUsers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Менеджер користувачів'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: const Text('Додати'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Пошук по імені...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                  tooltip: 'Очистити',
                  onPressed: _searchController.clear,
                  icon: const Icon(Icons.clear),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                if (_isLoading) {
                  return ListView.builder(
                    itemCount: 6,
                    itemBuilder: (_, __) => const SkeletonCard(),
                  );
                }

                if (_errorMessage != null) {
                  return AppErrorWidget(
                    message: _errorMessage!,
                    onRetry: () => _fetchUsers(),
                  );
                }

                if (visibleUsers.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 160),
                        Center(
                          child: Text(
                            'Нічого не знайдено',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Stack(
                  children: [
                    RefreshIndicator(
                      onRefresh: _refresh,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: visibleUsers.length,
                        itemBuilder: (context, index) {
                          final user = visibleUsers[index];
                          return ItemCard(
                            user: user,
                            onTap: () => _openDetail(user),
                            onEdit: () => _openEdit(user),
                            onDelete: () => _deleteUser(user),
                          );
                        },
                      ),
                    ),
                    if (_isRefreshing)
                      const Positioned(
                        top: 12,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}