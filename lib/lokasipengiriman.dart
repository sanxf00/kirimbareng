import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map_cancellable_tile_provider/flutter_map_cancellable_tile_provider.dart';

import 'keteranganbarang.dart';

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
    final url =
        "https://nominatim.openstreetmap.org/search?q=$input&format=json&addressdetails=1&limit=5&countrycodes=id";
    final res =
    await http.get(Uri.parse(url), headers: {'User-Agent': 'FlutterApp'});
    if (res.statusCode != 200) return [];
    final data = jsonDecode(res.body) as List;
    return data
        .map((p) => PlaceSuggestion(
      description: p["display_name"],
      placeId: p["place_id"].toString(),
    ))
        .toList();
  } catch (e) {
    return [];
  }
}

Future<LatLngResult?> fetchLatLngFromSearch(String query) async {
  try {
    final url =
        "https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=1";
    final res =
    await http.get(Uri.parse(url), headers: {'User-Agent': 'FlutterApp'});
    if (res.statusCode != 200) return null;
    final data = jsonDecode(res.body) as List;
    if (data.isEmpty) return null;
    final loc = data[0];
    return LatLngResult(
      lat: double.parse(loc["lat"]),
      lng: double.parse(loc["lon"]),
    );
  } catch (e) {
    return null;
  }
}

OrderType parseOrderType(String raw) {
  final t = raw.toLowerCase().trim();
  final isMultiPickup = t.contains("multi pickup");
  final isMultiDrop = t.contains("multi drop");

  if (isMultiPickup && isMultiDrop) return OrderType.MultiPickupMultiDrop;
  if (isMultiPickup && !isMultiDrop) return OrderType.MultiPickupOneDrop;
  if (!isMultiPickup && isMultiDrop) return OrderType.OnePickupMultiDrop;
  return OrderType.OnePickupOneDrop;
}

class LocationData {
  String address;
  double? lat;
  double? lng;
  LocationData({this.address = '', this.lat, this.lng});
}

/// ================== MAIN PAGE ==================

class LokasiPengirimanPage extends StatefulWidget {
  final String orderType;
  const LokasiPengirimanPage({super.key, required this.orderType});

  @override
  State<LokasiPengirimanPage> createState() => _LokasiPengirimanPageState();
}

class _LokasiPengirimanPageState extends State<LokasiPengirimanPage> {
  final List<LocationData> _pickupLocations = [];
  final List<LocationData> _dropLocations = [];

  bool _allowMultiPickup = false;
  bool _allowMultiDrop = false;

  String _selectedVehicle = 'Reefer';

  // Untuk map center
  double _mapLat = -6.2088;
  double _mapLng = 106.8456;
  final MapController _mapController = MapController();

  // List kendaraan
  final List<Map<String, String>> _vehicles = [
    {'name': 'Reefer', 'icon': '🚚'},
    {'name': 'Mobil', 'icon': '🚗'},
    {'name': 'Mobil XL', 'icon': '🚙'},
    {'name': 'Van', 'icon': '🚐'},
    {'name': 'Pickup', 'icon': '🛻'},
    {'name': 'Box Kecil', 'icon': '🚚'},
    {'name': 'Engkel CDD', 'icon': '🚚'},
    {'name': 'CDD Long', 'icon': '🚛'},
    {'name': 'Fuso', 'icon': '🚛'},
    {'name': 'Truk', 'icon': '🚛'},
  ];

