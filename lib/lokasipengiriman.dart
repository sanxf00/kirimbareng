import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';
import 'keteranganbarang.dart'; // IMPORT HALAMAN KETERANGAN BARANG

/// ================== MODEL & HELPERS ==================

class PlaceSuggestion {
  final String description;
  final String placeId;
  PlaceSuggestion({required this.description, required this.placeId});
}

class LatLngResult {
  final double lat;
  final double lng;
  LatLngResult({required this.lat, required this.lng});
}

Future<List<PlaceSuggestion>> fetchSuggestions(String input) async {
  if (input.isEmpty) return [];
  try {
    final url = "https://nominatim.openstreetmap.org/search?q=$input&format=json&addressdetails=1&limit=5&countrycodes=id";
    final res = await http.get(Uri.parse(url), headers: {'User-Agent': 'FlutterApp'});
    if (res.statusCode != 200) return [];
    final data = jsonDecode(res.body) as List;
    return data.map((p) => PlaceSuggestion(description: p["display_name"], placeId: p["place_id"].toString())).toList();
  } catch (e) {
    return [];
  }
}

Future<LatLngResult?> fetchLatLngFromSearch(String query) async {
  try {
    final url = "https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1";
    final res = await http.get(Uri.parse(url), headers: {'User-Agent': 'FlutterApp'});
    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body) as List;
    if (data.isEmpty) return null;
    final loc = data[0];
    return LatLngResult(lat: double.parse(loc["lat"]), lng: double.parse(loc["lon"]));
  } catch (e) {
    return null;
  }
}

class AddressModel {
  final TextEditingController controller = TextEditingController();
  final TextEditingController lebarJalanController = TextEditingController();
  final TextEditingController jamPembatasanController = TextEditingController();
  bool tenagaAngkut = false;
  bool showMap = false;
  double? lat;
  double? lng;
}

/// ================== MAIN PAGE ==================

class LokasiPengirimanPage extends StatefulWidget {
  final String orderType;
  const LokasiPengirimanPage({super.key, required this.orderType});

  @override
  State<LokasiPengirimanPage> createState() => _LokasiPengirimanPageState();
}

