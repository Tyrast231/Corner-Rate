import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/dummy_images.dart';
import '../../providers/auth_provider.dart';
import '../../providers/kuliner_provider.dart';
import '../../services/geocoding_service.dart';

class AddTempatScreen extends StatefulWidget {
  const AddTempatScreen({super.key});

  @override
  State<AddTempatScreen> createState() => _AddTempatScreenState();
}

class _AddTempatScreenState extends State<AddTempatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _jamCtrl = TextEditingController();

  String _selectedKategori = 'Mie & Bakso';
  String _fotoBase64 = '';
  Uint8List? _fotoBytes;

  // Default Koordinat Kota Sampit (YouNeed Area)
  LatLng _selectedLocation = const LatLng(-2.5312, 112.9496);
  final MapController _mapController = MapController();
  bool _isLoading = false;
  bool _isGeocoding = false;

  final List<String> _kategoriOptions = [
    'Mie & Bakso',
    'Nasi & Lauk',
    'Kafe & Kopi',
    'Camilan & Dessert',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    // Otomatis ambil nama jalan dari titik pin awal
    _updateAddressFromPin(_selectedLocation);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _deskripsiCtrl.dispose();
    _alamatCtrl.dispose();
    _jamCtrl.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _updateAddressFromPin(LatLng point) async {
    setState(() => _isGeocoding = true);
    final address = await GeocodingService.getAddressFromCoordinates(
      point.latitude,
      point.longitude,
    );
    if (mounted) {
      setState(() {
        _selectedLocation = point;
        _alamatCtrl.text = address;
        _isGeocoding = false;
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 75,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        setState(() {
          _fotoBytes = bytes;
          _fotoBase64 = base64Str;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  void _removeImage() {
    setState(() {
      _fotoBytes = null;
      _fotoBase64 = '';
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final auth = context.read<AuthProvider>();
    final kuliner = context.read<KulinerProvider>();

    // Jika pengguna tidak upload foto, gunakan foto dummy berkualitas sesuai kategori
    final finalFoto = _fotoBase64.isNotEmpty
        ? _fotoBase64
        : DummyImages.getDummyByKategori(_selectedKategori);

    await kuliner.tambahTempatMakan(
      nama: _namaCtrl.text.trim(),
      deskripsi: _deskripsiCtrl.text.trim(),
      alamat: _alamatCtrl.text.trim(),
      kategori: _selectedKategori,
      jamOperasional: _jamCtrl.text.trim(),
      latitude: _selectedLocation.latitude,
      longitude: _selectedLocation.longitude,
      pengusulUid: auth.currentUser?.uid ?? '',
      pengusulNama: auth.currentUser?.nama ?? 'Pengguna',
      fotoBase64: finalFoto,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.primaryOrange),
            SizedBox(width: 8),
            Text('Usulan Terkirim!'),
          ],
        ),
        content: Text(
          'Tempat makan "${_namaCtrl.text.trim()}" telah berhasil diajukan dan sedang menunggu verifikasi oleh Admin.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Tempat Makan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informasi Tempat Kuliner',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.charcoalText,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Letakkan pin di peta Sampit untuk mengisi alamat secara otomatis.',
                style: TextStyle(fontSize: 13, color: AppColors.mutedGreyText),
              ),
              const SizedBox(height: 20),

              // Peta Interaktif Titik Pin (Ditempatkan di atas agar alamat langsung terisi)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pilih Titik Lokasi di Peta Sampit *',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.charcoalText,
                    ),
                  ),
                  if (_isGeocoding)
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Mendeteksi jalan...',
                          style: TextStyle(fontSize: 11, color: AppColors.primaryOrange),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Ketuk titik lokasi pada peta. Alamat jalan akan otomatis terdeteksi.',
                style: TextStyle(fontSize: 12, color: AppColors.mutedGreyText),
              ),
              const SizedBox(height: 8),
              Container(
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.dividerGrey),
                ),
                clipBehavior: Clip.antiAlias,
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selectedLocation,
                    initialZoom: 14.5,
                    onTap: (tapPosition, point) {
                      _updateAddressFromPin(point);
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'id.cornerrate.corner_rate',
                      errorTileCallback: (tile, error, stackTrace) {},
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selectedLocation,
                          width: 44,
                          height: 44,
                          child: const Icon(
                            Icons.location_pin,
                            color: AppColors.errorRed,
                            size: 44,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Lat: ${_selectedLocation.latitude.toStringAsFixed(4)}, Lng: ${_selectedLocation.longitude.toStringAsFixed(4)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.mutedGreyText),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.my_location, size: 16),
                    label: const Text('Reset ke Sampit', style: TextStyle(fontSize: 12)),
                    onPressed: () {
                      const sampit = LatLng(-2.5312, 112.9496);
                      _mapController.move(sampit, 14.5);
                      _updateAddressFromPin(sampit);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Alamat Lengkap (Terisi Otomatis Dari Pin Peta)
              TextFormField(
                controller: _alamatCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Alamat Lokasi (Otomatis dari Pin Peta) *',
                  hintText: 'Ketuk peta untuk menentukan alamat...',
                  prefixIcon: const Icon(Icons.location_on, color: AppColors.primaryOrange),
                  helperText: 'Alamat diambil otomatis dari titik pin peta di atas.',
                  suffixIcon: _isGeocoding
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : null,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Silakan tentukan titik lokasi pada peta.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Nama Tempat Makan
              TextFormField(
                controller: _namaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Tempat Makan *',
                  hintText: 'Contoh: Bakso Arema Sampit',
                  prefixIcon: Icon(Icons.storefront_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Nama tempat makan wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Deskripsi Tempat Makan (Fitur 7)
              TextFormField(
                controller: _deskripsiCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Tempat Makan',
                  hintText: 'Jelaskan suasana tempat, menu andalan, atau keunikan kuliner ini...',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
              ),
              const SizedBox(height: 16),

              // Kategori Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedKategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori *',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _kategoriOptions.map((kat) {
                  return DropdownMenuItem(value: kat, child: Text(kat));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedKategori = val);
                },
              ),
              const SizedBox(height: 16),

              // Jam Operasional
              TextFormField(
                controller: _jamCtrl,
                decoration: const InputDecoration(
                  labelText: 'Jam Operasional',
                  hintText: 'Contoh: 10:00 - 22:00',
                  prefixIcon: Icon(Icons.access_time_outlined),
                ),
              ),
              const SizedBox(height: 24),

              // Foto Tempat Makan
              const Text(
                'Foto Tempat Makan',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.charcoalText,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pilih foto dari galeri atau biarkan kosong untuk menggunakan foto dummy otomatis.',
                style: TextStyle(fontSize: 12, color: AppColors.mutedGreyText),
              ),
              const SizedBox(height: 8),
              if (_fotoBytes != null) ...[
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _fotoBytes!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    IconButton(
                      icon: const CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.close, color: Colors.white, size: 18),
                      ),
                      onPressed: _removeImage,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ] else ...[
                InkWell(
                  onTap: _pickImage,
                  child: Container(
                    height: 110,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.softOrangeBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryOrange.withValues(alpha: 0.5),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_a_photo_outlined,
                          size: 32,
                          color: AppColors.primaryOrange,
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Pilih Foto dari Galeri (Opsional)',
                          style: TextStyle(
                            color: AppColors.primaryOrange,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 32),

              // Tombol Submit
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: AppColors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Usulkan Tempat Makan'),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
