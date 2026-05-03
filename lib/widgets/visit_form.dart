import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../models/claim.dart';
import '../services/firebase_service.dart';
import '../services/calculation_service.dart';
import '../services/cloudinary_service.dart';

class VisitForm extends StatefulWidget {
  final String raId;
  final String mpId;
  final String raName;
  final String mpName;

  const VisitForm({
    super.key,
    required this.raId,
    required this.mpId,
    required this.raName,
    required this.mpName,
  });

  @override
  State<VisitForm> createState() => _VisitFormState();
}

class _VisitFormState extends State<VisitForm> {
  final FirebaseService _firebaseService = FirebaseService();
  final CalculationService _calcService = CalculationService();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  String _claimType = 'RA_TADA';
  final _purposeController = TextEditingController();
  final _destinationController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isSubmitting = false;
  bool _isUploading = false;
  List<PlatformFile> _selectedFiles = [];
  String? _errorMessage;
  String? _successMessage;

  double _budgetRemaining = 0;
  bool _budgetLoaded = false;

  final Map<String, String> _claimTypeLabels = {
    'RA_TADA': 'RA TA/DA',
    'MP_TADA': 'MP TA/DA',
    'MP_HE': 'MP H&E',
  };

  @override
  void initState() {
    super.initState();
    _loadBudgetRemaining();
  }

