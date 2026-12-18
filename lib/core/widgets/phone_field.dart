import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// One country the phone field can prefix.
class PhoneCountry {
  const PhoneCountry(this.code, this.name, this.dial);

  /// ISO code, also the flag emoji source.
  final String code;

  /// Arabic name, as the list shows it.
  final String name;

  /// Dial code without the plus.
  final String dial;

  String get flag => String.fromCharCodes(
        code.codeUnits.map((int unit) => 0x1F1E6 + (unit - 0x41)),
      );
}

/// Egypt first because that is where the company signs up; the rest follow in
/// the order a sales team is most likely to need them.
const List<PhoneCountry> kPhoneCountries = <PhoneCountry>[
  PhoneCountry('EG', 'مصر', '20'),
  PhoneCountry('SA', 'السعودية', '966'),
  PhoneCountry('AE', 'الإمارات', '971'),
  PhoneCountry('KW', 'الكويت', '965'),
  PhoneCountry('QA', 'قطر', '974'),
  PhoneCountry('BH', 'البحرين', '973'),
  PhoneCountry('OM', 'عمان', '968'),
  PhoneCountry('JO', 'الأردن', '962'),
  PhoneCountry('LB', 'لبنان', '961'),
  PhoneCountry('IQ', 'العراق', '964'),
  PhoneCountry('PS', 'فلسطين', '970'),
  PhoneCountry('SY', 'سوريا', '963'),
  PhoneCountry('YE', 'اليمن', '967'),
  PhoneCountry('SD', 'السودان', '249'),
  PhoneCountry('LY', 'ليبيا', '218'),
  PhoneCountry('TN', 'تونس', '216'),
  PhoneCountry('DZ', 'الجزائر', '213'),
  PhoneCountry('MA', 'المغرب', '212'),
  PhoneCountry('MR', 'موريتانيا', '222'),
  PhoneCountry('TR', 'تركيا', '90'),
  PhoneCountry('GB', 'بريطانيا', '44'),
  PhoneCountry('DE', 'ألمانيا', '49'),
  PhoneCountry('FR', 'فرنسا', '33'),
  PhoneCountry('US', 'أمريكا', '1'),
  PhoneCountry('CA', 'كندا', '1'),
];

/// A phone field with the country code attached to it.
///
/// The owner types the local number only; the field hands the rest of the app
/// the number in E.164 (`+201023117751`), which is what the server stores. It
/// sits inside the same rounded box as every other field, so the design does not
/// change — the code is a tappable prefix inside the field.
class PhoneField extends StatefulWidget {
  const PhoneField({
    required this.label,
    required this.controller,
    this.onChanged,
    this.initialCountry,
    this.hint,
    this.height = 44,
    this.labelGap = 8,
    super.key,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final PhoneCountry? initialCountry;
  final String? hint;
  final double height;
  final double labelGap;

  /// The number as E.164, or an empty string while nothing is typed.
  static String toE164(PhoneCountry country, String local) {
    final String digits = local.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    final String national = digits.startsWith('0') ? digits.substring(1) : digits;
    return '+${country.dial}$national';
  }

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  late PhoneCountry _country = widget.initialCountry ?? kPhoneCountries.first;

  void _emit() => widget.onChanged?.call(PhoneField.toE164(_country, widget.controller.text));

  Future<void> _pickCountry() async {
    final PhoneCountry? picked = await showModalBottomSheet<PhoneCountry>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (BuildContext context) => _CountrySheet(selected: _country),
    );
    if (picked != null && picked.code != _country.code) {
      setState(() => _country = picked);
      _emit();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(widget.label, style: AppTypography.label),
        SizedBox(height: widget.labelGap),
        Container(
          height: widget.height,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.fieldBorder,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              InkWell(
                onTap: _pickCountry,
                borderRadius: AppRadius.fieldBorder,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
                  child: Row(
                    children: <Widget>[
                      Text(
                        '+${_country.dial}',
                        style: AppTypography.bodyStrong.copyWith(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: AppColors.border,
              ),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  keyboardType: TextInputType.phone,
                  onChanged: (_) => _emit(),
                  style: AppTypography.bodyStrong.copyWith(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: widget.hint,
                    hintStyle: AppTypography.body.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The country list: searchable by name (Arabic or the ISO code) or by dial code.
class _CountrySheet extends StatefulWidget {
  const _CountrySheet({required this.selected});

  final PhoneCountry selected;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<PhoneCountry> get _matches {
    final String q = _query.trim().toLowerCase();
    if (q.isEmpty) return kPhoneCountries;
    return kPhoneCountries.where((PhoneCountry c) {
      return c.name.contains(_query.trim()) ||
          c.code.toLowerCase().contains(q) ||
          c.dial.contains(q.replaceAll('+', ''));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<PhoneCountry> rows = _matches;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'كود الدولة',
              style: AppTypography.bodyStrong.copyWith(fontSize: 14, color: AppColors.textPrimary),
            ),
            const SizedBox(height: 10),
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: AppRadius.fieldBorder,
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.search_rounded, size: 18, color: AppColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onChanged: (String value) => setState(() => _query = value),
                      style: AppTypography.body.copyWith(fontSize: 13, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: 'دوّر بالاسم أو الكود',
                        hintStyle: AppTypography.body.copyWith(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: rows.length,
                separatorBuilder: (BuildContext context, int index) =>
                    Divider(height: 1, color: AppColors.border),
                itemBuilder: (BuildContext context, int index) {
                  final PhoneCountry country = rows[index];
                  final bool isSelected = country.code == widget.selected.code;
                  return ListTile(
                    dense: true,
                    onTap: () => Navigator.of(context).pop(country),
                    title: Text(
                      country.name,
                      style: AppTypography.bodyStrong.copyWith(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          '+${country.dial}',
                          style: AppTypography.body.copyWith(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (isSelected) ...<Widget>[
                          const SizedBox(width: 6),
                          Icon(Icons.check_rounded, size: 16, color: AppColors.secondary),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
