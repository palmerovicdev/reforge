# AGENTS.md — ReForge

## Arquitectura

Antes de proponer cambios estructurales o revisar código, leer `docs/architecture.md`. Es la fuente de verdad; si el código la contradice, actualizar el documento en el mismo cambio.

Resumen operativo:

| Zona | Contiene | Regla |
|---|---|---|
| `features/<feature>/` | Negocio de una funcionalidad: `domain`, `infrastructure`, `presentation` | Solo esa feature; nunca importa `app/` |
| `core/` | Base de datos compartida, l10n, extensiones, constantes, estados base | No importa `app/` ni `presentation` |
| `app/` | Arranque, DI, router, instanciación de servicios | Es el composition root; sin lógica de negocio |

- **`app/` arma, `core/` presta, `features/` decide.**
- La base de datos compartida va en `core/database/`. No va en `app/` ni dentro de una feature.
- `core` puede importar modelos y tablas de features: `@DriftDatabase` enumera las tablas en tiempo de compilación. Esa es la excepción deliberada.
- Dominio sin Flutter ni infrastructure. Estado inmutable con `Equatable` y `@CopyWith()`.

## Durante las revisiones

- [ ] Dirección de dependencias: `app → core|features`, `features → core`; prohibido `features → app`, `core → app`, `core → presentation`.
- [ ] Modelos de dominio inmutables, sin importar paquetes de UI ni de `infrastructure`.
- [ ] `@DriftDatabase` incluye las tablas nuevas; la DB sigue en `core/database/`.
- [ ] Cambios de `schemaVersion` incluyen `onUpgrade`.
- [ ] Cubits/BLoCs con sufijo `Cubit`/`Bloc` y archivo `_cubit.dart`/`_bloc.dart` para auto-registro.
- [ ] Rutas nuevas registradas en `app_router.dart`; textos nuevos en `app_en.arb` y `app_es.arb`.
- [ ] No editar a mano `app_database.g.dart`, `injector.config.dart` ni `app_localizations*.dart`.
- [ ] Tests nuevos ejercitan la feature por su interfaz pública (`test/features/<feature>/`).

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
