import 'package:flutter/material.dart';
import '../../UI/role_dashboard.dart';

class VetHome extends StatelessWidget {
  final OpenPageFn onOpen;
  const VetHome({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return RoleDashboard(
      title: "Dashboard Veterinario",
      onOpen: onOpen,
      quick: const [
        ("mascotas", "Mascotas", Icons.pets),
        ("atenciones", "Atenciones", Icons.medical_services),
        ("vacunas", "Vacunación", Icons.vaccines),
        ("seguimiento", "Seguimiento", Icons.event),
        ("cuentas", "Cuentas", Icons.account_balance_wallet),
      ],
    );
  }
}
