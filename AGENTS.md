# AGENTS.md — ReForge

## Arquitectura

Antes de proponer cambios estructurales o revisar código, leer `docs/architecture.md`. Es la fuente de verdad; si el código la contradice, actualizar el documento en el mismo cambio.

Resumen operativo:

| Zona | Contiene | Regla |
|---|---|---|
| `lib/features/<feature>/` | Negocio de una funcionalidad de producto: `domain/{entities,repositories,use_cases}`, `data/{models,repositories}`, `presentation/{bloc,pages,widgets}` | Solo esa feature; puede importar `core/`, `app/theme` (dominio/presentación) y `app/di/injector.dart` solo para singletons globales de `core/` |
| `lib/app/` | Composición (arranque, DI, router, generados) **más** la feature de aplicación `theme/` con las mismas capas internas | El composition root arma; `app/theme` puede importar `core/` y lo consumen `app/app.dart` y las pantallas |
| `lib/core/` | Base de datos compartida, migraciones, diagnósticos, l10n, extensiones, constantes, estados base y errores | No importa `app/` ni `features/` ni `presentation`, salvo `core/database/` para tablas/modelos/entidades por Drift |
| `test/` | `test/core/` para código compartido; `test/features/<feature>/` para features | Tests por interfaz pública |

- **`app/` arma, `core/` presta, `features/` decide.**
- La base de datos compartida va en `core/database/`. Las tablas y modelos Drift viven en la capa `data` de su feature (hoy `app/theme/data/models/theme_model.dart`).
- `core/database` puede importar tablas, modelos y entidades de una feature o de `app/theme`: `@DriftDatabase` enumera las tablas en tiempo de compilación. Esa es la excepción deliberada de Drift; cualquier otro import de `core/` hacia `app/` o `features/` está prohibido.
- `features/` no importa `app/app.dart`, `app/bootstrap.dart` ni `app/routing/`. Sí puede importar el dominio/presentación de `app/theme` y `app/di/injector.dart` solo para resolver singletons globales de `core/` (hoy `Diagnostics`); los repositorios y BLoCs propios de la feature llegan por constructor o `BlocProvider`.
- Dominio sin Flutter/UI ni `data`/`presentation`; la desviación actual de `app/theme/domain/entities/theme.dart` está registrada en `docs/architecture.md` §11.
- Estado y modelos inmutables con `Equatable` y `copyWith` (generado con `@copyWith` o manual). Errores con `AppException` sellada (`code`, `tag`), `mapException` en la frontera y `ErrorTagL10n.messageFor` en la UI.

## Durante las revisiones

- [ ] Dirección de dependencias: `app → core|features`; `features → core|app/theme|app/di (solo singletons de core)`; `app/theme → core`; `core` fuera de `database/` no importa `app/` ni `features/`; `core/database/` solo importa tablas/modelos/entidades por Drift.
- [ ] Modelos de dominio inmutables y sin paquetes de UI ni `data`/`presentation` (salvo la desviación registrada).
- [ ] `@DriftDatabase` en `core/database/app_database.dart` incluye las tablas nuevas; la DB sigue en `core/database/`.
- [ ] Cambios de `schemaVersion` rellenan `schemaUpgrade` en `core/database/migrations/on_upgrade.dart` y actualizan el snapshot.
- [ ] Errores nuevos: `ErrorTag`, mensajes en `app_en.arb` y `app_es.arb`, caso en `error_tag_l10n.dart`; excepciones mapeadas con `mapException`.
- [ ] BLoCs/Cubits con sufijo `Bloc`/`Cubit` y archivo `_bloc.dart`/`_cubit.dart` para auto-registro; casos de uso en `domain/use_cases`.
- [ ] Rutas nuevas registradas en `app_router.dart`; textos nuevos en `app_en.arb` y `app_es.arb`.
- [ ] No editar a mano `app_database.g.dart`, `injector.config.dart`, `app_localizations*.dart` ni `assets.gen.dart`.
- [ ] Tests nuevos ejercitan la feature por su interfaz pública (`test/features/<feature>/` o `test/core/`).

## Formato de las revisiones de arquitectura

Toda revisión de arquitectura se escribe para un programador humano que **no vio la conversación**. El objetivo es que entienda qué pasa y qué opciones buenas hay, no recibir una lista de defectos.

Estructura obligatoria, en este orden:

1. **Flujo actual de punta a punta.** Antes de señalar problemas, describir cómo funciona hoy el recorrido completo (arranque, DI, datos, UI) con un diagrama simple. Sin esto, los hallazgos no se entienden.
2. **Hallazgos explicados.** Uno por sección, respondiendo siempre cuatro preguntas:
   - **Qué pasa hoy:** el mecanismo, con evidencia `ruta:línea`.
   - **Por qué importa:** la consecuencia concreta para el usuario o el equipo.
   - **Opciones:** las alternativas viables, cada una con su costo y su contrapartida.
   - **Recomendación:** cuál conviene y **con qué criterio**, incluyendo cuándo dejaría de aplicar.
3. **Riesgos transversales.** Tests, CI, datos, configuración y reglas del proyecto que no se ven en un archivo puntual.
4. **Hoja de ruta.** Ordenada por costo de equivocarse, no por gravedad percibida.
5. **Decisiones abiertas.** Lo que requiere criterio de producto o de equipo, explícito y separado de lo técnico.

Reglas:

- Explicar el mecanismo, no solo el síntoma. "El cubit queda cerrado" no alcanza; hay que decir quién lo cierra y por qué.
- Verificar el comportamiento de una dependencia contra su fuente (pub-cache o documentación) antes de afirmarlo. Si el código contradice `docs/architecture.md`, corregir el documento en el mismo cambio.
- Ninguna opción sin costo y contrapartida; ninguna recomendación sin criterio.
- Nada de afirmaciones sin evidencia ni listas de issues sin explicación.
- Español neutro, sin voseo ni slang.
- Guardar el resultado en `plans/reviews/<NNN>-(<DD-mm-YY>)/`, donde `NNN` es el correlativo de la carpeta con tres dígitos, por orden cronológico de fechas: la carpeta nueva toma el último + 1. Dentro de la carpeta, el archivo se llama `<NN>-<descripción>-<HH:MM>.md`, con dos dígitos; su correlativo empieza en `01` y se reinicia en cada carpeta, siguiendo el orden por hora. El número del archivo encabeza también su título. Ejemplo: `plans/reviews/001-(06-12-26)/01-revision-arquitectura-17:30.md`, con título `# 01 · Revisión de arquitectura — ReForge`.