  @override
  void dispose() {
    _purposeController.dispose();
    _destinationController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _loadBudgetRemaining() async {
    setState(() => _budgetLoaded = false);
    double remaining = 0;
    if (_claimType == 'RA_TADA') {
      remaining = await _calcService.calculateRATADARemaining(widget.raId);
    } else if (_claimType == 'MP_TADA') {
      remaining = await _calcService.calculateMPTADARemaining(widget.mpId);
    } else {
      remaining = await _calcService.calculateMPHERemaining(widget.mpId);
    }
    if (mounted) {
      setState(() {
        _budgetRemaining = remaining;
        _budgetLoaded = true;
      });
    }
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'docx', 'xlsx'],
      withData: true,
    );
    if (result != null) {
      final oversized = result.files
          .where((f) => f.size > 10 * 1024 * 1024)
          .toList();
      if (oversized.isNotEmpty) {
        setState(
          () => _errorMessage =
              'Some files exceed 10MB: ${oversized.map((f) => f.name).join(', ')}',
        );
        return;
      }
      setState(() {
        _selectedFiles = result.files;
        _errorMessage = null;
      });
    }
  }

  Future<void> _submitClaim() async {
    setState(() {
      _errorMessage = null;
      _successMessage = null;
    });

    if (_destinationController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please enter destination.');
      return;
    }
    if (_purposeController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Please enter purpose.');
      return;
    }

    final enteredAmount = double.tryParse(_amountController.text.trim());
    if (enteredAmount == null || enteredAmount <= 0) {
      setState(() => _errorMessage = 'Please enter a valid amount.');
      return;
    }

    final isValid = await _calcService.validateClaim(
      claimType: _claimType,
      amount: enteredAmount,
      raId: widget.raId,
      mpId: widget.mpId,
    );

    if (!isValid) {
      setState(
        () => _errorMessage =
            'Amount exceeds available budget of Nu ${_fmt(_budgetRemaining)}.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
      _isUploading = _selectedFiles.isNotEmpty;
    });

    List<String> uploadedURLs = [];
    for (final file in _selectedFiles) {
      if (file.bytes != null) {
        final result = await _cloudinaryService.uploadFile(
          fileBytes: file.bytes!,
          fileName: file.name,
        );
        if (result != null) {
          uploadedURLs.add(result['url']!);
        } else {
          setState(() {
            _errorMessage = 'Failed to upload ${file.name}. Please try again.';
            _isSubmitting = false;
            _isUploading = false;
          });
          return;
        }
      }
    }

    setState(() => _isUploading = false);

    double remaining = 0;
    if (_claimType == 'RA_TADA') {
      remaining =
          await _calcService.calculateRATADARemaining(widget.raId) -
          enteredAmount;
    } else if (_claimType == 'MP_TADA') {
      remaining =
          await _calcService.calculateMPTADARemaining(widget.mpId) -
          enteredAmount;
    } else {
      remaining =
          await _calcService.calculateMPHERemaining(widget.mpId) -
          enteredAmount;
    }

    final claim = Claim(
      claimId: '',
      raId: widget.raId,
      mpId: widget.mpId,
      raName: widget.raName,
      mpName: widget.mpName,
      claimType: _claimType,
      date: DateTime.now(),
      amount: enteredAmount,
      destination: _destinationController.text.trim(),
      purpose: _purposeController.text.trim(),
      mpAccompanied: false,
      documentURLs: uploadedURLs,
      remainingSnapshot: remaining,
      createdAt: DateTime.now(),
    );

    final success = await _firebaseService.addClaim(claim);

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) {
        _resetForm();
        setState(() => _successMessage = 'Claim submitted successfully!');
        _loadBudgetRemaining();
      } else {
        setState(
          () => _errorMessage = 'Failed to submit claim. Please try again.',
        );
      }
    }
  }

  void _resetForm() {
    _destinationController.clear();
    _purposeController.clear();
    _amountController.clear();
    setState(() {
      _selectedFiles = [];
      _claimType = 'RA_TADA';
    });
    _loadBudgetRemaining();
  }

  String _fmt(double n) {
    return n
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVeryNarrow = screenWidth < 600;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Form header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.add_circle_outline,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'New Claim',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (_budgetLoaded)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Available: Nu ${_fmt(_budgetRemaining)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Messages
                if (_successMessage != null)
                  _buildMessageBox(_successMessage!, true),
                if (_errorMessage != null)
                  _buildMessageBox(_errorMessage!, false),

                // Claim Type selector
                _buildLabel('Claim Type'),
                const SizedBox(height: 8),
                Row(
                  children: _claimTypeLabels.entries.map((e) {
                    final selected = _claimType == e.key;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _claimType = e.key;
                              _amountController.clear();
                            });
                            _loadBudgetRemaining();
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.divider,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                e.value,
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : AppColors.textDark,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Destination + Purpose
                isVeryNarrow
                    ? Column(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Destination *'),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _destinationController,
                                decoration: _inputDecoration(
                                  'Enter destination',
                                  Icons.location_on_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLabel('Purpose *'),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _purposeController,
                                decoration: _inputDecoration(
                                  'Purpose of visit',
                                  Icons.description_outlined,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Destination *'),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _destinationController,
                                  decoration: _inputDecoration(
                                    'Enter destination',
                                    Icons.location_on_outlined,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Purpose *'),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _purposeController,
                                  decoration: _inputDecoration(
                                    'Purpose of visit',
                                    Icons.description_outlined,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                const SizedBox(height: 20),

                // Amount field
                _buildLabel(
                  _claimType == 'MP_HE'
                      ? 'H&E Amount (Nu) *'
                      : _claimType == 'RA_TADA'
                          ? 'RA TA/DA Amount (Nu) *'
                          : 'MP TA/DA Amount (Nu) *',
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _inputDecoration(
                    'Enter amount',
                    Icons.attach_money,
                  ),
                ),
                const SizedBox(height: 20),

                // File upload
                _buildLabel('Supporting Documents (optional)'),
                const SizedBox(height: 4),
                const Text(
                  'PDF, JPG, PNG, DOCX, XLSX  •  Max 10MB per file',
                  style: TextStyle(fontSize: 11, color: AppColors.textLight),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _pickFiles,
                  icon: const Icon(Icons.upload_file, color: AppColors.primary),
                  label: const Text(
                    'Choose Files',
                    style: TextStyle(color: AppColors.primary),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),

                if (_selectedFiles.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: _selectedFiles
                          .map(
                            (f) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  Icon(
                                    _fileIcon(f.name.split('.').last),
                                    size: 16,
                                    color: _fileColor(f.name.split('.').last),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      f.name,
                                      style: AppTextStyles.body,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '${(f.size / 1024).toStringAsFixed(1)} KB',
                                    style: AppTextStyles.label,
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.close,
                                      size: 14,
                                      color: AppColors.danger,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _selectedFiles = _selectedFiles
                                            .where(
                                              (file) => file.name != f.name,
                                            )
                                            .toList();
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submitClaim,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.check_circle_outline,
                            color: Colors.white,
                          ),
                    label: Text(
                      _isSubmitting
                          ? (_isUploading
                                ? 'Uploading files...'
                                : 'Submitting...')
                          : 'Submit Claim',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    );
  }

  Widget _buildMessageBox(String message, bool isSuccess) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: (isSuccess ? AppColors.success : AppColors.danger).withValues(alpha: 
          0.08,
        ),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (isSuccess ? AppColors.success : AppColors.danger).withValues(alpha: 
            0.4,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isSuccess ? Icons.check_circle_outline : Icons.error_outline,
            color: isSuccess ? AppColors.success : AppColors.danger,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: isSuccess ? AppColors.success : AppColors.danger,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _fileIcon(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image_outlined;
      case 'docx':
        return Icons.description_outlined;
      case 'xlsx':
        return Icons.table_chart_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  Color _fileColor(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return Colors.red;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Colors.blue;
      case 'docx':
        return Colors.indigo;
      case 'xlsx':
        return Colors.green;
      default:
        return AppColors.primary;
    }
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.textLight, size: 20),
      hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
