import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../generated/l10n/app_localizations.dart';
import '../providers/profile_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/route_provider.dart';
import '../providers/theme_provider.dart';
import '../models/profile_models.dart';
import '../widgets/grade_statistics_chart.dart';
import '../widgets/performance_summary_card.dart';
import '../widgets/ticks_list.dart';
import '../widgets/send_badge.dart';
import '../widgets/likes_list.dart';
import '../widgets/projects_list.dart';
import '../widgets/language_selector.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/empty_state_display.dart';
import '../widgets/weekly_update_dialog.dart';
import '../themes/seasonal_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileProvider>().loadProfile();
    });
  }

  void _refreshProfileData() {
    if (mounted) {
      context.read<ProfileProvider>().loadProfile();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _promptEditNickname(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final authProvider = context.read<AuthProvider>();
    final controller = TextEditingController(
      text: authProvider.currentUser?.nickname ?? '',
    );
    String? errorText;
    bool isSubmitting = false;

    bool validate(String value) {
      final trimmedValue = value.trim();
      if (trimmedValue.isEmpty) {
        errorText = l10n.pleaseEnterNickname;
        return false;
      }
      if (trimmedValue.length < 3 || trimmedValue.length > 100) {
        errorText = l10n.nicknameLength;
        return false;
      }
      final disallowedPattern = RegExp(r'[<>]|[\x00-\x1F\x7F]');
      if (disallowedPattern.hasMatch(trimmedValue)) {
        errorText = l10n.nicknameFormat;
        return false;
      }
      errorText = null;
      return true;
    }

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setState) {
          return AlertDialog(
            title: Text(l10n.editNickname),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    labelText: l10n.nickname,
                    prefixIcon: const Icon(Icons.person_outline),
                    errorText: errorText,
                  ),
                  onChanged: (v) => setState(() {
                    validate(v);
                  }),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed:
                    isSubmitting ? null : () => Navigator.of(ctx).pop(false),
                child: Text(l10n.cancel),
              ),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        final value = controller.text.trim();
                        if (!validate(value)) {
                          setState(() {});
                          return;
                        }
                        setState(() {
                          isSubmitting = true;
                        });
                        final ok = await authProvider.updateNickname(value);
                        if (!ctx.mounted) return;
                        if (ok) {
                          Navigator.of(ctx).pop(true);
                        } else {
                          setState(() {
                            isSubmitting = false;
                            errorText =
                                authProvider.errorMessage ?? l10n.updateFailed;
                          });
                        }
                      },
                child: Text(l10n.save),
              ),
            ],
          );
        });
      },
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.nicknameUpdated)),
      );
      // No need to refresh profile data here; changing nickname doesn't affect stats/ticks/likes
      // and calling refresh immediately after provider rebuild can target a disposed instance.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.profileTitle,
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: const Icon(Icons.analytics),
              text: l10n.performanceTab,
            ),
            Tab(
              icon: const Icon(Icons.map),
              text: l10n.routesTab,
            ),
            Tab(
              icon: const Icon(Icons.settings),
              text: l10n.settingsTab,
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          AnimatedBuilder(
            animation: _tabController,
            builder: (context, child) => _tabController.index == 2
                ? const SizedBox.shrink()
                : const ProfileFilters(),
          ),
          // Loading and error state handling
          ValueListenableBuilder<bool>(
            valueListenable: context.read<ProfileProvider>().loadingNotifier,
            builder: (context, isLoading, child) {
              if (isLoading) {
                return const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          ValueListenableBuilder<String?>(
            valueListenable: context.read<ProfileProvider>().errorNotifier,
            builder: (context, error, child) {
              if (error != null) {
                return Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          '${l10n.error}: $error',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<ProfileProvider>().loadProfile(),
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          // Main content - only rebuild when data changes, not when filter changes
          Expanded(
            child: Consumer<ProfileProvider>(
              builder: (context, profileProvider, child) {
                // This Consumer only rebuilds when the actual data changes,
                // not when the time filter changes
                if (profileProvider.isLoading ||
                    profileProvider.error != null) {
                  return const SizedBox.shrink();
                }

                return TabBarView(
                  controller: _tabController,
                  children: [
                    // Performance Tab
                    RefreshIndicator(
                      onRefresh: () => profileProvider.refresh(),
                      child: const PerformanceTab(),
                    ),
                    // Routes Tab
                    RefreshIndicator(
                      onRefresh: () => profileProvider.refresh(),
                      child: RoutesTab(
                        onRouteReturn: () => _refreshProfileData(),
                      ),
                    ),
                    // Settings Tab
                    RefreshIndicator(
                      onRefresh: () => profileProvider.refresh(),
                      child: SettingsTab(
                        onEditNickname: () => _promptEditNickname(context),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileFilters extends StatelessWidget {
  const ProfileFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Consumer<ProfileProvider>(
      builder: (context, profile, child) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth < 500
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: width,
                      child: DropdownButtonFormField<bool>(
                        key: ValueKey(profile.currentOpeningOnly),
                        initialValue: profile.currentOpeningOnly,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: l10n.routeScope,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                        items: [
                          DropdownMenuItem(
                              value: false, child: Text(l10n.allOpenings)),
                          DropdownMenuItem(
                              value: true, child: Text(l10n.currentOpening)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            profile.setCurrentOpeningOnly(value);
                          }
                        },
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: ValueListenableBuilder<ProfileTimeFilter>(
                        valueListenable: profile.timeFilterNotifier,
                        builder: (context, filter, child) =>
                            DropdownButtonFormField<ProfileTimeFilter>(
                          key: ValueKey(filter),
                          initialValue: filter,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: l10n.timeFilter,
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                          items: ProfileTimeFilter.values
                              .map(
                                (value) => DropdownMenuItem(
                                    value: value,
                                    child: Text(_getTimeFilterDisplayName(
                                        value, l10n))),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) profile.setTimeFilter(value);
                          },
                        ),
                      ),
                    ),
                    if (profile.currentOpeningOnly)
                      Text(l10n.currentOpeningDescription,
                          style: Theme.of(context).textTheme.bodySmall),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  String _getTimeFilterDisplayName(
      ProfileTimeFilter filter, AppLocalizations l10n) {
    switch (filter) {
      case ProfileTimeFilter.all:
        return l10n.filterAll;
      case ProfileTimeFilter.lastWeek:
        return l10n.filterThisWeek;
      case ProfileTimeFilter.lastMonth:
        return l10n.filterThisMonth;
      case ProfileTimeFilter.last3Months:
        return l10n.filterLast3Months;
      case ProfileTimeFilter.lastYear:
        return l10n.filterThisYear;
    }
  }
}

class PerformanceTab extends StatefulWidget {
  const PerformanceTab({super.key});

  @override
  State<PerformanceTab> createState() => _PerformanceTabState();
}

class _PerformanceTabState extends State<PerformanceTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final l10n = AppLocalizations.of(context);

    return Consumer<ProfileProvider>(
      builder: (context, profileProvider, child) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ValueListenableBuilder<ProfileTimeFilter>(
                    valueListenable: profileProvider.timeFilterNotifier,
                    builder: (context, timeFilter, child) {
                      return PerformanceSummaryCard(
                        filteredTicks: profileProvider.filteredTicks,
                        filteredProjects: profileProvider.filteredProjects,
                        gradeDefinitions:
                            context.watch<RouteProvider>().gradeDefinitions,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  ValueListenableBuilder<ProfileTimeFilter>(
                    valueListenable: profileProvider.timeFilterNotifier,
                    builder: (context, timeFilter, child) {
                      final seasonal = SeasonalTheme.of(context);
                      final cornerBuilder = seasonal?.cardCornerBuilder;
                      return Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            if (cornerBuilder != null)
                              Positioned(
                                top: 4,
                                right: 6,
                                child: cornerBuilder(context, 3),
                              ),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.gradeBreakdown,
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 16),
                                  GradeStatisticsChart(
                                    gradeStats:
                                        profileProvider.filteredGradeStats,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class RoutesTab extends StatefulWidget {
  final VoidCallback? onRouteReturn;

  const RoutesTab({
    super.key,
    this.onRouteReturn,
  });

  @override
  State<RoutesTab> createState() => _RoutesTabState();
}

class _RoutesTabState extends State<RoutesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onSegmentTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  String _resolveRouteName(
    RouteProvider routeProvider,
    int routeId,
    String routeName,
  ) {
    if (routeName != 'Unnamed') {
      return routeName;
    }

    return routeProvider.getTopProposedNameForRoute(routeId) ?? routeName;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        // Modern segmented control
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildSegmentButton(
                  context: context,
                  index: 0,
                  icon: SendBadge.leadIcon,
                  label: l10n.ticksTab,
                  isSelected: _selectedIndex == 0,
                ),
              ),
              Expanded(
                child: _buildSegmentButton(
                  context: context,
                  index: 1,
                  icon: Icons.schedule,
                  label: l10n.inProgressTab,
                  isSelected: _selectedIndex == 1,
                ),
              ),
              Expanded(
                child: _buildSegmentButton(
                  context: context,
                  index: 2,
                  icon: Icons.favorite,
                  label: l10n.likesTab,
                  isSelected: _selectedIndex == 2,
                ),
              ),
              Expanded(
                child: _buildSegmentButton(
                  context: context,
                  index: 3,
                  icon: Icons.flag,
                  label: l10n.projectsTab,
                  isSelected: _selectedIndex == 3,
                ),
              ),
            ],
          ),
        ),
        // Content
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            children: [
              // Lead Sends (previously Ticks)
              _buildLeadSendsContent(),
              // In Progress
              _buildInProgressContent(),
              // Likes
              _buildLikesContent(),
              // Projects
              _buildProjectsContent(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentButton({
    required BuildContext context,
    required int index,
    required IconData icon,
    required String label,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () => _onSegmentTapped(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.surface
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Theme.of(context)
                        .colorScheme
                        .shadow
                        .withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeadSendsContent() {
    return ValueListenableBuilder<ProfileTimeFilter>(
      valueListenable: context.read<ProfileProvider>().timeFilterNotifier,
      builder: (context, timeFilter, child) {
        return Consumer<ProfileProvider>(
          builder: (context, profileProvider, child) {
            final l10n = AppLocalizations.of(context);
            final leadSends = profileProvider.filteredLeadSends;

            if (leadSends.isEmpty) {
              return EmptyStateDisplay(
                icon: SendBadge.leadIcon,
                title: l10n.noTicksFound,
                description: l10n.noTicksDescription,
              );
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats summary card
                  _buildStatsCard(
                    title: '${leadSends.length} ${l10n.ticksTab}',
                    icon: SendBadge.leadIcon,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  // List
                  Expanded(
                    child: TicksList(
                      ticks: leadSends,
                      routeColors:
                          context.watch<RouteProvider>().routeHoldColors,
                      resolveRouteName: (routeId, routeName) =>
                          _resolveRouteName(
                        context.read<RouteProvider>(),
                        routeId,
                        routeName,
                      ),
                      onRouteSelected: widget.onRouteReturn,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInProgressContent() {
    return ValueListenableBuilder<ProfileTimeFilter>(
      valueListenable: context.read<ProfileProvider>().timeFilterNotifier,
      builder: (context, timeFilter, child) {
        return Consumer<ProfileProvider>(
          builder: (context, profileProvider, child) {
            final l10n = AppLocalizations.of(context);
            final inProgressRoutes = profileProvider.filteredInProgressRoutes;

            if (inProgressRoutes.isEmpty) {
              return EmptyStateDisplay(
                icon: Icons.schedule_outlined,
                title: l10n.noInProgressFound,
                description: l10n.noInProgressDescription,
              );
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats summary card
                  _buildStatsCard(
                    title: '${inProgressRoutes.length} ${l10n.inProgressTab}',
                    icon: Icons.schedule,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  // List
                  Expanded(
                    child: TicksList(
                      ticks: inProgressRoutes,
                      routeColors:
                          context.watch<RouteProvider>().routeHoldColors,
                      resolveRouteName: (routeId, routeName) =>
                          _resolveRouteName(
                        context.read<RouteProvider>(),
                        routeId,
                        routeName,
                      ),
                      onRouteSelected: widget.onRouteReturn,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLikesContent() {
    return ValueListenableBuilder<ProfileTimeFilter>(
      valueListenable: context.read<ProfileProvider>().timeFilterNotifier,
      builder: (context, timeFilter, child) {
        return Consumer<ProfileProvider>(
          builder: (context, profileProvider, child) {
            final l10n = AppLocalizations.of(context);
            final likes = profileProvider.filteredLikes;

            if (likes.isEmpty) {
              return EmptyStateDisplay(
                icon: Icons.favorite_outline,
                title: l10n.noLikesFound,
                description: l10n.noLikesDescription,
              );
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats summary card
                  _buildStatsCard(
                    title: '${likes.length} ${l10n.likesTab}',
                    icon: Icons.favorite,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  // List
                  Expanded(
                    child: LikesList(
                      likes: likes,
                      routeColors:
                          context.watch<RouteProvider>().routeHoldColors,
                      resolveRouteName: (routeId, routeName) =>
                          _resolveRouteName(
                        context.read<RouteProvider>(),
                        routeId,
                        routeName,
                      ),
                      onRouteSelected: widget.onRouteReturn,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProjectsContent() {
    return ValueListenableBuilder<ProfileTimeFilter>(
      valueListenable: context.read<ProfileProvider>().timeFilterNotifier,
      builder: (context, timeFilter, child) {
        return Consumer<ProfileProvider>(
          builder: (context, profileProvider, child) {
            final l10n = AppLocalizations.of(context);
            final projects = profileProvider.filteredProjects;

            if (projects.isEmpty) {
              return EmptyStateDisplay(
                icon: Icons.flag_outlined,
                title: l10n.noProjectsFound,
                description: l10n.noProjectsDescription,
              );
            }

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats summary card
                  _buildStatsCard(
                    title: '${projects.length} ${l10n.projectsTab}',
                    icon: Icons.flag,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  // List
                  Expanded(
                    child: ProjectsList(
                      projects: projects,
                      routeColors:
                          context.watch<RouteProvider>().routeHoldColors,
                      resolveRouteName: (routeId, routeName) =>
                          _resolveRouteName(
                        context.read<RouteProvider>(),
                        routeId,
                        routeName,
                      ),
                      onRouteSelected: widget.onRouteReturn,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildStatsCard({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 20,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}

class SettingsTab extends StatefulWidget {
  final VoidCallback onEditNickname;

  const SettingsTab({
    super.key,
    required this.onEditNickname,
  });

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab>
    with AutomaticKeepAliveClientMixin {
  static final Uri _githubIssuesUri =
      Uri.parse('https://github.com/arqueffe/crux_gym/issues');
  static final Uri _whatsAppSupportUri =
      Uri.parse('https://chat.whatsapp.com/KwuXyfsNF0kCMxPUTB9eij');

  @override
  bool get wantKeepAlive => true;

  Future<void> _openSupportUrl(Uri uri, AppLocalizations l10n) async {
    final opened = await launchUrl(
      uri,
      webOnlyWindowName: '_blank',
    );
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final l10n = AppLocalizations.of(context);

    return Consumer2<AuthProvider, ThemeProvider>(
      builder: (context, authProvider, themeProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Info Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(
                        (authProvider.currentUser?.nickname ?? 'U')[0]
                            .toUpperCase(),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  authProvider.currentUser?.nickname ??
                                      l10n.unknown,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.editNicknameTooltip,
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: widget.onEditNickname,
                              ),
                            ],
                          ),
                          Text(
                            authProvider.currentUser?.email ?? '',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.memberSince(_formatDate(
                                authProvider.currentUser?.createdAt, l10n)),
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer
                                  .withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Settings Section
              Text(
                l10n.appSettings,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),

              // Dark Mode Setting
              Card(
                child: ListTile(
                  leading: const Icon(Icons.brightness_6),
                  title: Text(l10n.darkMode),
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (value) {
                      themeProvider.toggleTheme();
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Language Setting
              const Card(
                child: LanguageListTile(),
              ),
              const SizedBox(height: 8),

              // Support links
              Card(
                child: ListTile(
                  leading: const FaIcon(FontAwesomeIcons.whatsapp),
                  title: Text(l10n.whatsAppSupportAction),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _openSupportUrl(_whatsAppSupportUri, l10n),
                ),
              ),
              const SizedBox(height: 8),

              Card(
                child: ListTile(
                  leading: const FaIcon(FontAwesomeIcons.github),
                  title: Text(l10n.githubSupportAction),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _openSupportUrl(_githubIssuesUri, l10n),
                ),
              ),
              const SizedBox(height: 8),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.campaign_outlined),
                  title: Text(l10n.weeklyUpdateSettingsAction),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => showWeeklyUpdateDialog(context),
                ),
              ),
              const SizedBox(height: 24),

              // Logout Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    // Show confirmation dialog
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Logout'),
                        content: const Text('Are you sure you want to logout?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: Text(l10n.cancel),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Logout'),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true && context.mounted) {
                      await authProvider.logout();
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime? date, AppLocalizations l10n) {
    if (date == null) return l10n.unknown;
    return '${date.day}/${date.month}/${date.year}';
  }
}
