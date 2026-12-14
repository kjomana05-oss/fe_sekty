import 'package:fe_sekty/api/api_client.dart';
import 'dart:collection';

import 'package:fe_sekty/data/models/location_model.dart';
import 'package:fe_sekty/data/models/ride_model.dart';
import 'package:fe_sekty/data/services/place_service.dart';
import 'package:fe_sekty/data/services/ride_repository.dart';
import 'package:fe_sekty/ui/reusable_widget/app_input_field.dart';
import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/ui/reusable_widget/form_field_label.dart';
import 'package:fe_sekty/ui/reusable_widget/loading_button.dart';
import 'package:fe_sekty/ui/reusable_widget/screen_header.dart';
import 'package:fe_sekty/ui/screens/home/drivier/create_ride/widgets/choose_days_sheet.dart';
import 'package:fe_sekty/ui/screens/home/drivier/create_ride/widgets/day_time_list.dart';
import 'package:fe_sekty/ui/screens/home/drivier/create_ride/widgets/days_summary_card.dart';
import 'package:fe_sekty/ui/screens/home/drivier/create_ride/widgets/pick_location_sheet.dart';
import 'package:fe_sekty/ui/screens/home/drivier/create_ride/widgets/pick_time_sheet.dart';
import 'package:fe_sekty/ui/screens/home/drivier/create_ride/widgets/seats_selector.dart';
import 'package:fe_sekty/utils/helpers/validators.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// شاشة N06 · إنشاء رحلة: نقطة الانطلاق، الوجهة، الأيام مع مواعيد الالتقاء
/// وعدد المقاعد. زر "Publish ride" يُفعَّل فقط عندما تكون كل البيانات صحيحة.
///
/// نقطة الربط مع الـ backend: الـ [repository] هو من ينشر الرحلة.
class CreateRideScreen extends StatefulWidget {
  final RideRepository repository;

  const CreateRideScreen({
    super.key,
    this.repository = defaultRideRepository,
  });

  @override
  State<CreateRideScreen> createState() => _CreateRideScreenState();
}

class _CreateRideScreenState extends State<CreateRideScreen> {
  static const int _defaultPickupMinutes = 8 * 60; // الساعة 8:00 AM
  static const int _maxSeats = 4; // الحد الأقصى للمقاعد المعروضة

  final _pickupController = TextEditingController();
  final _destinationController = TextEditingController();

  // حالة اختيار الدبوس لكل حقل: null = لسه متحددش مكان على الخريطة.
  // اسم المكان المكتوب في الحقل هو اللي بيتعرض ويتحقق منه دايمًا.
  // دلوقتي بيتملوا من sheet تجريبية (_pickPlace) بأماكن ثابتة من PlaceService.
  // TODO(backend): لما الخريطة تجهز، شاشة/sheet اختيار الدبوس (map pin picker)
  // ترجّع LocationModel (اسم + lat/lng) فنحفظه هنا ونكتب اسمه في الـ controller.
  // TODO(backend): الاسم المقروء ييجي من reverse geocoding (خدمة خرائط / backend)،
  // وللوجهة ممكن نقترح الجامعة من UserSession.universityName.
  LocationModel? _pickupPin;
  LocationModel? _destinationPin;

  /// اليوم المختار ← دقائق موعد الالتقاء، مرتبة حسب التاريخ.
  final SplayTreeMap<DateTime, int> _schedule = SplayTreeMap();

  int _seats = 3;
  bool _isPublishing = false;

  final _formKey = GlobalKey<FormState>();

  /// أخطاء الأيام / المقاعد تظهر فقط بعد محاولة Publish.
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    // إعادة البناء أثناء الكتابة حتى يتفعّل/يتعطّل زر Publish مباشرةً.
    _pickupController.addListener(_refresh);
    _destinationController.addListener(_refresh);
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  /// يبني المكان من النص المكتوب + إحداثيات الدبوس لو لسه مطابقة لنفس الاسم
  /// (لو السائق عدّل النص بعد اختيار الدبوس، الإحداثيات القديمة متتبعتش).
  LocationModel _placeFrom(String label, LocationModel? pin) {
    final String address = label.trim();
    final bool pinMatches = pin != null && pin.address.trim() == address;
    return LocationModel(
      address: address,
      latitude: pinMatches ? pin.latitude : null,
      longitude: pinMatches ? pin.longitude : null,
    );
  }

