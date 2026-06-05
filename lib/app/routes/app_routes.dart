part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const LOGIN = _Paths.LOGIN;
  static const UNAUTHORIZED = _Paths.UNAUTHORIZED;
  static const GPS_TRACKING = _Paths.GPS_TRACKING;
}

abstract class _Paths {
  _Paths._();
  static const LOGIN = '/login';
  static const UNAUTHORIZED = '/unauthorized';
  static const GPS_TRACKING = '/gps-tracking';
}
