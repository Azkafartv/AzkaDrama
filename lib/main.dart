import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

// ===== CONFIG MONETAG - PASTE KODE LU DISINI NANTI =====
const String MONETAG_ZONE_ID = "PASTE_ZONE_ID_DISINI";
const String MONETAG_SDK_KEY = "PASTE_SDK_KEY_DISINI";
const String ADMIN_EMAIL = "diniiklima02@gmail.com";

void main() => runApp(AzkaDramaApp());

class Drama {
  String title, poster, synopsis;
  List<String> episodes;
  Drama({required this.title, required this.poster, required this.synopsis, required this.episodes});
  Map<String, dynamic> toJson() => {'title': title, 'poster': poster, 'synopsis': synopsis, 'episodes': episodes};
  factory Drama.fromJson(Map<String, dynamic> j) => Drama(title: j['title'], poster: j['poster'], synopsis: j['synopsis'], episodes: List<String>.from(j['episodes']));
}

class AzkaDramaApp extends StatelessWidget {
  @override Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, title: 'AzkaDrama',
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black, primaryColor: Colors.red),
      home: LoginGatePage());
  }
}

// ===== 1. HALAMAN LOGIN AWAL WAJIB =====
class LoginGatePage extends StatefulWidget { @override _LoginGatePageState createState() => _LoginGatePageState(); }
class _LoginGatePageState extends State<LoginGatePage> {
  final u = TextEditingController(); final p = TextEditingController();
  String savedUser = "azkafar25"; String savedPass = "Abray1123";
  @override void initState() { super.initState(); _loadPass(); }
  Future<void> _loadPass() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() { savedUser = prefs.getString('admin_user') ?? "azkafar25"; savedPass = prefs.getString('admin_pass') ?? "Abray1123"; });
  }
  void _login() {
    if (u.text.trim() == savedUser && p.text == savedPass) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(isAdmin: true)));
    } else if (u.text.trim() == "penonton" && p.text == "nonton") {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage(isAdmin: false)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Username / Password salah')));
    }
  }
  void _forgotPass() {
    // Simulasi kirim kode ke email
    final code = "AZKA-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}";
    showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: Colors.grey[900],
      title: Text('Ganti Password', style: TextStyle(color: Colors.white)),
      content: Text('Kode verifikasi sudah dikirim ke $ADMIN_EMAIL\n\nKode demo lu (karena belum ada server email): $code\n\nScreenshot kode ini, lalu masukin di bawah untuk ganti password.', style: TextStyle(color: Colors.white70)),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Tutup')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { Navigator.pop(context); _showChangePass(code); }, child: Text('Masukin Kode'))],
    ));
  }
  void _showChangePass(String realCode) {
    final c = TextEditingController(); final np = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: Colors.grey[900],
      title: Text('Masukin Kode & Password Baru', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: c, decoration: InputDecoration(labelText: 'Kode dari email', labelStyle: TextStyle(color: Colors.white70))),
        TextField(controller: np, decoration: InputDecoration(labelText: 'Password Baru', labelStyle: TextStyle(color: Colors.white70))),
      ]),
      actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () async {
        if (c.text.trim() == realCode) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('admin_pass', np.text);
          setState(() => savedPass = np.text);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Password berhasil diganti! Login pake password baru.')));
        } else { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kode salah'))); }
      }, child: Text('Ganti Password'))],
    ));
  }
  @override Widget build(BuildContext context) {
    return Scaffold(body: Stack(children: [
      Container(decoration: BoxDecoration(image: DecorationImage(image: AssetImage('bg.jpg'), fit: BoxFit.cover, opacity: 0.4))),
      Center(child: SingleChildScrollView(padding: EdgeInsets.all(24), child: Column(children: [
        Image.asset('icon.png', width: 130, height: 130, errorBuilder: (_,__,___) => Icon(Icons.tv, size: 100, color: Colors.red)),
        SizedBox(height: 10), Text('AZKADRAMA', style: TextStyle(color: Colors.red, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 3)),
        Text('Login untuk nonton', style: TextStyle(color: Colors.white70)),
        SizedBox(height: 25),
        TextField(controller: u, style: TextStyle(color: Colors.white), decoration: InputDecoration(prefixIcon: Icon(Icons.person, color: Colors.red), labelText: 'Username', labelStyle: TextStyle(color: Colors.white70), filled: true, fillColor: Colors.black54, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        SizedBox(height: 12),
        TextField(controller: p, obscureText: true, style: TextStyle(color: Colors.white), decoration: InputDecoration(prefixIcon: Icon(Icons.lock, color: Colors.red), labelText: 'Password', labelStyle: TextStyle(color: Colors.white70), filled: true, fillColor: Colors.black54, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
        SizedBox(height: 20),
        SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), onPressed: _login, child: Text('LOGIN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
        SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.key, size: 16, color: Colors.white54), TextButton(onPressed: _forgotPass, child: Text('Lupa / Ganti Password', style: TextStyle(color: Colors.white))),
        ]),
        SizedBox(height: 20), Text('Admin: azkafar25 / Abray1123\nPenonton: penonton / nonton', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12)),
      ])))),
    ]));
  }
}

