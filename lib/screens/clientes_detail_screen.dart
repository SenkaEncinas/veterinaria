import 'package:flutter/material.dart';
import 'clientes_list_screen.dart';

class ClienteDetailScreen extends StatefulWidget {
  final Cliente cliente;
  final bool isNew;
  final LogSqlFn onLog;

  const ClienteDetailScreen({
    super.key,
    required this.cliente,
    required this.isNew,
    required this.onLog,
  });

  @override
  State<ClienteDetailScreen> createState() => _ClienteDetailScreenState();
}

class _ClienteDetailScreenState extends State<ClienteDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _codigo;
  late final TextEditingController _apellido;
  late final TextEditingController _telefono;
  late final TextEditingController _direccion;
  late final TextEditingController _cuenta;

  late TabController _tabs;

  // pool mock global de personas (para simular "existentes")
  final List<Persona> _poolPersonas = [
    Persona(id: 10, nombres: "Luis Rojas", identificacion: "CI-999"),
    Persona(id: 11, nombres: "Ana Flores", identificacion: "CI-888"),
  ];
  int _nextPersonaId = 100;

  @override
  void initState() {
    super.initState();

    _codigo = TextEditingController(text: widget.cliente.codigo);
    _apellido = TextEditingController(text: widget.cliente.apellidoCabeza);
    _telefono = TextEditingController(text: widget.cliente.telefono);
    _direccion = TextEditingController(text: widget.cliente.direccion);
    _cuenta = TextEditingController(text: widget.cliente.cuentaBancaria);

    _tabs = TabController(length: 2, vsync: this);

    widget.onLog(
      widget.isNew ? "Abrir nuevo cliente" : "Abrir editar cliente",
      "SELECT 'open_cliente_detail' AS action;",
    );
  }

  @override
  void dispose() {
    _codigo.dispose();
    _apellido.dispose();
    _telefono.dispose();
    _direccion.dispose();
    _cuenta.dispose();
    _tabs.dispose();
    super.dispose();
  }

  void _saveClienteAndExit() {
    final c = widget.cliente;

    c.codigo = _codigo.text.trim();
    c.apellidoCabeza = _apellido.text.trim();
    c.telefono = _telefono.text.trim();
    c.direccion = _direccion.text.trim();
    c.cuentaBancaria = _cuenta.text.trim();

    widget.onLog(
      widget.isNew ? "Guardar cliente (preview)" : "Actualizar cliente (preview)",
      widget.isNew
          ? """
-- Preview INSERT
INSERT INTO cliente(codigo, apellido_cabeza, telefono, direccion, cuenta_bancaria)
VALUES('${c.codigo}','${c.apellidoCabeza}','${c.telefono}','${c.direccion}','${c.cuentaBancaria}');
""".trim()
          : """
-- Preview UPDATE
UPDATE cliente
SET apellido_cabeza='${c.apellidoCabeza}',
    telefono='${c.telefono}',
    direccion='${c.direccion}',
    cuenta_bancaria='${c.cuentaBancaria}'
WHERE codigo='${c.codigo}';
""".trim(),
    );

    Navigator.pop(context, c);
  }

  // ====== PERSONAS N:N ======

  void _logLinkPersona(Persona p) {
    widget.onLog(
      "Vincular persona a cliente",
      """
BEGIN TRANSACTION;
INSERT INTO cliente_persona(codigo_cliente, id_persona)
VALUES('${widget.cliente.codigo}', ${p.id});
COMMIT;
""".trim(),
    );
  }

  void _logUnlinkPersona(Persona p) {
    widget.onLog(
      "Quitar persona del cliente",
      """
BEGIN TRANSACTION;
DELETE FROM cliente_persona
WHERE codigo_cliente='${widget.cliente.codigo}' AND id_persona=${p.id};
COMMIT;
""".trim(),
    );
  }

  void _logCreatePersona(Persona p) {
    widget.onLog(
      "Crear persona y vincular",
      """
BEGIN TRANSACTION;
INSERT INTO persona(id_persona, nombres, identificacion)
VALUES(${p.id}, '${p.nombres}', '${p.identificacion}');
INSERT INTO cliente_persona(codigo_cliente, id_persona)
VALUES('${widget.cliente.codigo}', ${p.id});
COMMIT;
""".trim(),
    );
  }

  void _addNewPersonaDialog() {
    final nombresCtrl = TextEditingController();
    final idCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Agregar persona nueva"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombresCtrl,
              decoration: const InputDecoration(labelText: "Nombres"),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: idCtrl,
              decoration: const InputDecoration(labelText: "Identificación"),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () {
              final p = Persona(
                id: _nextPersonaId++,
                nombres: nombresCtrl.text.trim(),
                identificacion: idCtrl.text.trim(),
              );

              setState(() {
                widget.cliente.personas.add(p);
                _poolPersonas.add(p); // ahora también existe globalmente
              });

              _logCreatePersona(p);
              Navigator.pop(context);
            },
            child: const Text("Agregar"),
          )
        ],
      ),
    );
  }

  void _linkExistingPersonaDialog() {
    final disponibles = _poolPersonas
        .where((p) => !widget.cliente.personas.any((x) => x.id == p.id))
        .toList();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Vincular persona existente"),
        content: SizedBox(
          width: 380,
          child: disponibles.isEmpty
              ? const Text("No hay personas disponibles para vincular.")
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: disponibles.length,
                  itemBuilder: (_, i) {
                    final p = disponibles[i];
                    return ListTile(
                      title: Text(p.nombres),
                      subtitle: Text(p.identificacion),
                      trailing: const Icon(Icons.link),
                      onTap: () {
                        setState(() => widget.cliente.personas.add(p.copy()));
                        _logLinkPersona(p);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cerrar")),
        ],
      ),
    );
  }

  void _removePersona(Persona p) {
    setState(() =>
        widget.cliente.personas.removeWhere((x) => x.id == p.id));
    _logUnlinkPersona(p);
  }

  Widget _tabDatosCliente() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _codigo,
                      readOnly: true,
                      decoration: const InputDecoration(labelText: "Código"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _apellido,
                      decoration: const InputDecoration(
                          labelText: "Apellido cabeza familia"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _telefono,
                      decoration: const InputDecoration(labelText: "Teléfono"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _cuenta,
                      decoration:
                          const InputDecoration(labelText: "Cuenta bancaria"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _direccion,
                decoration: const InputDecoration(labelText: "Dirección"),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancelar"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveClienteAndExit,
                      icon: const Icon(Icons.save),
                      label: const Text("Guardar"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tabPersonas() {
    final personas = widget.cliente.personas;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                "Personas asociadas",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: _linkExistingPersonaDialog,
                icon: const Icon(Icons.link),
                label: const Text("Vincular existente"),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _addNewPersonaDialog,
                icon: const Icon(Icons.person_add),
                label: const Text("Nueva persona"),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Card(
              child: personas.isEmpty
                  ? const Center(child: Text("No hay personas asociadas"))
                  : ListView.separated(
                      itemCount: personas.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: Colors.blueGrey.shade100),
                      itemBuilder: (_, i) {
                        final p = personas[i];
                        return ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(p.nombres,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text("ID: ${p.identificacion}"),
                          trailing: IconButton(
                            tooltip: "Quitar vínculo",
                            onPressed: () => _removePersona(p),
                            icon: const Icon(Icons.link_off),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.isNew;

    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? "Nuevo Cliente" : "Editar Cliente"),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: "Datos"),
            Tab(text: "Personas"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _tabDatosCliente(),
          _tabPersonas(),
        ],
      ),
    );
  }
}