class _LokasiPengirimanPageState extends State<LokasiPengirimanPage> {
  final List<AddressModel> _asalList = [];
  final List<AddressModel> _tujuanList = [];
  bool _allowAddAsal = false;
  bool _allowAddTujuan = false;
  final TextEditingController _jadwalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final type = widget.orderType.toLowerCase();
    _allowAddAsal = type.contains("multi pickup");
    _allowAddTujuan = type.contains("multi drop");
    _asalList.add(AddressModel());
    _tujuanList.add(AddressModel());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0052A3), Color(0xFF003B73)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              "Lokasi Pengiriman",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.3),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < _asalList.length; i++) ...[
              _buildLokasiCard(title: "Lokasi Asal", model: _asalList[i], isAsal: true),
              if (_allowAddAsal && i == _asalList.length - 1)
                GestureDetector(
                  onTap: () => setState(() => _asalList.add(AddressModel())),
                  child: const Padding(
                    padding: EdgeInsets.only(top: 8, bottom: 4),
                    child: Text("+ Tambah lokasi pickup", style: TextStyle(color: Color(0xFF1976D2), fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                ),
              const SizedBox(height: 16),
            ],
            for (int i = 0; i < _tujuanList.length; i++) ...[
              _buildLokasiCard(title: "Lokasi Tujuan", model: _tujuanList[i], isAsal: false),
              if (_allowAddTujuan && i == _tujuanList.length - 1)
                GestureDetector(
                  onTap: () => setState(() => _tujuanList.add(AddressModel())),
                  child: const Padding(
                    padding: EdgeInsets.only(top: 8, bottom: 4),
                    child: Text("+ Tambah lokasi tujuan", style: TextStyle(color: Color(0xFF1976D2), fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                ),
              const SizedBox(height: 16),
            ],
            _buildJadwalCard(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF424242),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  elevation: 0,
                ),
                onPressed: _handleNext,
                child: const Text("Selanjutnya", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLokasiCard({required String title, required AddressModel model, required bool isAsal}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0), width: 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: isAsal ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(4)),
                child: Icon(Icons.location_on, size: 16, color: isAsal ? const Color(0xFF4CAF50) : const Color(0xFFEF5350)),
              ),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 14, color: Color(0xFF212121), fontWeight: FontWeight.w600))
            ],
          ),
          const SizedBox(height: 12),
          GoogleAutocompleteTextField(
            controller: model.controller,
            hintText: "Cari lokasi, mis: Jl. Sudirman Jakarta",
            onLatLngSelected: (lat, lng) {
              setState(() {
                model.lat = lat;
                model.lng = lng;
                model.showMap = true;
              });
            },
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              setState(() {
                model.showMap = !model.showMap;
                if (model.lat == null || model.lng == null) {
                  model.lat = -6.2088;
                  model.lng = 106.8456;
                }
              });
            },
            child: Row(
              children: [
                Icon(model.showMap ? Icons.map : Icons.map_outlined, size: 16, color: const Color(0xFF1976D2)),
                const SizedBox(width: 6),
                Text(model.showMap ? "Sembunyikan peta" : "Pilih di peta", style: const TextStyle(color: Color(0xFF1976D2), fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          if (model.showMap && model.lat != null && model.lng != null) ...[
            const SizedBox(height: 12),
            Container(
              height: 250,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0))),
              clipBehavior: Clip.antiAlias,
              child: OpenStreetMapWidget(lat: model.lat!, lng: model.lng!, onTap: () => _openMapPicker(model)),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildInputField(label: "Lebar Jalan", controller: model.lebarJalanController, hintText: "mis. 3 meter")),
              const SizedBox(width: 12),
              Expanded(child: _buildInputField(label: "Jam Pembatasan", controller: model.jamPembatasanController, hintText: "mis. 7 pm")),
            ],
          ),
          if (isAsal) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Checkbox(
                    value: model.tenagaAngkut,
                    onChanged: (v) => setState(() => model.tenagaAngkut = v ?? false),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const SizedBox(width: 8),
                const Text("Tersedia tenaga angkut", style: TextStyle(fontSize: 13, color: Color(0xFF424242))),
              ],
            )
          ]
        ],
      ),
    );
  }

  Widget _buildInputField({required String label, required TextEditingController controller, required String hintText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        SizedBox(
          height: 40,
          child: TextField(
            controller: controller,
            style: const TextStyle(fontSize: 13, color: Color(0xFF212121)),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              border: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFBDBDBD)), borderRadius: BorderRadius.circular(4)),
              enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFBDBDBD)), borderRadius: BorderRadius.circular(4)),
              focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFF1976D2)), borderRadius: BorderRadius.circular(4)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildJadwalCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE0E0E0), width: 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(4)),
                child: const Icon(Icons.calendar_today, size: 16, color: Color(0xFF1976D2)),
              ),
              const SizedBox(width: 8),
              const Text("Jadwal Pengiriman", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF212121)))
            ],
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _pickDateTime,
            child: AbsorbPointer(
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(border: Border.all(color: const Color(0xFFBDBDBD)), borderRadius: BorderRadius.circular(4), color: Colors.white),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _jadwalController,
                        style: const TextStyle(fontSize: 13),
                        decoration: const InputDecoration(border: InputBorder.none, hintText: "26/11/2025  02:00 PM", hintStyle: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)), isDense: true, contentPadding: EdgeInsets.zero),
                      ),
                    ),
                    const Icon(Icons.calendar_month, size: 18, color: Color(0xFF757575)),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(context: context, firstDate: now, lastDate: DateTime(2100), initialDate: now);
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(now));
    if (time == null) return;
    setState(() => _jadwalController.text = "${date.day}/${date.month}/${date.year}  ${time.format(context)}");
  }

  void _handleNext() {
    for (final a in _asalList) {
      if (a.controller.text.isEmpty) {
        _showError("Isi semua lokasi asal");
        return;
      }
    }
    for (final t in _tujuanList) {
      if (t.controller.text.isEmpty) {
        _showError("Isi semua lokasi tujuan");
        return;
      }
    }
    if (_jadwalController.text.isEmpty) {
      _showError("Pilih jadwal pengiriman");
      return;
    }

    // Navigate to KeteranganBarangPage
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const KeteranganBarangPage(),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _openMapPicker(AddressModel model) async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => MapPickerPage(initialLat: model.lat ?? -6.2088, initialLng: model.lng ?? 106.8456)));
    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        model.lat = result['lat'];
        model.lng = result['lng'];
        if (result['address'] != null) model.controller.text = result['address'];
      });
    }
  }
}

/// ================== AUTOCOMPLETE WIDGET ==================

class GoogleAutocompleteTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final void Function(double lat, double lng)? onLatLngSelected;
  const GoogleAutocompleteTextField({super.key, required this.controller, this.hintText = "", this.onLatLngSelected});

  @override
  State<GoogleAutocompleteTextField> createState() => _GoogleAutocompleteTextFieldState();
}

