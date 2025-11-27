import 'package:nba_app2/database/model/player_model.dart';

class MyTeam {
  int? id;
  String name;
  String state;
  String? logoPath;
  List<MyPlayer> players;

  MyTeam({this.id, required this.name, required this.state, this.logoPath, this.players = const []});

  Map<String, dynamic> toMap() => {
    'name': name,
    'state': state,
    'logo_path': logoPath,
  };

  factory MyTeam.fromMap(Map<String, dynamic> map) {
    return MyTeam(
      id: map['id'],
      name: map['name'],
      state: map['state'],
      logoPath: map['logo_path'],
    );
  }
}