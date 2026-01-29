import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// ==================== MODEL ====================
class ArmadaModel {
  final String id;
  final String nama;
  final int harga;
  final String? tanggalTersedia;
  final String? jamTersedia;

  const ArmadaModel({
    required this.id,
    required this.nama,
    required this.harga,
    this.tanggalTersedia,
    this.jamTersedia,
  });
}

/// ==================== PILIH ARMADA PAGE ====================
class PilihArmadaPage extends StatefulWidget {
  final int biayaPacking;
  final int jumlahBarang;
  final Map<String, dynamic>? orderPayload;

  const PilihArmadaPage({
    super.key,
    this.biayaPacking = 0,
    this.jumlahBarang = 1,
    this.orderPayload,
  });

  @override
  State<PilihArmadaPage> createState() => _PilihArmadaPageState();
}

class _PilihArmadaPageState extends State<PilihArmadaPage> {
  String _selectedFilter = 'Tanggal';
  String? _selectedArmadaId;

  final TextEditingController _tanggalController =
  TextEditingController(text: '28/11/2025  02:00 PM');

  final Map<String, int> _customPrices = {};

  final List<ArmadaModel> _armadaListTanggal = const [
    ArmadaModel(id: '1', nama: 'Indah Cargo', harga: 80000),
    ArmadaModel(id: '2', nama: 'JNE', harga: 58000),
    ArmadaModel(id: '3', nama: 'Pos Indonesia', harga: 60000),
    ArmadaModel(id: '4', nama: 'Si Cepat', harga: 75000),
  ];

  final List<ArmadaModel> _armadaListTermurah = const [
    ArmadaModel(
        id: '1',
        nama: 'JNT',
        harga: 50000,
        tanggalTersedia: '28/11/2025',
        jamTersedia: '08:00 AM'),
    ArmadaModel(
        id: '2',
        nama: 'JNE',
        harga: 54000,
        tanggalTersedia: '29/11/2025',
        jamTersedia: '10:00 AM'),
    ArmadaModel(
        id: '3',
        nama: 'Indah Cargo',
        harga: 58000,
        tanggalTersedia: '28/11/2025',
        jamTersedia: '02:00 PM'),
  ];

  List<ArmadaModel> get _currentList =>
      _selectedFilter == 'Tanggal' ? _armadaListTanggal : _armadaListTermurah;

  int _getDisplayPrice(ArmadaModel armada) =>
      _customPrices[armada.id] ?? armada.harga;

