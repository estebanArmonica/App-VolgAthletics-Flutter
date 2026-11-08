import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/encargado/presentation/screens/encargado_home_screen.dart';
import '../../features/asistencia/presentation/screens/asistencia_screen.dart';
import '../../features/clases/presentation/screens/programar_clase_screen.dart';
import '../../features/pagos/presentation/screens/pagos_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/encargado/home',
      builder: (context, state) => const EncargadoHomeScreen(),
    ),
    GoRoute(
      path: '/asistencia',
      builder: (context, state) => const AsistenciaScreen(),
    ),
    GoRoute(
      path: '/clases/programar',
      builder: (context, state) => const ProgramarClaseScreen(),
    ),
    GoRoute(
      path: '/apoderado/pagos',
      builder: (context, state) => const PagosScreen(),
    ),
    // se agregan las demas rutas correspondientes de cada pages por rol
  ],
);