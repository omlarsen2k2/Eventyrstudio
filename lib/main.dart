import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

// Bruker ContentItem fra models.dart (title, description, body, audioAsset).
import 'models.dart';

Future<List<ContentItem>> loadItems(String assetPath) async {
  final jsonStr = await rootBundle.loadString(assetPath);
  final data = json.decode(jsonStr) as List<dynamic>;
  return data
      .map((e) => ContentItem.fromJson(e as Map<String, dynamic>))
      .toList();
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Norske eventyr og barnesanger',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.black),
        ),
      ),
      home: const HomePage(),
    );
  }
}

/// ---------- FORSIDE ----------
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Norske eventyr og barnesanger')),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/background.png'),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end, // legg knapper langt ned
              children: [
                _BigButton(
                  label: 'Eventyr',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ListPage(
                          title: 'Eventyr',
                          assetPath: 'assets/content/tales.json',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                _BigButton(
                  label: 'Sanger',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ListPage(
                          title: 'Sanger',
                          assetPath: 'assets/content/songs.json',
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Stor, rund, halvtransparent knapp
class _BigButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _BigButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.85),
          foregroundColor: Colors.black,
          minimumSize: const Size(double.infinity, 60),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          shadowColor: Colors.black45,
          elevation: 6,
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// ---------- LISTE-SIDE (brukes for både Eventyr og Sanger) ----------
class ListPage extends StatelessWidget {
  final String title;
  final String assetPath;
  const ListPage({super.key, required this.title, required this.assetPath});

  @override
  Widget build(BuildContext context) {
    final isSongs = assetPath.contains('songs');
    final bg = isSongs
        ? 'assets/images/background2.png'
        : 'assets/images/background1.png';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(bg),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        child: FutureBuilder<List<ContentItem>>(
          future: loadItems(assetPath),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child:
                    Text('Kunne ikke laste innhold: ${snapshot.error}'),
              );
            }
            final items = snapshot.data ?? [];
            if (items.isEmpty) {
              return Center(
                child: Text(
                  isSongs
                      ? 'Ingen sanger enda'
                      : 'Ingen eventyr enda',
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final it = items[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    title: Text(it.title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle:
                        it.description != null ? Text(it.description!) : null,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => DetailPage(
                            item: it,
                            isSong: isSongs,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// ---------- DETALJ-SIDE ----------
class DetailPage extends StatelessWidget {
  final ContentItem item;
  final bool isSong;
  const DetailPage({super.key, required this.item, required this.isSong});

  @override
  Widget build(BuildContext context) {
    final bg = isSong
        ? 'assets/images/background2.png'
        : 'assets/images/background1.png';

    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(bg),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.description != null && item.description!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(item.description!,
                        style: const TextStyle(fontSize: 14)),
                  ),

                // Tekstkort med halvtransparent hvit bakgrunn
                Expanded(
                  child: SingleChildScrollView(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            offset: Offset(0, 2),
                            blurRadius: 6,
                            color: Colors.black26,
                          ),
                        ],
                      ),
                      child: Text(
                        (item.body ?? '').isEmpty
                            ? (isSong
                                ? 'Ingen tekst lagret for denne sangen enda.'
                                : 'Ingen tekst lagret for dette eventyret enda.')
                            : item.body!,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.55,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Lyd-info (vises bare hvis audioAsset er satt)
                if (item.audioAsset != null && item.audioAsset!.isNotEmpty)
                  _AudioHint(asset: item.audioAsset!)
                else
                  const Text(
                    'Ingen lydfil lagt til. Legg MP3/OGG i assets/audio og sett "audioAsset" i JSON.',
                    style: TextStyle(fontSize: 12),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Liten infoboks om lyd (placeholder til vi evt. kobler på spiller)
class _AudioHint extends StatelessWidget {
  final String asset;
  const _AudioHint({required this.asset});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Lyd', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text('Lokal fil: $asset'),
          const SizedBox(height: 4),
          const Text(
            'Tips: Bruk f.eks. just_audio for avspilling av assets.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}