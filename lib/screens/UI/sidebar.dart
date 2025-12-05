import 'package:flutter/material.dart';

class SidebarItem {
  final String id;
  final String label;
  final IconData icon;
  const SidebarItem(this.id, this.label, this.icon);
}

class Sidebar extends StatelessWidget {
  final List<SidebarItem> items;
  final String currentPage;
  final void Function(String id, String label) onOpen;

  const Sidebar({
    super.key,
    required this.items,
    required this.currentPage,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: const Color(0xFF0B1F2A),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Text("🐾", style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Vet DB",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                  Text("Mock UI",
                      style:
                          TextStyle(color: Colors.white70, fontSize: 12))
                ],
              )
            ],
          ),
          const SizedBox(height: 14),
          const Text("NAVEGACIÓN",
              style: TextStyle(
                  color: Color(0xFF9FB6C6),
                  fontSize: 12,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: items.map((p) {
                final active = currentPage == p.id;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: InkWell(
                    onTap: () => onOpen(p.id, p.label),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: active
                            ? Colors.white.withOpacity(.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: active
                            ? Border.all(
                                color: Colors.white.withOpacity(.18))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Icon(p.icon, size: 18, color: Colors.white70),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(p.label,
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 14.5)),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
