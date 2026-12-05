import 'package:material_ui/material_ui.dart';

class PlasticType {
  const PlasticType({
    required this.code,
    required this.symbol,
    required this.fullName,
    required this.example,
    required this.background,
    required this.accent,
    required this.description,
    required this.characteristics,
    required this.recycling,
  });

  final String code;
  final String symbol;
  final String fullName;
  final String example;
  final Color background;
  final Color accent;
  final String description;
  final List<String> characteristics;
  final String recycling;
}

class PlasticTypes {
  static const all = <PlasticType>[pet, hdpe, pp, ps];

  static PlasticType? byCode(String code) {
    for (final type in all) {
      if (type.code == code) return type;
    }
    return null;
  }

  static const pet = PlasticType(
    code: 'PET',
    symbol: '♳',
    fullName: 'Polyethylene Terephthalate',
    example: 'Botol minum',
    background: Color(0xFFDFF0FF),
    accent: Color(0xFF2B7BC0),
    description:
        'PET sering digunakan untuk botol minuman dan kemasan makanan. '
        'Bahannya ringan dan bening.',
    characteristics: ['Ringan', 'Bening', 'Umum untuk botol'],
    recycling:
        'Botol PET biasanya dapat didaur ulang menjadi serat tekstil atau '
        'kemasan baru. Kosongkan dan pilah sesuai aturan setempat.',
  );

  static const hdpe = PlasticType(
    code: 'HDPE',
    symbol: '♴',
    fullName: 'High-Density Polyethylene',
    example: 'Botol sabun',
    background: Color(0xFFFFF1C9),
    accent: Color(0xFFC58A00),
    description:
        'HDPE adalah plastik yang cukup kuat dan sering dijumpai pada botol '
        'sabun, sampo, serta wadah rumah tangga.',
    characteristics: ['Kuat', 'Agak kaku', 'Tahan lembap'],
    recycling:
        'Wadah HDPE dapat diterima oleh sebagian fasilitas daur ulang. '
        'Bilas wadah dan periksa panduan pemilahan di daerahmu.',
  );

  static const pp = PlasticType(
    code: 'PP',
    symbol: '♷',
    fullName: 'Polypropylene',
    example: 'Gelas plastik',
    background: Color(0xFFFFE1DC),
    accent: Color(0xFFD0533F),
    description:
        'PP banyak digunakan untuk wadah makanan, gelas plastik, dan tutup '
        'kemasan. Material ini ringan dan cukup tahan panas.',
    characteristics: ['Ringan', 'Tahan panas', 'Serbaguna'],
    recycling:
        'Penerimaan PP berbeda-beda antar fasilitas. Pastikan kemasan bersih '
        'dan ikuti panduan pemilahan setempat.',
  );

  static const ps = PlasticType(
    code: 'PS',
    symbol: '♸',
    fullName: 'Polystyrene',
    example: 'Styrofoam',
    background: Color(0xFFECE3FF),
    accent: Color(0xFF7552C4),
    description:
        'PS dapat ditemukan pada styrofoam, baki makanan, dan beberapa '
        'kemasan sekali pakai.',
    characteristics: ['Ringan', 'Mudah dibentuk', 'Kemasan sekali pakai'],
    recycling:
        'PS tidak diterima di semua fasilitas daur ulang. Cek program lokal '
        'sebelum membuang atau menyerahkannya.',
  );
}
