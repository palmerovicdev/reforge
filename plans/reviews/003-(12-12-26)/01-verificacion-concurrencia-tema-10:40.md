# 01 · Verificación de la corrección de concurrencia del tema

- **Fecha:** 12-12-2026 10:40
- **Alcance:** el cambio sin commitear en `lib/app/theme/presentation/bloc/app_theme_bloc.dart` y `app_theme_state.dart`, contrastado con la sección 2.4 de `plans/reviews/002-(09-12-26)/01-revision-arquitectura-20:02.md`.
- **Fuentes verificadas:** `bloc_concurrency` 0.3.2 y `bloc` 9.2.3 en el pub-cache (la revisión anterior citaba 0.3.1; la diferencia entre ambas versiones es solo de ignores de lint, la semántica es la misma), documentación oficial de `bloc_concurrency` y los 38 tests del proyecto.
- **Verificación ejecutada:** `flutter test` (38 aprobados), `flutter analyze` (2 infos en archivo generado) y tres pruebas deterministas temporales con repositorios falsos y escrituras controladas por `Completer`. Las pruebas temporales se ejecutaron fuera del árbol de trabajo y se eliminaron.
- **Conclusión:** el cambio implementa la mitad visible de la recomendación 2.4 —agrega `emit.isDone` y mueve el destino del reintento al estado—, pero **no cierra el hallazgo**. Introduce dos regresiones verificadas: escrituras en cascada del tema anterior cuando dos eventos se solapan, y pérdida de la acción de reintento después de un guardado exitoso.
- **Reverificación 12-12-2026 10:46:** el código actual cambió `restartable()` por `sequential()` y eliminó `_reverse()`, con lo que el hallazgo 2.1 quedó cerrado: dos guardados rápidos producen solo `WRITES: [light, dark]` y `STATE: dark`. El hallazgo 2.2 sigue abierto: `savedTheme` continúa fuera de `props` y sin limpieza explícita; con un primer guardado exitoso y un segundo fallido se observa `CAN_RETRY: false` y `SAVED: null`. Los 38 tests siguen aprobando, por lo que ninguna de las dos regresiones quedó fijada como test.

---

## 1. Flujo actual de punta a punta

**Arranque y composición**

```
main() → bootstrap() → configureDependencyInjection() → App → MultiBlocProvider(AppThemeBloc)
                                                          → BlocBuilder<AppThemeBloc, AppThemeState>
                                                          → MaterialApp.router → HomePage
```

El DI crea `AppDatabase` como singleton (`core/database/app_database.dart:13-16`), abre `db.sqlite` en el directorio de soporte de la app sobre un isolate (`core/database/connection.dart:10-18`), registra `ThemeRepositoryImpl` como `ThemeRepository` y `AppThemeBloc` como singleton. El constructor del Bloc se suscribe a `watchTheme()` (`app_theme_bloc.dart:22-26`).

**Camino de guardado**

```
HomePage (FAB guardar) → ChangeThemeEvent(shouldSync: true) → pipeline restartable
  → _onChangeTheme → _syncTheme → emit(savedTheme) → ThemeRepository.setTheme
  → Drift insertOnConflictUpdate → SQLite
  → stream de Drift → watchTheme() → ChangeThemeEvent(shouldSync: false)
  → state.withTheme(...) → BlocBuilder → tema aplicado
```

El FAB de previsualización (`home_page.dart:51-65`) y el de guardar (`:66-81`) calculan el modo siguiente desde el tema mostrado. El error sigue otro camino: `catch` → `ErrorEvent` (pipeline `sequential`) → `withError` → `BlocListener` en `HomePage` (`home_page.dart:19-41`) → SnackBar con reintento → `RetryThemeSyncEvent` (pipeline `sequential`) → `_syncTheme`.

**La fractura relevante para esta revisión:** la escritura y la confirmación vuelven a entrar por el mismo pipeline `restartable`, y los tres tipos de evento tienen colas independientes. El guard `emit.isDone` se activa cuando un evento nuevo cancela al handler anterior, pero la operación de E/S ya iniciada no se cancela.

---

## 2. Hallazgos explicados

### 2.1 El guard `emit.isDone` revierte en lugar de retirarse, y encadena escrituras del tema anterior

