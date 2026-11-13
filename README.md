# VolgAthletics - App Mobile

Aplicación movíl de **VolgAthletics** desarrollada en **Flutter**, en esté README se documenta la configuración, arquitectura, convenciones y flujo de trabajo del proyecto para que cualquier desarrollador pueda incorporarse rápidamente.

---

# Tabla de contenido

[Descripción general](#descripción-general)
[Requisitos previos](#requisitos-previos)
[Instalación y configuración](#instalación-y-configuración)
[Variables de entorno](#variables-de-entorno)
[Estructura del proyecto](#estructura-del-proyecto)
[Arquitectura y stack tecnológico](#arquitectura-y-stack-tecnológico)
[Comandos útiles](#comandos-útiles)
[Generación de íconos de la app](#generación-de-íconos-de-la-app)
[Convenciones de código](#convenciones-de-código)
[Flujo de trabajo con Git](#flujo-de-trabajo-con-git)
[Solución de problemas comunes](#solución-de-problemas-comunes)

---

# Descripción general

**VolgAthletics Mobile** es la aplicación cliente para la plataforma VolgAthletics, orientada al seguimiento y gestión de actividades deportivas. Está construida con Flutter para ofrecer una experiencia nativa en **Android** e **iOS** desde una única base de código.

| Campos             | Valor           |
|--------------------|-----------------|
| Nombre del paquete | `volgathletics` |
| Version actual     | `0.1.0+1`       |
| SDK de Dart        | `^3.13.7`       |
| Plataformas        | Android + iOS   |

---

# Requisitos previos

Antes de comenzar, asegúrate de tener instalado:

- **Flutter SDK** `3.x` o superior → Guía de instalación
- **Dart SDK** `^3.13.7` (viene incluido con Flutter)
- **Android Studio** con el SDK de Android y un emulador configurado (para Android)
- **Xcode** (solo macOS, para iOS)
- **Git** para control de versiones

Verifica tu entorno

```bash

    flutter doctor

```
> [!NOTE]
> No continúes hasta que `flutter doctor` no muestre errores criticos en las 
> plataformas que vas a utilizar.

---

# Instalación y configuración

Sigue estos pasos en orden:

## 1. Clona el repositorio

```bash 

    git clone <URL_DEL_REPOSITORIO>
    cd volgathletics

```

## 2. Instala las dependencias

```bash

    flutter pub get

```

## 3. Configura las variables de entorno

Copia el archivo de ejemplo y completa los valores **(ver sección Variables de entorno)**.

```bash

    cp .env.example .env

```

> [!IMPORTANT]
> El archivo `.env` **no dede subirse al repositorio**. Ya está incluido en el `.gitignore`

## 4. Ejecuta la app

```bash

    flutter run

```

Para elegir un dispositivo especifico:

```bash

    flutter devices          # lista dispositivos disponibles
    flutter run -d <device_id>

```

---

# Variables de entorno

El proyecto utiliza `flutter_dotenv` para gestionar configuración sensible sin exponerla en el código

## Archivo `.env` requerido

Ubicado en la raíz del proyecto:

```env
    API_BASE_URL=https://api.volgathletics.com
    API_TIMEOUT=30
    ENVIRONMENT=development

```

## Reglas de uso
- **Sí**: Declara el archivo en `pubspec.yaml` bajo `assets`: (ya está configurado).
- **Sí**: Carga el archivo al inicio de la app antes de cualquier uso:

```dart

    await dotenv.load(fileName: ".env");

```

- **No**: Hardcodees URLs, tokens o claves directamente en el código.
- **No**: Subas el archivo `.env` real al repositorio.
- **Sí**: Mantén un `.env.example` con las claves (sin valores reales) para nuevos desarrolladores.

---

# Estructura del proyecto

> [!NOTE]
> Cada **features** es autocontenida. Si necesitas algo compartido entre features, va en `core/`. Evita
> dependencias cruzadas entre features.

```text

    volgathletics/
    ├── android/                    # Proyecto nativo Android
    ├── ios/                        # Proyecto nativo iOS
    ├── assets/
    │   └── icon/                   # Íconos de la app (launcher icons)
    ├── lib/
    │   ├── core/                   # Utilidades, constantes, tema global
    │   ├── features/               # Módulos por funcionalidad
    │   │   └── <feature>/
    │   │       ├── data/           # Repositorios, datasources, modelos
    │   │       ├── domain/         # Entidades y casos de uso
    │   │       └── presentation/   # Widgets, pantallas, providers
    │   ├── router/                 # Configuración de GoRouter
    │   └── main.dart               # Punto de entrada
    ├── test/                       # Pruebas unitarias y de widgets
    ├── .env                        # Variables de entorno (NO versionar)
    ├── .env.example                # Plantilla de variables
    ├── pubspec.yaml                # Dependencias y configuración
    └── README.md

```

---

# Arquitectura y stack tecnológico

## Stack principal

| Paquete              | Version   |  Proósito                 |
|----------------------|-----------|---------------------------|
| `flutter_riverpod`   | `^2.5.1`  | Gestión de estado         |
| `go_router`          | `^14.0.0` | Navegación declarativa    |
| `dio`                | `^5.4.0`  | Cliente HTTP              |
| `shared_preferences` | `^2.2.2`  | Persistencia local simple |
| `flutter_dotenv`     | `^6.0.1`  | Variables de entorno      |
| `google_fonts`       | `^9.0.0`  | Tipografía                |

## Principios de arquitectura

- **Feature-first**: la carpeta `lib/features/` agrupa todo por dominio funcional.
- **Separación por capas**: `data` → `domain` → `presentation`.
- **Riverpod** como única fuente de verdad para el estado. Se prefieren `Provider`, `Notifier` y `AsyncNotifier` antes que `StatefulWidget` con lógica.
- **Dio** centralizado en un cliente configurado (interceptores, base URL, timeouts) dentro de `core/network/`.
- **GoRouter** centraliza todas las rutas en `lib/router/`. Las rutas se definen de forma declarativa y tipada.

---

# Comandos útiles

## Desarrollo

```bash

    # Instalar / actualizar dependencias
    flutter pub get

    # Ejecutar en modo debug
    flutter run

    # Ejecutar en modo release
    flutter run --release

    # Hot reload (dentro de la sesión)
    r

    # Hot restart
    R

```

## Calidad de código

```bash

    # Analizar el proyecto en busca de problemas
    flutter analyze

    # Formatear todo el código
    dart format lib/ test/

    # Ejecutar pruebas
    flutter test

    # Ejecutar pruebas con cobertura
    flutter test --coverage

```

## Build de producción

```bash

    # Android — APK
    flutter build apk --release

    # Android — App Bundle (recomendado para Play Store)
    flutter build appbundle --release

    # iOS (requiere macOS + Xcode)
    flutter build ios --release

```

## Limpieza

```bash

    flutter clean
    flutter pub get

```

---

# Generación de íconos de la app

El proyecto usa `flutter_launcher_icons` para generar los íconos de Android e iOS desde una única imagen fuente.

## Configuración (`pubspec.yaml`)

```yaml

    dev_dependencies:
    flutter_launcher_icons: ^0.14.4

    flutter_launcher_icons:
    android: "launcher_icon"
    ios: true
    image_path: "assets/icon/VolgAthletics_icon_mobile.png"
    min_sdk_android: 21

```

## Requisitos de la imagen

- Formato **PNG** con fondo (no transparente si se usa como ícono adaptativo base).
- Tamaño recomendado: **1024×1024 px**.
- Ubicación exacta: `assets/icon/VolgAthletics_icon_mobile.png`.

## Generar los íconos

Cada vez que modifiques la imagen fuente:

> [!NOTE]
> Este paso **no se ejecuta automáticamente**. Si cambias la imagen, debes volver a correr
> el comando y hacer commit de los archivos generados en `android/` e `ios/`.

```bash
    
    dart run flutter_launcher_icons

```

---

# Convenciones de código

|Elemento              | Convención                     | Ejemplo                   |
|----------------------|--------------------------------|---------------------------|
|Archivos              | `snake_case`                   | `workout_repository.dart` |
|Clases                | `PascalCase`                   | `WorkoutRepository`       |
|Variables / funciones | `camelCase`	                | `fetchWorkouts()`         |
|Constantes	           | `camelCase` con `const`        | `const defaultTimeout`    |
|Providers	           | `camelCase` + sufijo `Provider`| `authProvider`            |

## Estilo general

- **Usa** `const` siempre que sea posible.
- **Prefiere** `StatelessWidget` salvo que necesites estado local real.
- **Maneja** errores explícitamente con `AsyncValue.when` en UI.
- **Documenta** clases y métodos públicos con `///`.
- **Mantén** widgets cortos; extrae subwidgets privados (`_MyWidget`) si supera ~100 líneas.
- **No** dejes `print()` en el código productivo. Usa un logger.
- **No** hardcodees strings visibles; considera un archivo de localización si crece

## Linter

El proyecto usa `flutter_lints ^6.0.0`. Configuración en `analysis_options.yaml`. **Los PRs no se aceptan si** `flutter analyze` **reporta issues.**

---

# Flujo de trabajo con Git
Rama	Propósito
main	Código estable y desplegable
develop	Integración de nuevas features
feature/<nombre>	Nueva funcionalidad
fix/<nombre>	Corrección de bugs
hotfix/<nombre>	Corrección urgente sobre main

