import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bico.dart';

class FirestoreBicos {
  FirestoreBicos(this.uid);

  final String uid;
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _bicos =>
      _db.collection('bicos');
  CollectionReference<Map<String, dynamic>> get _interesses =>
      _db.collection('usuarios').doc(uid).collection('interesses');

  Stream<List<Bico>> listar() => _bicos
      .orderBy('dataCriacao', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs.map((doc) {
          final dados = doc.data();
          final ponto = dados['localizacao'] as GeoPoint?;
          return Bico(
            id: doc.id,
            titulo: dados['titulo'] as String,
            descricao: dados['descricao'] as String,
            categoria: dados['categoria'] as String,
            cidade: dados['cidade'] as String,
            bairro: dados['bairro'] as String,
            valor: (dados['valor'] as num).toDouble(),
            data: DateTime.parse(dados['data'] as String),
            horarioInicio: dados['horarioInicio'] as String,
            horarioFim: dados['horarioFim'] as String,
            quantidadeVagas: dados['quantidadeVagas'] as int,
            dataCriacao: DateTime.parse(dados['criadoEm'] as String),
            latitude: ponto?.latitude,
            longitude: ponto?.longitude,
          );
        }).toList(),
      );

  Stream<Set<String>> listarInteresses() => _interesses.snapshots().map(
    (snapshot) => snapshot.docs.map((doc) => doc.id).toSet(),
  );

  Future<void> publicar(Bico bico) async {
    await _bicos.add({
      'autorId': uid,
      'titulo': bico.titulo,
      'descricao': bico.descricao,
      'categoria': bico.categoria,
      'cidade': bico.cidade,
      'bairro': bico.bairro,
      'valor': bico.valor,
      'data': bico.data.toIso8601String(),
      'horarioInicio': bico.horarioInicio,
      'horarioFim': bico.horarioFim,
      'quantidadeVagas': bico.quantidadeVagas,
      'criadoEm': bico.dataCriacao.toIso8601String(),
      'dataCriacao': FieldValue.serverTimestamp(),
      'localizacao': GeoPoint(bico.latitude!, bico.longitude!),
    });
  }

  Future<void> registrarInteresse(String id) =>
      _interesses.doc(id).set({'bicoId': id});
}
