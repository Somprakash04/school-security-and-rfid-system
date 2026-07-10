// lib/features/students/presentation/screens/assign_rfid_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/student_bloc.dart';
import '../../domain/student_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class AssignRFIDScreen extends StatefulWidget {
  final StudentModel student;
  const AssignRFIDScreen({super.key, required this.student});

  @override
  State<AssignRFIDScreen> createState() => _AssignRFIDScreenState();
}

class _AssignRFIDScreenState extends State<AssignRFIDScreen>
    with SingleTickerProviderStateMixin {
  final _uidCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool   _isScanning     = false;
  bool   _scanSuccess    = false;
  String _scannedUid     = '';

  late AnimationController _pulseCtrl;
  late Animation<double>   _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _uidCtrl.dispose();
    super.dispose();
  }

  // Simulate waiting for an RFID scan from the ESP32 WebSocket
  void _startScan() async {
    setState(() {
      _isScanning  = true;
      _scanSuccess = false;
      _scannedUid  = '';
    });

    // TODO: replace with real WebSocket scan listener:
    // _webSocketService.onRFIDScan.listen((uid) { _onScanReceived(uid); });
    await Future.delayed(const Duration(seconds: 3));

    if (mounted) {
      _onScanReceived('E7A4C291'); // Simulated scan
    }
  }

  void _onScanReceived(String uid) {
    setState(() {
      _isScanning  = false;
      _scanSuccess = true;
      _scannedUid  = uid;
      _uidCtrl.text = uid;
    });
    HapticFeedback.mediumImpact();
  }

  void _cancelScan() {
    setState(() {
      _isScanning  = false;
      _scanSuccess = false;
    });
  }

  void _assignCard() {
    final uid = _uidCtrl.text.trim().toUpperCase();
    if (uid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:         Text('Please scan or enter a card UID'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    context.read<StudentBloc>().add(
      AssignRFIDCard(studentId: widget.student.id, uid: uid),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudentBloc, StudentState>(
      listener: (context, state) {
        if (state is StudentActionSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:         Text(state.message),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        final isSubmitting = state is StudentLoaded && state.isSubmitting;

        return Scaffold(
          backgroundColor: AppColors.bgDeep,
          appBar: AppBar(
            backgroundColor: AppColors.bgDeep,
            title: Text('Assign RFID Card', style: AppTextStyles.titleLarge),
            leading: const BackIconButton(),
            leadingWidth: 64,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Student info card ─────────────────────
                _StudentInfoCard(student: widget.student),
                const SizedBox(height: 28),

                // ── Scan area ─────────────────────────────
                Center(
                  child: _ScanArea(
                    isScanning:  _isScanning,
                    scanSuccess: _scanSuccess,
                    scannedUid:  _scannedUid,
                    pulseAnim:   _pulseAnim,
                    onStartScan: _startScan,
                    onCancel:    _cancelScan,
                  ),
                ),
                const SizedBox(height: 28),

                // ── Divider ───────────────────────────────
                const LabelDivider(label: 'or enter manually'),
                const SizedBox(height: 20),

                // ── Manual UID input ──────────────────────
                Form(
                  key: _formKey,
                  child: AppTextField(
                    controller:   _uidCtrl,
                    label:        'Card UID',
                    hint:         'e.g. A3F9B244',
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(14),
                      child:   Icon(Icons.credit_card_rounded,
                        size: 20, color: AppColors.textHint),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Card UID is required';
                      }
                      final clean = v.replaceAll('-', '').replaceAll(' ', '');
                      if (clean.length < 6) {
                        return 'UID must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Hex format accepted: A3F9B244 or A3-F9-B2-44',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textHint,
                  ),
                ),
                const SizedBox(height: 32),

                // ── Assign button ─────────────────────────
                PrimaryButton(
                  label:     'Assign Card to ${widget.student.name.split(' ').first}',
                  icon:      Icons.add_card_rounded,
                  isLoading: isSubmitting,
                  onPressed: _assignCard,
                ),

                // ── Existing card warning ─────────────────
                if (widget.student.rfidCard != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding:    const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color:        AppColors.warning.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.warning.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                          color: AppColors.warning, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'This will replace the existing card '
                            '(${widget.student.rfidCard!.formattedUid})',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color:    AppColors.warning.withOpacity(0.9),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Student info card at top
// ─────────────────────────────────────────────────────────
class _StudentInfoCard extends StatelessWidget {
  final StudentModel student;
  const _StudentInfoCard({required this.student});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:    const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width:  48, height: 48,
            decoration: BoxDecoration(
              color:        AppColors.primary.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(
              child: Text(student.initials,
                style: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w800,
                )),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  )),
                Text('${student.rollNumber} · Class ${student.className}',
                  style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
              ],
            ),
          ),
          StatusChip(
            label: student.rfidCard != null ? 'Replace' : 'New Assign',
            color: student.rfidCard != null ? AppColors.warning : AppColors.primary,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
//  Scan Area widget
// ─────────────────────────────────────────────────────────
class _ScanArea extends StatelessWidget {
  final bool             isScanning;
  final bool             scanSuccess;
  final String           scannedUid;
  final Animation<double>pulseAnim;
  final VoidCallback     onStartScan;
  final VoidCallback     onCancel;

  const _ScanArea({
    required this.isScanning,
    required this.scanSuccess,
    required this.scannedUid,
    required this.pulseAnim,
    required this.onStartScan,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    // Success state
    if (scanSuccess) {
      return Column(
        children: [
          Container(
            width:  130, height: 130,
            decoration: BoxDecoration(
              color:        AppColors.success.withOpacity(0.10),
              shape:        BoxShape.circle,
              border:       Border.all(color: AppColors.success.withOpacity(0.4), width: 2),
            ),
            child: const Icon(Icons.check_circle_rounded,
              size: 60, color: AppColors.success),
          ),
          const SizedBox(height: 16),
          Text('Card Detected!',
            style: AppTextStyles.headlineMedium.copyWith(color: AppColors.success)),
          const SizedBox(height: 6),
          Text(
            'UID: ${_formatUID(scannedUid)}',
            style: AppTextStyles.bodyMedium.copyWith(
              fontFamily:    'monospace',
              letterSpacing: 2,
              color:         AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: onCancel,
            child: Text('Scan Again',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecond,
              )),
          ),
        ],
      );
    }

    // Scanning state
    if (isScanning) {
      return Column(
        children: [
          AnimatedBuilder(
            animation: pulseAnim,
            builder: (_, child) {
              return Transform.scale(
                scale: pulseAnim.value,
                child: Container(
                  width:  130, height: 130,
                  decoration: BoxDecoration(
                    color:  AppColors.primary.withOpacity(0.10),
                    shape:  BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.5), width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:       AppColors.primary.withOpacity(0.2),
                        blurRadius:  30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.nfc_rounded,
                    size: 56, color: AppColors.primary),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text('Waiting for card scan…',
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary)),
          const SizedBox(height: 6),
          Text('Hold RFID card near the reader',
            style: AppTextStyles.bodyMedium),
          const SizedBox(height: 20),
          TextButton(
            onPressed: onCancel,
            child: Text('Cancel',
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
          ),
        ],
      );
    }

    // Idle state
    return Column(
      children: [
        GestureDetector(
          onTap: onStartScan,
          child: Container(
            width:  130, height: 130,
            decoration: BoxDecoration(
              color:  AppColors.bgCard,
              shape:  BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: const Icon(Icons.nfc_rounded,
              size: 56, color: AppColors.textHint),
          ),
        ),
        const SizedBox(height: 16),
        Text('Tap to Scan RFID Card',
          style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('Place card on the reader after tapping',
          style: AppTextStyles.bodyMedium),
      ],
    );
  }

  String _formatUID(String uid) {
    final clean = uid.replaceAll('-', '').toUpperCase();
    final parts = <String>[];
    for (var i = 0; i < clean.length; i += 2) {
      parts.add(clean.substring(i, (i + 2).clamp(0, clean.length)));
    }
    return parts.join('-');
  }
}
