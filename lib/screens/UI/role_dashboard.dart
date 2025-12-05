import 'package:flutter/material.dart';

typedef OpenPageFn = void Function(String id, String label);

class RoleDashboard extends StatelessWidget {
  final String title;
  final List<(String id, String label, IconData icon)> quick;
  final OpenPageFn onOpen;

  const RoleDashboard({
    super.key,
    required this.title,
    required this.quick,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text("Fase 0: solo navegación / mock."),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.count(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: quick.map((q) {
              return Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onOpen(q.$1, q.$2),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(q.$3, size: 28),
                        const Spacer(),
                        Text(q.$2,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        const Text("Abrir módulo",
                            style: TextStyle(color: Colors.black54)),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