  @override
  void initState() {
    super.initState();
    final type = widget.orderType.toLowerCase();
    _allowMultiPickup = type.contains("multi pickup");
    _allowMultiDrop = type.contains("multi drop");

    // Initialize dengan 1 lokasi pickup dan 1 lokasi drop
    _pickupLocations.add(LocationData());
    _dropLocations.add(LocationData());
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF263A79), Color(0xFF1A2A5E)],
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
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          // MAP BACKGROUND
          SizedBox(
            height: h * 0.35,
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LatLng(_mapLat, _mapLng),
                initialZoom: 13,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.app',
                  tileProvider: CancellableNetworkTileProvider(),
                ),
                // Markers untuk pickup locations
                MarkerLayer(
                  markers: [
                    for (var loc in _pickupLocations)
                      if (loc.lat != null && loc.lng != null)
                        Marker(
                          point: LatLng(loc.lat!, loc.lng!),
                          width: 40,
                          height: 40,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFF263A79),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text(
                                'DR',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    for (var loc in _dropLocations)
                      if (loc.lat != null && loc.lng != null)
                        Marker(
                          point: LatLng(loc.lat!, loc.lng!),
                          width: 40,
                          height: 40,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFFFFC107),
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Text(
                                'KE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                  ],
                ),
              ],
            ),
          ),

          // VEHICLE SELECTOR (OVERLAY ON MAP)
          Positioned(
            top: 16,
            left: 0,
            right: 0,
            child: Container(
              height: 90,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _vehicles.length,
                itemBuilder: (context, index) {
                  final vehicle = _vehicles[index];
                  return _buildVehicleCard(
                    vehicle['name']!,
                    vehicle['icon']!,
                  );
                },
              ),
            ),
          ),

          // BOTTOM SHEET WITH LOCATIONS
          DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.45,
            maxChildSize: 0.88,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // DRAG HANDLE
                    Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    Expanded(
                      child: ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.all(20),
                        children: [
                          // PICKUP LOCATIONS
                          for (int i = 0; i < _pickupLocations.length; i++)
                            _buildLocationInput(
                              index: i,
                              location: _pickupLocations[i],
                              isPickup: true,
                              label: _pickupLocations.length > 1
                                  ? 'Lokasi Pickup ${i + 1}'
                                  : 'Dari',
                              icon: Icons.circle,
                              iconColor: const Color(0xFF263A79),
                            ),

                          // ADD PICKUP BUTTON
                          if (_allowMultiPickup)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _pickupLocations.add(LocationData());
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  children: const [
                                    Icon(Icons.add_circle_outline,
                                        color: Color(0xFF263A79), size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Tambah Lokasi Pickup',
                                      style: TextStyle(
                                        color: Color(0xFF263A79),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          const SizedBox(height: 8),

                          // DROP LOCATIONS
                          for (int i = 0; i < _dropLocations.length; i++)
                            _buildLocationInput(
                              index: i,
                              location: _dropLocations[i],
                              isPickup: false,
                              label: _dropLocations.length > 1
                                  ? 'Lokasi Tujuan ${i + 1}'
                                  : 'Ke',
                              icon: Icons.circle,
                              iconColor: const Color(0xFFFFC107),
                            ),

                          // ADD DROP BUTTON
                          if (_allowMultiDrop)
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _dropLocations.add(LocationData());
                                });
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Row(
                                  children: const [
                                    Icon(Icons.add_circle_outline,
                                        color: Color(0xFF263A79), size: 20),
                                    SizedBox(width: 8),
                                    Text(
                                      'Tambah Tujuan',
                                      style: TextStyle(
                                        color: Color(0xFF263A79),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // BOTTOM BUTTON
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF424242),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _handleNext,
                    child: const Text(
                      "Selanjutnya",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(String name, String emoji) {
    final isSelected = _selectedVehicle == name;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedVehicle = name;
        });
      },
      child: Container(
        width: 85,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF263A79) : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(height: 6),
            Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFF263A79) : Colors.black87,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationInput({
    required int index,
    required LocationData location,
    required bool isPickup,
    required String label,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ICON
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),

          const SizedBox(width: 12),

          // INPUT FIELD
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GoogleAutocompleteTextField(
                  initialValue: location.address,
                  hintText: label,
                  onAddressSelected: (address, lat, lng) {
                    setState(() {
                      location.address = address;
                      location.lat = lat;
                      location.lng = lng;

                      // Update map center
                      if (lat != null && lng != null) {
                        _mapLat = lat;
                        _mapLng = lng;
                        _mapController.move(LatLng(lat, lng), 14);
                      }
                    });
                  },
                ),
              ],
            ),
          ),

          // DELETE BUTTON (for multiple locations)
          if ((isPickup && _pickupLocations.length > 1) ||
              (!isPickup && _dropLocations.length > 1))
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              color: Colors.red,
              onPressed: () {
                setState(() {
                  if (isPickup) {
                    _pickupLocations.removeAt(index);
                  } else {
                    _dropLocations.removeAt(index);
                  }
                });
              },
            ),
        ],
      ),
    );
  }

  void _handleNext() {
    // Validasi
    for (var loc in _pickupLocations) {
      if (loc.address.isEmpty) {
        _showError("Isi semua lokasi pickup");
        return;
      }
    }

    for (var loc in _dropLocations) {
      if (loc.address.isEmpty) {
        _showError("Isi semua lokasi tujuan");
        return;
      }
    }

    final pickupList = _pickupLocations.map((e) => e.address).toList();
    final dropList = _dropLocations.map((e) => e.address).toList();
    final parsedType = parseOrderType(widget.orderType);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KeteranganBarangPage(
          pickupLocations: pickupList,
          dropLocations: dropList,
          orderType: parsedType,
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }
}

