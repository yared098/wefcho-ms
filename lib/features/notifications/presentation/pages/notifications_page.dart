import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/notification_service.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final NotificationService _service = sl<NotificationService>();
  bool _loading = true;
  List<AppNotification> _notifications = <AppNotification>[];

  @override
  void initState() {
    super.initState();
    _load(evaluate: true);
  }

  Future<void> _load({bool evaluate = false}) async {
    setState(() => _loading = true);
    if (evaluate) {
      await _service.evaluateAndDispatch();
    }
    final List<AppNotification> items = await _service.listNotifications();
    if (mounted) {
      setState(() {
        _notifications = items;
        _loading = false;
      });
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'out_of_stock':
      case 'credit_overdue':
        return Icons.error_outline;
      case 'low_stock':
      case 'credit_due_today':
        return Icons.warning_amber_outlined;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: <Widget>[
            FilledButton.tonalIcon(
              onPressed: () => _load(evaluate: true),
              icon: const Icon(Icons.sync),
              label: Text(l10n.notifCheckReminders),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                await _service.markAllAsRead();
                await _load();
              },
              icon: const Icon(Icons.done_all),
              label: Text(l10n.notifMarkAllRead),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _notifications.isEmpty
                  ? Center(child: Text(l10n.notifEmpty))
                  : ListView.separated(
                      itemCount: _notifications.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (BuildContext context, int i) {
                        final AppNotification n = _notifications[i];
                        return Card(
                          child: ListTile(
                            leading: Icon(
                              _iconForType(n.type),
                              color: n.isRead
                                  ? Theme.of(context).colorScheme.outline
                                  : Theme.of(context).colorScheme.primary,
                            ),
                            title: Text(
                              n.title,
                              style: TextStyle(
                                fontWeight: n.isRead
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${n.message}\n${fmt.format(n.createdAt)}',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                IconButton(
                                  tooltip: l10n.notifCopyMessage,
                                  icon: const Icon(Icons.copy_outlined),
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: n.message),
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(l10n.notifCopied),
                                        ),
                                      );
                                    }
                                  },
                                ),
                                if (!n.isRead)
                                  IconButton(
                                    tooltip: l10n.notifMarkRead,
                                    icon: const Icon(Icons.check_outlined),
                                    onPressed: () async {
                                      await _service.markAsRead(n.id);
                                      await _load();
                                    },
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
