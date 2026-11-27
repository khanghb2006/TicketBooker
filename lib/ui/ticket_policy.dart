import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

/// Scrollable list of ticket rules.
class TicketPolicy extends StatelessWidget {
  const TicketPolicy({super.key, this.bottomInset = 0});

  /// Extra scroll space for whatever overlaps the end of the list.
  final double bottomInset;

  static const _rules = [
    'Mỗi tài khoản được mua tối đa năm (5) Vé. Một (1) Mã Vé có giá trị '
        'sử dụng cho một (1) người và một (1) lần duy nhất.',
    'Quy định về độ tuổi: Sự kiện dành cho Người Tham Dự từ đủ 14 tuổi '
        'trở lên.',
    'Vé đã mua KHÔNG đổi, trả, nâng cấp, hủy hay hoàn tiền trong bất kì '
        'trường hợp nào. Vé bị mất KHÔNG được xuất lại.',
    'Người Tham Dự có trách nhiệm cần kiểm tra ngày giờ, địa điểm và giá vé '
        'trùng khớp với thông tin đơn hàng, nếu có bất cứ thay đổi nào trước '
        'khi sự kiện diễn ra.',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.only(bottom: bottomInset),
      children: [
        const Text(
          'CHÍNH SÁCH',
          style: TextStyle(
            color: AppTheme.gold,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        for (final rule in _rules) _buildRule(rule),
      ],
    );
  }

  /// A bullet followed by text that wraps beside it.
  Widget _buildRule(String rule) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('•  ', style: TextStyle(color: AppTheme.gold)),
        Expanded(
          child: Text(
            rule,
            style: const TextStyle(color: Colors.white70, height: 1.4),
          ),
        ),
      ],
    ),
  );
}