// ===== 2. HOME - LIST VIDEO =====
class HomePage extends StatefulWidget { final bool isAdmin; HomePage({required this.isAdmin}); @override _HomePageState createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  List<Drama> dramas = [];
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('dramas_v2');
    if (data != null) { setState(() { dramas = (jsonDecode(data) as List).map((e) => Drama.fromJson(e)).toList(); }); }
    else { setState(() { dramas = [Drama(title: 'Bu Isma - Drama Pembuka', poster: '', synopsis: 'Episode 1-3 gratis. Episode 4+ buka pake iklan.', episodes: List.generate(5, (i) => 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'))]; }); }
  }
  Future<void> _save() async { final prefs = await SharedPreferences.getInstance(); prefs.setString('dramas_v2', jsonEncode(dramas.map((e) => e.toJson()).toList())); }
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.black, title: Text('AZKADRAMA', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)), centerTitle: true,
        actions: [if (widget.isAdmin) IconButton(icon: Icon(Icons.admin_panel_settings, color: Colors.red), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminPage(dramas: dramas, onSave: (l){ setState(()=> dramas=l); _save(); }))))]),
      body: dramas.isEmpty ? Center(child: Text('Belum ada drama', style: TextStyle(color: Colors.white))) : ListView.builder(itemCount: dramas.length, itemBuilder: (_, i) {
        final d = dramas[i];
        return Card(color: Colors.grey[900], margin: EdgeInsets.all(10), child: ListTile(
          leading: d.poster.isNotEmpty ? Image.network(d.poster, width: 60, height: 80, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(width: 60, height: 80, color: Colors.red, child: Icon(Icons.play_arrow, color: Colors.white))) : Container(width: 60, height: 80, color: Colors.red, child: Icon(Icons.play_arrow, color: Colors.white, size: 35)),
          title: Text(d.title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          subtitle: Text('${d.episodes.length} Episode • 1-3 Gratis, 4+ Iklan • ${d.synopsis}', maxLines: 2, style: TextStyle(color: Colors.white70)),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(drama: d, isAdmin: widget.isAdmin))),
        ));
      }),
      floatingActionButton: widget.isAdmin ? FloatingActionButton(backgroundColor: Colors.red, child: Icon(Icons.add), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminPage(dramas: dramas, onSave: (l){ setState(()=> dramas=l); _save(); })))) : null,
    );
  }
}

