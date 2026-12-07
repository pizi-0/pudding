import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:go_transitions/go_transitions.dart';
import 'package:pudding/screens/auth/auth_provider.dart';
import 'package:pudding/screens/auth/auth_screen.dart';
import 'package:pudding/screens/detail_screens/collection_detail/collection_detail_screen.dart';
import 'package:pudding/screens/detail_screens/folder_detail/folder_detail_screen.dart';
import 'package:pudding/screens/detail_screens/movie_detail/movies_detail_screen.dart';
import 'package:pudding/screens/home/home.dart';
import 'package:pudding/screens/library/library_detail_screen.dart';
import 'package:pudding/screens/splash/splash.dart';
import 'package:pudding/screens/detail_screens/tvshow_detail/tvshow_detail.dart';

final routeProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    redirect: (context, state) {
      final authState = ref.watch(authStateProvider);

      final matchedLocation = state.matchedLocation;

      switch (authState) {
        case .authd:
          if (matchedLocation == '/login' || matchedLocation == '/splash') {
            return '/';
          }
          return null;
        case .unauthd:
          return '/login';
        default:
          return '/splash';
      }
    },
    initialLocation: '/splash',

    routes: [
      GoRoute(
        name: 'Splash',
        path: '/splash',
        builder: (context, state) => Splash(),
        pageBuilder: GoTransitions.fade.call,
      ),
      GoRoute(
        name: 'Login',
        path: '/login',
        builder: (context, state) => AuthScreen(),
        pageBuilder: GoTransitions.fade.call,
      ),
      GoRoute(
        name: 'Home',
        path: '/',
        builder: (context, state) => Home(),
        pageBuilder: GoTransitions.fade.call,
      ),
      GoRoute(
        path: '/library/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'];

          return LibraryDetail(id: id);
        },
        pageBuilder: GoTransitions.fade.call,
      ),
      GoRoute(
        name: 'TvShow details',
        path: '/show/:showId',
        builder: (context, state) => TvshowDetail(
          id: state.pathParameters['showId']!,
        ),
        pageBuilder: GoTransitions.fade.call,
      ),
      GoRoute(
        name: 'Movie details',
        path: '/movie/:movieId',
        builder: (context, state) => MovieDetailScreen(
          id: state.pathParameters['movieId']!,
        ),
        pageBuilder: GoTransitions.fade.call,
      ),
      GoRoute(
        name: 'Home video and photo details',
        path: '/homeVideo/:id',
        builder: (context, state) => FolderDetailScreen(
          id: state.pathParameters['id']!,
        ),
        pageBuilder: GoTransitions.fade.call,
      ),
      GoRoute(
        name: 'Collection details',
        path: '/collection/:collectionId',
        builder: (context, state) => CollectionDetailScreen(
          id: state.pathParameters['collectionId']!,
        ),
        pageBuilder: GoTransitions.fade.call,
      ),
      // StatefulShellRoute(
      //   builder: (context, state, navigationShell) => navigationShell,
      //   navigatorContainerBuilder: (context, navigationShell, children) =>
      //       MainNavigationShell(
      //         navigationShell: navigationShell,
      //         children: children,
      //       ),
      //   branches: [
      //     StatefulShellBranch(
      //       routes: [
      //         GoRoute(
      //           name: 'Home',
      //           path: '/',
      //           builder: (context, state) => Home(),
      //         ),
      //       ],
      //     ),
      //     // StatefulShellBranch(
      //     //   routes: [
      //     //     GoRoute(
      //     //       name: 'Library',
      //     //       path: '/library',
      //     //       builder: (context, state) => Library(),
      //     //       routes: [
      //     //         GoRoute(
      //     //           path: ':id',
      //     //           builder: (context, state) {
      //     //             final id = state.pathParameters['id'];

      //     //             return LibraryDetail(id: id);
      //     //           },
      //     //           pageBuilder: GoTransitions.fade.call,
      //     //         ),
      //     //       ],
      //     //     ),
      //     //   ],
      //     // ),
      //     StatefulShellBranch(
      //       routes: [
      //         GoRoute(
      //           name: 'Settings',
      //           path: '/settings',
      //           builder: (context, state) => Settings(),
      //         ),
      //       ],
      //     ),
      //     StatefulShellBranch(
      //       routes: [
      //         GoRoute(
      //           name: 'User',
      //           path: '/user',
      //           builder: (context, state) => Settings(),
      //         ),
      //       ],
      //     ),
      //   ],
      // ),
    ],
  ),
);
