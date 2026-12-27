import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

void main() => runApp(AzkaDramaApp());

class Drama {
  String title, poster, synopsis;
  List<String> episodes;
  Drama({required this.title, required this.poster, required this.synopsis, required this.episodes});
  Map<String, dynamic> toJson() => {'title': title, 'poster': poster, 'synopsis': synopsis, 'episodes': episodes};
  factory Drama.fromJson(Map<String, dynamic> j) => Drama(title: j['title'], poster: j['poster'], synopsis: j['synopsis'], episodes: List<String>.from(j['episodes']));
}

class AzkaDramaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AzkaDrama',
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black, primaryColor: Colors.red),
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget { @override _HomePageState createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  List<Drama> dramas = [];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('dramas');
    if (data != null) {
      setState(() { dramas = (jsonDecode(data) as List).map((e) => Drama.fromJson(e)).toList(); });
    } else {
      setState(() {
        dramas = [Drama(title: 'Bu Isma - Episode 1', poster: '', synopsis: 'Drama pertama AzkaDrama. Tonton sampai habis!', episodes: ['https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'])];
      });
    }
  }
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('dramas', jsonEncode(dramas.map((e) => e.toJson()).toList()));
  }
  void _showLogin() {
    final u = TextEditingController(); final p = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: Colors.grey[900], title: Text('Login Admin', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: u, decoration: InputDecoration(labelText: 'Username', labelStyle: TextStyle(color: Colors.white70))),
        TextField(controller: p, obscureText: true, decoration: InputDecoration(labelText: 'Password', labelStyle: TextStyle(color: Colors.white70))),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Batal')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () {
          if ((u.text == '@Azka25' && p.text == 'Abray1123') || (u.text == 'azkaadmin' && p.text == 'azka123')) {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => AdminPage(dramas: dramas, onSave: (list) { setState(() => dramas = list); _save(); })));
          } else { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Username / Password salah'))); }
        }, child: Text('Login')),
      ],
    ));
  }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.black, title: Text('AZKADRAMA', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, letterSpacing: 2)), centerTitle: true),
      body: Column(children: [
        Expanded(child: dramas.isEmpty ? Center(child: Text('Belum ada drama', style: TextStyle(color: Colors.white))) : ListView.builder(itemCount: dramas.length, itemBuilder: (_, i) {
          final d = dramas[i];
          return Card(color: Colors.grey[900], margin: EdgeInsets.all(10), child: ListTile(
            leading: Container(width: 60, height: 80, color: Colors.red, child: Icon(Icons.play_arrow, color: Colors.white, size: 35)),
            title: Text(d.title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(d.synopsis, maxLines: 2, style: TextStyle(color: Colors.white70)),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(drama: d))),
          ));
        })),
        Padding(padding: EdgeInsets.all(12), child: TextButton(onPressed: _showLogin, child: Text('Admin Login', style: TextStyle(color: Colors.white38)))),
      ]),
    );
  }
}

class DetailPage extends StatelessWidget {
  final Drama drama; DetailPage({required this.drama});
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(drama.title), backgroundColor: Colors.black),
      body: ListView(children: [
        Container(height: 200, color: Colors.grey[900], child: Icon(Icons.movie, size: 80, color: Colors.red)),
        Padding(padding: EdgeInsets.all(16), child: Text(drama.synopsis, style: TextStyle(color: Colors.white))),
        ...drama.episodes.asMap().entries.map((e) => ListTile(leading: Icon(Icons.play_circle_fill, color: Colors.red, size: 35), title: Text('Episode ${e.key + 1}', style: TextStyle(color: Colors.white)), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(url: e.value, title: 'Episode ${e.key + 1}'))))).toList(),
      ]));
  }
}

class PlayerPage extends StatefulWidget { final String url, title; PlayerPage({required this.url, required this.title}); @override _PlayerPageState createState() => _PlayerPageState(); }
class _PlayerPageState extends State<PlayerPage> {
  VideoPlayerController? _vc; ChewieController? _cc;
  @override void initState() { super.initState(); _vc = VideoPlayerController.networkUrl(Uri.parse(widget.url))..initialize().then((_) { setState(() { _cc = ChewieController(videoPlayerController: _vc!, autoPlay: true, looping: false); }); }); }
  @override void dispose() { _vc?.dispose(); _cc?.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.title), backgroundColor: Colors.black), backgroundColor: Colors.black, body: Center(child: _cc != null ? Chewie(controller: _cc!) : CircularProgressIndicator(color: Colors.red)));
}

class AdminPage extends StatefulWidget { final List<Drama> dramas; final Function(List<Drama>) onSave; AdminPage({required this.dramas, required this.onSave}); @override _AdminPageState createState() => _AdminPageState(); }
class _AdminPageState extends State<AdminPage> {
  void _addDrama() {
    final t = TextEditingController(); final s = TextEditingController(); final v = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: Colors.grey[900], title: Text('Tambah Drama', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: t, decoration: InputDecoration(labelText: 'Judul')), TextField(controller: s, decoration: InputDecoration(labelText: 'Sinopsis')), TextField(controller: v, decoration: InputDecoration(labelText: 'Link Video MP4'))]),
      actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { setState(() { widget.dramas.add(Drama(title: t.text.isEmpty ? 'Drama Baru' : t.text, poster: '', synopsis: s.text, episodes: [v.text])); }); widget.onSave(widget.dramas); Navigator.pop(context); }, child: Text('Simpan'))]));
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Admin Dashboard'), backgroundColor: Colors.red),
    floatingActionButton: FloatingActionButton(backgroundColor: Colors.red, onPressed: _addDrama, child: Icon(Icons.add)),
    body: ListView.builder(itemCount: widget.dramas.length, itemBuilder: (_, i) => ListTile(title: Text(widget.dramas[i].title, style: TextStyle(color: Colors.white)), subtitle: Text('${widget.dramas[i].episodes.length} episode', style: TextStyle(color: Colors.white70)), trailing: IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () { setState(() => widget.dramas.removeAt(i)); widget.onSave(widget.dramas); }))));
}
