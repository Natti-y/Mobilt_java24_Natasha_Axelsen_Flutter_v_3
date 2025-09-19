import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter v3 Uppgift',
      theme: _isDark ? ThemeData.dark() : ThemeData.light(),
      initialRoute: '/',
      routes: {
        '/': (context) => HomePage(onToggleTheme: _toggleTheme),
        '/second': (context) => SecondPage(onToggleTheme: _toggleTheme),
      },
    );
  }

  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
  }
}

class HomePage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  HomePage({required this.onToggleTheme});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _controller = TextEditingController();
  bool _switchValue = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final savedText = prefs.getString('saved_text') ?? '';
    final savedSwitch = prefs.getBool('saved_switch') ?? false;
    setState(() {
      _controller.text = savedText;
      _switchValue = savedSwitch;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('saved_text', _controller.text);
    await prefs.setBool('saved_switch', _switchValue);
    final snack = SnackBar(content: Text('Sparat lokalt'));
    ScaffoldMessenger.of(context).showSnackBar(snack);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hem'),
        actions: [
          IconButton(
            icon: Icon(Icons.color_lens),
            onPressed: widget.onToggleTheme,
            tooltip: 'Byt tema',
          )
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Lokal bild (assets)
                  Image.asset('assets/images/logo.png', height: 120),
                  SizedBox(height: 16),
                  // TextFormField (interaktiv)
                  TextFormField(
                    controller: _controller,
                    decoration: InputDecoration(
                      labelText: 'Skriv något',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Text('En switch:'),
                      Spacer(),
                      Switch(
                        value: _switchValue,
                        onChanged: (v) => setState(() => _switchValue = v),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton(
                        onPressed: _save,
                        child: Text('Spara lokalt'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/second'),
                        child: Text('Gå till nästa sida'),
                      )
                    ],
                  ),
                  Spacer(),
                  Text(
                    'Detta är samma layout för både Android & Webb. Begränsa bredd så UI inte blir för utspritt.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SecondPage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  SecondPage({required this.onToggleTheme});

  @override
  _SecondPageState createState() => _SecondPageState();
}

class _SecondPageState extends State<SecondPage> {
  String _loadedText = '';
  bool _loadedSwitch = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _loadedText = prefs.getString('saved_text') ?? '(inget sparat)';
      _loadedSwitch = prefs.getBool('saved_switch') ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sida 2'),
        leading: BackButton(),
        actions: [
          IconButton(
            icon: Icon(Icons.color_lens),
            onPressed: widget.onToggleTheme,
          )
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 700),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Visa samma bild igen (reflekterad UI)
                  Image.asset('assets/images/logo.png', height: 100),
                  SizedBox(height: 12),
                  Text('Sparad text:', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  SelectableText(_loadedText),
                  SizedBox(height: 12),
                  Text('Switch var: ${_loadedSwitch ? "På" : "Av"}'),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () async {
                      // uppdatera visning efter eventuellt spar ändring
                      await _loadSaved();
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Uppdaterat visning')));
                    },
                    child: Text('Ladda om sparad data'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
