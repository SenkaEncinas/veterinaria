import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SqlAction {
  final String title;
  final String sql;
  final DateTime time;

  SqlAction({required this.title, required this.sql, DateTime? time})
      : time = time ?? DateTime.now();
}

class SqlPanel extends StatelessWidget {
  final List<SqlAction> actions;
  final VoidCallback onClear;
  final VoidCallback onCopy;

  const SqlPanel({
    super.key,
    required this.actions,
    required this.onClear,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      color: cs.primaryContainer.withOpacity(.95),
      child: Column(
        children: [
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            color: cs.primary,
            child: Row(
              children: [
                const Icon(Icons.code, color: Colors.white),
                const SizedBox(width: 8),
                const Text(
                  "Acciones SQL",
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onCopy,
                  child: const Text("Copiar",
                      style: TextStyle(color: Colors.white)),
                ),
                TextButton(
                  onPressed: onClear,
                  child: const Text("Limpiar",
                      style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          Expanded(
            child: actions.isEmpty
                ? const Center(
                    child: Text("Aún no hay acciones",
                        style: TextStyle(color: Colors.white70)),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(10),
                    itemCount: actions.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final a = actions[i];
                      final t =
                          "${a.time.hour.toString().padLeft(2, '0')}:"
                          "${a.time.minute.toString().padLeft(2, '0')}:"
                          "${a.time.second.toString().padLeft(2, '0')}";
                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.12)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("$t • ${a.title}",
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: SelectableText(
                                a.sql,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12.5,
                                  height: 1.4,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

void copySqlToClipboard(List<SqlAction> actions) {
  final all = actions
      .map((a) => a.sql)
      .toList()
      .reversed
      .join("\n\n-- -----------------\n\n");
  Clipboard.setData(ClipboardData(text: all));
}
