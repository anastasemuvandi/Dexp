import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../providers/expense_provider.dart';
import '../utils/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionHeader(label: 'Data'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.download_outlined,
                      color: kPrimary),
                  title: const Text('Export to CSV'),
                  subtitle: const Text('Share all expenses as a CSV file'),
                  trailing:
                      const Icon(Icons.chevron_right, color: kTextSecondary),
                  onTap: () async {
                    try {
                      final provider = context.read<ExpenseProvider>();
                      final file = await provider.exportCsv();
                      await Share.shareXFiles(
                        [XFile(file.path)],
                        subject: 'Family Expenses Export',
                      );
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Export failed: $e')),
                        );
                      }
                    }
                  },
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading:
                      const Icon(Icons.delete_forever_outlined, color: kDanger),
                  title: const Text('Clear All Data',
                      style: TextStyle(color: kDanger)),
                  subtitle: const Text('Permanently delete all expenses and budgets'),
                  onTap: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Clear all data?'),
                        content: const Text(
                            'This will permanently delete ALL expenses and budgets. This action cannot be undone.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: kDanger),
                            child: const Text('Delete Everything'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true && context.mounted) {
                      await context.read<ExpenseProvider>().clearAll();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('All data cleared')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _SectionHeader(label: 'Categories'),
          Card(
            child: Column(
              children: [
                _CategoryManagerTile(),
              ],
            ),
          ),

          const SizedBox(height: 20),
          _SectionHeader(label: 'About'),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.info_outline, color: kPrimary),
                  title: Text('Family Expenses'),
                  subtitle: Text('Version 1.0.0 — Offline-first expense tracker'),
                ),
                Divider(height: 1, indent: 56),
                ListTile(
                  leading: Icon(Icons.lock_outline, color: kSuccess),
                  title: Text('100% Offline'),
                  subtitle: Text('All data stays on your device'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: Text(label.toUpperCase(),
            style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: kTextSecondary,
                letterSpacing: 0.8)),
      );
}

class _CategoryManagerTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.category_outlined, color: kPrimary),
      title: const Text('Manage Categories'),
      subtitle: const Text('Add or remove custom categories'),
      trailing: const Icon(Icons.chevron_right, color: kTextSecondary),
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(20))),
        builder: (_) => const _CategoriesSheet(),
      ),
    );
  }
}

class _CategoriesSheet extends StatefulWidget {
  const _CategoriesSheet();

  @override
  State<_CategoriesSheet> createState() => _CategoriesSheetState();
}

class _CategoriesSheetState extends State<_CategoriesSheet> {
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      expand: false,
      builder: (ctx, scrollCtrl) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: kDivider,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text('Categories',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        hintText: 'New category name…',
                        isDense: true,
                      ),
                      textCapitalization:
                          TextCapitalization.words,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final name = _ctrl.text.trim();
                      if (name.isEmpty) return;
                      await context
                          .read<ExpenseProvider>()
                          .addCategory(name);
                      _ctrl.clear();
                    },
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 13)),
                    child: const Text('Add'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                itemCount: provider.categories.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 56),
                itemBuilder: (ctx, i) {
                  final cat = provider.categories[i];
                  return ListTile(
                    leading: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: categoryColor(i).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          cat.name.substring(0, 1),
                          style: TextStyle(
                              color: categoryColor(i),
                              fontWeight: FontWeight.w700,
                              fontSize: 14),
                        ),
                      ),
                    ),
                    title: Text(cat.name),
                    subtitle: Text(
                        cat.isCustom ? 'Custom' : 'Default',
                        style: const TextStyle(
                            fontSize: 11)),
                    trailing: cat.isCustom
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: kDanger, size: 20),
                            onPressed: () async {
                              await context
                                  .read<ExpenseProvider>()
                                  .deleteCategory(cat.id!);
                            },
                          )
                        : null,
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