/// ================== AUTOCOMPLETE WIDGET ==================

class GoogleAutocompleteTextField extends StatefulWidget {
  final String initialValue;
  final String hintText;
  final void Function(String address, double? lat, double? lng)? onAddressSelected;

  const GoogleAutocompleteTextField({
    super.key,
    this.initialValue = '',
    this.hintText = "",
    this.onAddressSelected,
  });

  @override
  State<GoogleAutocompleteTextField> createState() =>
      _GoogleAutocompleteTextFieldState();
}

class _GoogleAutocompleteTextFieldState
    extends State<GoogleAutocompleteTextField> {
  late TextEditingController _controller;
  bool _focused = false;
  List<PlaceSuggestion> _suggestions = [];
  Timer? _debounce;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (text.isEmpty) {
        setState(() => _suggestions = []);
        _removeOverlay();
        return;
      }
      final results = await fetchSuggestions(text);
      if (mounted) {
        setState(() => _suggestions = results);
        if (results.isNotEmpty) {
          _showOverlay();
        } else {
          _removeOverlay();
        }
      }
    });
  }

  void _showOverlay() {
    _removeOverlay();

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: MediaQuery.of(context).size.width - 96,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 56),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: _suggestions.length,
                itemBuilder: (_, i) {
                  final s = _suggestions[i];
                  return ListTile(
                    dense: true,
                    leading: const Icon(Icons.location_on, size: 18, color: Color(0xFF263A79)),
                    title: Text(
                      s.description,
                      style: const TextStyle(fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () async {
                      _controller.text = s.description;
                      _suggestions = [];
                      _removeOverlay();
                      FocusScope.of(context).unfocus();

                      final loc = await fetchLatLngFromSearch(s.description);
                      if (widget.onAddressSelected != null) {
                        widget.onAddressSelected!(
                          s.description,
                          loc?.lat,
                          loc?.lng,
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: _controller,
        style: const TextStyle(fontSize: 13, color: Color(0xFF212121)),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
          prefixIcon: const Icon(Icons.search, size: 20, color: Color(0xFF757575)),
          border: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
            borderRadius: BorderRadius.circular(4),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
            borderRadius: BorderRadius.circular(4),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFF263A79), width: 2),
            borderRadius: BorderRadius.circular(4),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          isDense: true,
        ),
        onChanged: (txt) {
          _onSearchChanged(txt);
        },
        onTap: () {
          setState(() => _focused = true);
        },
      ),
    );
  }
}