import 'package:intl/intl.dart';

String formatRupiah(num amount) =>
    'Rp ${NumberFormat.decimalPattern('id_ID').format(amount)}';
