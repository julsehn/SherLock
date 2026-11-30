# Seguretat de l'extensió

## Límit de confiança

- L'extensió només parla amb `browser-extension/native/sherlock_native.py` per missatgeria nativa. El navegador decideix quin host pot arrencar segons el manifest.
- L'host crida l'API local a `http://127.0.0.1:<port>/api/v1`; el port és a `~/.password_manager/extension_port`.
- El vincle és independent de la instal·lació. Un navegador no vinculat no rep res: l'aplicació genera un codi de sis xifres que caduca als dos minuts, l'extensió registra una clau pública ECDSA P-256 i cada petició signa un nonce nou.
- La interfície de l'aplicació fa servir IPC de Tauri; l'extensió no hi té accés.

## Què es desa on

- La caixa segueix xifrada al disc i només es desxifra dins de l'aplicació.
- L'extensió desa la clau privada i el client id a `browser.storage.local`. No desa credencials ni la caixa.
- El núvol rep blobs xifrats i metadades del compte; mai la contrasenya mestra.
- Els content scripts construeixen els avisos a partir del text de la pàgina, però no posen contrasenyes en atributs del DOM.

## A tenir en compte

- El servei local només accepta connexions de loopback i valida la signatura del client o el testimoni de sessió.
- Instal·lar l'host no autoritza cap navegador; el vincle és el que autoritza. Si l'ordinador és compartit, revoca el vincle a **Configuració → Browsers vinculats**.
- Aquest document és un resum. La referència és el codi de l'host i del servidor Rust.
