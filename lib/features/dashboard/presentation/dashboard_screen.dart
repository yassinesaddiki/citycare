// Tableau de bord de l'analyste (lecture seule) :
//  - 4 compteurs : total, ouverts, en retard, résolus
//  - camembert (PieChart) : répartition par catégorie
//  - barres (BarChart) : nombre de tickets par statut
// Les chiffres sont calculés en Dart par DashboardStats.
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/status_chip.dart';
import '../data/dashboard_repository.dart';
import '../domain/dashboard_stats.dart';
import 'dashboard_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DashboardProvider(DashboardRepository())..load(),
      child: const _Dashboard(),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  Future<void> _refresh(BuildContext context) async {
    final provider = context.read<DashboardProvider>();
    await provider.load();
    if (provider.error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(provider.error!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final stats = provider.stats;

    // Premier chargement.
    if (provider.loading && stats == null) {
      return const LoadingView(message: 'Calcul des statistiques…');
    }

    // Erreur sans données : message + bouton Réessayer.
    if (stats == null) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          EmptyState(
            icon: Icons.cloud_off,
            message: provider.error ?? 'Aucune donnée.',
          ),
          FilledButton.tonal(
            onPressed: () => _refresh(context),
            child: const Text('Réessayer'),
          ),
        ],
      );
    }

    final textTheme = Theme.of(context).textTheme;
    return RefreshIndicator(
      onRefresh: () => _refresh(context),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Les 4 compteurs, en grille 2 × 2.
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.6,
            children: [
              _CounterCard(
                label: 'Total',
                value: stats.total,
                icon: Icons.inventory_2_outlined,
                color: Colors.blueGrey,
              ),
              _CounterCard(
                label: 'Ouverts',
                value: stats.open,
                icon: Icons.pending_actions,
                color: Colors.blue,
              ),
              _CounterCard(
                label: 'En retard',
                value: stats.late,
                icon: Icons.warning_amber_rounded,
                color: Colors.red,
              ),
              _CounterCard(
                label: 'Résolus',
                value: stats.resolved,
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (stats.total == 0)
            const EmptyState(
              icon: Icons.bar_chart,
              message: 'Aucun ticket pour le moment : pas de graphique.',
            )
          else ...[
            // 2. Répartition par catégorie.
            Text('Par catégorie', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            _CategoryPie(stats: stats),
            const SizedBox(height: 24),

            // 3. Nombre de tickets par statut.
            Text('Par statut', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            _StatusBars(stats: stats),
          ],
        ],
      ),
    );
  }
}

// Une Card avec une icône, un nombre et un libellé.
class _CounterCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const _CounterCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),
            Text(
              '$value',
              style: textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(label, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

// Camembert : une part par catégorie (couleurs de CategoryIcon) + légende.
class _CategoryPie extends StatelessWidget {
  final DashboardStats stats;

  const _CategoryPie({required this.stats});

  @override
  Widget build(BuildContext context) {
    final entries = stats.byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value)); // la plus grande d'abord

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    for (final e in entries)
                      PieChartSectionData(
                        value: e.value.toDouble(),
                        color: CategoryIcon.color(e.key),
                        title: '${e.value}',
                        radius: 60,
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Légende : pastille de couleur + catégorie + pourcentage.
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                for (final e in entries)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 6,
                        backgroundColor: CategoryIcon.color(e.key),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${CategoryIcon.label(e.key)} '
                        '(${(e.value * 100 / stats.total).round()} %)',
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Barres : une barre par statut (couleurs de StatusChip), dans l'ordre du cycle.
class _StatusBars extends StatelessWidget {
  final DashboardStats stats;

  const _StatusBars({required this.stats});

  @override
  Widget build(BuildContext context) {
    const statuses = DashboardStats.statusOrder;
    final maxValue = stats.byStatus.values.fold(0, (a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 24, 16, 8),
        child: SizedBox(
          height: 240,
          child: BarChart(
            BarChartData(
              maxY: maxValue + 1,
              gridData: const FlGridData(drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              barGroups: [
                for (var i = 0; i < statuses.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: (stats.byStatus[statuses[i]] ?? 0).toDouble(),
                        color: StatusChip.color(statuses[i]),
                        width: 18,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  ),
              ],
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                // À gauche : nombres entiers seulement.
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      if (value != value.roundToDouble()) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          '${value.toInt()}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      );
                    },
                  ),
                ),
                // En bas : libellé du statut, incliné pour tenir.
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (value, meta) => SideTitleWidget(
                      meta: meta,
                      angle: -0.6,
                      child: Text(
                        StatusChip.label(statuses[value.toInt()]),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
