import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'native.dart';
import 'screens/home_screen.dart';
import 'screens/intro_screen.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final settings = await Native.settings();
  final access = await Native.access();
  runApp(PawApp(store: Store(settings, access)));
}

class PawApp extends StatelessWidget {
  const PawApp({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawSD',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: ListenableBuilder(
        listenable: store,
        builder: (context, _) => store.settings.onboarded
            ? HomeScreen(store: store)
            : IntroScreen(store: store),
      ),
    );
  }
}
