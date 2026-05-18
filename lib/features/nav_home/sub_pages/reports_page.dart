import 'dart:math';
import 'package:flutter/material.dart';
import '../../../database/db_helper.dart';

class ReportsPage extends StatefulWidget {
  final String userEmail;

  const ReportsPage({super.key, required this.userEmail});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final Color primaryBlue = const Color(0xFF1E60D5);
  final Color backgroundGrey = const Color(0xFFF8F9FA);

  String _selectedFilter = 'All';
  late Future<List<Map<String, dynamic>>> _transactionHistoryFuture;

  @override
  void initState() {
    super.initState();
    _transactionHistoryFuture = DatabaseHelper.instance.getTransactionHistory(
      widget.userEmail,
    );
  }

  bool _checkIsCashIn(String type) {
    final lowerType = type.toLowerCase();
    return lowerType == 'cash in' ||
        lowerType == 'deposit' ||
        lowerType == 'transfer in';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGrey,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black87,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Financial Report',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _transactionHistoryFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final transactions = snapshot.data ?? [];

            double totalCashIn = 0.0;
            double totalExpenses = 0.0;

            for (var tx in transactions) {
              final type = tx['type']?.toString() ?? '';
              final amount = double.tryParse(tx['amount'].toString()) ?? 0.0;

              if (_checkIsCashIn(type)) {
                totalCashIn += amount;
              } else {
                totalExpenses += amount;
              }
            }

            final filteredTransactions = transactions.where((tx) {
              final type = tx['type']?.toString() ?? '';
              if (_selectedFilter == 'Incoming') return _checkIsCashIn(type);
              if (_selectedFilter == 'Outgoing') return !_checkIsCashIn(type);
              return true;
            }).toList();

            return Padding(
              padding: const EdgeInsets.fromLTRB(20.0, 24.0, 20.0, 0.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.015),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Cash Flow Ratio',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            SizedBox(
                              width: 120,
                              height: 120,
                              child: CustomPaint(
                                painter: NativePieChartPainter(
                                  cashIn: totalCashIn,
                                  expenses: totalExpenses,
                                  cashInColor: const Color(0xFF1F9254),
                                  expenseColor: const Color(0xFFDC3545),
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLegendItem(
                                  color: const Color(0xFF1F9254),
                                  label: 'Incoming',
                                  percentage: totalCashIn + totalExpenses > 0
                                      ? (totalCashIn /
                                                (totalCashIn + totalExpenses) *
                                                100)
                                            .toStringAsFixed(0)
                                      : '0',
                                ),
                                const SizedBox(height: 12),
                                _buildLegendItem(
                                  color: const Color(0xFFDC3545),
                                  label: 'Outgoing',
                                  percentage: totalCashIn + totalExpenses > 0
                                      ? (totalExpenses /
                                                (totalCashIn + totalExpenses) *
                                                100)
                                            .toStringAsFixed(0)
                                      : '0',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFE6F7ED),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_downward_rounded,
                                      color: Color(0xFF1F9254),
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Total Received',
                                    style: TextStyle(
                                      color: Colors.black45,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '₱${totalCashIn.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFCE8E6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_upward_rounded,
                                      color: Color(0xFFDC3545),
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'Total Outflow',
                                    style: TextStyle(
                                      color: Colors.black45,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '₱${totalExpenses.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      _buildFilterChip('All'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Incoming'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Outgoing'),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Transaction History',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: filteredTransactions.isEmpty
                          ? Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.receipt_long_rounded,
                                    size: 48,
                                    color: Colors.black.withValues(alpha: 0.15),
                                  ),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'No transactions found',
                                    style: TextStyle(
                                      color: Colors.black38,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.01),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              child: ListView.separated(
                                padding: EdgeInsets.zero,
                                physics: const BouncingScrollPhysics(),
                                itemCount: filteredTransactions.length,
                                separatorBuilder: (context, index) => Divider(
                                  height: 1,
                                  color: Colors.black.withValues(alpha: 0.03),
                                  indent: 56,
                                ),
                                itemBuilder: (context, index) {
                                  final tx = filteredTransactions[index];

                                  final displayTitle =
                                      tx['title']?.toString() ?? 'Transaction';
                                  final type = tx['type']?.toString() ?? '';
                                  final amount =
                                      double.tryParse(
                                        tx['amount'].toString(),
                                      ) ??
                                      0.0;
                                  final dateStr = tx['date']?.toString() ?? '';

                                  final isCashIn = _checkIsCashIn(type);

                                  String formattedDate = dateStr;
                                  try {
                                    DateTime parsedDate = DateTime.parse(
                                      dateStr,
                                    );
                                    const months = [
                                      "Jan",
                                      "Feb",
                                      "Mar",
                                      "Apr",
                                      "May",
                                      "Jun",
                                      "Jul",
                                      "Aug",
                                      "Sep",
                                      "Oct",
                                      "Nov",
                                      "Dec",
                                    ];
                                    int hour = parsedDate.hour > 12
                                        ? parsedDate.hour - 12
                                        : (parsedDate.hour == 0
                                              ? 12
                                              : parsedDate.hour);
                                    String minute = parsedDate.minute
                                        .toString()
                                        .padLeft(2, '0');
                                    String period = parsedDate.hour >= 12
                                        ? "PM"
                                        : "AM";
                                    formattedDate =
                                        "${months[parsedDate.month - 1]} ${parsedDate.day}, ${parsedDate.year} • $hour:$minute $period";
                                  } catch (e) {
                                    formattedDate = dateStr;
                                  }

                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                      vertical: 14.0,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: isCashIn
                                                ? const Color(0xFFE6F7ED)
                                                : const Color(0xFFFCE8E6),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Icon(
                                              isCashIn
                                                  ? Icons.arrow_downward_rounded
                                                  : Icons.arrow_upward_rounded,
                                              size: 18,
                                              color: isCashIn
                                                  ? const Color(0xFF1F9254)
                                                  : const Color(0xFFDC3545),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                displayTitle,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                formattedDate,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.black
                                                      .withValues(alpha: 0.35),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          '${isCashIn ? "+" : "-"} ₱${amount.toStringAsFixed(2)}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: isCashIn
                                                ? const Color(0xFF1F9254)
                                                : const Color(0xFFDC3545),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? primaryBlue : Colors.black.withValues(alpha: 0.05),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem({
    required Color color,
    required String label,
    required String percentage,
  }) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          '$percentage%',
          style: TextStyle(
            fontSize: 14,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class NativePieChartPainter extends CustomPainter {
  final double cashIn;
  final double expenses;
  final Color cashInColor;
  final Color expenseColor;

  NativePieChartPainter({
    required this.cashIn,
    required this.expenses,
    required this.cashInColor,
    required this.expenseColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double total = cashIn + expenses;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22.0
      ..strokeCap = StrokeCap.round;

    if (total == 0) {
      paint.color = Colors.black.withValues(alpha: 0.05);
      canvas.drawCircle(center, radius, paint);
      return;
    }

    final double cashInSweepAngle = (cashIn / total) * 2 * pi;
    final double expenseSweepAngle = (expenses / total) * 2 * pi;

    paint.color = cashInColor;
    canvas.drawArc(rect, -pi / 2, cashInSweepAngle, false, paint);

    paint.color = expenseColor;
    canvas.drawArc(
      rect,
      -pi / 2 + cashInSweepAngle,
      expenseSweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant NativePieChartPainter oldDelegate) {
    return oldDelegate.cashIn != cashIn || oldDelegate.expenses != expenses;
  }
}
