import 'package:fe_sekty/api/api_client.dart';
import 'package:fe_sekty/data/models/car_details_model.dart';
import 'package:fe_sekty/data/services/car_media_picker.dart';
import 'package:fe_sekty/data/services/car_setup_repository.dart';
import 'package:fe_sekty/ui/reusable_widget/app_input_field.dart';
import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/ui/reusable_widget/form_field_label.dart';
import 'package:fe_sekty/ui/reusable_widget/loading_button.dart';
import 'package:fe_sekty/ui/reusable_widget/screen_header.dart';
import 'package:fe_sekty/ui/screens/home/drivier/your_car/widgets/media_source_sheet.dart';
import 'package:fe_sekty/ui/screens/home/drivier/your_car/widgets/upload_card.dart';
import 'package:fe_sekty/utils/helpers/validators.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// N05 · Your car: إعداد السيارة لمرة واحدة يكمله السائق قبل أول رحلة.
/// عند "Save and continue" تُحفظ البيانات عبر [repository] ثم ينتقل السائق
/// إلى شاشة Create Ride.
///
/// نقاط الربط مع الـ backend:
/// * [picker]: picker حقيقي للكاميرا / المعرض / المستندات.
/// * [repository]: يرفع البيانات ويتذكر أن الإعداد قد اكتمل.
class YourCarScreen extends StatefulWidget {
  final CarMediaPicker picker;
  final CarSetupRepository repository;

  const YourCarScreen({
    super.key,
    this.picker = const MockCarMediaPicker(),
    this.repository = defaultCarSetupRepository,
  });

  @override
  State<YourCarScreen> createState() => _YourCarScreenState();
}

class _YourCarScreenState extends State<YourCarScreen> {
  final _formKey = GlobalKey<FormState>();
  final _carModelController = TextEditingController();

  // خانة لكل بطاقة رفع: الملف المختار وحالته والمرجع البعيد بعد رفعه.
  final _license = _UploadSlot();
  final _carPhoto = _UploadSlot();

  bool _isSaving = false; // true أثناء الرفع والحفظ

  // أخطاء الرفع تظهر فقط بعد أن يحاول السائق المتابعة.
  bool _submitted = false;

  @override
  void dispose() {
    _carModelController.dispose();
    super.dispose();
  }

