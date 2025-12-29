import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PilihArmadaPage extends StatefulWidget {
  final int biayaPacking;
  final int jumlahBarang;

  const PilihArmadaPage({
    Key? key,
    this.biayaPacking = 0,
    this.jumlahBarang = 1,
  }) : super(key: key);

  @override
  State<PilihArmadaPage> createState() => _PilihArmadaPageState();
}

class _PilihArmadaPageState extends State<PilihArmadaPage> {
  String _selectedFilter = 'Tanggal';
  final TextEditingController _tanggalController = TextEditingController(text: '28/11/2025  02:00 PM');
  String? _selectedArmadaId;
  Map<String, int> _customPrices = {}; // Menyimpan harga custom per armada

  final List<ArmadaModel> _armadaListTanggal = [
    ArmadaModel(id: '1', nama: 'Indah Cargo', harga: 80000),
    ArmadaModel(id: '2', nama: 'JNE', harga: 58000),
    ArmadaModel(id: '3', nama: 'Pos Indonesia', harga: 60000),
    ArmadaModel(id: '4', nama: 'Si Cepat', harga: 75000),
  ];

  final List<ArmadaModel> _armadaListTermurah = [
    ArmadaModel(id: '1', nama: 'JNT', harga: 50000, tanggalTersedia: '28/11/2025', jamTersedia: '08:00 AM'),
    ArmadaModel(id: '2', nama: 'JNE', harga: 54000, tanggalTersedia: '29/11/2025', jamTersedia: '10:00 AM'),
    ArmadaModel(id: '3', nama: 'Indah Cargo', harga: 58000, tanggalTersedia: '28/11/2025', jamTersedia: '02:00 PM'),
    ArmadaModel(id: '4', nama: 'Si Cepat', harga: 60000, tanggalTersedia: '30/11/2025', jamTersedia: '09:00 AM'),
    ArmadaModel(id: '5', nama: 'Ninja Xpress', harga: 69000, tanggalTersedia: '01/12/2025', jamTersedia: '11:00 AM'),
    ArmadaModel(id: '6', nama: 'Tiki', harga: 75000, tanggalTersedia: '28/11/2025', jamTersedia: '03:00 PM'),
    ArmadaModel(id: '7', nama: 'Pos Indonesia', harga: 75000, tanggalTersedia: '29/11/2025', jamTersedia: '01:00 PM'),
  ];

  List<ArmadaModel> get _currentList => _selectedFilter == 'Tanggal' ? _armadaListTanggal : _armadaListTermurah;

  int _getDisplayPrice(ArmadaModel armada) {
    return _customPrices[armada.id] ?? armada.harga;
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
              "Pilih Armada",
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
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildFilterButton(
                    label: 'Tanggal',
                    isSelected: _selectedFilter == 'Tanggal',
                    onTap: () => setState(() {
                      _selectedFilter = 'Tanggal';
                      _selectedArmadaId = null;
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFilterButton(
                    label: 'Termurah',
                    isSelected: _selectedFilter == 'Termurah',
                    onTap: () => setState(() {
                      _selectedFilter = 'Termurah';
                      _selectedArmadaId = null;
                    }),
                  ),
                ),
              ],
            ),
          ),

