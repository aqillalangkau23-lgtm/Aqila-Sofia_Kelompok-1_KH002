import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/lost_item.dart';

class DataService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/posts';
  static List<LostItem>? _inMemoryCache;

  Future<File?> _getLocalFile() async {
    if (kIsWeb) return null;
    try {
      final dir = await getApplicationDocumentsDirectory();
      return File('${dir.path}/lost_items.json');
    } catch (_) {
      return null;
    }
  }

  Future<void> saveItemsLocally(List<LostItem> items) async {
    _inMemoryCache = items;
    if (kIsWeb) return;
    try {
      final file = await _getLocalFile();
      if (file != null) {
        final jsonString = jsonEncode(items.map((e) => e.toJson()).toList());
        await file.writeAsString(jsonString);
      }
    } catch (_) {}
  }

  // Cek lokal dulu; jika kosong baru ambil 5 data awal dari API GET
  Future<List<LostItem>> loadItems() async {
    if (_inMemoryCache != null && _inMemoryCache!.isNotEmpty) {
      return _inMemoryCache!;
    }
    if (!kIsWeb) {
      try {
        final file = await _getLocalFile();
        if (file != null && await file.exists()) {
          final content = await file.readAsString();
          if (content.isNotEmpty) {
            final List<dynamic> decoded = jsonDecode(content);
            if (decoded.isNotEmpty) {
              _inMemoryCache = decoded.map((e) => LostItem.fromJson(e)).toList();
              return _inMemoryCache!;
            }
          }
        }
      } catch (_) {}
    }

    try {
      final response = await http.get(Uri.parse('$baseUrl?_limit=5'));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        final items = data.map((e) => LostItem.fromJson(e)).toList();
        _inMemoryCache = items;
        await saveItemsLocally(items);
        return items;
      }
    } catch (_) {}

    // Fallback default items jika API/Lokal gagal
    return [
      LostItem(id: 1, itemName: 'Dompet Coklat', description: 'Tertinggal di Lab 1', type: 'Lost', isClaimed: false),
      LostItem(id: 2, itemName: 'Kunci Motor', description: 'Parkiran Fakultas', type: 'Found', isClaimed: true),
    ];
  }

  // HTTP POST laporan barang baru
  Future<void> postItem(LostItem item) async {
    try {
      await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'title': item.itemName,
          'body': item.description,
          'type': item.type,
          'isClaimed': item.isClaimed,
          'latitude': item.latitude,
          'longitude': item.longitude,
          'userId': 1,
        }),
      );
    } catch (_) {}
  }

  // HTTP DELETE hapus data
  Future<void> deleteItem(int id) async {
    try {
      await http.delete(Uri.parse('$baseUrl/$id'));
    } catch (_) {}
  }

  // Ambil titik koordinat LBS dengan fallback koordinat kampus
  Future<Map<String, double>> getCurrentLocation() async {
    const double fallbackLat = -6.1754;
    const double fallbackLng = 106.8272;

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return {'lat': fallbackLat, 'lng': fallbackLng};

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return {'lat': fallbackLat, 'lng': fallbackLng};
        }
      }
      if (permission == LocationPermission.deniedForever) {
        return {'lat': fallbackLat, 'lng': fallbackLng};
      }

      Position pos = await Geolocator.getCurrentPosition();
      return {'lat': pos.latitude, 'lng': pos.longitude};
    } catch (_) {
      return {'lat': fallbackLat, 'lng': fallbackLng};
    }
  }
}