**Qué pasa hoy.** `_syncTheme` escribe `savedTheme` antes del `await` (`app_theme_bloc.dart:99`), espera la escritura (`:103`) y, si `emit.isDone` es verdadero, llama a `_reverse()` y retorna (`:104-107`, `:111-114`). `_reverse()` (`:80-84`) lee `state.savedTheme` y añade otro `ChangeThemeEvent(shouldSync: true)`, que entra al mismo pipeline `restartable` (`:28-31`).

La fuente de `bloc_concurrency` 0.3.2 (`lib/src/restartable.dart`) establece que al cancelar un handler se ignoran sus emisiones posteriores, pero **`any pending Future or I/O operations will continue running to completion`**. En `bloc` 9.2.3 la cancelación del stream del transformador llama a `emitter.cancel` (`lib/src/bloc.dart:208-213`) y `isDone` pasa a `true` (`lib/src/emitter.dart:139`). Es decir: el handler cancelado seguirá escribiendo, y ahora además añade una escritura nueva con el valor anterior.

**Evidencia.** Con dos `ChangeThemeEvent(shouldSync: true)` rápidos y escrituras controladas, la secuencia observada fue:

```
WRITES: [light, dark, system, system, system, system, system, system]
STATE:  null
```

`light` y `dark` son los valores elegidos; `system` es el tema previo que `_reverse()` reintroduce. `await _reverse()` no espera ninguna operación: la función solo hace `add` y retorna, así que el `await` no serializa nada.

**Por qué importa.** El valor que queda persistido puede ser el que el usuario cambió antes del último toque, y el estado final puede no mostrar ninguno de los dos. Cada handler cancelado genera una escritura adicional: con una ráfaga de eventos el número de revertidos crece con la ráfaga. Esto es más grave que el problema original que pretendía corregir 2.4, porque ahora la capa de presentación escribe activamente un valor obsoleto.

**Opciones.**

- **A) Quitar `_reverse()` y que `emit.isDone` solo haga `return`.**
  - Costo: bajo (borrar una función y dos llamadas).
  - Contrapartida: insuficiente por sí sola. Con `restartable`, las E/S en vuelo de los handlers cancelados siguen completándose y pueden llegar fuera de orden; se evita la cascada, no la inversión de escrituras.
- **B) Un solo pipeline `sequential()` para `ChangeThemeEvent`, sin `_reverse()`.**
  - Costo: bajo (cambiar un transformer y borrar `_reverse`).
  - Contrapartida: una escritura lenta bloquea la cola de eventos de tema. Para un ajuste de tema es aceptable; dejaría de serlo si la escritura incluyera operaciones largas o varias entidades.
- **C) Sacar la escritura del Bloc y serializarla en infraestructura** (opción B de la revisión anterior).
  - Costo: medio (una pieza nueva y un contrato).
  - Contrapartida: más indirección para una operación hoy trivial; es la forma correcta cuando varias features escriben la misma fila.
- **D) Mantener el código actual.**
  - Costo: cero.
  - Contrapartida: comportamiento de revertido verificado, sin test que lo detecte.

**Recomendación: B ahora, C cuando exista una segunda escritura que compita por la misma fila.** El criterio para B es que el evento sea una escritura única y rápida: `sequential` garantiza orden y elimina la cancelación que dispara `_reverse`. El criterio para pasar a C es la aparición de dos operaciones que puedan solaparse sobre el mismo dato, o una escritura que bloquee la interacción. La opción A puede acompañar a B como defensa ante `close()`, pero no sustituye la serialización.

---

### 2.2 `savedTheme` cambió al estado pero quedó fuera de `props` y se limpia por efecto colateral

**Qué pasa hoy.** `app_theme_state.dart:16` declara `savedTheme`, pero `props` solo contiene `themeState` (`:18-21`). `copyWith` usa `savedTheme ?? this.savedTheme` (`:23-29`), por lo que no puede asignar `null` explícitamente. La única forma de limpiarlo es `withTheme` (`:31-33`), que construye un `AppThemeState` nuevo sin pasar ese campo. Además, `bloc` descarta emisiones donde el estado nuevo es igual al actual (`bloc-9.2.3/lib/src/bloc.dart:200`).

