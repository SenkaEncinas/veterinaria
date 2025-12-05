import 'package:flutter/material.dart';
import 'clientes_detail_screen.dart';

typedef LogSqlFn = void Function(String title, String sql);

class Persona {
  final int id;
  String nombres;
  String identificacion;

  Persona({
    required this.id,
    required this.nombres,
    required this.identificacion,
  });

  Persona copy() => Persona(
        id: id,
        nombres: nombres,
        identificacion: identificacion,
      );
}

class Cliente {
  final int id;
  String codigo;
  String apellidoCabeza;
  String telefono;
  String direccion;
  String cuentaBancaria;

  // ✅ relación N:N mock
  List<Persona> personas;

  Cliente({
    required this.id,
    required this.codigo,
    required this.apellidoCabeza,
    required this.telefono,
    required this.direccion,
    required this.cuentaBancaria,
    this.personas = const [],
  });

  Cliente copy() => Cliente(
        id: id,
        codigo: codigo,
        apellidoCabeza: apellidoCabeza,
        telefono: telefono,
        direccion: direccion,
        cuentaBancaria: cuentaBancaria,
        personas: personas.map((p) => p.copy()).toList(),
      );
}

class ClientesListScreen extends StatefulWidget {
  final LogSqlFn onLog;
  const ClientesListScreen({super.key, required this.onLog});

  @override
  State<ClientesListScreen> createState() => _ClientesListScreenState();
}

class _ClientesListScreenState extends State<ClientesListScreen> {
  final List<Cliente> _clientes = [
    Cliente(
      id: 1,
      codigo: "CL-001",
      apellidoCabeza: "Mamani",
      telefono: "70123456",
      direccion: "Av. Siempre Viva 123",
      cuentaBancaria: "123-456-789",
      personas: [
        Persona(id: 1, nombres: "Juan Mamani", identificacion: "CI-123"),
        Persona(id: 2, nombres: "Rosa Mamani", identificacion: "CI-456"),
      ],
    ),
    Cliente(
      id: 2,
      codigo: "CL-002",
      apellidoCabeza: "Quispe",
      telefono: "76543210",
      direccion: "Calle Luna 456",
      cuentaBancaria: "987-654-321",
      personas: [
        Persona(id: 3, nombres: "Pedro Quispe", identificacion: "CI-789"),
      ],
    ),
  ];

  int _nextId = 3;
  String _filter = "";

  List<Cliente> get _filtered {
    if (_filter.trim().isEmpty) return _clientes;
    final f = _filter.toLowerCase();
    return _clientes.where((c) {
      return c.codigo.toLowerCase().contains(f) ||
          c.apellidoCabeza.toLowerCase().contains(f) ||
          c.telefono.toLowerCase().contains(f);
    }).toList();
  }

  void _logInsert(Cliente c) {
    widget.onLog(
      "Crear cliente",
      """
BEGIN TRANSACTION;
INSERT INTO cliente(codigo, apellido_cabeza, telefono, direccion, cuenta_bancaria)
VALUES('${c.codigo}','${c.apellidoCabeza}','${c.telefono}','${c.direccion}','${c.cuentaBancaria}');
COMMIT;
""".trim(),
    );
  }

  void _logUpdate(Cliente c) {
    widget.onLog(
      "Editar cliente",
      """
BEGIN TRANSACTION;
UPDATE cliente
SET apellido_cabeza='${c.apellidoCabeza}',
    telefono='${c.telefono}',
    direccion='${c.direccion}',
    cuenta_bancaria='${c.cuentaBancaria}'
WHERE codigo='${c.codigo}';
COMMIT;
""".trim(),
    );
  }

  void _logDelete(Cliente c) {
    widget.onLog(
      "Eliminar cliente",
      """
BEGIN TRANSACTION;
DELETE FROM cliente WHERE codigo='${c.codigo}';
COMMIT;
""".trim(),
    );
  }

  Future<void> _openNew() async {
    final newCliente = Cliente(
      id: _nextId,
      codigo: "CL-${_nextId.toString().padLeft(3, '0')}",
      apellidoCabeza: "",
      telefono: "",
      direccion: "",
      cuentaBancaria: "",
      personas: [],
    );

    final created = await Navigator.push<Cliente>(
      context,
      MaterialPageRoute(
        builder: (_) => ClienteDetailScreen(
          onLog: widget.onLog,
          isNew: true,
          cliente: newCliente,
        ),
      ),
    );

    if (created != null) {
      setState(() {
        _clientes.add(created);
        _nextId++;
      });
      _logInsert(created);
    }
  }

  Future<void> _openEdit(Cliente c) async {
    final edited = await Navigator.push<Cliente>(
      context,
      MaterialPageRoute(
        builder: (_) => ClienteDetailScreen(
          onLog: widget.onLog,
          isNew: false,
          cliente: c.copy(),
        ),
      ),
    );

    if (edited != null) {
      setState(() {
        final idx = _clientes.indexWhere((x) => x.id == c.id);
        if (idx != -1) _clientes[idx] = edited;
      });
      _logUpdate(edited);
    }
  }

  void _confirmDelete(Cliente c) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar cliente"),
        content: Text("¿Seguro que quieres eliminar a ${c.apellidoCabeza}?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _clientes.removeWhere((x) => x.id == c.id));
              _logDelete(c);
              Navigator.pop(context);
            },
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "Clientes & Personas",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            SizedBox(
              height: 44,
              child: ElevatedButton.icon(
                onPressed: _openNew,
                icon: const Icon(Icons.add),
                label: const Text("Nuevo cliente"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: "Buscar por código, apellido o teléfono...",
            suffixIcon: _filter.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _filter = ""),
                  ),
          ),
          onChanged: (v) => setState(() => _filter = v),
        ),
        const SizedBox(height: 12),

        Expanded(
          child: Card(
            child: _filtered.isEmpty
                ? const Center(child: Text("No hay clientes"))
                : ListView.separated(
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) =>
                        Divider(height: 1, color: Colors.blueGrey.shade100),
                    itemBuilder: (context, i) {
                      final c = _filtered[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: cs.primaryContainer,
                          child: Text(
                            c.apellidoCabeza.isEmpty
                                ? "?"
                                : c.apellidoCabeza[0].toUpperCase(),
                            style: TextStyle(color: cs.onPrimaryContainer),
                          ),
                        ),
                        title: Text(
                          "${c.codigo} • ${c.apellidoCabeza}",
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          "${c.telefono} • ${c.direccion}\nPersonas: ${c.personas.length}",
                        ),
                        isThreeLine: true,
                        trailing: Wrap(
                          spacing: 6,
                          children: [
                            IconButton(
                              tooltip: "Editar",
                              onPressed: () => _openEdit(c),
                              icon: const Icon(Icons.edit),
                            ),
                            IconButton(
                              tooltip: "Eliminar",
                              onPressed: () => _confirmDelete(c),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
