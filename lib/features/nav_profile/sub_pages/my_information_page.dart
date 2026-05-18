import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../database/db_helper.dart';
import '../../../utils/input_formatter.dart';

class MyInformationPage extends StatefulWidget {
  final String userEmail;

  const MyInformationPage({super.key, required this.userEmail});

  @override
  State<MyInformationPage> createState() => _MyInformationPageState();
}

class _MyInformationPageState extends State<MyInformationPage> {
  final Color primaryBlue = const Color(0xFF1E60D5);
  final Color backgroundGrey = const Color(0xFFF8F9FA);

  bool _isLoading = true;

  String _firstName = '';
  String _middleName = '';
  String _lastName = '';
  String _studentId = '';
  String _phoneNumber = '';
  String _birthday = '';

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    setState(() => _isLoading = true);

    final userData = await DatabaseHelper.instance.getUserData(
      widget.userEmail,
    );

    if (userData != null && mounted) {
      setState(() {
        _firstName = userData['first_name'] ?? '';
        _middleName = userData['middle_name'] ?? '';
        _lastName = userData['last_name'] ?? '';
        _studentId = userData['student_id'] ?? '';
        _phoneNumber = userData['phone_number'] ?? '';
        _birthday = userData['birthday'] ?? '';
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
      _showSnackbar(
        "Failed to sync your local account profile details.",
        Colors.red,
      );
    }
  }

  void _showEditModal({
    required String title,
    required String initialValue,
    required Function(String) onSave,
    TextInputType keyboardType = TextInputType.text,
  }) {
    final TextEditingController editController = TextEditingController(
      text: initialValue,
    );
    final formKey = GlobalKey<FormState>();

    List<TextInputFormatter>? customFormatters;
    if (title == 'Student ID') {
      customFormatters = [
        FilteringTextInputFormatter.digitsOnly,
        StudentIdInputFormatter(),
      ];
    } else if (title == 'Phone Number') {
      customFormatters = [
        FilteringTextInputFormatter.digitsOnly,
        PHPhoneInputFormatter(),
      ];
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24.0,
          right: 24.0,
          top: 24.0,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit $title',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: editController,
                keyboardType: (title == 'Student ID' || title == 'Phone Number')
                    ? TextInputType.number
                    : keyboardType,
                autofocus: true,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                inputFormatters: customFormatters,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.03),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                  hintText: title == 'Student ID'
                      ? '000-000'
                      : (title == 'Phone Number' ? '0912-345-6789' : null),
                  hintStyle: const TextStyle(color: Colors.black38),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'This field cannot be empty';
                  }

                  if (title == 'Student ID' && value.trim().length < 7) {
                    return 'Please enter a complete Student ID (XXX-XXX)';
                  }
                  if (title == 'Phone Number' && value.trim().length < 13) {
                    return 'Please enter a valid phone number (09XX-XXX-XXXX)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState!.validate()) {
                    onSave(editController.text.trim());
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Save Changes',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditNameModal() {
    final TextEditingController firstCtrl = TextEditingController(
      text: _firstName,
    );
    final TextEditingController middleCtrl = TextEditingController(
      text: _middleName,
    );
    final TextEditingController lastCtrl = TextEditingController(
      text: _lastName,
    );
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: 24.0,
          right: 24.0,
          top: 24.0,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24.0,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Edit Full Name',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildModalField(controller: firstCtrl, hint: 'First Name'),
              const SizedBox(height: 12),
              _buildModalField(
                controller: middleCtrl,
                hint: 'Middle Name (Optional)',
                isRequired: false,
              ),
              const SizedBox(height: 12),
              _buildModalField(controller: lastCtrl, hint: 'Last Name'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (formKey.currentState!.validate()) {
                    final fName = firstCtrl.text.trim();
                    final mName = middleCtrl.text.trim();
                    final lName = lastCtrl.text.trim();

                    bool success = await _updateDatabaseField({
                      'first_name': fName,
                      'middle_name': mName,
                      'last_name': lName,
                    });

                    if (success) {
                      setState(() {
                        _firstName = fName;
                        _middleName = mName;
                        _lastName = lName;
                      });

                      if (!context.mounted) return;

                      Navigator.pop(context);

                      _showSnackbar(
                        "Full Name updated successfully!",
                        Colors.green,
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Save Name',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModalField({
    required TextEditingController controller,
    required String hint,
    bool isRequired = true,
  }) {
    return TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),

      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s\-]")),
      ],

      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.black45, fontSize: 14),
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.03),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: (v) {
        if (isRequired && (v == null || v.trim().isEmpty)) {
          return '$hint is required';
        }
        return null;
      },
    );
  }

  Future<bool> _updateDatabaseField(Map<String, dynamic> valuesToUpdate) async {
    try {
      final db = await DatabaseHelper.instance.database;
      int rowsAffected = await db.update(
        'users',
        valuesToUpdate,
        where: 'email = ?',
        whereArgs: [widget.userEmail],
      );
      return rowsAffected > 0;
    } catch (e) {
      debugPrint("Database update configuration error: $e");
      _showSnackbar("Failed to update field entry data records.", Colors.red);
      return false;
    }
  }

  void _showSnackbar(String message, Color bgColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        backgroundColor: bgColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String displayedFullName =
        '$_firstName ${_middleName.isNotEmpty ? '$_middleName ' : ''}$_lastName'
            .trim();
    if (displayedFullName.isEmpty) displayedFullName = 'Loading...';

    return Scaffold(
      backgroundColor: backgroundGrey,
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
          'My Information',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: primaryBlue))
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 24.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Personal Information',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryBlue,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildInfoTile(
                            icon: Icons.person_outline_rounded,
                            label: 'Full Name',
                            value: displayedFullName,
                            showTrailing: true,
                            onTap: _showEditNameModal,
                          ),
                          _buildDivider(),

                          _buildInfoTile(
                            icon: Icons.badge_outlined,
                            label: 'Student ID',
                            value: _studentId.isEmpty
                                ? 'Not Provided'
                                : _studentId,
                            showTrailing: true,
                            onTap: () => _showEditModal(
                              title: 'Student ID',
                              initialValue: _studentId,
                              keyboardType: TextInputType.text,
                              onSave: (newValue) async {
                                bool success = await _updateDatabaseField({
                                  'student_id': newValue,
                                });
                                if (success) {
                                  setState(() => _studentId = newValue);
                                  _showSnackbar(
                                    "Student ID successfully modified!",
                                    Colors.green,
                                  );
                                }
                              },
                            ),
                          ),
                          _buildDivider(),

                          _buildInfoTile(
                            icon: Icons.mail_outline_rounded,
                            label: 'Email Address',
                            value: widget.userEmail,
                            showTrailing: false,
                          ),
                          _buildDivider(),

                          _buildInfoTile(
                            icon: Icons.phone_outlined,
                            label: 'Phone Number',
                            value: _phoneNumber.isEmpty
                                ? 'Not Provided'
                                : _phoneNumber,
                            showTrailing: true,
                            onTap: () => _showEditModal(
                              title: 'Phone Number',
                              initialValue: _phoneNumber,
                              keyboardType: TextInputType.phone,
                              onSave: (newValue) async {
                                bool success = await _updateDatabaseField({
                                  'phone_number': newValue,
                                });
                                if (success) {
                                  setState(() => _phoneNumber = newValue);
                                  _showSnackbar(
                                    "Phone Number updated directly!",
                                    Colors.green,
                                  );
                                }
                              },
                            ),
                          ),
                          _buildDivider(),

                          _buildInfoTile(
                            icon: Icons.calendar_today_rounded,
                            label: 'Date of Birth',
                            value: _birthday.isEmpty
                                ? 'Not Provided'
                                : _birthday,
                            showTrailing: false,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    bool showTrailing = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Row(
          children: [
            Icon(icon, color: Colors.black54, size: 24),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.black45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            if (showTrailing)
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.black38,
                size: 14,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      height: 1,
      thickness: 1,
      color: Colors.black.withValues(alpha: 0.05),
      indent: 64,
    );
  }
}
