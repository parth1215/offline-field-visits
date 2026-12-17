import 'package:material_ui/material_ui.dart';
import 'visits_controller.dart';
import 'visits_list_screen.dart';

class VisitsApp extends StatefulWidget {
  const VisitsApp({super.key, this.controller});
  final VisitsController? controller;
  @override
  State<VisitsApp> createState() => _VisitsAppState();
}

class _VisitsAppState extends State<VisitsApp> {
  late final VisitsController controller;
  late final bool ownsController;
  @override
  void initState() {
    super.initState();
    ownsController = widget.controller == null;
    controller = widget.controller ?? VisitsController();
    controller.initialize();
  }
  @override
  void dispose() {
    if (ownsController) controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Field Notes',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF6F8F7),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3D7681)),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xFFF6F8F7), surfaceTintColor: Colors.transparent),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFE5EAE8))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF3D7681), width: 1.5)),
      ),
    ),
    home: VisitsListScreen(controller: controller),
  );
}
