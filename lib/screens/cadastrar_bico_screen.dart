import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/bico.dart';
import '../services/endereco_service.dart';
import '../widgets/mapa_bico.dart';

class CadastrarBicoScreen extends StatefulWidget {
  const CadastrarBicoScreen({super.key, required this.onSave});
  final Future<void> Function(Bico) onSave;
  @override
  State<CadastrarBicoScreen> createState() => _CadastrarBicoScreenState();
}

class _CadastrarBicoScreenState extends State<CadastrarBicoScreen> {
  final _form = GlobalKey<FormState>();
  final _titulo = TextEditingController(),
      _descricao = TextEditingController(),
      _cidade = TextEditingController(),
      _bairro = TextEditingController(),
      _valor = TextEditingController(),
      _vagas = TextEditingController(text: '1');
  String _categoria = 'Limpeza', _inicio = '08:00', _fim = '12:00';
  DateTime? _data;
  LatLng? _ponto;
  final _endereco = EnderecoService();
  bool _buscando = false;
  bool _salvando = false;
  String? _avisoEndereco;
  static const _categorias = [
    'Mudanças',
    'Limpeza',
    'Jardinagem',
    'Eventos',
    'Construção',
    'Serviços gerais',
  ];
  @override
  void dispose() {
    _titulo.dispose();
    _descricao.dispose();
    _cidade.dispose();
    _bairro.dispose();
    _valor.dispose();
    _vagas.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) =>
      InputDecoration(labelText: label, prefixIcon: Icon(icon));
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Publicar oportunidade')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: AbsorbPointer(
          absorbing: _salvando,
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Conte sobre o serviço',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Preencha os dados para encontrar ajuda na sua região.',
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _titulo,
                    maxLength: 120,
                    decoration: _dec('Título do bico', Icons.work_outline),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Informe um título.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _categoria,
                    decoration: _dec('Categoria', Icons.category_outlined),
                    items: _categorias
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _categoria = v!),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descricao,
                    maxLength: 3000,
                    decoration: _dec(
                      'Descrição',
                      Icons.notes_outlined,
                    ).copyWith(alignLabelWithHint: true),
                    minLines: 3,
                    maxLines: 5,
                    validator: (v) => v == null || v.trim().length < 10
                        ? 'Descreva o serviço (mínimo 10 caracteres).'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Local do bico',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Toque no mapa para marcar o ponto e confira a cidade e o bairro.',
                  ),
                  const SizedBox(height: 12),
                  MapaBico(ponto: _ponto, aoMarcar: _buscando ? null : _marcar),
                  if (_buscando) const LinearProgressIndicator(),
                  if (_avisoEndereco != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(_avisoEndereco!),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _cidade,
                          enabled: _ponto != null && !_buscando,
                          maxLength: 120,
                          decoration: _dec(
                            'Cidade',
                            Icons.location_city_outlined,
                          ),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Obrigatório'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _bairro,
                          enabled: _ponto != null && !_buscando,
                          maxLength: 120,
                          decoration: _dec('Bairro', Icons.place_outlined),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? 'Obrigatório'
                              : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _valor,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: _dec(
                            'Valor (R\$)',
                            Icons.payments_outlined,
                          ),
                          validator: (v) {
                            final n = double.tryParse(
                              (v ?? '').replaceAll(',', '.'),
                            );
                            return n == null ||
                                    !n.isFinite ||
                                    n <= 0 ||
                                    n > 1000000
                                ? 'Informe um valor de até R\$ 1.000.000.'
                                : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _vagas,
                          keyboardType: TextInputType.number,
                          decoration: _dec('Vagas', Icons.groups_outlined),
                          validator: (v) {
                            final n = int.tryParse(v ?? '');
                            return n == null || n < 1 || n > 10000
                                ? 'Informe de 1 a 10.000 vagas.'
                                : null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(
                          const Duration(days: 1),
                        ),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (mounted && d != null) setState(() => _data = d);
                    },
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(
                      _data == null
                          ? 'Selecionar data'
                          : '${_data!.day}/${_data!.month}/${_data!.year}',
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                  ),
                  if (_data == null)
                    const Padding(
                      padding: EdgeInsets.only(left: 12, top: 4),
                      child: Text('A data é obrigatória.'),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _timeField(
                          'Início',
                          _inicio,
                          (v) => setState(() => _inicio = v),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _timeField(
                          'Fim',
                          _fim,
                          (v) => setState(() => _fim = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: _salvando || _buscando ? null : _salvar,
                    icon: const Icon(Icons.publish_outlined),
                    label: Text(_salvando ? 'Publicando…' : 'Publicar bico'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _timeField(
    String label,
    String value,
    ValueChanged<String> onChange,
  ) => InputDecorator(
    decoration: _dec(label, Icons.schedule),
    child: InkWell(
      onTap: () async {
        final t = await showTimePicker(
          context: context,
          initialTime: TimeOfDay(
            hour: int.parse(value.substring(0, 2)),
            minute: int.parse(value.substring(3)),
          ),
        );
        if (mounted && t != null) {
          onChange(
            '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
          );
        }
      },
      child: Text(value),
    ),
  );
  Future<void> _marcar(LatLng ponto) async {
    if (_buscando || _salvando) return;
    setState(() {
      _buscando = true;
      _avisoEndereco = null;
      _ponto = ponto;
      _cidade.clear();
      _bairro.clear();
    });
    try {
      final endereco = await _endereco.consultar(ponto);
      if (!mounted) return;
      _cidade.text = endereco.cidade;
      _bairro.text = endereco.bairro;
      if (endereco.cidade.isEmpty || endereco.bairro.isEmpty) {
        _avisoEndereco = 'Complete os dados do local marcado.';
      }
    } catch (_) {
      if (mounted) {
        _avisoEndereco = 'Preencha a cidade e o bairro do ponto marcado.';
      }
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _salvar() async {
    if (_salvando || _buscando) return;
    if (!_form.currentState!.validate()) return;
    if (_ponto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Marque o local do bico no mapa.')),
      );
      return;
    }
    if (_data == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data do serviço.')),
      );
      return;
    }
    try {
      final b = Bico(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        titulo: _titulo.text.trim(),
        descricao: _descricao.text.trim(),
        categoria: _categoria,
        cidade: _cidade.text.trim(),
        bairro: _bairro.text.trim(),
        valor: double.parse(_valor.text.replaceAll(',', '.')),
        data: _data!,
        horarioInicio: _inicio,
        horarioFim: _fim,
        quantidadeVagas: int.parse(_vagas.text),
        dataCriacao: DateTime.now(),
        latitude: _ponto!.latitude,
        longitude: _ponto!.longitude,
      );
      setState(() => _salvando = true);
      await widget.onSave(b);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Oportunidade publicada com sucesso!')),
      );
      Navigator.of(context).pop();
    } on ArgumentError catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message.toString())));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível publicar. Tente novamente.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }
}