// ===== 3. DETAIL - EPISODE 1-100 + KUNCI =====
class DetailPage extends StatelessWidget {
  final Drama drama; final bool isAdmin; DetailPage({required this.drama, required this.isAdmin});
  @override Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(title: Text(drama.title), backgroundColor: Colors.black),
      body: ListView(children: [
        Container(height: 200, color: Colors.grey[900], child: drama.poster.isNotEmpty ? Image.network(drama.poster, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(Icons.movie, size: 80, color: Colors.red)) : Icon(Icons.movie, size: 80, color: Colors.red)),
        Padding(padding: EdgeInsets.all(16), child: Text(drama.synopsis, style: TextStyle(color: Colors.white))),
        Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('EPISODE 1-${drama.episodes.length}  •  1-3 Gratis, 4+ Kunci Iklan', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
        SizedBox(height: 10),
        ...drama.episodes.asMap().entries.map((e) {
          final idx = e.key; final isLocked = idx >= 3; // 0,1,2 gratis, 3+ kunci
          return ListTile(
            leading: Icon(isLocked ? Icons.lock : Icons.play_circle_fill, color: isLocked ? Colors.amber : Colors.red, size: 35),
            title: Text('Episode ${idx + 1} ${isLocked ? "(Terkunci - Tonton Iklan)" : "(Gratis)"}', style: TextStyle(color: Colors.white)),
            trailing: isLocked ? Text('IKLAN', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)) : Text('FREE', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            onTap: () {
              if (isLocked) { showAdDialog(context, drama, idx); }
              else { Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(drama: drama, startIndex: idx))); }
            },
          );
        }).toList(),
      ]));
  }
  void showAdDialog(BuildContext context, Drama drama, int idx) {
    showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(backgroundColor: Colors.grey[900],
      title: Text('Episode ${idx+1} Terkunci', style: TextStyle(color: Colors.white)),
      content: Text('Tonton iklan Monetag dulu untuk membuka Episode ${idx+1}.\n\nZone: $MONETAG_ZONE_ID\n\nSetelah iklan selesai, episode otomatis terbuka.', style: TextStyle(color: Colors.white70)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text('Batal')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.amber), onPressed: () {
          Navigator.pop(context);
          // === DISINI MONETAG AKAN DIPANGGIL ===
          // showMonetagRewardedAd(zoneId: MONETAG_ZONE_ID, onComplete: () { ... })
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Memutar Iklan Monetag... (Demo 3 detik)')));
          Future.delayed(Duration(seconds: 3), () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => PlayerPage(drama: drama, startIndex: idx)));
          });
        }, child: Text('TONTON IKLAN', style: TextStyle(color: Colors.black))),
      ],
    ));
  }
}

// ===== 4. PLAYER - AUTO NEXT + IKLAN DI ANTARA EPISODE =====
class PlayerPage extends StatefulWidget { final Drama drama; final int startIndex; PlayerPage({required this.drama, required this.startIndex}); @override _PlayerPageState createState() => _PlayerPageState(); }
class _PlayerPageState extends State<PlayerPage> {
  VideoPlayerController? _vc; ChewieController? _cc; late int current;
  @override void initState() { super.initState(); current = widget.startIndex; _initVideo(widget.drama.episodes[current]); }
  void _initVideo(String url) {
    _vc?.dispose(); _cc?.dispose();
    _vc = VideoPlayerController.networkUrl(Uri.parse(url))
      ..initialize().then((_) {
        setState(() { _cc = ChewieController(videoPlayerController: _vc!, autoPlay: true, looping: false); });
        _vc!.addListener(() {
          if (_vc!.value.position >= _vc!.value.duration && _vc!.value.duration.inSeconds > 0) { _onVideoFinished(); }
        });
      });
  }
  void _onVideoFinished() {
    if (current + 1 >= widget.drama.episodes.length) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Tamat! Semua episode selesai.'))); return; }
    // Kunci dulu, iklan, baru auto next
    showDialog(context: context, barrierDismissible: false, builder: (_) => AlertDialog(backgroundColor: Colors.grey[900],
      title: Text('Episode ${current+1} Selesai', style: TextStyle(color: Colors.white)),
      content: Text('Iklan Monetag akan tayang dulu, lalu otomatis lanjut ke Episode ${current+2}.', style: TextStyle(color: Colors.white70)),
      actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Memutar Iklan Monetag... (Demo 3 detik)')));
        Future.delayed(Duration(seconds: 3), () { setState(() { current++; _initVideo(widget.drama.episodes[current]); }); });
      }, child: Text('LANJUT + IKLAN'))],
    ));
  }
  @override void dispose() { _vc?.dispose(); _cc?.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('${widget.drama.title} - Ep ${current+1}'), backgroundColor: Colors.black),
    backgroundColor: Colors.black, body: Column(children: [
      Expanded(child: Center(child: _cc != null ? Chewie(controller: _cc!) : CircularProgressIndicator(color: Colors.red))),
      Padding(padding: EdgeInsets.all(12), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        ElevatedButton(onPressed: current > 0 ? () { setState(() { current--; _initVideo(widget.drama.episodes[current]); }); } : null, child: Text('<< Prev')),
        Text('Episode ${current+1} / ${widget.drama.episodes.length}', style: TextStyle(color: Colors.white)),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: current + 1 < widget.drama.episodes.length ? () => _onVideoFinished() : null, child: Text('Next >>')),
      ])),
      Padding(padding: EdgeInsets.only(bottom: 12), child: Text('Monetag Banner / Zone: $MONETAG_ZONE_ID', style: TextStyle(color: Colors.white38, fontSize: 11))),
    ]));
}

