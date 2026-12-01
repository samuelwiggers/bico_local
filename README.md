# BicoLocal

**Samuel Wiggers Martins**

Aplicativo Flutter acadêmico para encontrar e publicar oportunidades de trabalho no Alto Vale do Itajaí. Inclui busca por localidade e categoria, mapa do serviço, login e registro de interesses.

## Rodar a demonstração

Com o Flutter 3.41.2 ou compatível instalado e no PATH, abra um terminal na raiz do projeto.

```sh
flutter pub get
flutter run -d navegador --dart-define=BICOLOCAL_DEMO=true
```

Para usar o Chrome, troque `navegador` por `edge` ou `chrome`. A demonstração usa dados fictícios em memória. O mapa requer internet. [Instalação do Flutter](https://docs.flutter.dev/install)

## Rodar com Firebase

Esta opção habilita login e grava os anúncios e interesses no Cloud Firestore.

1. No [Console do Firebase](https://console.firebase.google.com/), ative **Authentication → E-mail/senha**. Para teste Web, confira se `localhost` está em **Domínios autorizados**.
2. Crie o banco Firestore **(default)** em modo de produção e publique [firestore.rules](firestore.rules) na aba **Regras**.
3. Registre o app Web e use os valores de `firebaseConfig` do console para preencher `FIREBASE_WEB` em uma cópia de [firebase.config.example.json](firebase.config.example.json) chamada `firebase.config.json`. Se o arquivo local já estiver configurado, use-o.

```sh
flutter run -d edge --dart-define-from-file=firebase.config.json
```

Para Android, registre no mesmo projeto o pacote `br.edu.unidavi.bicolocal`. Preencha `FIREBASE_ANDROID` com os valores do `google-services.json` e troque `edge` pelo ID exibido em `flutter devices`. O modelo lista os campos necessários.

## Verificação

Execute `flutter analyze` e `flutter test`. Com o Firebase configurado, crie uma conta, publique um bico e entre com outra conta para conferir o marcador e salvar o interesse no perfil.

[Documentação acadêmica e capturas de tela](docs/documentacao-projeto.md)
