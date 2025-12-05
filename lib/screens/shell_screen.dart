import 'package:flutter/material.dart';
import 'UI/sql_widget.dart';
import 'UI/sidebar.dart';
import 'UI/topbar.dart';
import 'placeholder_page.dart';
import 'login_screen.dart';
import 'clientes_list_screen.dart';

// roles homes
import 'roles/admin/admin_home.dart';
import 'roles/reception/reception_home.dart';
import 'roles/vet/vet_home.dart';
import 'roles/shelter/shelter_home.dart';
import 'roles/rescuer/rescuer_home.dart';
import 'roles/sponsor/sponsor_home.dart';

// Fase 1 (si no lo tienes aún, puedes comentar este import)
// import 'clientes_list_screen.dart';

class ShellScreen extends StatefulWidget {
  final String role;
  final List<SqlAction> seedActions;

  const ShellScreen({
    super.key,
    required this.role,
    this.seedActions = const [],
  });

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  late List<SqlAction> _sqlActions;
  String currentPage = "dashboard";

  // ===== Menú completo (catálogo) =====
  final List<SidebarItem> _allItems = const [
    SidebarItem("dashboard", "Dashboard", Icons.home),

    SidebarItem("clientes", "Clientes & Personas", Icons.group),
    SidebarItem("mascotas", "Mascotas", Icons.pets),
    SidebarItem("atenciones", "Atenciones", Icons.medical_services),
    SidebarItem("vacunas", "Vacunación", Icons.vaccines),

    SidebarItem("rescates", "Rescates", Icons.volunteer_activism),
    SidebarItem("refugio", "Refugio", Icons.home_work),

    SidebarItem("mecenas", "Mecenas", Icons.favorite),
    SidebarItem("postulantes", "Postulantes", Icons.assignment),
    SidebarItem("adopciones", "Adopciones", Icons.handshake),
    SidebarItem("seguimiento", "Seguimiento", Icons.event),

    SidebarItem("cuentas", "Cuentas", Icons.account_balance_wallet),
    SidebarItem("reportes", "Reportes", Icons.bar_chart),
    SidebarItem("config", "Configuración", Icons.settings),
  ];

  // ===== Permisos por rol =====
  final Map<String, Set<String>> _rolePermissions = {
    "Recepción / Admin Vet": {
      "dashboard",
      "clientes",
      "mascotas",
      "atenciones",
      "vacunas",
      "cuentas",
      "reportes",
    },
    "Veterinario": {
      "dashboard",
      "mascotas",
      "atenciones",
      "vacunas",
      "seguimiento",
      "cuentas",
    },
    "Voluntario Refugio": {"dashboard", "rescates", "refugio", "cuentas"},
    "Rescatista": {"dashboard", "rescates", "postulantes", "seguimiento"},
    "Mecenas": {"dashboard", "mecenas", "rescates", "seguimiento", "cuentas"},
    "Administrador General": {
      "dashboard",
      "clientes",
      "mascotas",
      "atenciones",
      "vacunas",
      "rescates",
      "refugio",
      "mecenas",
      "postulantes",
      "adopciones",
      "seguimiento",
      "cuentas",
      "reportes",
      "config",
    },
  };

  Set<String> get _allowedIds =>
      _rolePermissions[widget.role] ??
      _rolePermissions["Administrador General"]!;

  List<SidebarItem> get _itemsForRole =>
      _allItems.where((i) => _allowedIds.contains(i.id)).toList();

  @override
  void initState() {
    super.initState();
    _sqlActions = List.of(widget.seedActions);
    _log("Entró al sistema", "SELECT 'entered_app' AS action;");
  }

  void _log(String title, String sql) {
    setState(() => _sqlActions.insert(0, SqlAction(title: title, sql: sql)));
  }

  void _openPage(String id, String label) {
    if (!_allowedIds.contains(id)) {
      _log(
        "Acceso denegado → $label",
        "-- Permiso denegado (mock)\nSELECT 'access_denied_$id' AS action;",
      );
      return;
    }

    setState(() => currentPage = id);
    _log(
      "Navegación → $label",
      "-- Navegación (mock)\nSELECT 'redirect_to_$id' AS action;",
    );
  }

  // ✅ Cerrar sesión
  void _logout() {
    _log("Cerrar sesión", "-- Logout simulado\nSELECT 'logout' AS action;");

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  Widget _roleDashboard() {
    switch (widget.role) {
      case "Veterinario":
        return VetHome(onOpen: _openPage);
      case "Recepción / Admin Vet":
        return ReceptionHome(onOpen: _openPage);
      case "Voluntario Refugio":
        return ShelterHome(onOpen: _openPage);
      case "Rescatista":
        return RescuerHome(onOpen: _openPage);
      case "Mecenas":
        return SponsorHome(onOpen: _openPage);
      default:
        return AdminHome(onOpen: _openPage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final showRightSql = w >= 1000;

    final roleItems = _itemsForRole;

    if (!_allowedIds.contains(currentPage)) {
      currentPage = "dashboard";
    }

    final currentLabel = roleItems
        .firstWhere(
          (i) => i.id == currentPage,
          orElse: () => const SidebarItem("dashboard", "Dashboard", Icons.home),
        )
        .label;

    return Scaffold(
      body: Row(
        children: [
          Sidebar(
            items: roleItems,
            currentPage: currentPage,
            onOpen: _openPage,
          ),

          Expanded(
            child: Column(
              children: [
                // ✅ Topbar con logout
                Topbar(role: widget.role, onLogout: _logout),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: () {
                      if (currentPage == "dashboard") return _roleDashboard();

                      if (currentPage == "clientes") {
                        return ClientesListScreen(onLog: _log);
                      }

                      return PlaceholderPage(title: currentLabel);
                    }(),
                  ),
                ),
              ],
            ),
          ),

          if (showRightSql)
            SizedBox(
              width: 330,
              child: SqlPanel(
                actions: _sqlActions,
                onClear: () => setState(_sqlActions.clear),
                onCopy: () {
                  copySqlToClipboard(_sqlActions);
                  _log("Copiado", "SELECT 'copied_to_clipboard' AS action;");
                },
              ),
            ),
        ],
      ),

      bottomSheet: showRightSql
          ? null
          : SizedBox(
              height: 280,
              child: SqlPanel(
                actions: _sqlActions,
                onClear: () => setState(_sqlActions.clear),
                onCopy: () {
                  copySqlToClipboard(_sqlActions);
                  _log("Copiado", "SELECT 'copied_to_clipboard' AS action;");
                },
              ),
            ),
    );
  }
}
