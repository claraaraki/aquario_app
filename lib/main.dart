import 'package:flutter/material.dart';

void main() {
  runApp(const AquarioApp());
}

/// Modelo de dados de um registro do aquário.
class Registro {
  String especie;
  String origem;
  String tanque;

  Registro({
    required this.especie,
    required this.origem,
    required this.tanque,
  });
}

class AquarioApp extends StatelessWidget {
  const AquarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aquário',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ListaRegistrosPage(),
    );
  }
}

// ===================== TELA DE LISTAGEM =====================

class ListaRegistrosPage extends StatefulWidget {
  const ListaRegistrosPage({super.key});

  @override
  State<ListaRegistrosPage> createState() => _ListaRegistrosPageState();
}

class _ListaRegistrosPageState extends State<ListaRegistrosPage> {
  // Lista em memória (registro de exemplo do enunciado).
  final List<Registro> _registros = [
    Registro(especie: 'Guppy', origem: 'Brasil', tanque: 'T1'),
  ];

  // Cadastro: abre o formulário vazio e adiciona o novo registro.
  Future<void> _adicionar() async {
    final novo = await Navigator.push<Registro>(
      context,
      MaterialPageRoute(builder: (_) => const FormularioPage()),
    );
    if (novo != null) {
      setState(() => _registros.add(novo));
      _mensagem('Registro cadastrado!');
    }
  }

  // Edição: abre o formulário preenchido e substitui no mesmo índice.
  Future<void> _editar(int index) async {
    final editado = await Navigator.push<Registro>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioPage(registro: _registros[index]),
      ),
    );
    if (editado != null) {
      setState(() => _registros[index] = editado);
      _mensagem('Registro atualizado!');
    }
  }

  // Exclusão: confirma e remove da lista.
  Future<void> _remover(int index) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir registro'),
        content: Text('Deseja excluir "${_registros[index].especie}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      setState(() => _registros.removeAt(index));
      _mensagem('Registro excluído!');
    }
  }

  void _mensagem(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aquário'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: _registros.isEmpty
          ? const Center(child: Text('Nenhum registro cadastrado.'))
          : ListView.builder(
              itemCount: _registros.length,
              itemBuilder: (context, index) {
                final r = _registros[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.water)),
                    title: Text(
                      r.especie,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Origem: ${r.origem}\nTanque: ${r.tanque}'),
                    isThreeLine: true,
                    onTap: () => _editar(index),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Excluir',
                      onPressed: () => _remover(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionar,
        icon: const Icon(Icons.add),
        label: const Text('Novo'),
      ),
    );
  }
}

// ===================== TELA DE FORMULÁRIO =====================

class FormularioPage extends StatefulWidget {
  /// Se vier preenchido, a tela funciona em modo edição.
  final Registro? registro;

  const FormularioPage({super.key, this.registro});

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _especieCtrl;
  late final TextEditingController _origemCtrl;
  late final TextEditingController _tanqueCtrl;

  bool get _editando => widget.registro != null;

  @override
  void initState() {
    super.initState();
    _especieCtrl = TextEditingController(text: widget.registro?.especie ?? '');
    _origemCtrl = TextEditingController(text: widget.registro?.origem ?? '');
    _tanqueCtrl = TextEditingController(text: widget.registro?.tanque ?? '');
  }

  @override
  void dispose() {
    _especieCtrl.dispose();
    _origemCtrl.dispose();
    _tanqueCtrl.dispose();
    super.dispose();
  }

  // Validação: impede campos vazios ou só com espaços.
  String? _obrigatorio(String? valor, String campo) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe $campo';
    }
    return null;
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      Registro(
        especie: _especieCtrl.text.trim(),
        origem: _origemCtrl.text.trim(),
        tanque: _tanqueCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editando ? 'Editar registro' : 'Novo registro'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _especieCtrl,
                decoration: const InputDecoration(
                  labelText: 'Espécie',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.set_meal),
                ),
                validator: (v) => _obrigatorio(v, 'a espécie'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _origemCtrl,
                decoration: const InputDecoration(
                  labelText: 'Origem',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.public),
                ),
                validator: (v) => _obrigatorio(v, 'a origem'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tanqueCtrl,
                decoration: const InputDecoration(
                  labelText: 'Tanque',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.inventory_2),
                ),
                validator: (v) => _obrigatorio(v, 'o tanque'),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.save),
                label: Text(_editando ? 'Salvar alterações' : 'Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
