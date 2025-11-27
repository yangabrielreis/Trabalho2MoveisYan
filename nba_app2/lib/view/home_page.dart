import 'package:flutter/material.dart';
import 'package:nba_app2/view/create_team.dart';
import 'package:nba_app2/view/view_myteams.dart';
import 'package:nba_app2/view/view_nbateams.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/gif/lebron.gif',
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.5)),
          ),
          SingleChildScrollView(
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(
                      'assets/images/nba.png',
                      height: 100,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 40),
                    _buildMenuButton(
                      context,
                      title: "Ver Times NBA",
                      icon: Icons.public,
                      color: Colors.blueGrey,
                      page: const ViewNbaTeamsPage(),
                    ),
                    const SizedBox(height: 20),
                    _buildMenuButton(
                      context,
                      title: "Meus Times Salvos",
                      icon: Icons.list_alt,
                      color: Colors.indigo,
                      page: const ViewMyTeamsPage(),
                    ),
                    const SizedBox(height: 20),
                    _buildMenuButton(
                      context,
                      title: "Criar Novo Time",
                      icon: Icons.add_circle_outline,
                      color: Colors.green,
                      page: const CreateTeamPage(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, {
    required String title, 
    required IconData icon, 
    required Widget page, 
    required Color color
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
      icon: Icon(icon, size: 28),
      label: Text(title),
    );
  }
}