**Evidencia.** Con un primer guardado exitoso y un segundo fallido, la salida observada fue:

```
WRITES:     [light, dark]
ERROR:      UnknownException(9001, ErrorTag.unknown)
CAN_RETRY:  false
SAVED_THEME: null
```

Hubo una escritura fallida, pero la acción de reintento no aparece. La revisión anterior proponía mover `_failedTheme` al estado; el movimiento se hizo de forma incompleta.

**Por qué importa.** El reintento desaparece justo en el escenario normal: después de haber guardado correctamente al menos una vez. El mecanismo de limpieza es implícito y frágil: si `withTheme` se reescribe usando `copyWith`, `savedTheme` nunca se limpia y el reintento queda disponible para siempre. Que `savedTheme` no esté en `props` también significa que un cambio aislado en ese campo puede ser descartado por `bloc`.

**Opciones.**

- **A) Incluir `savedTheme` en `props` y agregar una operación explícita para limpiarlo** (por ejemplo `withSavedTheme(null)`).
  - Costo: bajo-medio (un campo en `props`, un método, un test).
  - Contrapartida: más superficie de estado; cada cambio de `savedTheme` produce una reconstrucción de la UI.
- **B) Guardar el destino del reintento dentro del error tipado de la feature.**
  - Costo: medio.
  - Contrapartida: la taxonomía de errores pasa a conocer el tema, acoplando dominio y presentación.
- **C) Volver al campo privado `_failedTheme` del Bloc.**
  - Costo: bajo.
  - Contrapartida: reinstaura el estado oculto que la revisión anterior quería eliminar; `HomePage` leería un getter que no dispara reconstrucción.

**Recomendación: A.** El criterio es que `canRetryLastSync` ya es una lectura pública de la UI (`home_page.dart:33`) y por lo tanto debe derivar de un estado observable. B solo se justifica si la taxonomía de errores se convierte en la fuente de verdad de la UI de error; C es un retroceso frente al hallazgo original.

---

### 2.3 La suite actual no puede detectar ninguno de los dos defectos

**Qué pasa hoy.** El fake del test (`test/features/theme/presentation/bloc/app_theme_bloc_test.dart:12-32`) tiene un `StreamController` que nunca recibe datos y una escritura que solo cuenta y falla bajo demanda. Los cuatro tests (`:48-103`) cubren un error aislado, un reintento exitoso, el cambio local y el reintento sin nada pendiente. `flutter test` termina con 38 pruebas aprobadas y `flutter analyze` con 2 infos en `app_localizations.dart`, un archivo generado.

**Por qué importa.** El cambio bajo revisión pasa la suite completa y `analyze` sin errores. Sin un test con dos escrituras solapadas ni otro con fallo posterior a un éxito, la corrección parece terminada cuando no lo está.

**Opciones.**

- **A) Agregar tres tests de regresión con completers controlados:** dos escrituras rápidas, fallo tras éxito y una escritura cuyo stream emite.
  - Costo: bajo (el fake actual se amplía; no se necesita base real).
  - Contrapartida: los tests dependen del orden de microtasks, por lo que deben usar completers explícitos y no `Future.delayed` arbitrarios.
- **B) Test de integración con Drift en memoria.**
  - Costo: medio-alto.
  - Contrapartida: más lento y no sustituye al test determinista de concurrencia; aporta valor sobre todo para el stream real y las migraciones.
- **C) No agregar tests.**
  - Costo: cero.
  - Contrapartida: los dos defectos quedan invisibles ante la suite.

**Recomendación: A, y B cuando aparezca el primer cambio de esquema.** El criterio es que si el fallo se reproduce con un fake determinista, no hace falta una base real para fijarlo; en cambio, un `onUpgrade` vacío sí exige una base real para probarse.

---

## 3. Riesgos transversales

