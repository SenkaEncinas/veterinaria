import 'package:flutter/material.dart';
import '../../UI/role_dashboard.dart';

class RescuerHome extends StatelessWidget {
  final OpenPageFn onOpen;
  const RescuerHome({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return RoleDashboard(
      title: "Dashboard Rescatista",
      onOpen: onOpen,
      quick: const [
        ("rescates", "Rescates", Icons.volunteer_activism),
        ("seguimiento", "Seguimiento", Icons.event),
        ("postulantes", "Postulantes", Icons.assignment),
      ],
    );
  }
}
