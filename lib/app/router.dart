import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:alma/app/router_pages.dart';
import 'package:alma/ui/menu/main_menu_screen.dart';
import 'package:alma/ui/menu/save_slots_screen.dart';
import 'package:alma/ui/menu/create_soul_screen.dart';
import 'package:alma/ui/menu/achievements_screen.dart';
import 'package:alma/ui/soul/soul_home_screen.dart';
import 'package:alma/ui/soul/life_selection_screen.dart';
import 'package:alma/ui/soul/soul_subjects_screen.dart';
import 'package:alma/ui/soul/nirvana_screen.dart';
import 'package:alma/ui/soul/game_over_screen.dart';
import 'package:alma/ui/soul/past_lives_summary_screen.dart';
import 'package:alma/ui/soul/past_life_detail_screen.dart';
import 'package:alma/ui/life/life_shell_screen.dart';
import 'package:alma/ui/life/store_placeholder_screen.dart';
import 'package:alma/ui/life/life_summary_screen.dart';
import 'package:alma/ui/menu/settings_screen.dart';
import 'package:alma/ui/debug/main_debug_screen.dart';
import 'package:alma/ui/debug/events_debug_screen.dart';
import 'package:alma/ui/debug/health_debug_screen.dart';
import 'package:alma/ui/debug/work_debug_screen.dart';
import 'package:alma/ui/debug/education_debug_screen.dart';
import 'package:alma/ui/debug/social_debug_screen.dart';
import 'package:alma/ui/debug/soul_debug_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    // The menu is under every other screen, however it was opened.
    GoRoute(
      path: '/',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return buildPageWithSwipeBack(state, const MainMenuScreen());
      },
      routes: <RouteBase>[
        GoRoute(
          path: 'create-soul',
          pageBuilder: (BuildContext context, GoRouterState state) {
            return buildPageWithSwipeBack(state, const CreateSoulScreen());
          },
        ),
        GoRoute(
          path: 'save-slots',
          pageBuilder: (BuildContext context, GoRouterState state) {
            return buildPageWithSwipeBack(state, const SaveSlotsScreen());
          },
        ),
        GoRoute(
          path: 'achievements',
          pageBuilder: (BuildContext context, GoRouterState state) {
            return buildPageWithSwipeBack(state, const AchievementsScreen());
          },
        ),
        GoRoute(
          path: 'settings',
          pageBuilder: (BuildContext context, GoRouterState state) {
            return buildPageWithSwipeBack(state, const SettingsScreen());
          },
        ),
        GoRoute(
          path: 'soul',
          pageBuilder: (BuildContext context, GoRouterState state) {
            return buildPageWithSwipeBack(state, const SoulHomeScreen());
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'choose-life',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(
                  state,
                  const LifeSelectionScreen(),
                );
              },
            ),
            GoRoute(
              path: 'subjects',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(
                  state,
                  const SoulSubjectsScreen(),
                );
              },
            ),
            GoRoute(
              path: 'nirvana',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(state, const NirvanaScreen());
              },
            ),
            GoRoute(
              path: 'game-over',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(state, const GameOverScreen());
              },
            ),
            GoRoute(
              path: 'life-summary',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(state, const LifeSummaryScreen());
              },
            ),
            GoRoute(
              path: 'past-lives',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(
                  state,
                  const PastLivesSummaryScreen(),
                );
              },
              routes: <RouteBase>[
                GoRoute(
                  path: ':lifeId',
                  pageBuilder: (BuildContext context, GoRouterState state) {
                    final String? lifeId = state.pathParameters['lifeId'];
                    if (lifeId == null) {
                      return buildPageWithSwipeBack(
                        state,
                        const PastLivesSummaryScreen(),
                      );
                    }
                    return buildPageWithSwipeBack(
                      state,
                      PastLifeDetailScreen(lifeId: lifeId),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'life',
          pageBuilder: (BuildContext context, GoRouterState state) {
            return buildPageWithSwipeBack(state, const LifeShellScreen());
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'store',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(
                  state,
                  const StorePlaceholderScreen(),
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: 'debug',
          pageBuilder: (BuildContext context, GoRouterState state) {
            return buildPageWithSwipeBack(state, const MainDebugScreen());
          },
          routes: <RouteBase>[
            GoRoute(
              path: 'events',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(state, const EventsDebugScreen());
              },
            ),
            GoRoute(
              path: 'health',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(state, const HealthDebugScreen());
              },
            ),
            GoRoute(
              path: 'work',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(state, const WorkDebugScreen());
              },
            ),
            GoRoute(
              path: 'education',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(
                  state,
                  const EducationDebugScreen(),
                );
              },
            ),
            GoRoute(
              path: 'social',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(state, const SocialDebugScreen());
              },
            ),
            GoRoute(
              path: 'soul',
              pageBuilder: (BuildContext context, GoRouterState state) {
                return buildPageWithSwipeBack(state, const SoulDebugScreen());
              },
            ),
          ],
        ),
      ],
    ),
  ],
);
