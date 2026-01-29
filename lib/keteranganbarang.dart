import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'piliharmada.dart';

/// =======================================================
/// KETERANGAN BARANG PAGE (FULL) + MAPPING LOKASI PER BARANG
/// + FINAL PAYLOAD (order_type, pickups, drops, items)
/// =======================================================

enum OrderType {
  OnePickupOneDrop,      // 1P1D
  MultiPickupOneDrop,    // MP1D
  OnePickupMultiDrop,    // 1PMD
  MultiPickupMultiDrop,  // MPMD
}

class KeteranganBarangPage extends StatefulWidget {
  final List<String> pickupLocations;
  final List<String> dropLocations;
  final OrderType orderType;

  const KeteranganBarangPage({
    super.key,
    required this.pickupLocations,
    required this.dropLocations,
    required this.orderType,
  });

  @override
  State<KeteranganBarangPage> createState() => _KeteranganBarangPageState();
}

class _KeteranganBarangPageState extends State<KeteranganBarangPage> {
  final List<BarangModel> _barangList = [];

  @override
  void initState() {
    super.initState();
    _barangList.add(BarangModel());
  }

  @override
  void dispose() {
    for (final b in _barangList) {
      b.dispose();
    }
    super.dispose();
  }

  // ======== LOGIC: kebutuhan mapping lokasi per item ========
  bool get _needPickupPerItem =>
      widget.orderType == OrderType.MultiPickupOneDrop ||
          widget.orderType == OrderType.MultiPickupMultiDrop;

  bool get _needDropPerItem =>
      widget.orderType == OrderType.OnePickupMultiDrop ||
          widget.orderType == OrderType.MultiPickupMultiDrop;

  String? get _singlePickup =>
      widget.pickupLocations.length == 1 ? widget.pickupLocations.first : null;

  String? get _singleDrop =>
      widget.dropLocations.length == 1 ? widget.dropLocations.first : null;

  bool get _shouldForceSinglePickup =>
      widget.orderType == OrderType.OnePickupOneDrop ||
          widget.orderType == OrderType.OnePickupMultiDrop;

  bool get _shouldForceSingleDrop =>
      widget.orderType == OrderType.OnePickupOneDrop ||
          widget.orderType == OrderType.MultiPickupOneDrop;

  // Method untuk menghitung total biaya packing
  int _calculateTotalPackingCost() {
    int total = 0;
    for (var barang in _barangList) {
      if (barang.packingKardus) total += 15000;
      if (barang.packingBubbleWrap) total += 25000;
      if (barang.packingKayuPallet) total += 100000;
      if (barang.packingPlastikWrapping) total += 20000;
      if (barang.packingSterofoam) total += 35000;
    }
    return total;
  }

  void _addBarang() {
    setState(() {
      final newItem = BarangModel();

      // UX: auto-isi mapping sama barang terakhir (biar enak)
      if (_barangList.isNotEmpty) {
        newItem.pickupLocation = _barangList.last.pickupLocation;
        newItem.dropLocation = _barangList.last.dropLocation;
      }

      // kalau flow mengharuskan single pickup/drop, set default otomatis
      if (_shouldForceSinglePickup && widget.pickupLocations.isNotEmpty) {
        newItem.pickupLocation = widget.pickupLocations.first;
      }
      if (_shouldForceSingleDrop && widget.dropLocations.isNotEmpty) {
        newItem.dropLocation = widget.dropLocations.first;
      }

      _barangList.add(newItem);
    });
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
              "Keterangan Barang",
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < _barangList.length; i++) ...[
              _buildBarangCard(i, _barangList[i]),
              const SizedBox(height: 16),
            ],

