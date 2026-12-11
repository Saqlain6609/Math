import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Apna Render URL yahan daalo (bina / ke end par)
const String serverUrl = 'https://kitabmath.onrender.com';

void main() => runApp(const BookMathApp());

class BookMathApp extends StatelessWidget {
  const BookMathApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BookMath AI',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const TutorPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class TutorPage extends StatefulWidget {
  const TutorPage({super.key});

  @override
  State<TutorPage> createState() => _TutorPageState();
}

class _TutorPageState extends State<TutorPage> {
  final _controller = TextEditingController();
  String _answer = '';
  bool _loading = false;

  Future<void> _ask() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;

    setState(() {
      _loading = true;
      _answer = '';
    });

    try {
      final res = await http
          .post(
            Uri.parse('$serverUrl/tutor'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'question': q}),
          )
          .timeout(const Duration(seconds: 90));

      final data = jsonDecode(res.body);
      setState(() {
        _answer = res.statusCode == 200
            ? data['answer'] as String
            : 'Error: ${data['error']}';
      });
    } catch (e) {
      setState(() {
        _answer =
            'Connection error. Server so raha ho sakta hai, 1 minute baad dobara try karo.\n\n$e';
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BookMath AI Tutor')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Math sawaal likho',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _ask,
                child: Text(_loading ? 'Soch raha hoon...' : 'Poochho'),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  _answer,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
