import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../database/db_helper.dart';
import '../../../utils/amount_formatter.dart';

class CashInPage extends StatefulWidget {
  final String userEmail;

  const CashInPage({super.key, required this.userEmail});

  @override
  State<CashInPage> createState() => _CashInPageState();
}

class _CashInPageState extends State<CashInPage> {
  final _formKey = GlobalKey<FormState>();
  String _selectedMethod = 'Bank Transfer';
  final TextEditingController _amountController = TextEditingController(
    text: '0.00',
  );

  bool _isProcessing = false;
  bool _isButtonActive = false;

  final List<Map<String, dynamic>> _methods = [
    {
      'title': 'Bank Transfer',
      'subtitle': 'Transfer from your bank',
      'icon': Icons.account_balance_rounded,
    },
    {
      'title': 'GCash',
      'subtitle': 'Cash in using GCash',
      'icon': Icons.phonelink_setup_rounded,
    },
    {
      'title': 'PayMaya',
      'subtitle': 'Cash in using PayMaya',
      'icon': Icons.payment_rounded,
    },
    {
      'title': '7-Eleven',
      'subtitle': 'Cash in at any 7-Eleven',
      'icon': Icons.store_rounded,
    },
    {
      'title': 'Other E-Wallets',
      'subtitle': 'Other supported wallets',
      'icon': Icons.account_balance_wallet_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_validateAmountCompletion);
  }

  @override
  void dispose() {
    _amountController.removeListener(_validateAmountCompletion);
    _amountController.dispose();
    super.dispose();
  }

  void _validateAmountCompletion() {
    final text = _amountController.text.trim().replaceAll(',', '');

    final parsedAmount = double.tryParse(text);

    setState(() {
      _isButtonActive = parsedAmount != null && parsedAmount >= 100.0;
    });
  }

  void _handleCashIn() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isProcessing = true);

    final String cleanAmountText = _amountController.text.trim().replaceAll(
      ',',
      '',
    );
    final double amount = double.parse(cleanAmountText);

    bool success = await DatabaseHelper.instance.insertTransaction(
      email: widget.userEmail,
      title: 'Deposited via $_selectedMethod',
      type: 'Cash In',
      amount: amount,
    );

    setState(() => _isProcessing = false);

    if (success && mounted) {
      FocusScope.of(context).unfocus();
      _showSuccessDialog(amount);
    } else {
      _showSnackbar("Transaction failed! Please try again later.", Colors.red);
    }
  }

  void _showSnackbar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showSuccessDialog(double amount) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text('Success', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Successfully added ₱${amount.toStringAsFixed(2)} to your EduWallet using $_selectedMethod.',
          style: const TextStyle(fontSize: 15, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'Done',
              style: TextStyle(
                color: Color(0xFF1E60D5),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1E60D5);
    const backgroundGrey = Color(0xFFF8F9FA);

    InputDecoration modernInput({required IconData icon}) {
      return InputDecoration(
        hintStyle: const TextStyle(color: Colors.black38, fontSize: 16),
        prefixIcon: Icon(icon, color: Colors.black54, size: 22),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.03),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: backgroundGrey,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.black87,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cash In',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 8.0,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 15,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Specify Amount",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _amountController,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E60D5),
                              ),
                              decoration: modernInput(
                                icon: Icons.payments_outlined,
                              ),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),

                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                                AmountTextInputFormatter(),
                              ],
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Please input an amount';
                                }

                                final cleanValue = v.replaceAll(',', '');
                                final val = double.tryParse(cleanValue);

                                if (val == null || val < 100) {
                                  return 'Minimum cash in is ₱100';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 8),
                            const Padding(
                              padding: EdgeInsets.only(left: 4.0),
                              child: Text(
                                'Minimum configuration threshold: ₱100.00',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black38,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 15,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Select Payment Provider",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 12),

                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _methods.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final method = _methods[index];
                                final isSelected =
                                    _selectedMethod == method['title'];

                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedMethod = method['title'];
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(14),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFFF4F8FF)
                                          : const Color(0xFFF8F9FA),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: isSelected
                                            ? primaryBlue
                                            : Colors.transparent,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          method['icon'],
                                          color: isSelected
                                              ? primaryBlue
                                              : Colors.black45,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                method['title'],
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.w600,
                                                  color: isSelected
                                                      ? primaryBlue
                                                      : Colors.black87,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                method['subtitle'],
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.black45,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          isSelected
                                              ? Icons
                                                    .radio_button_checked_rounded
                                              : Icons.radio_button_off_rounded,
                                          color: isSelected
                                              ? primaryBlue
                                              : Colors.black26,
                                          size: 18,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(
                left: 20.0,
                right: 20.0,
                bottom: 16.0,
                top: 8.0,
              ),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 250),
                opacity: _isButtonActive ? 1.0 : 0.4,
                child: ElevatedButton(
                  onPressed: (_isButtonActive && !_isProcessing)
                      ? _handleCashIn
                      : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: primaryBlue,
                    disabledForegroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    elevation: 0,
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Proceed to Deposit',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
