import 'package:flutter/material.dart';
import '../../UI/role_dashboard.dart';

class ReceptionHome extends StatelessWidget {
  final OpenPageFn onOpen;
  const ReceptionHome({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return RoleDashboard(
      title: "Dashboard Recepción / Admin Vet",
      onOpen: onOpen,
      quick: const [
        ("clientes", "Clientes & Personas", Icons.group),
        ("mascotas", "Mascotas", Icons.pets),
        ("atenciones", "Atenciones", Icons.medical_services),
        ("cuentas", "Cuentas & Pagos", Icons.account_balance_wallet),
        ("reportes", "Reportes", Icons.bar_chart),
      ],
    );
  }
}
