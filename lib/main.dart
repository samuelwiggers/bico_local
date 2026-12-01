import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'data/bicos_data.dart';
import 'models/bico.dart';
import 'screens/cadastrar_bico_screen.dart';
import 'screens/detalhes_bico_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/perfil_screen.dart';
import 'services/bico_service.dart';
import 'services/firestore_bicos.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final configuracao = kIsWeb
      ? const String.fromEnvironment('FIREBASE_WEB')
      : const String.fromEnvironment('FIREBASE_ANDROID');
  if (configuracao.isEmpty) {
    if (const bool.fromEnvironment('BICOLOCAL_DEMO')) {
      runApp(const BicoLocalApp());
    } else {
      runApp(
        const BicoLocalApp(
          erro: 'Configure o Firebase conforme o README para usar sua conta.',
        ),
      );
    }
    return;
  }

  try {
    final dados = jsonDecode(configuracao) as Map<String, dynamic>;
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: dados['apiKey'] as String,
        appId: dados['appId'] as String,
        messagingSenderId: dados['messagingSenderId'] as String,
        projectId: dados['projectId'] as String,
        authDomain: dados['authDomain'] as String?,
      ),
    );
    runApp(BicoLocalApp(auth: FirebaseAuth.instance));
  } catch (erro) {
    debugPrint('Falha ao iniciar Firebase (${erro.runtimeType}).');
    runApp(
      const BicoLocalApp(
        erro:
            'Confira a configuração do Firebase desta plataforma e abra o app novamente.',
      ),
    );
  }
}

class BicoLocalApp extends StatelessWidget {
  const BicoLocalApp({super.key, this.auth, this.erro});
  final FirebaseAuth? auth;
  final String? erro;

  @override
  Widget build(BuildContext context) {
    final scheme =
        ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: const Color(0xff9879ff),
        ).copyWith(
          primary: const Color(0xffc6b4ff),
          onPrimary: const Color(0xff220e46),
          secondary: const Color(0xff61f3d5),
          surface: const Color(0xff101426),
          surfaceContainer: const Color(0xff181e34),
          surfaceContainerHigh: const Color(0xff222944),
        );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xff373e5f)),
    );
    return MaterialApp(
      title: 'BicoLocal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xff0b1020),
        cardTheme: CardThemeData(
          elevation: 0,
          color: scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: Color(0xff303856)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: scheme.surfaceContainer,
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: BorderSide(color: scheme.primary, width: 2),
          ),
        ),
      ),
      home: erro != null
          ? _Aviso(texto: erro!)
          : auth == null
          ? const _AreaBicos()
          : _Sessao(auth: auth!),
    );
  }
}

class _Sessao extends StatefulWidget {
  const _Sessao({required this.auth});
  final FirebaseAuth auth;

  @override
  State<_Sessao> createState() => _SessaoState();
}

class _SessaoState extends State<_Sessao> {
  late final _usuarios = widget.auth.authStateChanges();

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: _usuarios,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return const _Aviso(texto: 'Não foi possível verificar sua sessão.');
      }
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const _Aviso();
      }
      final usuario = snapshot.data;
      if (usuario == null) return LoginScreen(auth: widget.auth);
      return _AreaBicos(
        key: ValueKey(usuario.uid),
        usuario: usuario,
        sair: widget.auth.signOut,
      );
    },
  );
}

class _AreaBicos extends StatefulWidget {
  const _AreaBicos({super.key, this.usuario, this.sair});
  final User? usuario;
  final Future<void> Function()? sair;

  @override
  State<_AreaBicos> createState() => _AreaBicosState();
}

class _AreaBicosState extends State<_AreaBicos> {
  late final _repositorio = widget.usuario == null
      ? null
      : FirestoreBicos(widget.usuario!.uid);
  late final _bicos = _repositorio?.listar();
  late final _interesses = _repositorio?.listarInteresses();
  late final _demo = BicoService(bicosIniciais);
  int _aba = 0;

  @override
  Widget build(BuildContext context) {
    if (_repositorio == null) return _conteudo(_demo);
    return StreamBuilder<List<Bico>>(
      stream: _bicos,
      builder: (context, bicos) => StreamBuilder<Set<String>>(
        stream: _interesses,
        builder: (context, interesses) {
          if (bicos.hasError || interesses.hasError) {
            return _Aviso(
              texto:
                  'Não foi possível carregar os bicos. Confira a conexão e as regras do Firestore.',
              sair: widget.sair,
            );
          }
          if (!bicos.hasData || !interesses.hasData) return const _Aviso();
          return _conteudo(
            BicoService(bicos.data!, interesses: interesses.data!),
          );
        },
      ),
    );
  }

  Widget _conteudo(BicoService service) => Scaffold(
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: _aba == 0
            ? HomeScreen(
                service: service,
                demo: _repositorio == null,
                onSelect: (bico) => _abrir(bico, service),
              )
            : PerfilScreen(
                interesses: service.interesses,
                bicos: service.todos,
                email: widget.usuario?.email,
                sair: widget.sair,
                aoAbrir: (bico) => _abrir(bico, service),
              ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _aba,
      onDestinationSelected: (i) => setState(() => _aba = i),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.explore_outlined),
          selectedIcon: Icon(Icons.explore),
          label: 'Explorar',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ],
    ),
    floatingActionButton: _aba == 0
        ? FloatingActionButton.extended(
            onPressed: _cadastrar,
            icon: const Icon(Icons.add),
            label: const Text('Publicar'),
          )
        : null,
  );

  Future<void> _abrir(Bico bico, BicoService service) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetalhesBicoScreen(
          bico: bico,
          salvo: service.interesses.contains(bico.id),
          aoSalvar: () async {
            final repositorio = _repositorio;
            if (repositorio == null) {
              _demo.demonstrarInteresse(bico.id);
            } else {
              await repositorio.registrarInteresse(bico.id);
            }
          },
        ),
      ),
    );
    if (mounted && _repositorio == null) setState(() {});
  }

  Future<void> _cadastrar() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CadastrarBicoScreen(
          onSave: (bico) async {
            final repositorio = _repositorio;
            if (repositorio == null) {
              _demo.cadastrar(bico);
            } else {
              await repositorio.publicar(bico);
            }
          },
        ),
      ),
    );
    if (mounted && _repositorio == null) setState(() {});
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({this.texto, this.sair});
  final String? texto;
  final Future<void> Function()? sair;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: texto == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(texto!, textAlign: TextAlign.center),
                  if (sair != null)
                    TextButton(
                      onPressed: sair,
                      child: const Text('Sair da conta'),
                    ),
                ],
              ),
      ),
    ),
  );
}
