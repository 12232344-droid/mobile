import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'state/store_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const GiftStoreApp());
}

class GiftStoreApp extends StatefulWidget {
  final StoreState? storeState;

  const GiftStoreApp({super.key, this.storeState});

  @override
  State<GiftStoreApp> createState() => _GiftStoreAppState();
}

class _GiftStoreAppState extends State<GiftStoreApp> {
  late final StoreState _storeState;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.storeState == null;
    _storeState = widget.storeState ?? StoreState();
  }

  @override
  void dispose() {
    if (_ownsState) {
      _storeState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      storeState: _storeState,
      child: MaterialApp(
        title: 'Gift Store',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