class _GoogleAutocompleteTextFieldState extends State<GoogleAutocompleteTextField> {
  bool _focused = false;
  List<PlaceSuggestion> _suggestions = [];
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (text.isEmpty) {
        setState(() => _suggestions = []);
        return;
      }
      final results = await fetchSuggestions(text);
      if (mounted) setState(() => _suggestions = results);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Focus(
        onFocusChange: (f) => setState(() {
          _focused = f;
          if (!f) _suggestions = [];
        }),
        child: TextField(
          controller: widget.controller,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
            prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF757575)),
            suffixIcon: widget.controller.text.isNotEmpty ? IconButton(icon: const Icon(Icons.clear, size: 20), onPressed: () { widget.controller.clear(); setState(() => _suggestions = []); }) : null,
            border: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFBDBDBD)), borderRadius: BorderRadius.circular(4)),
            enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFBDBDBD)), borderRadius: BorderRadius.circular(4)),
            focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFF1976D2)), borderRadius: BorderRadius.circular(4)),
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            isDense: true,
          ),
          onChanged: (txt) { setState(() {}); _onSearchChanged(txt); },
        ),
      ),
      if (_focused && _suggestions.isNotEmpty)
        Container(
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFE0E0E0)), borderRadius: BorderRadius.circular(4), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2))]),
          constraints: const BoxConstraints(maxHeight: 200),
          child: ListView.builder(
            itemCount: _suggestions.length,
            shrinkWrap: true,
            itemBuilder: (_, i) {
              final s = _suggestions[i];
              return ListTile(
                dense: true,
                leading: const Icon(Icons.location_on, size: 18, color: Color(0xFF757575)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                title: Text(s.description, style: const TextStyle(fontSize: 13, color: Color(0xFF212121)), maxLines: 2, overflow: TextOverflow.ellipsis),
                onTap: () async {
                  widget.controller.text = s.description;
                  _suggestions = [];
                  FocusScope.of(context).unfocus();
                  setState(() {});
                  final loc = await fetchLatLngFromSearch(s.description);
                  if (loc != null && widget.onLatLngSelected != null) widget.onLatLngSelected!(loc.lat, loc.lng);
                },
              );
            },
          ),
        )
    ]);
  }
}

/// ================== MAP WIDGET ==================

class OpenStreetMapWidget extends StatelessWidget {
  final double lat;
  final double lng;
  final VoidCallback onTap;
  const OpenStreetMapWidget({super.key, required this.lat, required this.lng, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          FlutterMap(
            options: MapOptions(initialCenter: LatLng(lat, lng), initialZoom: 16, interactionOptions: const InteractionOptions(flags: InteractiveFlag.none)),
            children: [
              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.app', tileProvider: CancellableNetworkTileProvider()),
              MarkerLayer(markers: [Marker(point: LatLng(lat, lng), width: 40, height: 40, child: const Icon(Icons.location_on, color: Colors.red, size: 40))]),
            ],
          ),
          Positioned(
            bottom: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 4)]),
              child: const Row(children: [Icon(Icons.touch_app, size: 14, color: Color(0xFF1976D2)), SizedBox(width: 6), Text("Tap untuk ubah lokasi", style: TextStyle(fontSize: 11, color: Color(0xFF424242)))]),
            ),
          ),
        ],
      ),
    );
  }
}

/// ================== MAP PICKER PAGE ==================

class MapPickerPage extends StatefulWidget {
  final double initialLat;
  final double initialLng;
  const MapPickerPage({super.key, required this.initialLat, required this.initialLng});

  @override
  State<MapPickerPage> createState() => _MapPickerPageState();
}

class _MapPickerPageState extends State<MapPickerPage> {
  late double _currentLat;
  late double _currentLng;
  String _currentAddress = '';
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _currentLat = widget.initialLat;
    _currentLng = widget.initialLng;
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    setState(() => _isLoading = true);
    final address = await _getAddressFromLatLng(_currentLat, _currentLng);
    setState(() {
      _currentAddress = address ?? 'Alamat tidak ditemukan';
      _isLoading = false;
    });
  }

  Future<String?> _getAddressFromLatLng(double lat, double lng) async {
    try {
      final url = "https://nominatim.openstreetmap.org/reverse?lat=$lat&lon=$lng&format=json";
      final res = await http.get(Uri.parse(url), headers: {'User-Agent': 'FlutterApp'});
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body);
      return data["display_name"];
    } catch (e) {
      return null;
    }
  }

  void _moveMarker(double lat, double lng) {
    setState(() {
      _currentLat = lat;
      _currentLng = lng;
    });
    _mapController.move(LatLng(lat, lng), 16);
    _loadAddress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF0052A3), Color(0xFF003B73)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white), onPressed: () => Navigator.pop(context)),
            title: const Text("Pilih Lokasi", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: GoogleAutocompleteTextField(
              controller: _searchController,
              hintText: "Cari lokasi, mis: Jl. Sudirman Jakarta",
              onLatLngSelected: (lat, lng) => _moveMarker(lat, lng),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: LatLng(_currentLat, _currentLng),
                    initialZoom: 16,
                    onTap: (tapPosition, point) => _moveMarker(point.latitude, point.longitude),
                    onLongPress: (tapPosition, point) => _moveMarker(point.latitude, point.longitude),
                  ),
                  children: [
                    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.app', tileProvider: CancellableNetworkTileProvider()),
                    MarkerLayer(markers: [Marker(point: LatLng(_currentLat, _currentLng), width: 50, height: 50, alignment: Alignment.topCenter, child: const Icon(Icons.location_on, color: Colors.red, size: 50))]),
                  ],
                ),
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8)]),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Lokasi Terpilih:', style: TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w500)),
                        const SizedBox(height: 4),
                        _isLoading ? const Text('Memuat alamat...', style: TextStyle(fontSize: 13)) : Text(_currentAddress, style: const TextStyle(fontSize: 13, color: Color(0xFF212121)), maxLines: 2, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003B73), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)), elevation: 0),
                onPressed: () => Navigator.pop(context, {'lat': _currentLat, 'lng': _currentLng, 'address': _currentAddress}),
                child: const Text("Pilih Lokasi Ini", style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}