import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/right_side_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../domain/entities/inventory_entities.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final InventoryRepository _repo = sl<InventoryRepository>();
  final TextEditingController _searchCtrl = TextEditingController();
  bool _loading = true;
  List<ProductCategory> _categories = <ProductCategory>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final List<ProductCategory> items =
        await _repo.listCategories(query: _searchCtrl.text);
    if (mounted) {
      setState(() {
        _categories = items;
        _loading = false;
      });
    }
  }

  Future<void> _showCategorySheet({ProductCategory? existing}) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController nameCtrl =
        TextEditingController(text: existing?.name ?? '');
    final TextEditingController descCtrl =
        TextEditingController(text: existing?.description ?? '');
    String? error;

    final bool? saved = await showRightSideSheet<bool>(
      context: context,
      width: 440,
      title: existing == null
          ? '${l10n.commonAdd} ${l10n.navCategories}'
          : '${l10n.commonEdit} ${l10n.navCategories}',
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (error != null) ...<Widget>[
                            Text(
                              error!,
                              style: TextStyle(
                                color: Theme.of(ctx).colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: nameCtrl,
                            decoration: InputDecoration(
                              labelText: l10n.navCategories,
                            ),
                            validator: (String? v) =>
                                (v == null || v.trim().isEmpty)
                                    ? l10n.validationRequired
                                    : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: descCtrl,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: l10n.commonDescription,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(l10n.commonCancel),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          try {
                            if (existing == null) {
                              await _repo.createCategory(
                                name: nameCtrl.text,
                                description: descCtrl.text,
                                actorUserId: auth.user.id,
                              );
                            } else {
                              await _repo.updateCategory(
                                id: existing.id,
                                name: nameCtrl.text,
                                description: descCtrl.text,
                                actorUserId: auth.user.id,
                              );
                            }
                            if (ctx.mounted) Navigator.of(ctx).pop(true);
                          } catch (e) {
                            setSheetState(() => error = e.toString());
                          }
                        },
                        child: Text(l10n.commonSave),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true) await _load();
  }

  Future<void> _deleteCategory(ProductCategory cat) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text('${l10n.commonDelete} "${cat.name}"?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _repo.deleteCategory(id: cat.id, actorUserId: auth.user.id);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final bool canCreate =
        auth is AuthAuthenticated && auth.canCreate(AppModules.categories);
    final bool canEdit =
        auth is AuthAuthenticated && auth.canEdit(AppModules.categories);
    final bool canDelete =
        auth is AuthAuthenticated && auth.canDelete(AppModules.categories);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 280,
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: l10n.commonSearch,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (_) => _load(),
              ),
            ),
            if (canCreate)
              FilledButton.icon(
                onPressed: () => _showCategorySheet(),
                icon: const Icon(Icons.add),
                label: Text('${l10n.commonAdd} ${l10n.navCategories}'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _categories.isEmpty
                  ? Center(child: Text(l10n.prodNoCategories))
                  : Card(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                          columns: <DataColumn>[
                            DataColumn(label: Text(l10n.navCategories)),
                            DataColumn(label: Text(l10n.commonDescription)),
                            DataColumn(label: Text(l10n.commonActions)),
                          ],
                          rows: _categories.map((ProductCategory c) {
                            return DataRow(
                              cells: <DataCell>[
                                DataCell(Text(c.name)),
                                DataCell(Text(c.description ?? '-')),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      if (canEdit)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              _showCategorySheet(existing: c),
                                        ),
                                      if (canDelete)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                          ),
                                          onPressed: () => _deleteCategory(c),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
        ),
      ],
    );
  }
}
