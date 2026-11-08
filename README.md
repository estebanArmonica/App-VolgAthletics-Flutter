# volgathletics

A new Flutter project.


```text
    lib/
    ├── core/                  # Todo lo transversal
    │   ├── config/            # Tema, colores, fuentes
    │   ├── network/           # Cliente HTTP (Dio), interceptores
    │   └── router/            # Configuración de GoRouter o AutoRoute
    ├── features/              # Aquí vive la lógica por rol o por dominio
    │   ├── auth/              # Login (compartido)
    │   │   ├── data/          # Repositorios y modelos API
    │   │   ├── domain/        # Entidades y casos de uso
    │   │   └── presentation/  # Pantallas y widgets (UI)
    │   ├── encargado/         # Dashboard, clases, pagos
    │   ├── profesor/          # Clases, asistencia
    │   ├── apoderado/         # Pagos, alumnos
    │   └── alumno/            # Asistencia, clases
    └── main.dart              # Punto de entrada

```