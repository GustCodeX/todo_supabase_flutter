import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Tarefa {
  final String id;
  final String nome;
  final String descricao;
  final bool status;
  final String prioridade;
  final DateTime? createdAt;

  Tarefa({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.status,
    required this.prioridade,
    this.createdAt,
  });

  factory Tarefa.fromMap(Map<String, dynamic> json) {
    return Tarefa(
      id: json['id'] as String,
      nome: json['nome'] ?? '',
      descricao: json['descricao'] ?? '',
      status: json['status'] ?? false,
      prioridade: json['prioridade'] ?? 'Baixa',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toInsertMap() {
    return {
      'nome': nome,
      'descricao': descricao,
      'status': status,
      'prioridade': prioridade,
    };
  }
}

final supabaseProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

class TodoNotifier extends AsyncNotifier<List<Tarefa>> {
  late final SupabaseClient _supabase;

  @override
  Future<List<Tarefa>> build() async {
    _supabase = ref.read(supabaseProvider);
    return fetchTarefas();
  }

  Future<List<Tarefa>> fetchTarefas() async {
    final response = await _supabase
        .from('tarefas')
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => Tarefa.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> recarregar() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(fetchTarefas);
  }

  Future<String?> addTarefa({
    required String nome,
    required String descricao,
    required bool status,
    required String prioridade,
  }) async {
    try {
      await _supabase.from('tarefas').insert({
        'nome': nome,
        'descricao': descricao,
        'status': status,
        'prioridade': prioridade,
      });

      await recarregar();
      return null;
    } catch (e, stack) {
      print('ERRO COMPLETO: $e');
      print('STACK: $stack');
      return e.toString();
    }
  }

  Future<void> removeTarefa(String id) async {
    await _supabase.from('tarefas').delete().eq('id', id);
    await recarregar();
  }

  Future<void> alternarStatus(Tarefa tarefa) async {
    await _supabase
        .from('tarefas')
        .update({'status': !tarefa.status})
        .eq('id', tarefa.id);

    await recarregar();
  }
}

final todoProvider = AsyncNotifierProvider<TodoNotifier, List<Tarefa>>(
  TodoNotifier.new,
);
