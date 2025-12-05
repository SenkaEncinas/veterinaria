import 'package:flutter/material.dart';
import '../../UI/role_dashboard.dart';

class ShelterHome extends StatelessWidget {
  final OpenPageFn onOpen;
  const ShelterHome({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return RoleDashboard(
      title: "Dashboard Refugio",
      onOpen: onOpen,
      quick: const [
        ("rescates", "Mascotas Rescatadas", Icons.volunteer_activism),
        ("refugio", "Hospedaje & Cuidados", Icons.home_work),
        ("cuentas", "Cuentas", Icons.account_balance_wallet),
      ],
    );
  }
}
