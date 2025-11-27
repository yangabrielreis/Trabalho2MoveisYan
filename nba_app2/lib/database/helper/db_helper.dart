import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:nba_app2/database/model/team_model.dart';
import 'package:nba_app2/database/model/player_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper.internal();
  factory DBHelper() => _instance;
  DBHelper.internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, "nba_manager_v1.db");

    return await openDatabase(path, version: 1, onCreate: (db, newer) async {
      await db.execute(
        "CREATE TABLE teams(id INTEGER PRIMARY KEY, name TEXT, state TEXT, logo_path TEXT)"
      );
      await db.execute(
        "CREATE TABLE players(id INTEGER PRIMARY KEY, api_id INTEGER, name TEXT, position TEXT, team_id INTEGER)"
      );
    });
  }

  Future<int> saveTeam(MyTeam team) async {
    Database dbContact = await db;
    int teamId = await dbContact.insert('teams', team.toMap());

    for (var player in team.players) {
      Map<String, dynamic> playerMap = player.toMap();
      playerMap['team_id'] = teamId;
      await dbContact.insert('players', playerMap);
    }
    return teamId;
  }

  Future<List<MyTeam>> getAllTeams() async {
    Database dbContact = await db;
    List<Map<String, dynamic>> listMap = await dbContact.query('teams');
    List<MyTeam> listTeams = [];

    for (Map<String, dynamic> m in listMap) {
      MyTeam t = MyTeam.fromMap(m);
      List<Map<String, dynamic>> playersMap = await dbContact.query(
        'players', 
        where: 'team_id = ?', 
        whereArgs: [t.id]
      );
      t.players = playersMap.map((p) => MyPlayer.fromMap(p)).toList();
      listTeams.add(t);
    }
    return listTeams;
  }

  Future<int> deleteTeam(int teamId) async {
    Database dbContact = await db;
    
    await dbContact.delete(
      'players', 
      where: 'team_id = ?', 
      whereArgs: [teamId]
    );

    return await dbContact.delete(
      'teams', 
      where: 'id = ?', 
      whereArgs: [teamId]
    );
  }

  Future<int> updateTeam(MyTeam team) async {
    Database dbClient = await db;
    return await dbClient.transaction((txn) async {
      Map<String, dynamic> teamMap = Map<String, dynamic>.from(team.toMap());
      teamMap.remove('id');

      int count = await txn.update(
        'teams',
        teamMap,
        where: 'id = ?',
        whereArgs: [team.id],
      );

      await txn.delete(
        'players',
        where: 'team_id = ?',
        whereArgs: [team.id],
      );

      for (var player in team.players) {
        Map<String, dynamic> pMap = Map<String, dynamic>.from(player.toMap());
        pMap.remove('id'); 
        pMap['team_id'] = team.id;
        await txn.insert('players', pMap);
      }

      return count;
    });
  }
}
