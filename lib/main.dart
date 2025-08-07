import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/vad/vad_screen.dart';
import 'shared/providers/vad_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SpiderVadApp());
}

class SpiderVadApp extends StatelessWidget {
  const SpiderVadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => VadProvider(),
      child: MaterialApp(
        title: 'Spider VAD',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const VadScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