// ===== 5. ADMIN - FULL CRUD 1-100 EPISODE =====
class AdminPage extends StatefulWidget { final List<Drama> dramas; final Function(List<Drama>) onSave; AdminPage({required this.dramas, required this.onSave}); @override _AdminPageState createState() => _AdminPageState(); }
class _AdminPageState extends State<AdminPage> {
  void _editDrama({Drama? old, int? index}) {
    final t = TextEditingController(text: old?.title ?? '');
    final s = TextEditingController(text: old?.synopsis ?? '');
    final p = TextEditingController(text: old?.poster ?? '');
    final eps = TextEditingController(text: old?.episodes.join('\n') ?? '');
    showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: Colors.grey[900], title: Text(old == null ? 'Tambah Drama Baru' : 'Edit Drama', style: TextStyle(color: Colors.white)),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: t, style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Judul Video', labelStyle: TextStyle(color: Colors.white70))),
        TextField(controller: s, style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Sinopsis / Deskripsi', labelStyle: TextStyle(color: Colors.white70))),
        TextField(controller: p, style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Link Thumbnail (Poster URL)', labelStyle: TextStyle(color: Colors.white70))),
        SizedBox(height: 10), Text('Link Video Episode 1-100 (1 baris = 1 episode, tanpa batas):', style: TextStyle(color: Colors.amber, fontSize: 12)),
        TextField(controller: eps, maxLines: 8, style: TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'https://.../ep1.mp4\nhttps://.../ep2.mp4\n... sampai 100', hintStyle: TextStyle(color: Colors.white30))),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('Batal')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () {
          final listEps = eps.text.split('\n').where((e) => e.trim().isNotEmpty).toList();
          final newDrama = Drama(title: t.text.isEmpty ? 'Drama Baru' : t.text, poster: p.text, synopsis: s.text, episodes: listEps.isEmpty ? ['https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4'] : listEps);
          setState(() { if (index == null) widget.dramas.add(newDrama); else widget.dramas[index] = newDrama; });
          widget.onSave(widget.dramas); Navigator.pop(context);
        }, child: Text('SIMPAN'))]));
  }
  void _addEpisodeQuick(int dramaIndex) {
    final v = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(backgroundColor: Colors.grey[900], title: Text('Add Video / Tambah Episode', style: TextStyle(color: Colors.white)),
      content: TextField(controller: v, style: TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Link Video MP4 Baru', labelStyle: TextStyle(color: Colors.white70))),
      actions: [ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () { setState(() => widget.dramas[dramaIndex].episodes.add(v.text)); widget.onSave(widget.dramas); Navigator.pop(context); }, child: Text('Tambah'))]));
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Admin Dashboard - ${widget.dramas.length} Drama'), backgroundColor: Colors.red),
    floatingActionButton: FloatingActionButton(backgroundColor: Colors.red, onPressed: () => _editDrama(), child: Icon(Icons.add)),
    body: ListView.builder(itemCount: widget.dramas.length, itemBuilder: (_, i) {
      final d = widget.dramas[i];
      return Card(color: Colors.grey[900], margin: EdgeInsets.all(8), child: ListTile(
        leading: d.poster.isNotEmpty ? Image.network(d.poster, width: 50, height: 70, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(Icons.image, color: Colors.white)) : Icon(Icons.movie, color: Colors.red),
        title: Text(d.title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text('${d.episodes.length} Episode • Klik untuk edit', style: TextStyle(color: Colors.white70)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(icon: Icon(Icons.video_call, color: Colors.green), onPressed: () => _addEpisodeQuick(i)),
          IconButton(icon: Icon(Icons.edit, color: Colors.amber), onPressed: () => _editDrama(old: d, index: i)),
          IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: () { setState(() => widget.dramas.removeAt(i)); widget.onSave(widget.dramas); }),
        ]),
      ));
    }));
}
