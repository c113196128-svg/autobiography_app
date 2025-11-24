// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(AutobiographyApp());
}

class AutobiographyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '自傳簡易版',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: AutobiographyPage(),
    );
  }
}

class AutobiographyPage extends StatefulWidget {
  @override
  _AutobiographyPageState createState() => _AutobiographyPageState();
}

class _AutobiographyPageState extends State<AutobiographyPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _educationCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();

  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameCtrl.text = prefs.getString('name') ?? '';
      _ageCtrl.text = prefs.getString('age') ?? '';
      _educationCtrl.text = prefs.getString('education') ?? '';
      _experienceCtrl.text = prefs.getString('experience') ?? '';
      _contactCtrl.text = prefs.getString('contact') ?? '';
      _loaded = true;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('name', _nameCtrl.text);
    await prefs.setString('age', _ageCtrl.text);
    await prefs.setString('education', _educationCtrl.text);
    await prefs.setString('experience', _experienceCtrl.text);
    await prefs.setString('contact', _contactCtrl.text);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已儲存')));
  }

  Future<void> _clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('name');
    await prefs.remove('age');
    await prefs.remove('education');
    await prefs.remove('experience');
    await prefs.remove('contact');
    setState(() {
      _nameCtrl.clear();
      _ageCtrl.clear();
      _educationCtrl.clear();
      _experienceCtrl.clear();
      _contactCtrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已清除')));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _educationCtrl.dispose();
    _experienceCtrl.dispose();
    _contactCtrl.dispose();
    super.dispose();
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _nameCtrl,
            decoration: InputDecoration(labelText: '姓名'),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return '請輸入姓名';
              return null;
            },
            onChanged: (_) => setState(() {}),
          ),
          TextFormField(
            controller: _ageCtrl,
            decoration: InputDecoration(labelText: '年齡'),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          TextFormField(
            controller: _educationCtrl,
            decoration: InputDecoration(labelText: '學歷 / 專業'),
            onChanged: (_) => setState(() {}),
          ),
          TextFormField(
            controller: _experienceCtrl,
            decoration: InputDecoration(labelText: '經歷 / 技能'),
            maxLines: 3,
            onChanged: (_) => setState(() {}),
          ),
          TextFormField(
            controller: _contactCtrl,
            decoration: InputDecoration(labelText: '連絡資訊'),
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton.icon(
                icon: Icon(Icons.save),
                label: Text('儲存'),
                onPressed: () {
                  if (_formKey.currentState?.validate() ?? false) {
                    _save();
                  }
                },
              ),
              SizedBox(width: 8),
              OutlinedButton.icon(
                icon: Icon(Icons.delete_forever),
                label: Text('清除'),
                onPressed: _clearAll,
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPreviewCard() {
    final name = _nameCtrl.text.trim();
    final age = _ageCtrl.text.trim();
    final education = _educationCtrl.text.trim();
    final experience = _experienceCtrl.text.trim();
    final contact = _contactCtrl.text.trim();

    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name.isEmpty ? '你的名字' : name,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (age.isNotEmpty) Text('年齡：$age'),
            if (education.isNotEmpty) ...[
              SizedBox(height: 6),
              Text('學歷 / 專業', style: TextStyle(fontWeight: FontWeight.w600)),
              Text(education),
            ],
            if (experience.isNotEmpty) ...[
              SizedBox(height: 6),
              Text('經歷 / 技能', style: TextStyle(fontWeight: FontWeight.w600)),
              Text(experience),
            ],
            if (contact.isNotEmpty) ...[
              SizedBox(height: 6),
              Text('連絡資訊', style: TextStyle(fontWeight: FontWeight.w600)),
              Text(contact),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      // 等待載入偏好設定
      return Scaffold(
        appBar: AppBar(title: Text('自傳簡易版')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('自傳簡易版'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            Text('輸入你的資訊', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            _buildForm(),
            SizedBox(height: 16),
            Text('即時預覽', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            SizedBox(height: 8),
            _buildPreviewCard(),
          ],
        ),
      ),
    );
  }
}
