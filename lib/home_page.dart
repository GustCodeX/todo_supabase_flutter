import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:teste/todo.dart';

class TodoPage extends ConsumerStatefulWidget {
  const TodoPage({super.key});

  @override
  ConsumerState<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends ConsumerState<TodoPage> {
  final nomeController = TextEditingController();
  final descricaoController = TextEditingController();
  String prioridadeSelecionada = "Baixa";

  @override
  void dispose() {
    nomeController.dispose();
    descricaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tarefasAsync = ref.watch(todoProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "Daily Focus",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: tarefasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Erro ao carregar tarefas: $e'),
          ),
        ),
        data: (tarefas) {
          final pendentes = tarefas.where((e) => !e.status).length;

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: nomeController,
                            decoration: const InputDecoration(
                              hintText: "Título da tarefa...",
                              border: InputBorder.none,
                              icon: Icon(Icons.add_task, color: Colors.blue),
                            ),
                          ),
                        ),
                        DropdownButton<String>(
                          borderRadius: BorderRadius.circular(10),
                          value: prioridadeSelecionada,
                          underline: const SizedBox(),
                          items: ['Baixa', 'Média', 'Alta'].map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                prioridadeSelecionada = newValue;
                              });
                            }
                          },
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: const CircleBorder(),
                            padding: const EdgeInsets.all(12),
                          ),
                          onPressed: () async {
                            if (nomeController.text.trim().isEmpty) return;

                            final sucesso = await ref
                                .read(todoProvider.notifier)
                                .addTarefa(
                                  nome: nomeController.text.trim(),
                                  descricao: descricaoController.text.trim(),
                                  status: false,
                                  prioridade: prioridadeSelecionada,
                                );

                            if (!context.mounted) return;
                          },
                          child: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    TextField(
                      controller: descricaoController,
                      decoration: const InputDecoration(
                        hintText: "Descrição...",
                        border: InputBorder.none,
                        icon: Icon(
                          Icons.description_outlined,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              _buildSummarySection(pendentes),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => ref.read(todoProvider.notifier).recarregar(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: tarefas.length,
                    itemBuilder: (context, index) {
                      final tarefa = tarefas[index];

                      return Dismissible(
                        key: Key(tarefa.id),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.red[600],
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) async {
                          await ref
                              .read(todoProvider.notifier)
                              .removeTarefa(tarefa.id);

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("${tarefa.nome} removida"),
                              ),
                            );
                          }
                        },
                        child: _taskItem(tarefa, ref),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummarySection(int pendentes) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Suas Tarefas",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "$pendentes Pendentes",
              style: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _taskItem(Tarefa tarefa, WidgetRef ref) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: IconButton(
          icon: Icon(
            tarefa.status ? Icons.check_circle : Icons.radio_button_unchecked,
          ),
          color: tarefa.status ? Colors.green : Colors.grey,
          onPressed: () async {
            await ref.read(todoProvider.notifier).alternarStatus(tarefa);
          },
        ),
        title: Text(
          tarefa.nome,
          style: TextStyle(
            decoration: tarefa.status ? TextDecoration.lineThrough : null,
            color: tarefa.status ? Colors.grey : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: tarefa.descricao.isNotEmpty ? Text(tarefa.descricao) : null,
        trailing: _priorityTag(tarefa.prioridade),
      ),
    );
  }

  Widget _priorityTag(String p) {
    final Color cor = p == "Alta"
        ? Colors.red
        : (p == "Média" ? Colors.orange : Colors.blue);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: cor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        p,
        style: TextStyle(color: cor, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
