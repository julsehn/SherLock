# Extensió de navegador

Omple formularis d'inici de sessió i desa credencials noves sense donar accés al fitxer de la caixa. L'extensió parla amb l'aplicació per missatgeria nativa; no llegeix mai `vault.json`.

Chrome fa servir Manifest V3 i Firefox Manifest V2. Les dues versions surten del mateix codi.

## Abans de començar

Cal l'aplicació oberta, l'host de missatgeria registrat i un vincle únic entre extensió i aplicació. Sense el vincle, l'extensió s'obre però no pot accedir a la caixa.

```bash
./browser-extension/build.sh
./tools/install_native_host.sh
```

`install_native_host.sh` copia l'host a `~/Library/Application Support/SherLock/NativeMessaging` i escriu els manifests de Chrome i Firefox. Els navegadors basats en Chromium (Edge, Brave) tenen els seus propis directoris i no es registren per defecte.

## Carregar l'extensió

### Chrome

1. Obre `chrome://extensions/` i activa el **Mode de desenvolupador**.
2. Fes **Carrega sense empaquetar** i tria `browser-extension/build/chrome`.
3. Accepta el permís de missatgeria nativa.

### Firefox

1. Obre `about:debugging` i ves a **This Firefox**.
2. Fes **Load Temporary Add-on** i tria `browser-extension/build/firefox/manifest.json`.

Els complements temporals desapareixen en reiniciar Firefox i `build.sh` esborra la carpeta a cada compilació. Torna a carregar-lo després de cada build.

## Vincular el navegador

1. A l'aplicació, ves a **Configuració → Browsers vinculats** i prem **Generar codi per vincular un navegador**.
2. Obre el popup de l'extensió i escriu el codi de sis xifres.

El codi caduca als dos minuts i només funciona un cop. El vincle desa un parell de claus ECDSA P-256 al navegador; la clau pública va a l'aplicació i la privada no surt mai del navegador. Cada petició signa un nonce nou, així que no hi ha cap secret reutilitzable a l'extensió.


## Com viatja una petició

```
pàgina → content script → background (service worker)
       → host natiu (stdio, JSON amb longitud prefixada)
       → http://127.0.0.1:<port>/api/v1 (Bearer)
       → aplicació Tauri
```

L'aplicació publica el port a `~/.password_manager/extension_port`. Si el fitxer no hi és, l'host i el manifest de Firefox fan servir el 8080.

Els content scripts només reben la contrasenya quan l'usuari tria un resultat o quan n'hi ha un de sol, i només per al frame que el navegador identifica com a origen.

## Missatgeria nativa

L'host és `browser-extension/native/sherlock_native.py`, un procés Python que el navegador arrenca per stdio. Els missatges fan servir una longitud de 4 bytes en little-endian seguida de JSON UTF-8, amb un màxim d'1 MB.

El límit de confiança real és el manifest del navegador (`allowed_origins` a Chrome, `allowed_extensions` a Firefox). L'host comprova l'argument del llançador, però no es refia de cap identificador que arribi dins del missatge.

Si l'aplicació no respon, la petició falla; l'host no llegeix la caixa directament.

## Problemes habituals

**"Disconnected" al popup.** L'aplicació no deu estar oberta o l'host no està registrat. Torna a executar `./tools/install_native_host.sh` i reinicia el navegador.

**"Aquest navegador no està vinculat".** Vincula'l des de Configuració. Si l'aplicació s'ha reiniciat, torna a vincular-lo.

**No es troba l'host.** Comprova que `sherlock_native.sh` sigui executable i que el manifest apunti a la còpia instal·lada, no a la carpeta de build.

**Permís denegat a macOS.** Ves a Configuració del Sistema → Privadesa i seguretat i permet executar l'script.

**Firefox carrega codi antic.** Torna a carregar el complement temporal a `about:debugging` després de cada build.

## Fitxers

- `manifest.chrome.json`, `manifest.firefox.json`: manifests.
- `background.js`: service worker, vincle i encaminament de missatges.
- `content.js`, `content.css`: autocompletat i avisos per desar.
- `popup.html`, `popup.js`: popup de l'extensió.
- `native/sherlock_native.py`: host de missatgeria nativa.
- `native/sherlock_native.sh`: embolcall registrat al navegador.
- `build.sh`: genera `build/chrome` i `build/firefox`.

Més detalls sobre el límit de confiança a [SECURITY.md](SECURITY.md).

## Llicència

MIT. Consulta el README principal.
