import 'package:flutter/material.dart';
import '../../UI/role_dashboard.dart';

class SponsorHome extends StatelessWidget {
  final OpenPageFn onOpen;
  const SponsorHome({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return RoleDashboard(
      title: "Dashboard Mecenas",
      onOpen: onOpen,
      quick: const [
        ("mecenas", "Aportes Mensuales", Icons.favorite),
        ("rescates", "Mascotas Apadrinadas", Icons.pets),
        ("seguimiento", "Solicitar Visita", Icons.event),
      ],
    );
  }
}
