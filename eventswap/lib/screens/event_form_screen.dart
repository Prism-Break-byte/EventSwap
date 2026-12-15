import 'package:flutter/material.dart';
import '../models/event.dart';
import '../services/event_service.dart';
import '../services/storage_service.dart';
import '../theme.dart';
import '../widgets/event_image.dart';

/// Ura v formatu HH:mm, npr. 19:00. Ura je obvezna.
final _timeRe = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.existing});
  final EventItem? existing;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  final _service = EventService();
  final _storage = StorageService();
  final _formKey = GlobalKey<FormState>();

  late final _day = TextEditingController(text: widget.existing?.day);
  late final _year = TextEditingController(text: widget.existing?.year);
  late final _time = TextEditingController(text: widget.existing?.time);
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _venue = TextEditingController(text: widget.existing?.venue);
  late final _price = TextEditingController(text: widget.existing?.price.toString());

  String? _month; // "1".."12"
  String? _newImage; // nova slika kot zapis data:image/...;base64,...
  bool _removeImage = false; // pri urejanju: staro sliko smo odstranili
  bool _busy = false;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    // Stare vnose ("jun", "12") pretvorimo v številko meseca, da se izbere pravi element v seznamu.
    final m = monthNumber(widget.existing?.month ?? '');
    if (m != 0) _month = '$m';
  }

  @override
  void dispose() {
    for (final c in [_day, _year, _time, _title, _venue, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickImage() async {
    setState(() => _busy = true);
    try {
      final uri = await _storage.pickAsDataUri();
      if (uri == null || !mounted) return;
      if (uri.length > maxImageChars) {
        _snack('Slika je prevelika. Izberi manjšo ali bolj preprosto sliko.');
        return;
      }
      setState(() {
        _newImage = uri;
        _removeImage = false;
      });
    } catch (e) {
      _snack('Slike ni bilo mogoče prebrati: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickTime() async {
    final m = _timeRe.firstMatch(_time.text.trim());
    final picked = await showTimePicker(
      context: context,
      initialTime: m == null
          ? const TimeOfDay(hour: 20, minute: 0)
          : TimeOfDay(hour: int.parse(m.group(1)!), minute: int.parse(m.group(2)!)),
    );
    if (picked == null) return;
    final hh = picked.hour.toString().padLeft(2, '0');
    final mm = picked.minute.toString().padLeft(2, '0');
    _time.text = '$hh:$mm';
  }

  String? _required(String? v) => (v == null || v.trim().isEmpty) ? 'Obvezno polje' : null;

  String? _dayValid(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    return (n == null || n < 1 || n > 31) ? 'Dan med 1 in 31' : null;
  }

  String? _yearValid(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    return (n == null || n < 2000 || n > 2100) ? 'Npr. 2027' : null;
  }

  String? _timeValid(String? v) => _timeRe.hasMatch(v?.trim() ?? '') ? null : 'Izberi uro';

  String? _priceValid(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    return (n == null || n < 0) ? 'Vpiši celo število' : null;
  }

  /// Preveri datum po tem, ko so posamezna polja že veljavna. Vrne napako ali null.
  String? _dateError() {
    final date = parseEventDate(_day.text, _month ?? '', _year.text);
    if (date == null) return 'Datum ne obstaja. Preveri dan, mesec in leto.';
    final today = DateTime.now();
    if (date.isBefore(DateTime(today.year, today.month, today.day))) {
      return 'Datum dogodka je v preteklosti.';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final dateError = _dateError();
    if (dateError != null) {
      _snack(dateError);
      return;
    }

    setState(() => _busy = true);
    try {
      // Slika je že zapisana kot besedilo, zato jo shranimo kar skupaj z dokumentom.
      final imageData = _newImage ?? (_removeImage ? '' : (widget.existing?.imageUrl ?? ''));

      final item = EventItem(
        id: widget.existing?.id ?? '',
        ownerId: widget.existing?.ownerId ?? '',
        ownerEmail: widget.existing?.ownerEmail ?? '',
        day: _day.text.trim(),
        month: _month!,
        year: _year.text.trim(),
        time: _time.text.trim(),
        title: _title.text.trim(),
        venue: _venue.text.trim(),
        price: int.parse(_price.text.trim()),
        sold: widget.existing?.sold ?? false,
        imageUrl: imageData,
      );

      if (_editing) {
        await _service.update(item.id, item);
      } else {
        await _service.create(item);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      _snack('Napaka pri shranjevanju: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _imageBox() {
    final current = _newImage ?? (_removeImage ? '' : (widget.existing?.imageUrl ?? ''));
    final hasImage = current.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: _busy ? null : _pickImage,
            child: Container(
              height: 160,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.line),
              ),
              child: hasImage
                  ? EventImage(url: current)
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_photo_alternate_outlined, color: AppColors.muted, size: 32),
                          const SizedBox(height: 6),
                          Text(
                            'Dodaj sliko (neobvezno)',
                            style: manrope(size: 14, weight: FontWeight.w600, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Slika je vidna vsem. Na vstopnici zakrij črtno kodo.',
                  style: manrope(size: 12, color: AppColors.muted),
                ),
              ),
              if (hasImage)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                            _newImage = null;
                            _removeImage = true;
                          }),
                  child: const Text('Odstrani'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController c, {
    String? hint,
    IconData? icon,
    TextInputType? keyboard,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: manrope(size: 13, weight: FontWeight.w700)),
            const SizedBox(height: 6),
            TextFormField(
              controller: c,
              keyboardType: keyboard,
              validator: validator,
              readOnly: readOnly,
              onTap: onTap,
              style: manrope(size: 16),
              decoration: fieldDecoration(
                hint: hint,
                icon: icon,
                fill: AppColors.surface,
                border: AppColors.line,
              ),
            ),
          ],
        ),
      );

  Widget _monthDropdown() => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Mesec', style: manrope(size: 13, weight: FontWeight.w700)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _month,
              isExpanded: true,
              hint: Text('Izberi', style: manrope(size: 16, color: AppColors.muted)),
              decoration: fieldDecoration(fill: AppColors.surface, border: AppColors.line),
              style: manrope(size: 16),
              items: [
                for (var i = 1; i <= 12; i++)
                  DropdownMenuItem(value: '$i', child: Text(monthDisplay('$i'))),
              ],
              validator: (v) => v == null ? 'Izberi mesec' : null,
              onChanged: (v) => setState(() => _month = v),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          elevation: 0,
          foregroundColor: AppColors.ink,
          title: Text(
            _editing ? 'Uredi dogodek' : 'Nov dogodek',
            style: manrope(size: 18, weight: FontWeight.w800),
          ),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _imageBox(),
                Row(children: [
                  Expanded(
                    child: _field('Dan', _day,
                        hint: '12', keyboard: TextInputType.number, validator: _dayValid),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _monthDropdown()),
                ]),
                Row(children: [
                  Expanded(
                    child: _field('Leto', _year,
                        hint: '2027', keyboard: TextInputType.number, validator: _yearValid),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(
                      'Ura',
                      _time,
                      hint: 'Izberi',
                      icon: Icons.schedule,
                      readOnly: true,
                      onTap: _busy ? null : _pickTime,
                      validator: _timeValid,
                    ),
                  ),
                ]),
                _field('Naziv dogodka', _title, hint: 'npr. Festival Ljubljana', validator: _required),
                _field('Lokacija', _venue, hint: 'npr. Križanke, Ljubljana', validator: _required),
                _field('Cena (€)', _price,
                    hint: 'npr. 35', keyboard: TextInputType.number, validator: _priceValid),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.stub,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    textStyle: manrope(size: 16, weight: FontWeight.w700),
                  ),
                  child: _busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(_editing ? 'Shrani spremembe' : 'Objavi vstopnico'),
                ),
              ],
            ),
          ),
        ),
      );
}
