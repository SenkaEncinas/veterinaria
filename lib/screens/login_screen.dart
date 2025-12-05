import 'package:flutter/material.dart';
import 'shell_screen.dart';
import 'UI/sql_widget.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final roles = const [
    'Recepción / Admin Vet',
    'Veterinario',
    'Voluntario Refugio',
    'Rescatista',
    'Mecenas',
    'Administrador General',
  ];

  String? selectedRole;
  final List<SqlAction> _sqlActions = [];

  void _log(String title, String sql) {
    setState(() => _sqlActions.insert(0, SqlAction(title: title, sql: sql)));
  }

  void _goToShell() {
    final role = selectedRole ?? "Sin rol";
    _log("Inicio de sesión (mock)", "-- Login simulado\nSELECT '$role' AS rol;");

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ShellScreen(role: role, seedActions: _sqlActions),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Row(
        children: [
          Expanded(
            flex: 6,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cs.primary, cs.primaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("🐾", style: TextStyle(fontSize: 72)),
                    SizedBox(height: 8),
                    Text("Veterinaria • Proyecto BD",
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    SizedBox(height: 6),
                    Text("Fase 0: solo redirección",
                        style: TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text("Ingreso (Mock)",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: selectedRole,
                          decoration: const InputDecoration(
                            labelText: "Selecciona rol",
                          ),
                          items: roles
                              .map((r) =>
                                  DropdownMenuItem(value: r, child: Text(r)))
                              .toList(),
                          onChanged: (v) => setState(() => selectedRole = v),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton(
                            onPressed: _goToShell,
                            child: const Text("Entrar"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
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
    );
  }
}