            // Tambah Barang
            GestureDetector(
              onTap: _addBarang,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF263A79),
                    width: 1.5,
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_circle_outline, color: Color(0xFF263A79), size: 20),
                    SizedBox(width: 8),
                    Text(
                      "Tambah Barang",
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

            const SizedBox(height: 24),

            // Next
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
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildBarangCard(int index, BarangModel model) {
    // Tentukan value pickup/drop yang "dipakai"
    final String? effectivePickup = model.pickupLocation ??
        ((_shouldForceSinglePickup && widget.pickupLocations.isNotEmpty)
            ? widget.pickupLocations.first
            : _singlePickup);

    final String? effectiveDrop = model.dropLocation ??
        ((_shouldForceSingleDrop && widget.dropLocations.isNotEmpty)
            ? widget.dropLocations.first
            : _singleDrop);

    // Enable/disable dropdown berdasarkan tipe + jumlah lokasi
    final bool pickupEnabled = _needPickupPerItem && widget.pickupLocations.length > 1;
    final bool dropEnabled = _needDropPerItem && widget.dropLocations.length > 1;

    // Sinkronkan ke model biar konsisten
    model.pickupLocation = effectivePickup;
    model.dropLocation = effectiveDrop;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(Icons.inventory_2, size: 16, color: Color(0xFF263A79)),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Barang ${index + 1}",
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF212121),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (_barangList.length > 1)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _barangList[index].dispose();
                      _barangList.removeAt(index);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      "Hapus",
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFEF5350),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // ===== RUTE BARANG (MAPPING) =====
          const Text(
            "Rute Barang",
            style: TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: _buildDropdownField(
                  label: "Asal (Pickup)",
                  value: effectivePickup,
                  enabled: pickupEnabled,
                  items: widget.pickupLocations,
                  hint: widget.pickupLocations.isEmpty ? "Belum ada lokasi asal" : "Pilih lokasi asal",
                  onChanged: (v) => setState(() => model.pickupLocation = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdownField(
                  label: "Tujuan (Drop)",
                  value: effectiveDrop,
                  enabled: dropEnabled,
                  items: widget.dropLocations,
                  hint: widget.dropLocations.isEmpty ? "Belum ada lokasi tujuan" : "Pilih lokasi tujuan",
                  onChanged: (v) => setState(() => model.dropLocation = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Jumlah Barang
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: "Jumlah Barang",
                  controller: model.jumlahController,
                  keyboardType: TextInputType.number,
                  hintText: "Cth: 5",
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Container()),
              const SizedBox(width: 12),
              Expanded(child: Container()),
            ],
          ),
          const SizedBox(height: 12),

          // Dimensi
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: "Panjang (cm)",
                  controller: model.panjangController,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  label: "Lebar (cm)",
                  controller: model.lebarController,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  label: "Tinggi (cm)",
                  controller: model.tinggiController,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Berat & Volume
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  label: "Berat (kg)",
                  controller: model.beratController,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  label: "Volume (m³)",
                  controller: model.volumeController,
                  keyboardType: TextInputType.number,
                  readOnly: true,
                  suffixText: model.volumeController.text.isEmpty ? "Auto" : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Kondisi Barang
          const Text(
            "Kondisi Barang",
            style: TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildRadioOption(
                  label: "Pecah Belah",
                  value: "Pecah Belah",
                  groupValue: model.kondisiBarang,
                  onChanged: (v) => setState(() => model.kondisiBarang = v),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildRadioOption(
                  label: "Mudah Terbakar",
                  value: "Mudah Terbakar",
                  groupValue: model.kondisiBarang,
                  onChanged: (v) => setState(() => model.kondisiBarang = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Penempatan di Bak
          const Text(
            "Penempatan di Bak",
            style: TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFBDBDBD)),
              borderRadius: BorderRadius.circular(4),
              color: Colors.white,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: model.penempatanBak,
                hint: const Text(
                  "Pilih penempatan",
                  style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                ),
                style: const TextStyle(fontSize: 13, color: Color(0xFF212121)),
                items: const [
                  DropdownMenuItem(value: "Tidak Tahu", child: Text("Tidak Tahu")),
                  DropdownMenuItem(value: "Terbuka", child: Text("Terbuka")),
                  DropdownMenuItem(value: "Tertutup", child: Text("Tertutup")),
                ],
                onChanged: (v) => setState(() => model.penempatanBak = v),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Foto Barang
          const Text(
            "Foto Barang",
            style: TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => _pickImage(model),
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFBDBDBD), style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFFFAFAFA),
              ),
              child: model.fotoBarang == null
                  ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate_outlined, size: 40, color: Color(0xFF9E9E9E)),
                  SizedBox(height: 8),
                  Text("Tap untuk upload foto", style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                ],
              )
                  : ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Stack(
                  children: [
                    Image.file(model.fotoBarang!, width: double.infinity, height: 120, fit: BoxFit.cover),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => setState(() => model.fotoBarang = null),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.close, color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Catatan Tambahan
          const Text(
            "Catatan Tambahan",
            style: TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: model.catatanController,
            maxLines: 3,
            style: const TextStyle(fontSize: 13, color: Color(0xFF212121)),
            decoration: InputDecoration(
              hintText: "Tambahkan catatan khusus untuk barang ini...",
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              border: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFBDBDBD)), borderRadius: BorderRadius.circular(4)),
              enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFBDBDBD)), borderRadius: BorderRadius.circular(4)),
              focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFF263A79)), borderRadius: BorderRadius.circular(4)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
          const SizedBox(height: 16),

          // Button Opsi Tambahan
          GestureDetector(
            onTap: () => setState(() => model.showOpsiTambahan = !model.showOpsiTambahan),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: model.showOpsiTambahan ? const Color(0xFF263A79) : const Color(0xFFBDBDBD),
                  width: 1,
                ),
                borderRadius: BorderRadius.circular(4),
                color: model.showOpsiTambahan ? const Color(0xFFE3F2FD) : Colors.white,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.add_box_outlined,
                        size: 18,
                        color: model.showOpsiTambahan ? const Color(0xFF263A79) : const Color(0xFF757575),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Opsi Tambahan",
                        style: TextStyle(
                          fontSize: 13,
                          color: model.showOpsiTambahan ? const Color(0xFF263A79) : const Color(0xFF424242),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    model.showOpsiTambahan ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    size: 20,
                    color: model.showOpsiTambahan ? const Color(0xFF263A79) : const Color(0xFF757575),
                  ),
                ],
              ),
            ),
          ),

          // Opsi Packing (Conditional)
          if (model.showOpsiTambahan) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F9FF),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFBBDEFB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.inventory_outlined, size: 16, color: Color(0xFF263A79)),
                      SizedBox(width: 6),
                      Text("Pilih Jenis Packing", style: TextStyle(fontSize: 12, color: Color(0xFF263A79), fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildPackingOption(
                    label: "Kardus + Lakban",
                    description: "Barang ringan",
                    value: model.packingKardus,
                    onChanged: (v) => setState(() => model.packingKardus = v ?? false),
                  ),
                  const SizedBox(height: 8),
                  _buildPackingOption(
                    label: "Bubble Wrap",
                    description: "Barang pecah belah",
                    value: model.packingBubbleWrap,
                    onChanged: (v) => setState(() => model.packingBubbleWrap = v ?? false),
                  ),
                  const SizedBox(height: 8),
                  _buildPackingOption(
                    label: "Kayu Pallet",
                    description: "Barang berat/besar",
                    value: model.packingKayuPallet,
                    onChanged: (v) => setState(() => model.packingKayuPallet = v ?? false),
                  ),
                  const SizedBox(height: 8),
                  _buildPackingOption(
                    label: "Plastik Wrapping",
                    description: "Waterproof",
                    value: model.packingPlastikWrapping,
                    onChanged: (v) => setState(() => model.packingPlastikWrapping = v ?? false),
                  ),
                  const SizedBox(height: 8),
                  _buildPackingOption(
                    label: "Sterofoam",
                    description: "Barang elektronik",
                    value: model.packingSterofoam,
                    onChanged: (v) => setState(() => model.packingSterofoam = v ?? false),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF9E6),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline, size: 14, color: Color(0xFFF57C00)),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "Biaya packing akan ditambahkan ke total biaya",
                            style: TextStyle(fontSize: 11, color: Color(0xFFE65100)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===================== HELPERS UI =====================

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required bool enabled,
    required List<String> items,
    required String hint,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: enabled ? const Color(0xFFBDBDBD) : const Color(0xFFE0E0E0)),
            borderRadius: BorderRadius.circular(4),
            color: enabled ? Colors.white : const Color(0xFFF5F5F5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: (items.contains(value)) ? value : null,
              hint: Text(hint, style: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E))),
              style: const TextStyle(fontSize: 13, color: Color(0xFF212121)),
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: enabled ? onChanged : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    TextInputType? keyboardType,
    bool readOnly = false,
    String? suffixText,
    String? hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        SizedBox(
          height: 40,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            style: const TextStyle(fontSize: 13, color: Color(0xFF212121)),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              suffixText: suffixText,
              suffixStyle: const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
              border: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFBDBDBD)), borderRadius: BorderRadius.circular(4)),
              enabledBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFFBDBDBD)), borderRadius: BorderRadius.circular(4)),
              focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFF263A79)), borderRadius: BorderRadius.circular(4)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              isDense: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRadioOption({
    required String label,
    required String value,
    required String? groupValue,
    required Function(String?) onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Radio<String>(
            value: value,
            groupValue: groupValue,
            onChanged: onChanged,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: Color(0xFF424242)))),
      ],
    );
  }

  Widget _buildPackingOption({
    required String label,
    required String description,
    required bool value,
    required Function(bool?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: value ? const Color(0xFFE8F5E9) : Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: value ? const Color(0xFF4CAF50) : const Color(0xFFE0E0E0),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              activeColor: const Color(0xFF4CAF50),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: value ? const Color(0xFF2E7D32) : const Color(0xFF212121),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(description, style: const TextStyle(fontSize: 11, color: Color(0xFF757575))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(BarangModel model) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() {
        model.fotoBarang = File(image.path);
      });
    }
  }

  // ===================== IMPORTANT: NEXT + FINAL PAYLOAD =====================

  void _handleNext() {
    // ===== VALIDASI LOKASI LIST =====
    if (widget.pickupLocations.isEmpty) {
      _showError("Lokasi asal belum diisi. Kembali ke halaman lokasi.");
      return;
    }
    if (widget.dropLocations.isEmpty) {
      _showError("Lokasi tujuan belum diisi. Kembali ke halaman lokasi.");
      return;
    }

    // ===== VALIDASI MAPPING PER BARANG =====
    for (int i = 0; i < _barangList.length; i++) {
      final b = _barangList[i];

      final pickup = b.pickupLocation ??
          ((_shouldForceSinglePickup && widget.pickupLocations.isNotEmpty)
              ? widget.pickupLocations.first
              : _singlePickup);

      final drop = b.dropLocation ??
          ((_shouldForceSingleDrop && widget.dropLocations.isNotEmpty)
              ? widget.dropLocations.first
              : _singleDrop);

      if (_needPickupPerItem && pickup == null) {
        _showError("Pilih lokasi asal untuk Barang ${i + 1}");
        return;
      }
      if (_needDropPerItem && drop == null) {
        _showError("Pilih lokasi tujuan untuk Barang ${i + 1}");
        return;
      }

      b.pickupLocation = pickup;
      b.dropLocation = drop;
    }

    // ===== VALIDASI FORM BARANG =====
    for (int i = 0; i < _barangList.length; i++) {
      final barang = _barangList[i];

      if (barang.jumlahController.text.isEmpty) {
        _showError("Isi jumlah Barang ${i + 1}");
        return;
      }

      if (barang.panjangController.text.isEmpty ||
          barang.lebarController.text.isEmpty ||
          barang.tinggiController.text.isEmpty) {
        _showError("Lengkapi dimensi Barang ${i + 1}");
        return;
      }

      if (barang.beratController.text.isEmpty) {
        _showError("Isi berat Barang ${i + 1}");
        return;
      }
    }

    // ===== HITUNG PACKING =====
    final int totalBiayaPacking = _calculateTotalPackingCost();

    // ===== FINAL PAYLOAD (INI YANG KAMU TANYA) =====
    final List<Map<String, dynamic>> itemsJson =
    _barangList.map((b) => b.toJson()).toList();

    final payload = <String, dynamic>{
      "order_type": widget.orderType.name, // ex: "MultiPickupMultiDrop"
      "pickups": widget.pickupLocations,
      "drops": widget.dropLocations,
      "items": itemsJson,

      // optional, tapi berguna buat struk/payment nanti:
      "packing_fee": totalBiayaPacking,
      "items_count": _barangList.length,
    };

    // ===== NAVIGATE =====
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PilihArmadaPage(
          biayaPacking: totalBiayaPacking,
          jumlahBarang: _barangList.length,

          // OPTIONAL: kirim payload biar dipakai lanjut (payment/review)
          orderPayload: payload,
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

/// ==================== MODEL ====================

class BarangModel {
  final TextEditingController jumlahController = TextEditingController();
  final TextEditingController panjangController = TextEditingController();
  final TextEditingController lebarController = TextEditingController();
  final TextEditingController tinggiController = TextEditingController();
  final TextEditingController beratController = TextEditingController();
  final TextEditingController volumeController = TextEditingController();
  final TextEditingController catatanController = TextEditingController();

  // Mapping lokasi per barang
  String? pickupLocation;
  String? dropLocation;

  String? kondisiBarang;
  String? penempatanBak;
  File? fotoBarang;

  // Opsi Tambahan - Packing
  bool showOpsiTambahan = false;
  bool packingKardus = false;
  bool packingBubbleWrap = false;
  bool packingKayuPallet = false;
  bool packingPlastikWrapping = false;
  bool packingSterofoam = false;

  BarangModel() {
    panjangController.addListener(_calculateVolume);
    lebarController.addListener(_calculateVolume);
    tinggiController.addListener(_calculateVolume);
  }

  void _calculateVolume() {
    final p = double.tryParse(panjangController.text);
    final l = double.tryParse(lebarController.text);
    final t = double.tryParse(tinggiController.text);

    if (p != null && l != null && t != null) {
      final volume = (p * l * t) / 1000000; // cm3 -> m3
      volumeController.text = volume.toStringAsFixed(2);
    } else {
      volumeController.text = '';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      "qty": int.tryParse(jumlahController.text) ?? 0,
      "length_cm": double.tryParse(panjangController.text) ?? 0,
      "width_cm": double.tryParse(lebarController.text) ?? 0,
      "height_cm": double.tryParse(tinggiController.text) ?? 0,
      "weight_kg": double.tryParse(beratController.text) ?? 0,
      "volume_m3": double.tryParse(volumeController.text) ?? 0,

      "pickup": pickupLocation,
      "drop": dropLocation,

      "condition": kondisiBarang,
      "placement": penempatanBak,
      "note": catatanController.text,

      "packing": {
        "kardus": packingKardus,
        "bubble_wrap": packingBubbleWrap,
        "kayu_pallet": packingKayuPallet,
        "plastik_wrapping": packingPlastikWrapping,
        "sterofoam": packingSterofoam,
      },


      "has_photo": fotoBarang != null,
    };
  }

  void dispose() {
    jumlahController.dispose();
    panjangController.dispose();
    lebarController.dispose();
    tinggiController.dispose();
    beratController.dispose();
    volumeController.dispose();
    catatanController.dispose();
  }
}