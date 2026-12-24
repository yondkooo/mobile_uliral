import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/parcel_repository.dart';
import '../models/app_user.dart';
import '../providers/admin_parcels_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/my_parcels_provider.dart';
import '../providers/new_parcel_provider.dart';
import '../providers/parcel_detail_provider.dart';
import '../screens/admin_home_screen.dart';
import '../screens/admin_parcel_screen.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/home_screen.dart';
import '../screens/parcel_detail_screen.dart';
import '../screens/parcel_form_screen.dart';

String homeFor(AppUser user) => user.isAdmin ? '/admin' : '/home';

/// Зам бүр дээр ажиллах хамгаалалт. null = зөвшөөрнө, эс бөгөөс очих зам.
///   нэвтрээгүй         → зөвхөн /login, /register
///   хэрэглэгч          → зөвхөн /home...
///   админ              → зөвхөн /admin...
String? guardRedirect(AppUser? user, String path) {
  if (user == null) {
    return path == '/login' || path == '/register' ? null : '/login';
  }
  final home = homeFor(user);
  return path == home || path.startsWith('$home/') ? null : home;
}

///   /login, /register
///   /home                     хэрэглэгчийн нүүр
///   /home/new                 ачаа нэмэх
///   /home/parcel/:id          дэлгэрэнгүй
///   /home/parcel/:id/edit     засах
///   /admin                    админы нүүр
///   /admin/parcel/:id         жин, төлөв
GoRouter createRouter(AuthProvider auth, {String initialLocation = '/login'}) {
  ChangeNotifierProvider<ParcelDetailProvider> withDetail(GoRouterState state, Widget child) =>
      ChangeNotifierProvider(
        create: (context) => ParcelDetailProvider(
          context.read<ParcelRepository>(),
          auth.user!,
          int.tryParse(state.pathParameters['id'] ?? '') ?? -1,
        )..load(),
        child: child,
      );

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: auth,
    redirect: (context, state) => guardRedirect(auth.user, state.uri.path),
    // Байхгүй зам → нүүр рүү (нэвтрээгүй бол redirect нь /login руу илгээнэ).
    onException: (context, state, router) =>
        router.go(auth.user == null ? '/login' : homeFor(auth.user!)),
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(
        path: '/home',
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) =>
              MyParcelsProvider(context.read<ParcelRepository>(), auth.user!)..load(),
          child: const HomeScreen(),
        ),
        routes: [
          GoRoute(
            path: 'new',
            builder: (context, state) => ChangeNotifierProvider(
              create: (context) =>
                  NewParcelProvider(context.read<ParcelRepository>(), auth.user!),
              child: const NewParcelScreen(),
            ),
          ),
          GoRoute(
            path: 'parcel/:id',
            builder: (context, state) => withDetail(state, const ParcelDetailScreen()),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) => withDetail(state, const EditParcelScreen()),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => ChangeNotifierProvider(
          create: (context) =>
              AdminParcelsProvider(context.read<ParcelRepository>(), auth.user!)..load(),
          child: const AdminHomeScreen(),
        ),
        routes: [
          GoRoute(
            path: 'parcel/:id',
            builder: (context, state) => withDetail(state, const AdminParcelScreen()),
          ),
        ],
      ),
    ],
  );
}
