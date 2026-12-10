import 'package:flutter/material.dart';
import 'package:ujian_praktikum/gen_l10n/app_localizations.dart';
import 'models/lost_item.dart';
import 'services/data_service.dart';

// ==========================================================
// WAJIB UBAH SESUAI IDENTITAS KAMU (DIGIT AKHIR 4 = GENAP, 5 = GANJIL)
// ==========================================================
const String studentNim = '20240801065'; // NIM Mahasiswa (Akhir 5 = Ganjil)
const String studentName = 'Nama Mahasiswa'; // GANTI NAMA KAMU
const bool isEvenNim = false; // false karena digit akhir 5 (Ganjil)

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;
  // Ganjil: Default Indonesia ('id') | Genap: Default Inggris ('en')
  Locale _locale = const Locale('id');

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _changeLocale(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tema Oranye (Ganjil) vs Tema Ungu (Genap)
    final MaterialColor primarySwatch = isEvenNim ? Colors.deepPurple : Colors.orange;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Lost & Found',
      themeMode: _themeMode,
      theme: ThemeData(
        primarySwatch: primarySwatch,
        colorScheme: ColorScheme.fromSeed(seedColor: primarySwatch, brightness: Brightness.light),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primarySwatch, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: SplashScreen(
        onToggleTheme: _toggleTheme,
        onChangeLocale: _changeLocale,
        isDarkMode: _themeMode == ThemeMode.dark,
        currentLocale: _locale,
      ),
    );
  }
}

