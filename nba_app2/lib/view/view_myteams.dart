import 'dart:io';
import 'package:flutter/material.dart';
import '../database/helper/db_helper.dart';
import 'package:nba_app2/database/model/team_model.dart';
import 'create_team.dart'; // Importe a tela de criação

class ViewMyTeamsPage extends StatefulWidget {
  const ViewMyTeamsPage({super.key});

  @override
  State<ViewMyTeamsPage> createState() => _ViewMyTeamsPageState();
}

class _ViewMyTeamsPageState extends State<ViewMyTeamsPage> {
  final DBHelper _helper = DBHelper();
  List<MyTeam> _myTeams = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLocalTeams();
  }

  // Função que busca no banco e atualiza a tela
  Future<void> _loadLocalTeams() async {
    setState(() => _isLoading = true);
    final teams = await _helper.getAllTeams(); 
    setState(() {
      _myTeams = teams;
      _isLoading = false;
    });
  }

  void _confirmDelete(int id, String teamName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Excluir Time"),
        content: Text("Tem certeza que deseja excluir o time '$teamName'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), 
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteTeam(id); 
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Excluir"),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteTeam(int id) async {
    await _helper.deleteTeam(id);
    setState(() {
      _myTeams.removeWhere((team) => team.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Time deletado!'), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meus Times (Local)"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _myTeams.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: _myTeams.length,
                  itemBuilder: (context, index) {
                    final team = _myTeams[index];
                    return _buildTeamCard(team);
                  },
                ),
    );
  }

  Widget _buildTeamCard(MyTeam team) {
    File? imageFile;
    if (team.logoPath != null && team.logoPath!.isNotEmpty) {
      imageFile = File(team.logoPath!);
    }

    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: Colors.grey[200],
          backgroundImage: (imageFile != null && imageFile.existsSync())
              ? FileImage(imageFile)
              : null,
          child: (imageFile == null || !imageFile.existsSync())
              ? const Icon(Icons.person, color: Colors.grey)
              : null,
        ),
        title: Text(team.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("${team.state} • ${team.players.length} Jogadores"),
        children: [
          Container(
            color: Colors.grey[50],
            child: Column(
              children: [
                ...team.players.map((player) => ListTile(
                  leading: const Icon(Icons.person_outline, size: 20),
                  title: Text(player.name),
                  subtitle: Text(player.position),
                  dense: true,
                )),
                
                const Divider(),
                
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // --- BOTÃO EDITAR ---
                      TextButton.icon(
                        onPressed: () async {
                          // Navega para edição e espera voltar (await)
                          await Navigator.push(
                             context,
                             MaterialPageRoute(
                               builder: (context) => CreateTeamPage(teamToEdit: team),
                             ),
                           );
                           // Quando voltar, recarrega a lista para mostrar as mudanças
                           _loadLocalTeams();
                        },
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        label: const Text("Editar", style: TextStyle(color: Colors.blue)),
                      ),

                      const SizedBox(width: 10),

                      // --- BOTÃO DELETAR ---
                      TextButton.icon(
                        onPressed: () {
                          if (team.id != null) {
                            _confirmDelete(team.id!, team.name);
                          }
                        },
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        label: const Text("Excluir", style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.group_off, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          const Text("Você ainda não criou nenhum time."),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () async {
              await Navigator.push(
                context, 
                MaterialPageRoute(builder: (_) => const CreateTeamPage())
              );
              _loadLocalTeams();
            },
            child: const Text("Criar um Time Agora"),
          )
        ],
      ),
    );
  }
}