  // true لو النص الحالي في الحقل لسه هو نفس اسم الدبوس المختار
  bool _isPinned(TextEditingController controller, LocationModel? pin) =>
      _placeFrom(controller.text, pin).hasCoordinates;

  /// يفتح sheet اختيار المكان بالدبوس للانطلاق أو الوجهة، ويكتب الاسم في الحقل
  /// ويحفظ الإحداثيات في الـ state. الكتابة اليدوية في الحقل تفضل شغالة عادي.
  Future<void> _pickPlace({required bool isPickup}) async {
    _dismissKeyboard();
    // TODO(backend): هنا هتتفتح الخريطة الحقيقية بدل القائمة التجريبية.
    final LocationModel? place = await showPickLocationSheet(
      context,
      title: isPickup ? 'Pickup point' : 'Destination',
      subtitle: 'Choose a place on the map',
      places: isPickup
          ? PlaceService.instance.pickupSuggestions()
          : PlaceService.instance.destinationSuggestions(),
      selected: isPickup ? _pickupPin : _destinationPin,
    );
    _dismissKeyboard();
    if (place == null || !mounted) return; // اتقفلت من غير اختيار

    setState(() {
      if (isPickup) {
        _pickupPin = place;
        _pickupController.text = place.address; // الاسم المقروء في الحقل
      } else {
        _destinationPin = place;
        _destinationController.text = place.address;
      }
    });
  }

  /// يخفي الكيبورد. يُستدعى قبل وبعد كل sheet، لأن الـ sheet عند إغلاقها
  /// تعيد الـ focus لآخر حقل نصي إن لم نفعل ذلك.
  void _dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  bool get _seatsValid => _seats >= 1 && _seats <= _maxSeats;

  /// كل يوم التقاء يحمل موعدًا دائمًا، لذا "يوم واحد على الأقل بموعد"
  /// يعني ببساطة أن الـ schedule ليس فارغًا.
  bool get _isComplete =>
      _pickupError(_pickupController.text) == null &&
      _destinationError(_destinationController.text) == null &&
      _schedule.isNotEmpty &&
      _seatsValid;

  // إدخال بصيغة عنوان: حروف وأرقام ومسافات و , - . / فقط؛ ويجب أن يحتوي
  // على حرف واحد على الأقل؛ من 3 إلى 100 حرف.
  String? _pickupError(String? value) => Validators.location(
    value,
    fieldName: 'Pickup point',
    emptyMessage: 'Please enter a pickup point.',
  );

  // نفس القواعد، ويجب أن تختلف الوجهة عن نقطة الانطلاق.
  String? _destinationError(String? value) => Validators.location(
    value,
    fieldName: 'Destination',
    emptyMessage: 'Please enter a destination.',
    otherLocation: _pickupController.text,
  );

  /// يفتح sheet التقويم؛ يحتفظ بمواعيد الأيام التي بقيت مختارة، ويعطي
  /// الأيام الجديدة آخر موعد مستخدم.
  Future<void> _chooseDays() async {
    _dismissKeyboard();
    final Set<DateTime>? days = await showChooseDaysSheet(
      context,
      initialDays: _schedule.keys.toSet(),
    );
    _dismissKeyboard();
    if (days == null || !mounted) return; // أُغلقت الـ sheet بدون Done

    final int newDayTime = _schedule.isEmpty
        ? _defaultPickupMinutes
        : _schedule[_schedule.lastKey()]!;
    setState(() {
      _schedule.removeWhere((day, _) => !days.contains(day)); // حذف الأيام التي أُلغي اختيارها
      for (final day in days) {
        _schedule.putIfAbsent(day, () => newDayTime);
      }
    });
  }

