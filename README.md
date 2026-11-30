# Pensamientos_Remote

Pensamientos_Remote is a legacy ActionScript 3 / Adobe AIR interactive installation that places animated thought bubbles over live webcam or face-tracking input. It can use a local face-detection server over TCP (`localhost:6789`) instead of D-Imager input, and includes packaged Windows AIR builds plus a small face-detector helper.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

For security reasons, some parts of the project may have been edited or removed.

## Requirements / How to run

- **Language:** ActionScript 3.0; **toolchain:** Adobe Flash Professional/Animate with AIR 13.0 or later SDK/runtime.
- **Main source:** `dev/Bocadillos.as` and `dev/Bocadillos.fla` (output `Bocadillos.swf`); application descriptor `dev/Bocadillos-app.xml`.
- **Bundled libraries:** `dev/greensock.swc` (TweenNano), `dev/PanelRegistro.swc`, `dev/PanelRegistroWeb.swc`, `dev/textLayout_2.0.0.232.swz`, and the AS3NUI AIR Kinect ANE 2.3.0 included in the packaged apps.
- **Target environment:** Windows x86, webcam, Adobe AIR 13.0 runtime. The prebuilt apps are `release/Pensamientos_remote.app/Pensamientos.exe` and `release/Pensamientos_noreg_demo.app/Pensamientos.exe`.
- **Configuration:** edit the relevant `config.xml` (camera resolution/FPS, calibration, server URL/port, phrases, adornments). For the remote face-detector mode, run `release/MSFaceDetector_release/Launch_Face_Detector.bat` before starting the app.
- **Optional face detector:** `release/MSFaceDetector_release/` ships OpenCV 2.4.7 DLLs and a Haar cascade; it listens/connects using the `server` settings in `config.xml`.

## Disclaimer

The software is provided "as is", without warranty of any kind. No liability is accepted for errors, data loss, or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

---

# Pensamientos_Remote

Pensamientos_Remote es una instalación interactiva antigua, desarrollada en ActionScript 3 / Adobe AIR, que muestra bocadillos de pensamiento animados sobre la imagen de una cámara web o de un sistema de seguimiento de rostros. Puede usar un servidor local de detección de rostros mediante TCP (`localhost:6789`) en lugar de la entrada D-Imager, e incluye aplicaciones AIR empaquetadas para Windows y un pequeño auxiliar de detección de rostros.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Por motivos de seguridad, es posible que algunas partes del proyecto se encuentren editadas o eliminadas.

## Requisitos / Cómo ejecutar

- **Lenguaje:** ActionScript 3.0; **herramientas:** Adobe Flash Professional/Animate con AIR 13.0 o posterior.
- **Código principal:** `dev/Bocadillos.as` y `dev/Bocadillos.fla` (salida `Bocadillos.swf`); descriptor `dev/Bocadillos-app.xml`.
- **Librerías incluidas:** `dev/greensock.swc` (TweenNano), `dev/PanelRegistro.swc`, `dev/PanelRegistroWeb.swc`, `dev/textLayout_2.0.0.232.swz` y la extensión AS3NUI AIR Kinect ANE 2.3.0 incluida en las aplicaciones empaquetadas.
- **Entorno:** Windows x86, cámara web y entorno de ejecución Adobe AIR 13.0. Las aplicaciones compiladas son `release/Pensamientos_remote.app/Pensamientos.exe` y `release/Pensamientos_noreg_demo.app/Pensamientos.exe`.
- **Configuración:** edita el `config.xml` correspondiente (resolución/FPS de cámara, calibración, URL/puerto del servidor, frases y adornos). Para el modo remoto de detección de rostros, ejecuta `release/MSFaceDetector_release/Launch_Face_Detector.bat` antes de iniciar la aplicación.
- **Detector de rostros opcional:** `release/MSFaceDetector_release/` incluye DLL de OpenCV 2.4.7 y un clasificador Haar; se conecta usando los ajustes `server` de `config.xml`.

## Aviso

El software se proporciona «tal cual», sin ningún tipo de garantía. No se acepta responsabilidad por errores, pérdida de datos o daños que puedan producirse por su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).
