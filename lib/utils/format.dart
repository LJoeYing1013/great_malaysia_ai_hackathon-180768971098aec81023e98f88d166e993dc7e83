import 'package:intl/intl.dart';

class Formatters {
  static String time(DateTime t) => DateFormat('yyyy-MM-dd HH:mm').format(t);
  static String number(int n) => NumberFormat.compact().format(n);
}


