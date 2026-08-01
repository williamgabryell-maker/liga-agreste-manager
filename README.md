
# liga-agreste-manager

# Liga Agreste Manager

Base Flutter para gerenciamento de campeonatos de futebol, com suporte ao
Flutter Web para o painel administrativo.

## Arquitetura

O código da aplicação fica em `lib/src` e é organizado por responsabilidade:

- `app`: composição da aplicação e configuração global.
- `core`: recursos compartilhados, como tema, constantes e erros.
- `features`: módulos de negócio, cada um separado em `data`, `domain` e
	`presentation`.

Os módulos preparados são: autenticação, campeonatos, equipes, atletas, jogos,
classificação, arbitragem, financeiro e configurações.

## Firebase

A infraestrutura para Firebase deverá ser conectada na camada `data` quando as
funcionalidades forem implementadas. Os arquivos gerados pelo FlutterFire não
foram incluídos nesta etapa, pois ainda não há um projeto Firebase associado.

## Executar

```bash
flutter pub get
flutter run -d chrome
```

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

