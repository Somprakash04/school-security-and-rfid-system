// lib/features/students/presentation/screens/add_edit_student_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/student_bloc.dart';
import '../../domain/student_model.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/shared_widgets.dart';

class AddEditStudentScreen extends StatefulWidget {
  final StudentModel? student; // null = add mode, non-null = edit mode

  const AddEditStudentScreen({super.key, this.student});

  @override
  State<AddEditStudentScreen> createState() => _AddEditStudentScreenState();
}

class _AddEditStudentScreenState extends State<AddEditStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late final TextEditingController _nameCtrl;
  late final TextEditingController _rollCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _guardianNameCtrl;
  late final TextEditingController _guardianPhoneCtrl;
  late final TextEditingController _guardianEmailCtrl;

  // State
  late int            _selectedGrade;
  late String         _selectedSection;
  late Gender         _selectedGender;
  late StudentStatus  _selectedStatus;
  late String         _selectedRelation;
  DateTime?           _dateOfBirth;

  bool get _isEditMode => widget.student != null;

  static const _grades    = [1,2,3,4,5,6,7,8,9,10,11,12];
  static const _sections  = ['A','B','C','D','E'];
  static const _relations = ['Father','Mother','Guardian','Sibling','Other'];

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _nameCtrl         = TextEditingController(text: s?.name          ?? '');
    _rollCtrl         = TextEditingController(text: s?.rollNumber    ?? '');
    _addressCtrl      = TextEditingController(text: s?.address       ?? '');
    _guardianNameCtrl = TextEditingController(text: s?.guardian.name  ?? '');
    _guardianPhoneCtrl= TextEditingController(text: s?.guardian.phone ?? '');
    _guardianEmailCtrl= TextEditingController(text: s?.guardian.email ?? '');

    _selectedGrade    = s?.grade    ?? 1;
    _selectedSection  = s?.section  ?? 'A';
    _selectedGender   = s?.gender   ?? Gender.male;
    _selectedStatus   = s?.status   ?? StudentStatus.active;
    _selectedRelation = s?.guardian.relation ?? 'Father';
    _dateOfBirth      = s?.dateOfBirth;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _rollCtrl.dispose();
    _addressCtrl.dispose();
    _guardianNameCtrl.dispose();
    _guardianPhoneCtrl.dispose();
    _guardianEmailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context:      context,
      initialDate:  _dateOfBirth ?? DateTime(2010),
      firstDate:    DateTime(2000),
      lastDate:     DateTime.now(),
      builder: (_, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary:   AppColors.primary,
            onPrimary: AppColors.bgDark,
            surface:   AppColors.bgCard,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_dateOfBirth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:         Text('Please select date of birth'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final student = StudentModel(
      id:          _isEditMode ? widget.student!.id : DateTime.now().millisecondsSinceEpoch,
      name:        _nameCtrl.text.trim(),
      rollNumber:  _rollCtrl.text.trim(),
      className:   '$_selectedGrade-$_selectedSection',
      section:     _selectedSection,
      grade:       _selectedGrade,
      gender:      _selectedGender,
      dateOfBirth: _dateOfBirth!,
      address:     _addressCtrl.text.trim(),
      status:      _selectedStatus,
      rfidCard:    _isEditMode ? widget.student!.rfidCard : null,
      guardian: GuardianInfo(
        name:     _guardianNameCtrl.text.trim(),
        relation: _selectedRelation,
        phone:    _guardianPhoneCtrl.text.trim(),
        email:    _guardianEmailCtrl.text.trim().isEmpty
                    ? null
                    : _guardianEmailCtrl.text.trim(),
      ),
      attendanceRate: _isEditMode ? widget.student!.attendanceRate : 0.0,
      enrolledAt:     _isEditMode ? widget.student!.enrolledAt : DateTime.now(),
    );

    if (_isEditMode) {
      context.read<StudentBloc>().add(UpdateStudent(student));
    } else {
      context.read<StudentBloc>().add(AddStudent(student));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<StudentBloc, StudentState>(
      listener: (context, state) {
        if (state is StudentActionSuccess) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bgDeep,
        appBar: AppBar(
          backgroundColor: AppColors.bgDeep,
          title: Text(
            _isEditMode ? 'Edit Student' : 'Add New Student',
            style: AppTextStyles.titleLarge,
          ),
          leading: const BackIconButton(),
          leadingWidth: 64,
          actions: [
            BlocBuilder<StudentBloc, StudentState>(
              builder: (_, state) {
                final isLoading = state is StudentLoaded && state.isSubmitting;
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: TextButton(
                    onPressed: isLoading ? null : _submit,
                    child: isLoading
                        ? const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color:       AppColors.primary,
                            ),
                          )
                        : Text(
                            _isEditMode ? 'Update' : 'Save',
                            style: AppTextStyles.titleMedium.copyWith(
                              color: AppColors.primary, fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                );
              },
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Section: Personal ─────────────────────
                _FormSection(
                  title: 'Personal Information',
                  icon:  Icons.person_rounded,
                  children: [
                    // Full Name
                    AppTextField(
                      controller: _nameCtrl,
                      label:      'Full Name',
                      hint:       'Enter student full name',
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child:   Icon(Icons.person_outline_rounded,
                          size: 20, color: AppColors.textHint),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Full name is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Roll Number
                    AppTextField(
                      controller: _rollCtrl,
                      label:      'Roll Number',
                      hint:       'e.g. 2024-081',
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child:   Icon(Icons.tag_rounded,
                          size: 20, color: AppColors.textHint),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Roll number is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Gender selector
                    _FieldLabel('GENDER'),
                    const SizedBox(height: 8),
                    Row(
                      children: Gender.values.map((g) {
                        final selected = _selectedGender == g;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedGender = g),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin:  const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.primary.withOpacity(0.12)
                                    : AppColors.bgCardLight,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(
                                g.name.toUpperCase(),
                                textAlign: TextAlign.center,
                                style: AppTextStyles.labelLarge.copyWith(
                                  color:      selected ? AppColors.primary : AppColors.textHint,
                                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Date of Birth
                    _FieldLabel('DATE OF BIRTH'),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color:        AppColors.bgCardLight,
                          borderRadius: BorderRadius.circular(12),
                          border:       Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded,
                              size: 18, color: AppColors.textHint),
                            const SizedBox(width: 12),
                            Text(
                              _dateOfBirth == null
                                  ? 'Select date of birth'
                                  : _formatDate(_dateOfBirth!),
                              style: _dateOfBirth == null
                                  ? AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.textHint)
                                  : AppTextStyles.bodyLarge,
                            ),
                            const Spacer(),
                            const Icon(Icons.expand_more_rounded,
                              size: 20, color: AppColors.textHint),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Address
                    AppTextField(
                      controller: _addressCtrl,
                      label:      'Address',
                      hint:       'Enter home address',
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child:   Icon(Icons.location_on_outlined,
                          size: 20, color: AppColors.textHint),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Address is required' : null,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Section: Academic ─────────────────────
                _FormSection(
                  title: 'Academic Details',
                  icon:  Icons.school_rounded,
                  children: [
                    // Grade
                    _FieldLabel('GRADE'),
                    const SizedBox(height: 8),
                    _DropdownField<int>(
                      value:    _selectedGrade,
                      items:    _grades,
                      label:    (g) => 'Grade $g',
                      onChanged:(g) => setState(() => _selectedGrade = g!),
                    ),
                    const SizedBox(height: 16),

                    // Section
                    _FieldLabel('SECTION'),
                    const SizedBox(height: 8),
                    Row(
                      children: _sections.map((s) {
                        final sel = _selectedSection == s;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedSection = s),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              margin:   const EdgeInsets.only(right: 8),
                              padding:  const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color:  sel
                                    ? AppColors.primary.withOpacity(0.12)
                                    : AppColors.bgCardLight,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: sel ? AppColors.primary : AppColors.border,
                                ),
                              ),
                              child: Text(s,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.labelLarge.copyWith(
                                  color:      sel ? AppColors.primary : AppColors.textHint,
                                  fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                                )),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Status
                    _FieldLabel('STATUS'),
                    const SizedBox(height: 8),
                    _DropdownField<StudentStatus>(
                      value:    _selectedStatus,
                      items:    StudentStatus.values,
                      label:    (s) => s.label,
                      onChanged:(s) => setState(() => _selectedStatus = s!),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Section: Guardian ─────────────────────
                _FormSection(
                  title: 'Guardian / Parent',
                  icon:  Icons.family_restroom_rounded,
                  children: [
                    AppTextField(
                      controller: _guardianNameCtrl,
                      label:      'Guardian Name',
                      hint:       'Full name of parent/guardian',
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child:   Icon(Icons.person_outline_rounded,
                          size: 20, color: AppColors.textHint),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Guardian name is required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Relation
                    _FieldLabel('RELATION'),
                    const SizedBox(height: 8),
                    _DropdownField<String>(
                      value:    _selectedRelation,
                      items:    _relations,
                      label:    (r) => r,
                      onChanged:(r) => setState(() => _selectedRelation = r!),
                    ),
                    const SizedBox(height: 16),

                    AppTextField(
                      controller:  _guardianPhoneCtrl,
                      label:       'Phone Number',
                      hint:        '+92-300-0000000',
                      keyboardType: TextInputType.phone,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child:   Icon(Icons.phone_outlined,
                          size: 20, color: AppColors.textHint),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Phone number is required' : null,
                    ),
                    const SizedBox(height: 16),

                    AppTextField(
                      controller:  _guardianEmailCtrl,
                      label:       'Email (optional)',
                      hint:        'parent@email.com',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.all(14),
                        child:   Icon(Icons.mail_outline_rounded,
                          size: 20, color: AppColors.textHint),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // ── Submit button ─────────────────────────
                BlocBuilder<StudentBloc, StudentState>(
                  builder: (_, state) => PrimaryButton(
                    label:     _isEditMode ? 'Update Student' : 'Add Student',
                    icon:      _isEditMode ? Icons.save_rounded : Icons.person_add_rounded,
                    isLoading: state is StudentLoaded && state.isSubmitting,
                    onPressed: _submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun',
                'Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
  }
}

// ─────────────────────────────────────────────────────────
//  Helpers
// ─────────────────────────────────────────────────────────
class _FormSection extends StatelessWidget {
  final String       title;
  final IconData     icon;
  final List<Widget> children;

  const _FormSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:        AppColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border:       Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Row(
              children: [
                Container(
                  width:  32, height: 32,
                  decoration: BoxDecoration(
                    color:        AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 17, color: AppColors.primary),
                ),
                const SizedBox(width: 10),
                Text(title,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  )),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
      style: AppTextStyles.labelLarge.copyWith(
        letterSpacing: 0.08,
        color:         AppColors.textSecond,
      ));
  }
}

class _DropdownField<T> extends StatelessWidget {
  final T        value;
  final List<T>  items;
  final String Function(T) label;
  final void Function(T?) onChanged;

  const _DropdownField({
    required this.value,
    required this.items,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value:      value,
      onChanged:  onChanged,
      style:      AppTextStyles.bodyLarge,
      dropdownColor: AppColors.bgCard,
      decoration: InputDecoration(
        filled:     true,
        fillColor:  AppColors.bgCardLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:   const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      icon: const Icon(Icons.expand_more_rounded, color: AppColors.textHint),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item,
          child: Text(label(item), style: AppTextStyles.bodyLarge),
        );
      }).toList(),
    );
  }
}
