import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../domain/visit.dart';
import 'visits_controller.dart';

const _formInk = Color(0xFF183532);
const _formTeal = Color(0xFF3D7681);

class VisitFormScreen extends StatefulWidget {
  const VisitFormScreen({super.key, required this.controller});
  final VisitsController controller;
  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopName = TextEditingController();
  final _note = TextEditingController();
  VisitOutcome _outcome = VisitOutcome.sale;
  String? _photoPath;
  bool _saving = false;
  final _picker = ImagePicker();

  @override
  void dispose() { _shopName.dispose(); _note.dispose(); super.dispose(); }

  Future<void> _takePhoto() async {
    final picked = await _picker.pickImage(source: ImageSource.camera, imageQuality: 75, maxWidth: 1400);
    if (picked == null || !mounted) return;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/visit_photos');
    await dir.create(recursive: true);
    final saved = await File(picked.path).copy('${dir.path}/${DateTime.now().microsecondsSinceEpoch}.jpg');
    if (mounted) setState(() => _photoPath = saved.path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await widget.controller.addVisit(Visit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      shopName: _shopName.text.trim(), outcome: _outcome, note: _note.text.trim(),
      createdAt: DateTime.now(), photoPath: _photoPath,
    ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)), title: const Text('Log a visit', style: TextStyle(fontWeight: FontWeight.w800, color: _formInk)), centerTitle: false),
    body: SafeArea(child: Form(key: _formKey, child: ListView(padding: const EdgeInsets.fromLTRB(22, 12, 22, 24), children: [
      const Text('A quick field note', style: TextStyle(fontSize: 27, height: 1.1, fontWeight: FontWeight.w800, color: _formInk)),
      const SizedBox(height: 7), const Text('Your visit is saved on this phone first.', style: TextStyle(color: Color(0xFF75817D), fontSize: 15)),
      const SizedBox(height: 28), _label('SHOP NAME'), const SizedBox(height: 9),
      TextFormField(controller: _shopName, textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next, decoration: const InputDecoration(hintText: 'e.g. Green Basket Market', prefixIcon: Icon(Icons.storefront_outlined)), validator: (value) => value == null || value.trim().isEmpty ? 'Enter the shop name' : null),
      const SizedBox(height: 22), _label('VISIT OUTCOME'), const SizedBox(height: 9),
      ...VisitOutcome.values.map((value) => _OutcomeOption(value: value, selected: _outcome == value, onTap: () => setState(() => _outcome = value))),
      const SizedBox(height: 14), _label('NOTE  ·  OPTIONAL'), const SizedBox(height: 9),
      TextFormField(controller: _note, maxLines: 4, maxLength: 240, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(hintText: 'What should you remember about this visit?')),
      const SizedBox(height: 8), _label('SHOP FRONT  ·  OPTIONAL'), const SizedBox(height: 9),
      InkWell(onTap: _takePhoto, borderRadius: BorderRadius.circular(16), child: Container(height: 120, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EAE8))), child: _photoPath == null ? const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add_a_photo_outlined, color: _formTeal), SizedBox(width: 9), Text('Take a shop-front photo', style: TextStyle(fontWeight: FontWeight.w600, color: _formInk))]) : ClipRRect(borderRadius: BorderRadius.circular(15), child: Stack(fit: StackFit.expand, children: [Image.file(File(_photoPath!), fit: BoxFit.cover), Positioned(right: 8, top: 8, child: IconButton.filled(onPressed: () => setState(() => _photoPath = null), icon: const Icon(Icons.close), style: IconButton.styleFrom(backgroundColor: Colors.white)))])))),
      const SizedBox(height: 24),
      SizedBox(height: 54, child: FilledButton.icon(onPressed: _saving ? null : _save, style: FilledButton.styleFrom(backgroundColor: _formInk, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check), label: Text(_saving ? 'Saving visit…' : 'Save visit', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)))),
      const SizedBox(height: 10), const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.lock_outline, size: 14, color: Color(0xFF89938F)), SizedBox(width: 5), Text('Saved securely on this device', style: TextStyle(fontSize: 12, color: Color(0xFF89938F)))]),
    ]))),
  );

  Widget _label(String text) => Text(text, style: const TextStyle(fontSize: 11, letterSpacing: 1.3, fontWeight: FontWeight.w800, color: _formInk));
}

class _OutcomeOption extends StatelessWidget {
  const _OutcomeOption({required this.value, required this.selected, required this.onTap});
  final VisitOutcome value; final bool selected; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final icon = switch (value) { VisitOutcome.sale => Icons.check_circle_outline, VisitOutcome.followUp => Icons.event_repeat, VisitOutcome.noSale => Icons.remove_circle_outline };
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14), child: AnimatedContainer(duration: const Duration(milliseconds: 120), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13), decoration: BoxDecoration(color: selected ? const Color(0xFFEAF3F0) : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: selected ? _formTeal : const Color(0xFFE5EAE8), width: selected ? 1.5 : 1)), child: Row(children: [Icon(icon, color: selected ? _formTeal : const Color(0xFF89938F)), const SizedBox(width: 11), Expanded(child: Text(value.label, style: TextStyle(fontWeight: FontWeight.w700, color: selected ? _formInk : const Color(0xFF596661)))), if (selected) const Icon(Icons.check, size: 18, color: _formTeal)]))));
  }
}
