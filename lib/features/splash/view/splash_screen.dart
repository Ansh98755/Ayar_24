import 'package:ayar_app/ui/ayar_material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Image.asset(
        width: double.infinity,
        height: double.infinity,
        'assets/images/splash.gif',
        fit: BoxFit.cover,
      ),
    );
  }
}
