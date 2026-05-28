import 'package:get/get.dart';
import '../pages/home_page.dart';
import 'app_routes.dart';

class AppPages {
  static final List<GetPage<dynamic>> pages = [
    GetPage(name: Routes.home, page: () => const HomePage()),
  ];
}
