# IPTV Advanced — Full Source (Flutter)

Este pacote contém o código-fonte completo do app **IPTV Advanced** com as seguintes funcionalidades:
- Login (Firebase Email/Password) — tela de autenticação incluída.
- Gerenciamento de múltiplas playlists M3U.
- Parser M3U (EXTINF) e player com `better_player` (ExoPlayer no Android).
- Favoritos (SQLite via `sqflite`).
- Tela básica de PIN parental (usa `flutter_secure_storage`).
- UI para casting (placeholder) — implementação real de Chromecast exige setup nativo.

## O que eu entrego aqui
- Código-fonte completo pronto para você abrir no Android Studio / VS Code.
- `pubspec.yaml` com dependências.
- Instruções de build e deploy abaixo.

## Limitações técnicas (importante)
- NÃO gerei APKs neste ambiente. **Eu não consigo compilar um APK ou enviar para a Play Store a partir daqui** porque a construção do APK requer o Android SDK e ferramentas nativas (Java/Gradle) que não estão disponíveis no ambiente atual.
- Chromecast: o projeto inclui botões/UI, mas **o suporte completo ao Chromecast requer configuração nativa e possivelmente código Java/Kotlin/Obj-C/Swift**. Forneço instruções e snippets para implementar na pasta `android/` manualmente.

## Como gerar um APK pronto (passo a passo)
1. Instale o Flutter SDK e configure o Android toolchain (Android Studio, SDK, Java).
2. Abra o projeto em Android Studio (menu: Open an existing Android Studio project).
3. Adicione o arquivo `android/app/google-services.json` (Firebase) se quiser usar autenticação.
4. No terminal do projeto, execute:
   - `flutter pub get`
   - Para debug APK: `flutter build apk --debug`
   - Para release APK (prod): configure assinatura e execute `flutter build apk --release`
5. O APK será gerado em `build/app/outputs/flutter-apk/app-release.apk` (ou debug path).

## Passos extras recomendados
- Configurar SHA keys no Firebase console para autenticação.
- Implementar Chromecast nativo: use o SDK Cast da Google no módulo Android e exponha via MethodChannel ao Flutter.
- Testar múltiplas playlists, EPGs e tratar streams instáveis com reconexão/caching.
- Revisar políticas de conteúdo antes de publicar no Google Play.

## Arquivos no pacote
- lib/main.dart
- lib/screens/* (home, player, auth, pin, playlist_manager)
- lib/services/* (m3u_parser, storage, favorites_db, auth_service)
- pubspec.yaml

## Próximos passos que eu posso fazer (escolha)
A) Ajudar você a compilar o APK localmente, passo a passo.  
B) Gerar instruções detalhadas e snippets nativos Android para Chromecast.  
C) Implementar build automatizado (CI) com GitHub Actions para gerar APKs quando você subir o código.  
D) Fornecer um APK já assinado se você me enviar as chaves de assinatura (recomendo não enviar chaves privadas aqui).

Escolha uma opção (A–D) ou peça algo específico e eu já prossigo com o que preferir.
