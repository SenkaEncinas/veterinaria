import 'package:flutter/material.dart';
import '../../UI/role_dashboard.dart';

class AdminHome extends StatelessWidget {
  final OpenPageFn onOpen;
  const AdminHome({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return RoleDashboard(
      title: "Dashboard Administrador General",
      onOpen: onOpen,
      quick: const [
        ("clientes", "Clientes", Icons.group),
        ("mascotas", "Mascotas", Icons.pets),
        ("rescates", "Rescates", Icons.volunteer_activism),
        ("adopciones", "Adopciones", Icons.handshake),
        ("reportes", "Reportes", Icons.bar_chart),
        ("config", "Configuración", Icons.settings),
      ],
    );
  }
}
