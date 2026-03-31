import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../domain/entities/pet_service.dart';
import '../../../wallet/presentation/bloc/wallet_cubit.dart';
import '../bloc/services_bloc.dart';
import '../bloc/services_event.dart';
import '../bloc/services_state.dart';
import '../widgets/service_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PetService> _filter(List<PetService> services) {
    if (_query.isEmpty) return services;
    final q = _query.toLowerCase();
    return services
        .where((s) =>
            s.name.toLowerCase().contains(q) ||
            s.description.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ServicesBloc, ServicesState>(
          builder: (context, state) {
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                context.read<ServicesBloc>().add(LoadServices());
                await context
                    .read<ServicesBloc>()
                    .stream
                    .firstWhere((s) => s is! ServicesLoading);
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _Header(
                      controller: _searchController,
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  if (state is ServicesLoading || state is ServicesInitial)
                    _buildShimmerGrid(context),
                  if (state is ServicesError) _buildError(context, state),
                  if (state is ServicesLoaded) _buildGrid(context, state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildShimmerGrid(BuildContext context) {
    final gridInfo = _resolveGrid(context);
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(gridInfo.hPad, 8, gridInfo.hPad, 24),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridInfo.columns,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: gridInfo.aspectRatio,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, _) => _ShimmerCard(),
          childCount: gridInfo.columns * 2,
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, ServicesError state) {
    final cs = Theme.of(context).colorScheme;
    return SliverFillRemaining(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.wifi_off_rounded,
                    size: 48, color: AppColors.error),
              ),
              const SizedBox(height: 20),
              Text(
                'Oops! Something went wrong',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                state.message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () =>
                    context.read<ServicesBloc>().add(LoadServices()),
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(BuildContext context, ServicesLoaded state) {
    final gridInfo = _resolveGrid(context);
    final filtered = _filter(state.services);

    if (filtered.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.search_off_rounded,
                  size: 48,
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(
                'No services match "$_query"',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(gridInfo.hPad, 8, gridInfo.hPad, 24),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: gridInfo.columns,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: gridInfo.aspectRatio,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final service = filtered[index];
            return ServiceCard(
              service: service,
              index: index,
              onTap: () =>
                  context.pushNamed('serviceDetail', extra: service),
            );
          },
          childCount: filtered.length,
        ),
      ),
    );
  }

  _GridInfo _resolveGrid(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 360) {
      return const _GridInfo(columns: 1, aspectRatio: 1.4, hPad: 24);
    } else if (width < 400) {
      return const _GridInfo(columns: 2, aspectRatio: 0.62, hPad: 16);
    } else if (width < 600) {
      return const _GridInfo(columns: 2, aspectRatio: 0.70, hPad: 20);
    } else if (width < 900) {
      return const _GridInfo(columns: 3, aspectRatio: 0.70, hPad: 24);
    } else {
      return const _GridInfo(columns: 4, aspectRatio: 0.70, hPad: 32);
    }
  }
}

class _GridInfo {
  final int columns;
  final double aspectRatio;
  final double hPad;
  const _GridInfo({
    required this.columns,
    required this.aspectRatio,
    required this.hPad,
  });
}

// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _Header({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth > 600;
    final hPad = isWide ? 24.0 : screenWidth < 400 ? 16.0 : 20.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.grooming],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.pets_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 10),
              Text(
                'Conbun',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
              ),
              const Spacer(),
              BlocBuilder<WalletCubit, WalletState>(
                builder: (context, wallet) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wallet_rounded,
                            size: 15, color: AppColors.success),
                        const SizedBox(width: 4),
                        Text(
                          '\$${wallet.balance.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(width: 6),
              BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, mode) {
                  return GestureDetector(
                    onTap: () => context.read<ThemeCubit>().toggleTheme(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        mode == ThemeMode.dark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Hello there! 👋',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                  fontSize: screenWidth < 400 ? 20 : null,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'What does your pet need today?',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontSize: screenWidth < 400 ? 14 : null,
                ),
          ),
          const SizedBox(height: 14),

          // Functional search field
          TextField(
            controller: controller,
            onChanged: onChanged,
            style: TextStyle(color: cs.onSurface, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search services...',
              hintStyle: TextStyle(
                color: cs.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              prefixIcon: Icon(Icons.search_rounded,
                  color: cs.onSurfaceVariant.withValues(alpha: 0.5)),
              suffixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.close_rounded,
                          size: 20, color: cs.onSurfaceVariant),
                      onPressed: () {
                        controller.clear();
                        onChanged('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: cs.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: cs.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: cs.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _ShimmerCard extends StatefulWidget {
  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final opacity = 0.06 + (_controller.value * 0.08);
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: opacity),
            borderRadius: BorderRadius.circular(20),
          ),
        );
      },
    );
  }
}
