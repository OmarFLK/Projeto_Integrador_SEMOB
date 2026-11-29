import 'package:flutter/material.dart';
import 'package:semob_dashboard/core/theme/app_colors.dart';
import 'package:semob_dashboard/core/theme/app_theme.dart';
import 'package:semob_dashboard/shared/icons/semob_icon.dart';
import 'package:semob_dashboard/shared/widgets/page_components.dart';

const iconSamples = <(IconData, String)>[
  (Icons.dashboard_outlined, 'Visão geral'),
  (Icons.monitor_heart_outlined, 'Desempenho'),
  (Icons.alt_route, 'Viagens'),
  (Icons.signpost_outlined, 'Linhas'),
  (Icons.directions_bus_outlined, 'Frota'),
  (Icons.groups_outlined, 'Passageiros'),
  (Icons.account_balance_wallet_outlined, 'Financeiro'),
  (Icons.auto_awesome_outlined, 'Assistente IA'),
  (Icons.warning_amber_rounded, 'Anomalias'),
  (Icons.lightbulb_outline, 'Insights'),
  (Icons.description_outlined, 'Relatórios e dados'),
  (Icons.mark_email_unread_outlined, 'Solicitações de acesso'),
];

void main() => runApp(const SemobIconCatalog());

/// Development-only preview. The production router never imports this entry.
class SemobIconCatalog extends StatelessWidget {
  const SemobIconCatalog({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SEMOB / ICONOGRAFIA',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Ícones originais do Portal SEMOB.',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w600,
                letterSpacing: -1,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              '12 ícones originais · grade 24 · traço 1,8 · cores do tema',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 28),
            LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth < 1000
                  ? const Column(
                      children: [
                        _ThemePanel(dark: false),
                        SizedBox(height: 20),
                        _ThemePanel(dark: true),
                      ],
                    )
                  : const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _ThemePanel(dark: false)),
                        SizedBox(width: 24),
                        Expanded(child: _ThemePanel(dark: true)),
                      ],
                    ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Navegação e indicadores usam os novos desenhos. Busca, fechar, setas e demais controles mantêm o Material.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ThemePanel extends StatelessWidget {
  const _ThemePanel({required this.dark});
  final bool dark;

  @override
  Widget build(BuildContext context) => Theme(
    data: dark ? AppTheme.dark : AppTheme.light,
    child: Builder(
      builder: (context) {
        final p = context.palette;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: p.canvas,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dark ? 'FOREST / ESCURO' : 'SAGE / CLARO',
                style: TextStyle(
                  color: p.green,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              DefaultTextStyle(
                style: TextStyle(
                  color: p.muted,
                  fontSize: 10,
                  fontFamily: 'NotoSans',
                ),
                child: const Row(
                  children: [
                    Expanded(child: Text('MÓDULO')),
                    SizedBox(width: 52, child: Center(child: Text('ATUAL'))),
                    SizedBox(width: 52, child: Center(child: Text('16 px'))),
                    SizedBox(width: 52, child: Center(child: Text('24 px'))),
                    SizedBox(width: 52, child: Center(child: Text('32 px'))),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              for (final item in iconSamples)
                Container(
                  height: 49,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: p.line.withValues(alpha: .55)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.$2,
                          style: TextStyle(color: p.ink, fontSize: 13),
                        ),
                      ),
                      SizedBox(
                        width: 52,
                        child: Center(
                          child: Icon(item.$1, color: p.muted, size: 24),
                        ),
                      ),
                      for (final size in [16.0, 24.0, 32.0])
                        SizedBox(
                          width: 52,
                          child: Center(
                            child: SemobIcon(
                              item.$1,
                              size: size,
                              color: p.green,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 26),
              Text(
                'NOS COMPONENTES DO SISTEMA',
                style: TextStyle(
                  color: p.muted,
                  fontSize: 10,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: p.greenLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          SemobIcon(
                            Icons.directions_bus_outlined,
                            color: p.green,
                            size: 20,
                          ),
                          const SizedBox(width: 11),
                          Text(
                            'Frota',
                            style: TextStyle(
                              color: p.ink,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: () {},
                    icon: const SemobIcon(
                      Icons.auto_awesome_outlined,
                      size: 18,
                    ),
                    label: const Text('Assistente IA'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: MetricCard(
                      label: 'Frota',
                      value: '—',
                      icon: Icons.directions_bus_outlined,
                      helper: 'Exemplo visual',
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: MetricCard(
                      label: 'Passageiros',
                      value: '—',
                      icon: Icons.groups_outlined,
                      helper: 'Exemplo visual',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
