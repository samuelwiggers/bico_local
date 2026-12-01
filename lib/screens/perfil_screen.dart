import 'package:flutter/material.dart';
import '../models/bico.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({
    super.key,
    required this.interesses,
    required this.bicos,
    required this.aoAbrir,
    this.email,
    this.sair,
  });

  final Set<String> interesses;
  final List<Bico> bicos;
  final ValueChanged<Bico> aoAbrir;
  final String? email;
  final Future<void> Function()? sair;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final salvos = bicos.where((bico) => interesses.contains(bico.id)).toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Meu perfil',
            style: tema.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: tema.colorScheme.primaryContainer,
                    child: const Icon(Icons.person_outline),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      email ?? 'Alex Silva',
                      style: tema.textTheme.titleMedium,
                    ),
                  ),
                  if (sair != null)
                    IconButton(
                      tooltip: 'Sair da conta',
                      icon: const Icon(Icons.logout),
                      onPressed: () async {
                        try {
                          await sair!();
                        } catch (_) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Não foi possível sair. Tente novamente.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Meus interesses', style: tema.textTheme.titleLarge),
          const SizedBox(height: 10),
          if (salvos.isEmpty)
            const Text(
              'Os bicos em que você demonstrar interesse aparecerão aqui.',
            ),
          for (final bico in salvos)
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.favorite_outline,
                  color: tema.colorScheme.secondary,
                ),
                title: Text(bico.titulo),
                subtitle: Text('${bico.bairro}, ${bico.cidade}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => aoAbrir(bico),
              ),
            ),
        ],
      ),
    );
  }
}