          if (_selectedFilter == 'Tanggal')
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Pilih Tanggal Ketersediaan",
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF424242),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickDateTime,
                    child: AbsorbPointer(
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFBDBDBD)),
                          borderRadius: BorderRadius.circular(4),
                          color: Colors.white,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _tanggalController,
                                style: const TextStyle(fontSize: 13),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                            const Icon(Icons.calendar_month, size: 18, color: Color(0xFF757575)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 8),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _currentList.length,
              itemBuilder: (context, index) {
                final armada = _currentList[index];
                final isSelected = _selectedArmadaId == armada.id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildArmadaCard(
                    number: index + 1,
                    armada: armada,
                    isSelected: isSelected,
                    onTap: () => setState(() => _selectedArmadaId = armada.id),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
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
                onPressed: _selectedArmadaId != null ? _handleNext : null,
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
        ],
      ),
    );
  }

  Widget _buildFilterButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1976D2) : Colors.white,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isSelected ? const Color(0xFF1976D2) : const Color(0xFFBDBDBD),
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF757575),
          ),
        ),
      ),
    );
  }

  Widget _buildArmadaCard({
    required int number,
    required ArmadaModel armada,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final displayPrice = _getDisplayPrice(armada);
    final hasCustomPrice = _customPrices.containsKey(armada.id);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF1976D2) : const Color(0xFFE0E0E0),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text(
                '$number',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF424242),
                ),
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    armada.nama,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF212121),
                    ),
                  ),
                  if (_selectedFilter == 'Termurah' && armada.tanggalTersedia != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      '${armada.tanggalTersedia}  ${armada.jamTersedia}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF757575),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (hasCustomPrice) ...[
                          Text(
                            'Rp. ${_formatCurrency(armada.harga)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9E9E9E),
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          'Rp. ${_formatCurrency(displayPrice)}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: hasCustomPrice ? const Color(0xFF4CAF50) : const Color(0xFFEF5350),
                          ),
                        ),
                      ],
                    ),
                    if (_selectedFilter == 'Termurah') ...[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _showNegoDialog(armada),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Icon(
                            Icons.edit,
                            size: 16,
                            color: Color(0xFF1976D2),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (isSelected) ...[
                  const SizedBox(height: 4),
                  const Icon(
                    Icons.check_circle,
                    color: Color(0xFF1976D2),
                    size: 20,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showNegoDialog(ArmadaModel armada) {
    final currentPrice = _getDisplayPrice(armada);
    final minPrice = armada.harga - 2000;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NegoHargaPage(
          armada: armada,
          currentPrice: currentPrice,
          minPrice: minPrice,
          onPriceConfirmed: (newPrice) {
            setState(() {
              _customPrices[armada.id] = newPrice;
            });
          },
        ),
      ),
    );
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(2100),
      initialDate: now,
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null) return;

    setState(() {
      _tanggalController.text = "${date.day}/${date.month}/${date.year}  ${time.format(context)}";
    });
  }

  void _handleNext() {
    if (_selectedArmadaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pilih armada terlebih dahulu"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final selectedArmada = _currentList.firstWhere((a) => a.id == _selectedArmadaId);
    final finalPrice = _getDisplayPrice(selectedArmada);

    // Navigasi ke halaman asuransi dengan named route
    Navigator.pushNamed(
      context,
      '/asuransi',
      arguments: {
        'armadaNama': selectedArmada.nama,
        'armadaHarga': finalPrice,
      },
    );
  }
}

// ==================== MODEL ====================

class ArmadaModel {
  final String id;
  final String nama;
  final int harga;
  final String? tanggalTersedia;
  final String? jamTersedia;

  ArmadaModel({
    required this.id,
    required this.nama,
    required this.harga,
    this.tanggalTersedia,
    this.jamTersedia,
  });
}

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
  late TextEditingController _priceController;
  late int _tempPrice;

  @override
  void initState() {
    super.initState();
    _tempPrice = widget.currentPrice;
    _priceController = TextEditingController(
      text: _formatCurrency(_tempPrice),
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  String _formatCurrency(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
    );
  }

  int _parseCurrency(String text) {
    return int.tryParse(text.replaceAll('.', '')) ?? widget.currentPrice;
  }

  void _updatePrice(int newPrice) {
    setState(() {
      _tempPrice = newPrice;
      _priceController.text = _formatCurrency(newPrice);
    });
  }

  @override
  Widget build(BuildContext context) {
    final originalPrice = widget.armada.harga;
    final priceDiff = _tempPrice - originalPrice;
    final isBelow = _tempPrice < originalPrice;
    final isTooLow = _tempPrice < widget.minPrice;

    return Scaffold(
      backgroundColor: Colors.white,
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
              "Tawar Harga",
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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Armada Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.armada.nama,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF212121),
                          ),
                        ),
                        if (widget.armada.tanggalTersedia != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${widget.armada.tanggalTersedia}  ${widget.armada.jamTersedia}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF757575),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Original Price
                  const Text(
                    "Harga Asli",
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF757575),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rp. ${_formatCurrency(originalPrice)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF212121),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Input Harga
                  const Text(
                    "Tawar Harga Anda",
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF424242),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isTooLow ? Colors.red : const Color(0xFFBDBDBD),
                        width: isTooLow ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Text(
                          'Rp.',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF424242),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              TextInputFormatter.withFunction((oldValue, newValue) {
                                if (newValue.text.isEmpty) return newValue;
                                final number = int.tryParse(newValue.text.replaceAll('.', ''));
                                if (number == null) return oldValue;
                                return TextEditingValue(
                                  text: _formatCurrency(number),
                                  selection: TextSelection.collapsed(offset: _formatCurrency(number).length),
                                );
                              }),
                            ],
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF212121),
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: '0',
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 16),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _tempPrice = _parseCurrency(value);
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (isTooLow) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F), size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Harga minimal: Rp. ${_formatCurrency(widget.minPrice)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFD32F2F),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Price Difference Info
                  if (priceDiff != 0)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isBelow ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isBelow ? Icons.trending_down : Icons.trending_up,
                            color: isBelow ? const Color(0xFF4CAF50) : const Color(0xFFFF9800),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              isBelow
                                  ? 'Anda menghemat Rp. ${_formatCurrency(priceDiff.abs())}'
                                  : 'Anda menambah Rp. ${_formatCurrency(priceDiff)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: isBelow ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Bottom Button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isTooLow ? const Color(0xFFBDBDBD) : const Color(0xFF003B73),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  elevation: 0,
                ),
                onPressed: isTooLow ? null : () {
                  widget.onPriceConfirmed(_tempPrice);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Harga berhasil ditawar: Rp. ${_formatCurrency(_tempPrice)}'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
                child: const Text(
                  "Konfirmasi Harga",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}