  void _showMessage(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  /// الخطوة 1 (الضغط على البطاقة): نسأل عن المصدر، نختار ملفًا، ونحتفظ به
  /// محليًا كـ "Ready to upload". لا يُرفع شيء بعد.
  Future<void> _pickFile(
    _UploadSlot slot, {
    required String label,
    required String sheetTitle,
  }) async {
    final MediaSource? source = await showMediaSourceSheet(
      context,
      title: sheetTitle,
    );
    if (source == null || !mounted) return; // أُغلق الـ sheet بدون اختيار

    setState(() => slot.status = UploadStatus.picking); // إظهار مؤشر التحميل على البطاقة
    try {
      final PickedMediaFile? file = await widget.picker.pick(
        source,
        label: label,
      );
      if (!mounted) return;
      setState(() {
        if (file != null) {
          slot.file = file;
          slot.remoteRef = null; // الملف الجديد يجب رفعه من جديد
        }
        // إلغاء الـ picker يُبقي الملف السابق إن وُجد.
        slot.status = slot.file == null
            ? UploadStatus.empty
            : UploadStatus.selected;
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => slot.status = slot.file == null
            ? UploadStatus.empty
            : UploadStatus.selected,
      );
      _showMessage("Couldn't open the picker. Try again.");
    }
  }

  /// يرفع خانة واحدة (ويتخطاها إن كانت قد رُفعت في محاولة سابقة).
  Future<String> _upload(_UploadSlot slot) async {
    if (slot.remoteRef != null) return slot.remoteRef!; // مرفوعة مسبقًا
    setState(() => slot.status = UploadStatus.uploading);
    final String ref = await widget.repository.uploadFile(slot.file!.path);
    slot.remoteRef = ref;
    if (mounted) setState(() => slot.status = UploadStatus.uploaded);
    return ref;
  }

  /// الخطوة 2 ("Save and continue"): التحقق، رفع الملفين بالتوازي، حفظ
  /// البيانات، ثم الانتقال إلى Create Ride.
  Future<void> _saveAndContinue() async {
    if (_isSaving) return; // منع الضغط المزدوج
    setState(() => _submitted = true);

    final bool fieldsValid = _formKey.currentState!.validate();
    // التوقف إن كانت الخانات غير صحيحة أو ينقص أحد الملفين
    if (!fieldsValid || _license.file == null || _carPhoto.file == null) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    try {
      final List<String> refs = await Future.wait([
        _upload(_license),
        _upload(_carPhoto),
      ]);
      await widget.repository.saveCarDetails(
        CarDetailsModel(
          carModel: _carModelController.text.trim(),
          licenseFile: refs[0],
          carPhotoFile: refs[1],
        ),
      );
      if (!mounted) return;
      // توقف قصير ليرى السائق البطاقتين وقد أصبحتا "Uploaded".
      await Future.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      // استبدال هذه الشاشة حتى يعود Back من Create Ride إلى Home،
      // وليس إلى نموذج الإعداد.
      Navigator.pushReplacementNamed(context, AppRoutes.createRideRouteName);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        // الرفع الفاشل يعود إلى "Ready to upload" ليتمكن السائق من إعادة المحاولة.
        for (final slot in [_license, _carPhoto]) {
          if (slot.remoteRef == null) slot.status = UploadStatus.selected;
        }
      });
      _showMessage(error is ApiException
          ? error.message
          : "Couldn't upload your car details. Try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding = AppSizes.screenPadding(
      MediaQuery.sizeOf(context).width,
    );

    // منع الرجوع (الزر وإيماءة النظام) أثناء رفع الملفات.
    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        backgroundColor: AppColors.beigeBackGroundColor,
        body: SafeArea(
          child: Center(
            // يُبقي عرض النموذج مناسبًا للقراءة على الأجهزة اللوحية / القابلة للطي.
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: Column(
                children: [
                  // نموذج قابل للتمرير؛ والزر بالأسفل يبقى ثابتًا.
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPadding,
                        AppSizes.spaceXL,
                        horizontalPadding,
                        AppSizes.spaceL,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const ScreenHeader(title: 'Your car'),
                            const SizedBox(height: AppSizes.spaceS),
                            Text(
                              'One-time setup before your first ride.',
                              style: AppStyles.body.copyWith(fontSize: 14),
                            ),
                            const SizedBox(height: AppSizes.spaceL),

                            // موديل السيارة
                            const FormFieldLabel('Car model'),
                            AppInputField(
                              controller: _carModelController,
                              hintText: 'Car brand and model',
                              enabled: !_isSaving, // مقفلة أثناء الرفع
                              // حروف وأرقام ومسافات و'-' و'.' فقط؛
                              // يجب أن يحتوي على حرف؛ من 2 إلى 40 حرفًا.
                              validator: Validators.carModel,
                            ),
                            const SizedBox(height: AppSizes.spaceL),

                            // رخصة السيارة
                            const FormFieldLabel('Car license'),
                            UploadCard(
                              icon: Icons.file_upload_outlined,
                              title: 'Upload license photo',
                              subtitle:
                                  'JPG or PNG · front side, clear and readable',
                              status: _license.status,
                              fileName: _license.file?.name,
                              hasError: _submitted && _license.file == null,
                              onTap: () => _pickFile(
                                _license,
                                label: 'license',
                                sheetTitle: 'Add your car license',
                              ),
                            ),
                            _HelperNote(
                              _submitted && _license.file == null
                                  ? 'Please add your car license.'
                                  : 'Students only see that your car is verified, '
                                        'never the license itself.',
                              isError: _submitted && _license.file == null,
                            ),
                            const SizedBox(height: AppSizes.spaceL),

                            // صورة السيارة
                            const FormFieldLabel('Car photo'),
                            UploadCard(
                              icon: Icons.photo_camera_outlined,
                              title: 'Upload car photo',
                              subtitle: 'JPG or PNG · side view, plate visible',
                              status: _carPhoto.status,
                              fileName: _carPhoto.file?.name,
                              hasError: _submitted && _carPhoto.file == null,
                              onTap: () => _pickFile(
                                _carPhoto,
                                label: 'car_photo',
                                sheetTitle: 'Add a photo of your car',
                              ),
                            ),
                            _HelperNote(
                              _submitted && _carPhoto.file == null
                                  ? 'Please add a photo of your car.'
                                  : 'Riders see this photo so they can spot your '
                                        'car at pickup.',
                              isError: _submitted && _carPhoto.file == null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // الإجراء الرئيسي مثبت في الأسفل.
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      AppSizes.spaceS,
                      horizontalPadding,
                      AppSizes.spaceL,
                    ),
                    child: _isSaving
                        ? const LoadingButton(label: 'Uploading…')
                        : CustomElevatedButton(
                            text: 'Save and continue',
                            onPressed: _saveAndContinue,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// حالة بطاقة رفع واحدة: الملف المختار محليًا وحالته والمرجع البعيد بعد
/// نجاح الرفع.
class _UploadSlot {
  PickedMediaFile? file;
  UploadStatus status = UploadStatus.empty;
  String? remoteRef;
}

/// ملاحظة صغيرة رمادية (أو حمراء عند الخطأ) تحت بطاقة الرفع.
class _HelperNote extends StatelessWidget {
  final String text;
  final bool isError;

  const _HelperNote(this.text, {this.isError = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.spaceS),
      child: Text(
        text,
        style: AppStyles.cardSubtitle.copyWith(
          color: isError ? AppColors.redColor : null,
        ),
      ),
    );
  }
}
