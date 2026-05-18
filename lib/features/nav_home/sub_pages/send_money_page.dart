import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../database/db_helper.dart';
import '../../../utils/amount_formatter.dart';

class SendMoneyPage extends StatefulWidget {
  final String senderEmail;

  const SendMoneyPage({super.key, required this.senderEmail});

  @override
  State<SendMoneyPage> createState() => _SendMoneyPageState();
}

class _SendMoneyPageState extends State<SendMoneyPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController(
    text: '0.00',
  );

  bool _isLoading = false;
  bool _isConfirmed = false;
  bool _isFormComplete = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_validateFormCompletion);
    _firstNameController.addListener(_validateFormCompletion);
    _lastNameController.addListener(_validateFormCompletion);
    _amountController.addListener(_validateFormCompletion);
  }

  @override
  void dispose() {
    _emailController.removeListener(_validateFormCompletion);
    _firstNameController.removeListener(_validateFormCompletion);
    _lastNameController.removeListener(_validateFormCompletion);
    _amountController.removeListener(_validateFormCompletion);

    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _validateFormCompletion() {
    final hasEmail = _emailController.text.trim().isNotEmpty;
    final hasFirst = _firstNameController.text.trim().isNotEmpty;
    final hasLast = _lastNameController.text.trim().isNotEmpty;
    final hasAmount = _amountController.text.trim().isNotEmpty;

    setState(() {
      
      _isFormComplete =
          hasEmail && hasFirst && hasLast && hasAmount && _isConfirmed;
    });
  }

  void _processTransfer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final first = _firstNameController.text.trim();
    final last = _lastNameController.text.trim();

    
    final String cleanAmountText = _amountController.text.trim().replaceAll(
      ',',
      '',
    );
    double transferAmount = double.tryParse(cleanAmountText) ?? 0.0;

    if (email.toLowerCase() == widget.senderEmail.toLowerCase()) {
      _showSnackbar(
        "You cannot send money to your own account!",
        Colors.orange,
      );
      setState(() => _isLoading = false);
      return;
    }

    bool userExists = await DatabaseHelper.instance.verifyRecipient(
      email: email,
      firstName: first,
      lastName: last,
    );

    if (!userExists) {
      _showSnackbar(
        "Recipient details don't match any registered student!",
        Colors.red,
      );
      setState(() => _isLoading = false);
      return;
    }

    bool transferSuccess = await DatabaseHelper.instance.transferMoney(
      senderEmail: widget.senderEmail,
      receiverEmail: email,
      amount: transferAmount,
    );

    setState(() => _isLoading = false);

    if (transferSuccess) {
      _showSuccessDialog();
    } else {
      _showSnackbar(
        "Transfer failed! Please check if your balance is sufficient.",
        Colors.red,
      );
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

  void _showSuccessDialog() {
    
    final String cleanAmountText = _amountController.text.trim().replaceAll(
      ',',
      '',
    );
    final double parsedAmount = double.tryParse(cleanAmountText) ?? 0.0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.green, size: 28),
            SizedBox(width: 10),
            Text(
              'Transfer Complete',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Text(
          'Successfully sent ₱${parsedAmount.toStringAsFixed(2)} to ${_firstNameController.text.trim()}!',
          style: const TextStyle(fontSize: 15, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'Great',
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

    InputDecoration modernInput({
      required String hint,
      required IconData icon,
    }) {
      return InputDecoration(
        hintText: hint,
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
          'Send Money',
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
                              "Recipient Details",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              decoration: modernInput(
                                hint: 'Recipient Email Address',
                                icon: Icons.email_outlined,
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) => (v == null || v.isEmpty)
                                  ? 'Enter recipient email'
                                  : null,
                            ),

                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _firstNameController,
                              decoration: modernInput(
                                hint: 'First Name',
                                icon: Icons.person_outline_rounded,
                              ),
                              textCapitalization: TextCapitalization.words,
                              validator: (v) =>
                                  (v == null || v.isEmpty) ? 'Required' : null,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r"[a-zA-Z\s\-]"),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _lastNameController,
                              decoration: modernInput(
                                hint: 'Last Name',
                                icon: Icons.person_outline_rounded,
                              ),
                              textCapitalization: TextCapitalization.words,
                              validator: (v) =>
                                  (v == null || v.isEmpty) ? 'Required' : null,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r"[a-zA-Z\s\-]"),
                                ),
                              ],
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
                                color: primaryBlue,
                              ),
                              decoration: modernInput(
                                hint: '',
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
                                if (val == null || val <= 0) {
                                  return 'Enter a valid positive balance';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      
                      InkWell(
                        onTap: () {
                          setState(() {
                            _isConfirmed = !_isConfirmed;
                            _validateFormCompletion();
                          });
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 8.0,
                            horizontal: 4.0,
                          ),
                          child: Row(
                            children: [
                              Checkbox(
                                value: _isConfirmed,
                                onChanged: (v) {
                                  setState(() {
                                    _isConfirmed = v ?? false;
                                    _validateFormCompletion();
                                  });
                                },
                                activeColor: primaryBlue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              const Expanded(
                                child: Text(
                                  "I verify that these recipient details are correct and authorize this transaction.",
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.black54,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                opacity: _isFormComplete ? 1.0 : 0.4,
                child: ElevatedButton(
                  onPressed: (_isFormComplete && !_isLoading)
                      ? _processTransfer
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
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Text(
                          'Confirm Transaction',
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
