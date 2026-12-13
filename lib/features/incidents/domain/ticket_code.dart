// Génère le code d'un ticket : CC-AAAAMMJJ-XXXX (ex : CC-20261213-4821).
// AAAAMMJJ = date du jour, XXXX = 4 chiffres au hasard.
// La colonne "code" est UNIQUE en base : en cas de doublon, on régénère.
// La date et le Random sont passés en paramètre pour pouvoir tester.
import 'dart:math';

import 'package:intl/intl.dart';

String generateTicketCode(DateTime now, Random random) {
  final date = DateFormat('yyyyMMdd').format(now);
  final number = random.nextInt(10000).toString().padLeft(4, '0');
  return 'CC-$date-$number';
}