  /// يفتح sheet الوقت لليوم [day]؛ ويمكن تطبيق الموعد على كل الأيام اختياريًا.
  Future<void> _pickTime(DateTime day) async {
    _dismissKeyboard();
    final PickTimeResult? result = await showPickTimeSheet(
      context,
      day: day,
      initialMinutes: _schedule[day]!,
      canApplyToAll: _schedule.length > 1,
    );
    _dismissKeyboard();
    if (result == null || !mounted) return;

    setState(() {
      if (result.applyToAllDays) {
        for (final key in _schedule.keys.toList()) {
          _schedule[key] = result.minutes;
        }
      } else {
        _schedule[day] = result.minutes;
      }
    });
  }

  Future<void> _publish() async {
    if (_isPublishing) return; // منع النشر المزدوج
    _dismissKeyboard();

    // نأخذها قبل الـ await حتى يكون استخدامها آمنًا بعد الـ pop.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    // بيانات ناقصة: نُبرز كل حقل ناقص بدلًا من النشر.
    setState(() => _submitted = true);
    final bool fieldsValid = _formKey.currentState!.validate();
    if (!fieldsValid || !_isComplete) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Please complete the highlighted fields to publish.'),
          ),
        );
      return;
    }

    setState(() => _isPublishing = true);

    // المكانين باسمهم + إحداثياتهم (لو فيه دبوس)
    final LocationModel pickup = _placeFrom(_pickupController.text, _pickupPin);
    final LocationModel destination = _placeFrom(
      _destinationController.text,
      _destinationPin,
    );

    try {
      // TODO(backend): النشر الحقيقي بيتم من خلال RideRepository (POST للـ API)؛
      // والـ backend / خدمة الـ AI ممكن تستخدم الإحداثيات لحساب المسافة والتكلفة
      // وترشيح الرحلة للطلاب القريبين من نقطة الانطلاق.
      // الحقول المبعوتة: الاسم دايمًا + lat/lng للمكان المتحدد بدبوس بس
      // (التفاصيل في RideModel.toJson).
      await widget.repository.publishRide(
        RideModel(
          pickupPoint: pickup.address,
          destination: destination.address,
          pickupLocation: pickup, // الاسم + الإحداثيات الاختيارية
          destinationLocation: destination,
          seats: _seats,
          days: [
            for (final entry in _schedule.entries)
              RideDayModel(date: entry.key, pickupMinutes: entry.value),
          ],
        ),
      );
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Your ride is published.')),
      );
      navigator.pop(); // الرجوع إلى Home
    } catch (error) {
      if (!mounted) return;
      setState(() => _isPublishing = false); // إعادة تفعيل النموذج للمحاولة مجددًا
      // رسالة الباك لو موجودة (مثلًا: بيانات العربية لسه تحت المراجعة)
      messenger.showSnackBar(
        SnackBar(
          content: Text(error is ApiException
              ? error.message
              : "Couldn't publish your ride. Try again."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double horizontalPadding = AppSizes.screenPadding(
      MediaQuery.sizeOf(context).width,
    );

    // منع الرجوع (Back) أثناء نشر الرحلة.
    return PopScope(
      canPop: !_isPublishing,
      child: Scaffold(
        backgroundColor: AppColors.beigeBackGroundColor,
        body: SafeArea(
          child: Center(
            // يحافظ على عرض مقروء للنموذج على الأجهزة اللوحية / القابلة للطي.
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: Column(
                children: [
                  // نموذج قابل للتمرير؛ وزر Publish بالأسفل يبقى ثابتًا.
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
                            const ScreenHeader(title: 'Create a ride'),
                            const SizedBox(height: AppSizes.spaceL + 4),

                            // نقطة الانطلاق والوجهة
                            const FormFieldLabel('Pickup point'),
                            AppInputField(
                              controller: _pickupController,
                              hintText: 'Area, street, or landmark',
                              enabled: !_isPublishing,
                              textInputAction: TextInputAction.next,
                              validator: _pickupError,
                              // زر الدبوس لاختيار المكان من الخريطة
                              suffixIcon: _PinButton(
                                label: 'Pick pickup point on map',
                                isPinned: _isPinned(
                                  _pickupController,
                                  _pickupPin,
                                ),
                                onPressed: _isPublishing
                                    ? null
                                    : () => _pickPlace(isPickup: true),
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceL),
                            const FormFieldLabel('Destination'),
                            AppInputField(
                              controller: _destinationController,
                              hintText: 'University, campus, or area',
                              enabled: !_isPublishing,
                              validator: _destinationError,
                              // زر الدبوس لاختيار الجامعة/الوجهة من الخريطة
                              suffixIcon: _PinButton(
                                label: 'Pick destination on map',
                                isPinned: _isPinned(
                                  _destinationController,
                                  _destinationPin,
                                ),
                                onPressed: _isPublishing
                                    ? null
                                    : () => _pickPlace(isPickup: false),
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceL),

                            // الأيام والمواعيد
                            const FormFieldLabel('Days & times'),
                            DaysSummaryCard(
                              days: _schedule.keys.toList(),
                              hasError: _submitted && _schedule.isEmpty,
                              onTap: _isPublishing ? () {} : _chooseDays,
                            ),
                            if (_submitted && _schedule.isEmpty)
                              const _FieldError(
                                'Please choose at least one day with a '
                                'pickup time.',
                              ),
                            if (_schedule.isNotEmpty) ...[
                              const SizedBox(height: AppSizes.spaceS + 2),
                              DayTimeList(
                                schedule: _schedule,
                                onTimeTap: (day) {
                                  if (!_isPublishing) _pickTime(day);
                                },
                              ),
                            ],
                            const SizedBox(height: AppSizes.spaceL),

                            // المقاعد
                            const FormFieldLabel('Seats offered'),
                            SeatsSelector(
                              value: _seats,
                              maxSeats: _maxSeats,
                              onChanged: (seats) {
                                if (!_isPublishing) {
                                  setState(() => _seats = seats);
                                }
                              },
                            ),
                            if (_submitted && !_seatsValid)
                              const _FieldError(
                                'Choose between 1 and $_maxSeats seats.',
                              ),
                            const SizedBox(height: AppSizes.spaceM),
                            const Text(
                              'Students in your area will see this ride once '
                              'you publish.',
                              style: AppStyles.cardSubtitle,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // الإجراء الأساسي مثبّت في الأسفل.
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      AppSizes.spaceS,
                      horizontalPadding,
                      AppSizes.spaceL,
                    ),
                    child: _isPublishing
                        ? const LoadingButton(label: 'Publishing…')
                        : _PublishButton(
                            isComplete: _isComplete,
                            onPressed: _publish,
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

/// زر CustomElevatedButton المشترك، يظهر باهتًا حتى يكتمل النموذج.
/// يبقى قابلًا للضغط حتى يُبرز الضغط على نموذج ناقص ما ينقصه
/// (دالة النشر لا تنشر أبدًا رحلة ناقصة).
class _PublishButton extends StatelessWidget {
  final bool isComplete;
  final VoidCallback onPressed;

  const _PublishButton({required this.isComplete, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      hint: isComplete ? null : 'Complete all fields to publish',
      child: AnimatedOpacity(
        opacity: isComplete ? 1 : 0.4,
        duration: const Duration(milliseconds: 150),
        child: CustomElevatedButton(text: 'Publish ride', onPressed: onPressed),
      ),
    );
  }
}

/// زر الدبوس في آخر حقلي الانطلاق والوجهة.
/// أيقونة مليانة = المكان متحدد بإحداثيات؛ فاضية = لسه مكتوب بس.
class _PinButton extends StatelessWidget {
  final String label;
  final bool isPinned;
  final VoidCallback? onPressed;

  const _PinButton({
    required this.label,
    required this.isPinned,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: label, // للـ accessibility وقارئ الشاشة
      onPressed: onPressed,
      icon: Icon(
        isPinned ? Icons.location_on : Icons.location_on_outlined,
        color: isPinned ? AppColors.darkGreenColor : AppColors.grayColor,
      ),
    );
  }
}

/// رسالة حمراء صغيرة تحت حقل ليس حقل إدخال نصي.
class _FieldError extends StatelessWidget {
  final String text;

  const _FieldError(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.spaceS, left: 4),
      child: Text(
        text,
        style: AppStyles.cardSubtitle.copyWith(color: AppColors.redColor),
      ),
    );
  }
}
