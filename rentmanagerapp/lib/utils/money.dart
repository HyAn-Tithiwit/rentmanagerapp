import 'package:intl/intl.dart';

final _vnMoney = NumberFormat.decimalPattern('vi_VN');

String formatVnd(num value) => _vnMoney.format(value);

// nếu bạn muốn kèm chữ VND:
String formatVndText(num value) => "${_vnMoney.format(value)} VND";