- **Datos.** El defecto 2.1 escribe valores sobre la única fila de tema (`theme_repository_impl.dart:22-37`, `insertOnConflictUpdate` con `kThemeId`). No hay backup ni migración que permita recuperar el valor sobrescrito. `OnUpgrade` hoy está vacío (`core/database/migrations/on_upgrade.dart:6`) y no hay test de esquema.
- **Tests y CI.** No existe `.github/`; `flutter analyze` y `flutter test` se ejecutan a mano. Las tres pruebas deterministas de esta verificación fueron temporales y ya no están en el repositorio: la evidencia quedó documentada arriba, pero no protege futuros cambios.
- **Configuración.** La revisión anterior citaba `bloc_concurrency` 0.3.1; el `pubspec.lock` actual resuelve 0.3.2, `bloc` 9.2.3 y `flutter_bloc` 9.1.3. La semántica de los transformers es idéntica entre 0.3.1 y 0.3.2 (la diferencia del diff son ignores de lint), así que el hallazgo 2.4 sigue siendo válido.
- **Reglas del proyecto.** `AGENTS.md` exige que si el código contradice `docs/architecture.md`, el documento se corrija en el mismo cambio. El documento sigue describiendo `AppThemeCubit` en `features/theme/presentation/cubit/` (`docs/architecture.md:92,101-105`), mientras el código vive en `app/theme/presentation/bloc/` como `AppThemeBloc`. Esta desviación ya fue registrada en la revisión anterior (2.10) y continúa abierta. No se corrigió en esta verificación porque el alcance fue solo revisar; debe entrar en el cambio que aplique las recomendaciones.
- **Interfaz.** `HomePage` sigue con textos hardcodeados (`home_page.dart:44,89`) y un tercer FAB de demostración (`:82-98`) que añade un `RetryThemeSyncEvent` sin que haya fallado nada. No afecta la concurrencia, pero multiplica los caminos que recrean el error.

---

## 4. Hoja de ruta

Ordenada por costo de equivocarse, no por gravedad percibida.

| Fase | Objetivo | Decisión que requiere | Costo | Riesgo si no se hace |
|---|---|---|---|---|
| **1 · Corregir el guard** | Pasar `ChangeThemeEvent` a `sequential()`, eliminar `_reverse()` y dejar `return` en `emit.isDone` | Ninguna | Bajo | Cada ráfaga de toques persiste el tema anterior |
| **2 · Hacer observable el reintento** | Incluir `savedTheme` en `props` y agregar limpieza explícita | Ninguna | Bajo-medio | El reintento desaparece tras un guardado exitoso |
| **3 · Fijar con tests** | Los tres tests deterministas de 2.3 sobre la interfaz pública del Bloc | Ninguna | Bajo | Las regresiones vuelven a pasar desapercibidas |
| **4 · Documentar** | Actualizar `docs/architecture.md` en el mismo cambio que 1 y 2 | Ninguna | Bajo | El documento sigue enseñando otra estructura, contra `AGENTS.md` |
| **5 · Serializar en infraestructura** | Mover la escritura a una cola del repositorio si aparece un segundo productor | ¿Ya compiten dos escrituras por la misma fila? | Medio | Indirección prematura si se hace antes; escrituras fuera de orden si se hace tarde |

**Secuencia sugerida:** 1 → 2 → 3 → 4, y 5 solo cuando se cumpla su condición. Las fases 1 y 2 tocan el mismo par de archivos y conviene hacerlas en un solo cambio. La fase 3 debe entrar con ellas: sin tests, el cambio siguiente puede revertir la corrección sin que nadie lo note. La fase 4 es obligación de `AGENTS.md`, no una preferencia.

---

## 5. Decisiones abiertas

Requieren criterio de producto o de equipo; no se resuelven en esta revisión.

1. **¿Se necesita previsualizar el tema sin guardarlo?** Hoy conviven un FAB de preview y otro de guardar. Si el producto no necesita borrador, eliminar el preview reduce el número de eventos que compiten y simplifica el estado.
2. **¿Se conserva el tercer FAB de demostración?** Genera reintentos artificiales y textos no localizados; su presencia sugiere que la pantalla es un banco de pruebas y no una pantalla de producto.
3. **¿El reintento debe estar disponible solo para errores de base de datos o para cualquier fallo de sincronía?** Define si el destino del reintento vive en el estado del tema o en un mecanismo genérico de errores.
4. **¿Cuándo se considera que una segunda escritura "compite" y justifica la fase 5?** La respuesta depende del roadmap funcional (`tools/raw_docs/mobile-feature-inventory-roadmap.md`), donde 15 áreas funcionales pueden escribir preferencias.
