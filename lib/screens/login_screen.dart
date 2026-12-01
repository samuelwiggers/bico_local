import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final FirebaseAuth auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  bool _cadastro = false;
  bool _ocupado = false;
  bool _mostrarSenha = false;
  String? _mensagem;

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  String? _validarEmail(String? email) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email?.trim() ?? '')
      ? null
      : 'Informe um e-mail válido.';

  Future<void> _enviar({bool recuperar = false}) async {
    if (_ocupado) return;
    if (recuperar) {
      final erro = _validarEmail(_email.text);
      if (erro != null) {
        setState(() => _mensagem = erro);
        return;
      }
    } else if (!_form.currentState!.validate()) {
      return;
    }

    setState(() {
      _ocupado = true;
      _mensagem = null;
    });
    final email = _email.text.trim();
    try {
      if (recuperar) {
        await widget.auth.sendPasswordResetEmail(email: email);
        if (mounted) {
          setState(
            () => _mensagem =
                'Se o e-mail estiver cadastrado, você receberá um link para redefinir sua senha.',
          );
        }
      } else if (_cadastro) {
        await widget.auth.createUserWithEmailAndPassword(
          email: email,
          password: _senha.text,
        );
      } else {
        await widget.auth.signInWithEmailAndPassword(
          email: email,
          password: _senha.text,
        );
      }
    } on FirebaseAuthException catch (erro) {
      if (!mounted) return;
      setState(
        () => _mensagem = switch (erro.code) {
          'invalid-credential' || 'wrong-password' || 'user-not-found' =>
            recuperar
                ? 'Se o e-mail estiver cadastrado, você receberá um link para redefinir sua senha.'
                : 'E-mail ou senha inválidos.',
          'email-already-in-use' => 'Este e-mail já tem uma conta.',
          'weak-password' => 'Escolha uma senha mais forte.',
          'too-many-requests' => 'Muitas tentativas. Aguarde alguns minutos.',
          'network-request-failed' =>
            'Verifique sua conexão e tente novamente.',
          'operation-not-allowed' =>
            'Ative o login por e-mail e senha no Firebase.',
          _ => 'Não foi possível concluir. Tente novamente.',
        },
      );
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff201948), Color(0xff0b1020), Color(0xff092b2b)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Icon(
                              Icons.bolt,
                              size: 42,
                              color: tema.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'BicoLocal',
                            style: tema.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _cadastro
                                ? 'Crie sua conta'
                                : 'Entre para explorar os bicos da sua região.',
                          ),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _email,
                            enabled: !_ocupado,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            validator: _validarEmail,
                            decoration: const InputDecoration(
                              labelText: 'E-mail',
                              prefixIcon: Icon(Icons.mail_outline),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _senha,
                            enabled: !_ocupado,
                            obscureText: !_mostrarSenha,
                            autofillHints: [
                              _cadastro
                                  ? AutofillHints.newPassword
                                  : AutofillHints.password,
                            ],
                            onFieldSubmitted: (_) => _enviar(),
                            validator: (valor) => (valor?.length ?? 0) < 6
                                ? 'Informe pelo menos 6 caracteres.'
                                : null,
                            decoration: InputDecoration(
                              labelText: 'Senha',
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                tooltip: _mostrarSenha
                                    ? 'Ocultar senha'
                                    : 'Mostrar senha',
                                onPressed: () => setState(
                                  () => _mostrarSenha = !_mostrarSenha,
                                ),
                                icon: Icon(
                                  _mostrarSenha
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                              ),
                            ),
                          ),
                          if (_mensagem != null) ...[
                            const SizedBox(height: 12),
                            Semantics(
                              liveRegion: true,
                              child: Text(_mensagem!),
                            ),
                          ],
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: _ocupado ? null : () => _enviar(),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                            ),
                            child: Text(
                              _ocupado
                                  ? 'Aguarde…'
                                  : (_cadastro ? 'Criar conta' : 'Entrar'),
                            ),
                          ),
                          if (!_cadastro)
                            TextButton(
                              onPressed: _ocupado
                                  ? null
                                  : () => _enviar(recuperar: true),
                              child: const Text('Esqueci a senha'),
                            ),
                          TextButton(
                            onPressed: _ocupado
                                ? null
                                : () => setState(() {
                                    _cadastro = !_cadastro;
                                    _mensagem = null;
                                  }),
                            child: Text(
                              _cadastro
                                  ? 'Já tenho uma conta'
                                  : 'Criar uma conta',
                            ),
                          ),
                        ],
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