// ==========================================
// HALAMAN 1: SPLASH / ONBOARDING
// ==========================================
class SplashScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;
  final Function(Locale) onChangeLocale;
  final bool isDarkMode;
  final Locale currentLocale;

  const SplashScreen({
    super.key,
    required this.onToggleTheme,
    required this.onChangeLocale,
    required this.isDarkMode,
    required this.currentLocale,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  'https://images.unsplash.com/photo-1584438784894-089d6a62b8fa?w=400',
                  height: 140,
                  width: 140,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.find_in_page_rounded, size: 80),
                ),
              ),
              const SizedBox(height: 16),
              Text(studentName, style: Theme.of(context).textTheme.headlineSmall),
              Text('NIM: $studentNim (${isEvenNim ? "Genap" : "Ganjil"})'),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HomePage(
                        onToggleTheme: onToggleTheme,
                        onChangeLocale: onChangeLocale,
                        isDarkMode: isDarkMode,
                        currentLocale: currentLocale,
                      ),
                    ),
                  );
                },
                child: const Text('Masuk Portal / Enter Portal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// HALAMAN 2: DAFTAR BARANG HILANG & DITEMUKAN
// ==========================================
class HomePage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final Function(Locale) onChangeLocale;
  final bool isDarkMode;
  final Locale currentLocale;

  const HomePage({
    super.key,
    required this.onToggleTheme,
    required this.onChangeLocale,
    required this.isDarkMode,
    required this.currentLocale,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DataService _dataService = DataService();
  List<LostItem> _items = [];
  bool _isLoading = true;
  int _currentIndex = 0; // Untuk BottomNavigationBar (Genap)

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dataService.loadItems();
      setState(() => _items = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteItem(LostItem item) async {
    setState(() => _isLoading = true);
    await _dataService.deleteItem(item.id);
    _items.removeWhere((i) => i.id == item.id);
    await _dataService.saveItemsLocally(_items);
    setState(() => _isLoading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan dihapus')));
    }
  }

  String _formatAppBarTitle(String baseTitle) {
    // Genap: '[Judul] ([3DigitNIM])' | Ganjil: '[3DigitNIM] | [Judul]'
    final threeDigitNim = studentNim.length >= 3 ? studentNim.substring(studentNim.length - 3) : studentNim;
    return isEvenNim
        ? '$baseTitle ($threeDigitNim)'
        : '$threeDigitNim | $baseTitle';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Widget bodyContent = _isLoading
        ? const Center(child: CircularProgressIndicator())
        : isEvenNim
            // NIM GENAP: ListView (Card)
            ? ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _items.length,
                itemBuilder: (ctx, i) => _buildItemCard(_items[i], l10n),
              )
            // NIM GANJIL: GridView 2 Kolom (Rapih & Compact)
            : GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.78,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _items.length,
                itemBuilder: (ctx, i) => _buildItemCard(_items[i], l10n),
              );

    if (isEvenNim && _currentIndex == 1) {
      bodyContent = SummarySettingsPageContent(
        items: _items,
        currentLocale: widget.currentLocale,
        onChangeLocale: widget.onChangeLocale,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_formatAppBarTitle(l10n.appTitle)),
        actions: [
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: l10n.darkMode,
            onPressed: widget.onToggleTheme,
          ),
          if (!isEvenNim)
            IconButton(
              icon: const Icon(Icons.pie_chart),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SummarySettingsPage(
                      items: _items,
                      currentLocale: widget.currentLocale,
                      onChangeLocale: widget.onChangeLocale,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      // NIM GANJIL: Navigation Drawer
      drawer: isEvenNim
          ? null
          : Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(color: Theme.of(context).primaryColor),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(studentName, style: const TextStyle(color: Colors.white, fontSize: 18)),
                        const SizedBox(height: 4),
                        Text('NIM: $studentNim', style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.home),
                    title: const Text('Home'),
                    onTap: () => Navigator.pop(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.pie_chart),
                    title: const Text('Summary & Settings'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SummarySettingsPage(
                            items: _items,
                            currentLocale: widget.currentLocale,
                            onChangeLocale: widget.onChangeLocale,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
      body: bodyContent,
      // NIM GENAP: BottomNavigationBar
      bottomNavigationBar: isEvenNim
          ? BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Items'),
                BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Summary'),
              ],
            )
          : null,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final newItem = await Navigator.push<LostItem>(
            context,
            MaterialPageRoute(builder: (_) => const AddItemPage()),
          );
          if (newItem != null) {
            setState(() => _items.insert(0, newItem));
            await _dataService.saveItemsLocally(_items);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Laporan berhasil disimpan!')),
              );
            }
          }
        },
        icon: const Icon(Icons.add),
        label: Text(l10n.addItem),
      ),
    );
  }

  Widget _buildItemCard(LostItem item, AppLocalizations l10n) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ItemDetailPage(item: item)),
          );
          await _dataService.saveItemsLocally(_items);
          setState(() {});
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              'https://picsum.photos/seed/${item.id}/300/160',
              height: 100,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 100,
                color: Colors.orange.withOpacity(0.2),
                child: const Icon(Icons.image, color: Colors.orange),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.itemName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.type == 'Lost' ? l10n.lost : l10n.found,
                        style: TextStyle(
                          color: item.type == 'Lost' ? Colors.red : Colors.green,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        item.isClaimed ? l10n.claimed : l10n.unclaimed,
                        style: TextStyle(
                          color: item.isClaimed ? Colors.grey : Colors.orange[800],
                          fontWeight: FontWeight.w500,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                      tooltip: l10n.delete,
                      onPressed: () => _deleteItem(item),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// HALAMAN 3: FORM LAPOR BARANG BARU (+ LBS)
// ==========================================
class AddItemPage extends StatefulWidget {
  const AddItemPage({super.key});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final DataService _dataService = DataService();

  String _selectedType = 'Lost';
  double _lat = 0.0;
  double _lng = 0.0;
  bool _isSubmitting = false;

  Future<void> _fetchLocation() async {
    final loc = await _dataService.getCurrentLocation();
    setState(() {
      _lat = loc['lat']!;
      _lng = loc['lng']!;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Koordinat LBS diambil: $_lat, $_lng')),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    // Aturan POST: Genap -> NIM di catatan POST (Description) | Ganjil -> NIM di judul POST (ItemName)
    final String finalName = isEvenNim
        ? _nameController.text
        : '${_nameController.text} ($studentNim)';
    final String finalDesc = isEvenNim
        ? '${_descController.text} ($studentNim)'
        : _descController.text;

    final newItem = LostItem(
      id: DateTime.now().millisecondsSinceEpoch,
      itemName: finalName,
      description: finalDesc,
      type: _selectedType,
      isClaimed: false,
      latitude: _lat,
      longitude: _lng,
    );

    await _dataService.postItem(newItem);
    setState(() => _isSubmitting = false);
    if (mounted) Navigator.pop(context, newItem);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.addItem)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.itemName, hintText: l10n.enterItemName),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: InputDecoration(labelText: l10n.description, hintText: l10n.enterDescription),
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: InputDecoration(labelText: l10n.category),
                items: [
                  DropdownMenuItem(value: 'Lost', child: Text(l10n.lost)),
                  DropdownMenuItem(value: 'Found', child: Text(l10n.found)),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedType = val);
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: Text('${l10n.location}: $_lat, $_lng')),
                  ElevatedButton.icon(
                    onPressed: _fetchLocation,
                    icon: const Icon(Icons.location_on),
                    label: const Text('Ambil LBS'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                child: _isSubmitting
                    ? const CircularProgressIndicator()
                    : Text(l10n.addItem),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// HALAMAN 4: DETAIL BARANG & UBAH STATUS
// ==========================================
class ItemDetailPage extends StatefulWidget {
  final LostItem item;
  const ItemDetailPage({super.key, required this.item});

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(widget.item.itemName)),
      body: ListView(
        children: [
          Image.network(
            'https://picsum.photos/seed/${widget.item.id}/600/350',
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              height: 220,
              color: Colors.grey[300],
              child: const Icon(Icons.image, size: 64, color: Colors.grey),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l10n.itemName}: ${widget.item.itemName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${l10n.category}: ${widget.item.type == 'Lost' ? l10n.lost : l10n.found}'),
                const SizedBox(height: 8),
                Text('${l10n.description}: ${widget.item.description}'),
                const SizedBox(height: 8),
                Text('${l10n.location}: ${widget.item.latitude}, ${widget.item.longitude}'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('${l10n.status}: '),
                    Switch(
                      value: widget.item.isClaimed,
                      onChanged: (val) {
                        setState(() => widget.item.isClaimed = val);
                      },
                    ),
                    Text(widget.item.isClaimed ? l10n.claimed : l10n.unclaimed),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// HALAMAN 5: RINGKASAN STATISTIK & PENGATURAN
// ==========================================
class SummarySettingsPageContent extends StatelessWidget {
  final List<LostItem> items;
  final Locale currentLocale;
  final Function(Locale) onChangeLocale;

  const SummarySettingsPageContent({
    super.key,
    required this.items,
    required this.currentLocale,
    required this.onChangeLocale,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final int claimedCount = items.where((i) => i.isClaimed).length;
    final int unclaimedCount = items.length - claimedCount;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.person),
              title: const Text(studentName),
              subtitle: Text('NIM: $studentNim'),
            ),
          ),
          const SizedBox(height: 16),
          Text('Statistik Barang', style: Theme.of(context).textTheme.titleMedium),
          ListTile(title: Text(l10n.claimed), trailing: Text('$claimedCount')),
          ListTile(title: Text(l10n.unclaimed), trailing: Text('$unclaimedCount')),
          const Divider(),
          Text('Pengaturan Bahasa (i18n)', style: Theme.of(context).textTheme.titleMedium),
          DropdownButton<String>(
            value: currentLocale.languageCode,
            items: const [
              DropdownMenuItem(value: 'id', child: Text('Bahasa Indonesia (ID)')),
              DropdownMenuItem(value: 'en', child: Text('English (EN)')),
            ],
            onChanged: (val) {
              if (val != null) {
                onChangeLocale(Locale(val));
              }
            },
          ),
        ],
      ),
    );
  }
}

class SummarySettingsPage extends StatelessWidget {
  final List<LostItem> items;
  final Locale currentLocale;
  final Function(Locale) onChangeLocale;

  const SummarySettingsPage({
    super.key,
    required this.items,
    required this.currentLocale,
    required this.onChangeLocale,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ringkasan & Pengaturan')),
      body: SummarySettingsPageContent(
        items: items,
        currentLocale: currentLocale,
        onChangeLocale: onChangeLocale,
      ),
    );
  }
}
