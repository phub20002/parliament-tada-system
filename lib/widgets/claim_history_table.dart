import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';
import '../models/claim.dart';
import '../services/firebase_service.dart';
import '../services/cloudinary_service.dart';
import '../services/calculation_service.dart';

class ClaimHistoryTable extends StatelessWidget {
  final String raId;
  final String mpId;

  const ClaimHistoryTable({super.key, required this.raId, required this.mpId});

  @override
  Widget build(BuildContext context) {
    final firebaseService = FirebaseService();

    return StreamBuilder<QuerySnapshot>(
      stream: firebaseService.getClaimsStream(raId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.inbox_outlined,
                  size: 48,
                  color: AppColors.textLight,
                ),
                SizedBox(height: 12),
                Text(
                  'No claims submitted yet.',
                  style: AppTextStyles.bodyLight,
                ),
              ],
            ),
          );
        }

        final claims = snapshot.data!.docs.map((doc) {
          return Claim.fromMap(doc.data() as Map<String, dynamic>, doc.id);
        }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        return Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${claims.length} claim${claims.length == 1 ? '' : 's'} found',
                      style: AppTextStyles.bodyLight,
                    ),
                    const Text(
                      'Sorted by newest first',
                      style: AppTextStyles.label,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.divider),
              // Use ListView instead of DataTable for better control
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: claims.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.divider),
                itemBuilder: (context, index) =>
                    _buildClaimCard(context, claims[index]),
              ),
            ],
          ),
        );
      },
    );
  }

  // Each claim as a card row — no horizontal scroll needed
  Widget _buildClaimCard(BuildContext context, Claim claim) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1 — Type badge + Date + Actions
          Row(
            children: [
              _buildTypeBadge(claim.claimType),
              const SizedBox(width: 10),
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppColors.textLight,
              ),
              const SizedBox(width: 4),
              Text(
                '${claim.date.day}/${claim.date.month}/${claim.date.year}',
                style: AppTextStyles.bodyLight,
              ),
              const Spacer(),
              // ACTION BUTTONS — always visible
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // View
                  Tooltip(
                    message: 'View Details',
                    child: InkWell(
                      onTap: () => _showViewDialog(context, claim),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.visibility_outlined,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Edit
                  Tooltip(
                    message: 'Edit Claim',
                    child: InkWell(
                      onTap: () => _showEditDialog(context, claim),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Delete
                  Tooltip(
                    message: 'Delete Claim',
                    child: InkWell(
                      onTap: () => _confirmDelete(context, claim),
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          size: 16,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2 — Destination + Purpose
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        claim.destination,
                        style: AppTextStyles.body,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 14,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        claim.purpose,
                        style: AppTextStyles.bodyLight,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Row 3 — Amount + Remaining
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Nu ${_fmt(claim.amount)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: claim.remainingSnapshot < 5000
                      ? AppColors.danger.withValues(alpha: 0.08)
                      : AppColors.success.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${_remainingLabel(claim.claimType)}: Nu ${_fmt(claim.remainingSnapshot)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: claim.remainingSnapshot < 5000
                        ? AppColors.danger
                        : AppColors.success,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          // Row 4 — Documents
          if (claim.documentURLs.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: claim.documentURLs
                  .asMap()
                  .entries
                  .map((e) => _buildDocumentChip(context, e.value, e.key + 1))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ─── EDIT DIALOG ─────────────────────────────────────────────
  void _showEditDialog(BuildContext context, Claim claim) {
    final dateController = ValueNotifier<DateTime>(claim.date);
    final destinationController = TextEditingController(
      text: claim.destination,
    );
    final purposeController = TextEditingController(text: claim.purpose);
    final amountController = TextEditingController(
      text: claim.amount.toStringAsFixed(0),
    );
    final existingURLs = ValueNotifier<List<String>>(
      List<String>.from(claim.documentURLs),
    );
    final newFiles = ValueNotifier<List<PlatformFile>>([]);
    final isLoading = ValueNotifier<bool>(false);
    final errorMessage = ValueNotifier<String?>(null);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            _buildTypeBadge(claim.claimType),
            const SizedBox(width: 12),
            const Text('Edit Claim', style: AppTextStyles.heading2),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Error box
                ValueListenableBuilder<String?>(
                  valueListenable: errorMessage,
                  builder: (_, err, _) => err != null
                      ? Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.danger.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: AppColors.danger,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  err,
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),

                // Date
                _editLabel('Visit / Event Date'),
                const SizedBox(height: 6),
                ValueListenableBuilder<DateTime>(
                  valueListenable: dateController,
                  builder: (_, date, _) => InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: date,
                        firstDate: DateTime(2024),
                        lastDate: DateTime.now(),
                        builder: (context, child) => Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: AppColors.primary,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (picked != null) dateController.value = picked;
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        border: Border.all(color: AppColors.divider),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: AppColors.textLight,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${date.day}/${date.month}/${date.year}',
                            style: AppTextStyles.body,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Destination
                _editLabel('Destination'),
                const SizedBox(height: 6),
                TextField(
                  controller: destinationController,
                  decoration: _inputDecoration(
                    'Enter destination',
                    Icons.location_on_outlined,
                  ),
                ),
                const SizedBox(height: 16),

                // Purpose
                _editLabel('Purpose'),
                const SizedBox(height: 6),
                TextField(
                  controller: purposeController,
                  maxLines: 2,
                  decoration: _inputDecoration(
                    'Describe the purpose',
                    Icons.description_outlined,
                  ),
                ),
                const SizedBox(height: 16),

                // Amount
                _editLabel('Amount (Nu)'),
                const SizedBox(height: 6),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _inputDecoration(
                    'Enter amount',
                    Icons.attach_money,
                  ),
                ),
                const SizedBox(height: 16),

                // Existing Documents
                ValueListenableBuilder<List<String>>(
                  valueListenable: existingURLs,
                  builder: (_, urls, _) => urls.isEmpty
                      ? const SizedBox.shrink()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _editLabel('Existing Documents'),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: urls.asMap().entries.map((e) {
                                final ext = _getExtFromUrl(e.value);
                                final color = _getFileColor(ext);
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: color.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _getFileIcon(ext),
                                        size: 14,
                                        color: color,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'File ${e.key + 1}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: color,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      InkWell(
                                        onTap: () {
                                          final updated = List<String>.from(
                                            urls,
                                          );
                                          updated.removeAt(e.key);
                                          existingURLs.value = updated;
                                        },
                                        child: const Icon(
                                          Icons.close,
                                          size: 14,
                                          color: AppColors.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                ),

                // Add new files
                _editLabel('Add New Documents'),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles(
                      allowMultiple: true,
                      type: FileType.custom,
                      allowedExtensions: [
                        'pdf',
                        'jpg',
                        'jpeg',
                        'png',
                        'docx',
                        'xlsx',
                      ],
                      withData: true,
                    );
                    if (result != null) {
                      newFiles.value = result.files;
                    }
                  },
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
                ValueListenableBuilder<List<PlatformFile>>(
                  valueListenable: newFiles,
                  builder: (_, files, _) => files.isEmpty
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            children: files
                                .map(
                                  (f) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _getFileIcon(f.name.split('.').last),
                                          size: 16,
                                          color: _getFileColor(
                                            f.name.split('.').last,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            f.name,
                                            style: AppTextStyles.body,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: isLoading,
            builder: (_, loading, _) => ElevatedButton(
              onPressed: loading
                  ? null
                  : () => _saveEdit(
                      ctx,
                      claim,
                      dateController.value,
                      destinationController.text.trim(),
                      purposeController.text.trim(),
                      amountController.text.trim(),
                      existingURLs.value,
                      newFiles.value,
                      isLoading,
                      errorMessage,
                    ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Save Changes',
                      style: TextStyle(color: Colors.white),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveEdit(
    BuildContext context,
    Claim claim,
    DateTime newDate,
    String newDestination,
    String newPurpose,
    String newAmountStr,
    List<String> remainingURLs,
    List<PlatformFile> newFiles,
    ValueNotifier<bool> isLoading,
    ValueNotifier<String?> errorMessage,
  ) async {
    if (newDestination.isEmpty || newPurpose.isEmpty || newAmountStr.isEmpty) {
      errorMessage.value = 'Please fill in all required fields.';
      return;
    }

    final newAmount = double.tryParse(newAmountStr);
    if (newAmount == null || newAmount <= 0) {
      errorMessage.value = 'Please enter a valid amount.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = null;

    try {
      final calcService = CalculationService();
      final firebaseService = FirebaseService();
      final cloudinaryService = CloudinaryService();

      // Calculate available budget including old amount restored
      double currentRemaining = 0;
      double availableWithOld = 0;

      if (claim.claimType == 'RA_TADA') {
        currentRemaining = await calcService.calculateRATADARemaining(
          claim.raId,
        );
        availableWithOld = currentRemaining + claim.amount;
      } else if (claim.claimType == 'MP_TADA') {
        currentRemaining = await calcService.calculateMPTADARemaining(
          claim.mpId,
        );
        availableWithOld = currentRemaining + claim.amount;
      } else {
        currentRemaining = await calcService.calculateMPHERemaining(claim.mpId);
        availableWithOld = currentRemaining + claim.amount;
      }

      if (newAmount > availableWithOld) {
        errorMessage.value =
            'New amount exceeds available budget of Nu ${_fmt(availableWithOld)}.';
        isLoading.value = false;
        return;
      }

      final newRemaining = availableWithOld - newAmount;

      // Upload new files
      List<String> allURLs = List<String>.from(remainingURLs);
      for (final file in newFiles) {
        if (file.bytes != null) {
          final result = await cloudinaryService.uploadFile(
            fileBytes: file.bytes!,
            fileName: file.name,
          );
          if (result != null) allURLs.add(result['url']!);
        }
      }

      // Update claim in Firestore
      await firebaseService.updateClaim(claim.claimId, {
        'date': Timestamp.fromDate(newDate),
        'destination': newDestination,
        'purpose': newPurpose,
        'amount': newAmount,
        'documentURLs': allURLs,
        'remainingSnapshot': newRemaining,
      });

      // Update budget used amounts
      final amountDiff = newAmount - claim.amount;
      if (amountDiff != 0) {
        if (claim.claimType == 'RA_TADA') {
          await FirebaseFirestore.instance
              .collection('ras')
              .doc(claim.raId)
              .update({'taDAUsed': FieldValue.increment(amountDiff)});
        } else if (claim.claimType == 'MP_TADA') {
          await FirebaseFirestore.instance
              .collection('members')
              .doc(claim.mpId)
              .update({'taDAUsed': FieldValue.increment(amountDiff)});
        } else if (claim.claimType == 'MP_HE') {
          await FirebaseFirestore.instance
              .collection('members')
              .doc(claim.mpId)
              .update({'heUsed': FieldValue.increment(amountDiff)});
        }
      }

      isLoading.value = false;
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Claim updated successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Failed to update claim. Please try again.';
    }
  }

  // ─── DOCUMENT CHIP ────────────────────────────────────────────
  Widget _buildDocumentChip(BuildContext context, String url, int index) {
    final ext = _getExtFromUrl(url);
    final icon = _getFileIcon(ext);
    final color = _getFileColor(ext);

    return Tooltip(
      message: 'Open / Download file $index',
      child: InkWell(
        onTap: () => _openFile(context, url),
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                ext.toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.open_in_new, size: 12, color: color),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openFile(BuildContext context, String url) async {
    try {
      final ext = _getExtFromUrl(url).toLowerCase();
      Uri uri;

      if (['docx', 'doc', 'xlsx', 'xls'].contains(ext)) {
        final encoded = Uri.encodeComponent(url);
        uri = Uri.parse(
          'https://docs.google.com/viewer?url=$encoded&embedded=false',
        );
      } else {
        uri = Uri.parse(url);
      }

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open file. Please try again.'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  // ─── VIEW DIALOG ─────────────────────────────────────────────
  void _showViewDialog(BuildContext context, Claim claim) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            _buildTypeBadge(claim.claimType),
            const SizedBox(width: 12),
            const Text('Claim Details', style: AppTextStyles.heading2),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow(
                  'Date',
                  '${claim.date.day}/${claim.date.month}/${claim.date.year}',
                ),
                _buildDetailRow('RA Name', claim.raName),
                _buildDetailRow('MP Name', claim.mpName),
                _buildDetailRow('Destination', claim.destination),
                _buildDetailRow('Purpose', claim.purpose),
                _buildDetailRow('Amount', 'Nu ${_fmt(claim.amount)}'),
                _buildDetailRow(
                  '${_remainingLabel(claim.claimType)} After Claim',
                  'Nu ${_fmt(claim.remainingSnapshot)}',
                ),
                if (claim.documentURLs.isNotEmpty) ...[
                  const Divider(),
                  const SizedBox(height: 8),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Documents', style: AppTextStyles.heading3),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: claim.documentURLs
                        .asMap()
                        .entries
                        .map((e) => _buildDocumentChip(ctx, e.value, e.key + 1))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ─── DELETE DIALOG ────────────────────────────────────────────
  void _confirmDelete(BuildContext context, Claim claim) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Claim'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Are you sure you want to delete this claim?'),
            const SizedBox(height: 8),
            Text(
              'This will reverse the budget deduction of Nu ${_fmt(claim.amount)}.',
              style: const TextStyle(color: AppColors.danger, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final firebaseService = FirebaseService();
              final success = await firebaseService.deleteClaim(claim);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Claim deleted and budget restored.'
                          : 'Failed to delete claim.',
                    ),
                    backgroundColor: success
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ─── HELPERS ─────────────────────────────────────────────────
  Widget _editLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 160, child: Text(label, style: AppTextStyles.label)),
          Expanded(child: Text(value, style: AppTextStyles.body)),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(String type) {
    Color color;
    String label;
    switch (type) {
      case 'RA_TADA':
        color = AppColors.primary;
        label = 'RA TA/DA';
        break;
      case 'MP_TADA':
        color = AppColors.success;
        label = 'MP TA/DA';
        break;
      case 'MP_HE':
        color = AppColors.secondary;
        label = 'MP H&E';
        break;
      default:
        color = AppColors.textLight;
        label = type;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  String _getExtFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final path = uri.path;
      final lastDot = path.lastIndexOf('.');
      if (lastDot != -1) {
        return path.substring(lastDot + 1).toLowerCase();
      }
    } catch (_) {}
    return 'file';
  }

  IconData _getFileIcon(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image_outlined;
      case 'docx':
      case 'doc':
        return Icons.description_outlined;
      case 'xlsx':
      case 'xls':
        return Icons.table_chart_outlined;
      default:
        return Icons.insert_drive_file_outlined;
    }
  }

  Color _getFileColor(String ext) {
    switch (ext.toLowerCase()) {
      case 'pdf':
        return Colors.red;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Colors.blue;
      case 'docx':
      case 'doc':
        return Colors.indigo;
      case 'xlsx':
      case 'xls':
        return Colors.green;
      default:
        return AppColors.primary;
    }
  }

  String _remainingLabel(String claimType) {
    switch (claimType) {
      case 'RA_TADA':
        return 'RA Budget Left';
      case 'MP_TADA':
        return 'MP TA/DA Left';
      case 'MP_HE':
        return 'MP H&E Left';
      default:
        return 'Remaining';
    }
  }

  String _fmt(double n) {
    return n
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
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
