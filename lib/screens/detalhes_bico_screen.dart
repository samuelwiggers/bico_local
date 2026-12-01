import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/bico.dart';
import '../widgets/mapa_bico.dart';

class DetalhesBicoScreen extends StatefulWidget {
  const DetalhesBicoScreen({
    super.key,
    required this.bico,
    required this.salvo,
    required this.aoSalvar,
  });

  final Bico bico;
  final bool salvo;
  final Future<void> Function() aoSalvar;

  @override
  State<DetalhesBicoScreen> createState() => _DetalhesBicoScreenState();
}

class _DetalhesBicoScreenState extends State<DetalhesBicoScreen> {
  late bool _salvo = widget.salvo;
  bool _salvando = false;

  Future<void> _registrarInteresse() async {
    if (_salvando || _salvo) return;
    setState(() => _salvando = true);
    try {
      await widget.aoSalvar();
      if (mounted) setState(() => _salvo = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível registrar seu interesse. Tente novamente.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bico = widget.bico;
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do bico')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Chip(label: Text(bico.categoria)),
              ),
              const SizedBox(height: 8),
              Text(
                bico.titulo,
                style: tema.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'R\$ ${bico.valor.toStringAsFixed(2).replaceAll('.', ',')}',
                style: tema.textTheme.headlineSmall?.copyWith(
                  color: tema.colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 14),
              _linha(
                context,
                Icons.calendar_month_outlined,
                '${bico.data.day}/${bico.data.month}/${bico.data.year} • ${bico.horarioInicio} às ${bico.horarioFim}',
              ),
              _linha(
                context,
                Icons.groups_outlined,
                '${bico.quantidadeVagas} ${bico.quantidadeVagas == 1 ? 'vaga disponível' : 'vagas disponíveis'}',
              ),
              const SizedBox(height: 24),
              Text('Sobre o serviço', style: tema.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(bico.descricao, style: const TextStyle(height: 1.5)),
              const SizedBox(height: 24),
              Text('Local do bico', style: tema.textTheme.titleLarge),
              _linha(
                context,
                Icons.location_on_outlined,
                '${bico.bairro}, ${bico.cidade}',
              ),
              const SizedBox(height: 12),
              if (bico.latitude != null && bico.longitude != null)
                MapaBico(ponto: LatLng(bico.latitude!, bico.longitude!))
              else
                const Text('Localização disponível em texto.'),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _salvo || _salvando ? null : _registrarInteresse,
                icon: Icon(_salvo ? Icons.favorite : Icons.favorite_outline),
                label: Text(
                  _salvo
                      ? 'Interesse registrado'
                      : (_salvando ? 'Registrando…' : 'Tenho interesse'),
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _linha(BuildContext context, IconData icone, String texto) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Icon(icone, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(child: Text(texto)),
      ],
    ),
  );
}