  /// ==================== UI ====================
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
              'Pilih Armada',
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
      body: Column(
        children: [
          _buildFilter(),
          if (_selectedFilter == 'Tanggal') _buildDatePicker(),
          Expanded(child: _buildList()),
          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: _filterButton('Tanggal'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _filterButton('Termurah'),
          ),
        ],
      ),
    );
  }

  Widget _filterButton(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => _changeFilter(label),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF263A79) : Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
              color: isSelected
                  ? const Color(0xFF263A79)
                  : const Color(0xFFBDBDBD)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: GestureDetector(
        onTap: _pickDateTime,
        child: AbsorbPointer(
          child: TextField(
            controller: _tanggalController,
            decoration: InputDecoration(
              labelText: 'Tanggal Ketersediaan',
              labelStyle: const TextStyle(color: Color(0xFF757575)),
              suffixIcon: const Icon(Icons.calendar_today, color: Color(0xFF263A79)),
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
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _currentList.length,
      itemBuilder: (_, i) {
        final armada = _currentList[i];
        final selected = _selectedArmadaId == armada.id;

        return GestureDetector(
          onTap: () => setState(() => _selectedArmadaId = armada.id),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  color:
                  selected ? const Color(0xFF263A79) : Colors.grey.shade300,
                  width: selected ? 2 : 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(armada.nama,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600)),
                      if (armada.tanggalTersedia != null)
                        Text(
                          '${armada.tanggalTersedia} ${armada.jamTersedia}',
                          style: const TextStyle(fontSize: 12),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Rp ${_formatCurrency(_getDisplayPrice(armada))}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFEF5350)),
                    ),
                    if (_selectedFilter == 'Termurah')
                      IconButton(
                        icon: const Icon(Icons.edit, size: 18, color: Color(0xFF263A79)),
                        onPressed: () => _showNegoDialog(armada),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomButton() {
    return Container(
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
            onPressed: _selectedArmadaId == null ? null : _handleNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF424242),
              disabledBackgroundColor: const Color(0xFFBDBDBD),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Selanjutnya',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ==================== LOGIC ====================
  Future<void> _changeFilter(String filter) async {
    if (_selectedArmadaId != null) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Ganti Filter?'),
          content: const Text('Pilihan armada akan direset'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal', style: TextStyle(color: Color(0xFF757575)))),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Lanjut', style: TextStyle(color: Color(0xFF263A79)))),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() {
      _selectedFilter = filter;
      _selectedArmadaId = null;
    });
  }

  void _showNegoDialog(ArmadaModel armada) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NegoHargaPage(
          armada: armada,
          currentPrice: _getDisplayPrice(armada),
          minPrice: armada.harga - 2000,
          onPriceConfirmed: (price) {
            setState(() => _customPrices[armada.id] = price);
          },
        ),
      ),
    );
  }

  void _handleNext() {
    final armada =
    _currentList.firstWhere((e) => e.id == _selectedArmadaId);
    Navigator.pushNamed(
      context,
      '/asuransi',
      arguments: {
        'armadaNama': armada.nama,
        'armadaHarga': _getDisplayPrice(armada),
        'biayaPacking': widget.biayaPacking,
        'jumlahBarang': widget.jumlahBarang,
        'orderPayload': widget.orderPayload,
      },
    );
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      initialDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF263A79),
              onPrimary: Colors.white,
              onSurface: Color(0xFF212121),
            ),
          ),
          child: child!,
        );
      },
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF263A79),
              onPrimary: Colors.white,
              onSurface: Color(0xFF212121),
            ),
          ),
          child: child!,
        );
      },
    );
    if (time == null) return;

    setState(() {
      _tanggalController.text =
      '${date.day}/${date.month}/${date.year} ${time.format(context)}';
    });
  }

  String _formatCurrency(int value) =>
      value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}

/// ==================== NEGO HARGA PAGE ====================
class NegoHargaPage extends StatefulWidget {
  final ArmadaModel armada;
  final int currentPrice;
  final int minPrice;
  final Function(int) onPriceConfirmed;

  const NegoHargaPage({
    super.key,
    required this.armada,
    required this.currentPrice,
    required this.minPrice,
    required this.onPriceConfirmed,
  });

  @override
  State<NegoHargaPage> createState() => _NegoHargaPageState();
}

class _NegoHargaPageState extends State<NegoHargaPage> {
  late int _price;
  late TextEditingController _priceController;

  @override
  void initState() {
    super.initState();
    _price = widget.currentPrice;
    _priceController = TextEditingController(text: _price.toString());
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTooLow = _price < widget.minPrice;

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
              'Tawar Harga',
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
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.armada.nama,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Harga Awal: Rp ${_formatCurrency(widget.currentPrice)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF757575),
                    ),
                  ),
                  Text(
                    'Harga Minimum: Rp ${_formatCurrency(widget.minPrice)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF757575),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Masukkan Harga Tawaran',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 14, color: Color(0xFF212121)),
              decoration: InputDecoration(
                labelText: 'Harga',
                labelStyle: const TextStyle(color: Color(0xFF757575)),
                prefixText: 'Rp ',
                prefixStyle: const TextStyle(color: Color(0xFF212121)),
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
                errorBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFEF5350)),
                  borderRadius: BorderRadius.circular(4),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFEF5350), width: 2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              onChanged: (v) => setState(() => _price = int.tryParse(v) ?? _price),
            ),
            if (isTooLow)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Harga terlalu rendah! Minimum: Rp ${_formatCurrency(widget.minPrice)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFEF5350),
                  ),
                ),
              ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: isTooLow
                    ? null
                    : () {
                  widget.onPriceConfirmed(_price);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF424242),
                  disabledBackgroundColor: const Color(0xFFBDBDBD),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Konfirmasi',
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

  String _formatCurrency(int value) =>
      value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
}