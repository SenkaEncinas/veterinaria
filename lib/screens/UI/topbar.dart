import 'package:flutter/material.dart';

class Topbar extends StatelessWidget {
  final String role;
  final VoidCallback onLogout;

  const Topbar({
    super.key,
    required this.role,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primaryContainer, cs.primary],
        ),
        boxShadow: [
          BoxShadow(blurRadius: 8, color: Colors.black.withOpacity(.08))
        ],
      ),
      child: Row(
        children: [
          const Text(
            "Veterinaria • Proyecto BD",
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const Spacer(),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.18),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              "Rol: $role",
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),

          const Text(
            "Usuario",
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 10),

          // ✅ Botón cerrar sesión
          OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout, size: 18),
            label: const Text("Cerrar sesión"),
            style: OutlinedButton.styleFrom(
              foregroundColor: cs.onPrimary,
              side: BorderSide(color: Colors.white.withOpacity(.7)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
