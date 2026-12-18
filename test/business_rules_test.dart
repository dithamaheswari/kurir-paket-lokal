import 'package:flutter_test/flutter_test.dart';
import 'package:kurir_paket_lokal/logic/shipping_calculator.dart';
import 'package:kurir_paket_lokal/logic/status_validator.dart';
import 'package:kurir_paket_lokal/models/status_paket.dart';
import 'package:kurir_paket_lokal/models/zona_pengiriman.dart';

void main() {
  group('ShippingCalculator', () {
    test(
      '1. Kotak 30 x 20 x 10 cm, berat 0.4 kg, Dalam Kota -> 1 kg, Rp10.000',
      () {
        final result = ShippingCalculator.hitung(
          beratAsli: 0.4,
          panjang: 30,
          lebar: 20,
          tinggi: 10,
          zona: ZonaPengiriman.dalamKota,
        );

        expect(result.beratVolume, closeTo(1.0, 0.001));
        expect(result.beratDitagih, 1);
        expect(result.ongkosKirim, 10000);
      },
    );

    test(
      '2. Kotak 40 x 30 x 30 cm, berat 2 kg, Luar Kota -> 6 kg, Rp108.000',
      () {
        final result = ShippingCalculator.hitung(
          beratAsli: 2.0,
          panjang: 40,
          lebar: 30,
          tinggi: 30,
          zona: ZonaPengiriman.luarKota,
        );

        expect(result.beratVolume, closeTo(6.0, 0.001));
        expect(result.beratDitagih, 6);
        expect(result.ongkosKirim, 108000);
      },
    );

    test(
      '3. Paket kecil 10 x 10 x 10 cm, berat 1.2 kg, Dalam Kota -> 2 kg, Rp20.000',
      () {
        final result = ShippingCalculator.hitung(
          beratAsli: 1.2,
          panjang: 10,
          lebar: 10,
          tinggi: 10,
          zona: ZonaPengiriman.dalamKota,
        );

        expect(result.beratVolume, closeTo(0.167, 0.001));
        expect(result.beratDitagih, 2);
        expect(result.ongkosKirim, 20000);
      },
    );
  });

  group('StatusValidator', () {
    test('4. Transisi dari Diterima langsung ke Sampai ditolak', () {
      expect(
        StatusValidator.canTransition(StatusPaket.diterima, StatusPaket.sampai),
        isFalse,
      );
      expect(
        () => StatusValidator.validateTransition(
          StatusPaket.diterima,
          StatusPaket.sampai,
        ),
        throwsArgumentError,
      );
    });

    test('5. Transisi mundur dari Sampai ke Dikirim ditolak', () {
      expect(
        StatusValidator.canTransition(StatusPaket.sampai, StatusPaket.dikirim),
        isFalse,
      );
      expect(
        () => StatusValidator.validateTransition(
          StatusPaket.sampai,
          StatusPaket.dikirim,
        ),
        throwsArgumentError,
      );
    });

    test('6. Transisi valid Diterima -> Dikirim -> Sampai diterima', () {
      expect(
        StatusValidator.canTransition(
          StatusPaket.diterima,
          StatusPaket.dikirim,
        ),
        isTrue,
      );
      expect(
        StatusValidator.canTransition(StatusPaket.dikirim, StatusPaket.sampai),
        isTrue,
      );

      expect(
        () => StatusValidator.validateTransition(
          StatusPaket.diterima,
          StatusPaket.dikirim,
        ),
        returnsNormally,
      );
      expect(
        () => StatusValidator.validateTransition(
          StatusPaket.dikirim,
          StatusPaket.sampai,
        ),
        returnsNormally,
      );
    });
  });
}
