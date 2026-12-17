# CleanScope — Clean Architecture en Flutter (resumen de *Cleaner Flutter*)

> Fuente: serie **Cleaner Flutter** (10 volúmenes) de Marcos Sevilla — marcosevilla.dev — con aportes de Elian Ortega. Publicada originalmente en 2022.
> Notas originales en: `/Users/victorpalmero/Documents/obsidian/estudio/senior_flutter/01 cleaner flutter/`
> Documento generado: 2026-12-16

---

## Índice

1. [Qué es esta serie](#1-qué-es-esta-serie)
2. [Volumen por volumen](#2-volumen-por-volumen)
3. [La arquitectura final (CleanScope)](#3-la-arquitectura-final-cleanscope)
4. [Feature completa: `movies`](#4-feature-completa-movies-últimas-películas-con-caché)
5. [Checklist para replicar CleanScope](#5-checklist-para-replicar-cleanscope)

---

# 1. Qué es esta serie

Es *Cleaner Flutter* de **Marcos Sevilla** (marcossevilla.dev), con dos volúmenes escritos por **Elian Ortega**. Publicada originalmente en 2022, así que algunas APIs están algo viejas (lo marco abajo). La propuesta propia del autor se llama **CleanScope**: Clean Architecture adaptada a Flutter, no el diagrama de Uncle Bob copiado literal.

La idea central, repetida en todos los volúmenes:

> **La regla de la dependencia**: las dependencias apuntan siempre hacia adentro. El círculo interno no sabe nada del externo.

Y el criterio de éxito: **escalabilidad**, **confiabilidad** (tests en verde) y **desacoplamiento** (piezas LEGO intercambiables).

---

# 2. Volumen por volumen

## Vol. 1 — Introducción a Clean

- Presenta el diagrama de Uncle Bob y la regla de la dependencia.
- Adaptación a Flutter: **solo se extraen Domain y Data**. El autor dice que en Flutter "no podemos desacoplar demasiado porque UI y lógica están muy ligados" — es la única afirmación del volumen que luego **contradice** el resto de la serie (vol. 10 muestra UI perfectamente aislada vía estados).
- Ejemplo motivador: migrar de REST a GraphQL sin reescribir todo, porque las **entidades** no conocen el formato de transporte y los **modelos** sí.

## Vol. 2 — SOLID en Dart

Cinco principios con código Dart, todos encaminados a lo mismo: **escribir código nuevo sin romper lo que ya funciona**.

| Principio | Aplicación concreta en la serie                                                                              |
|-----------|--------------------------------------------------------------------------------------------------------------|
| **S**RP   | `signUp` no valida + serializa + persiste: se parte en `FormzInput` (validación) y `Repository` (I/O)        |
| **O**CP   | `PayableInterface` + `PaymentFactory` en vez de `if/else if` creciente                                       |
| **L**SP   | Cambiar cualquier implementación de una interfaz sin romper el consumidor (`RubberDuck` no implementa `fly`) |
| **I**SP   | `FlyInterface` separada de `Animal` para que `Dog` no implemente `fly()` con `throw`                         |
| **D**IP   | `BusinessLogic` depende de `DataRepositoryInterface`, no de `DataRepository`                                 |

Detalle fino: la clave de LSP/ISP aquí es que **una interfaz mal abstraída se paga con `throw Exception('no aplica')`** en las implementaciones. Si ves eso, la abstracción está mal.

## Vol. 3 — Entidades (inicio de Domain)

- **Contrato** = clase `abstract` (Dart no tiene keyword `interface`; `abstract class` cumple la función).
- **Entidad** = el mínimo: propiedades esenciales y comportamiento general. Nada de JSON, nada de Firebase.
- **Modelo** = extiende la entidad y añade lo específico (`fromJson`, `fromFirestore`, campos extra).
- Todo el código de Domain es **Dart puro, sin importar Flutter**. Esto es deliberado y se mantiene hasta el final.
- Regla implícita muy útil: si cambias una entidad, los errores de compilación te marcan **todos** los modelos y usos afectados. Eso es la regla de la dependencia trabajando a tu favor.

## Vol. 4 — Repositorios (contratos) + CleanScope

Aquí aparece el diagrama de la arquitectura, que es el corazón de la serie:

```
        ┌─────────────────────────────────────────┐
        │  PRESENTATION  (UI + estado)            │
        │  ┌───────────────────────────────────┐  │
        │  │  DOMAIN  (Dart puro)              │  │
        │  │  entities · repositorios abs.     │  │
        │  │  · casos de uso                   │  │
        │  └───────────────────────────────────┘  │
        │  ┌───────────────────────────────────┐  │
        │  │  DATA  (Dart puro)                │  │
        │  │  modelos · datasources · repos    │  │
        │  └───────────────────────────────────┘  │
        └─────────────────────────────────────────┘
```

Puntos clave que remarca:

- **Domain es la única capa 100 % autónoma**: define tipos (entidades) y acciones (repositorios + casos de uso).
- **Data implementa** los contratos de Domain. Puede haber N implementaciones del mismo contrato.
- Los repositorios **se comparten** entre capas: el contrato vive en Domain, la implementación en Data. No es un error del diagrama.
- Convención del prefijo **`I`** para la interfaz (`IMovieRepository`) y nombre limpio para la implementación (`MovieRepository`). El autor justifica: la interfaz se usa poco, la implementación mucho, mejor el nombre corto.
- Testing: `class MockMovieRepository extends Mock implements IMovieRepository {}` con `mocktail`. Los contratos existen en buena parte para que esto sea trivial.

## Vol. 5 — Casos de uso

- Cada interacción del usuario con el sistema = un caso de uso = **una clase**.
- Implementación con **callable classes**: método `call()`, así la instancia se invoca como función.
- Beneficio: el caso de uso es la única dependencia del gestor de estado, y el repositorio queda desacoplado de la UI/estado. Cambiar de Bloc a Riverpod no toca nada de Domain.
- Estructura de carpetas de Domain: `entities/`, `repositories/`, `usecases/`.

## Vol. 6 — Modelos (inicio de Data)

- `Model extends Entity`, constructor que reenvía con `super(...)`, y campos extra declarados en el modelo.
- `fromJson` / `toJson` como responsabilidad del modelo.
- Comparativa **Equatable + json_serializable vs Freezed**:
    - **Freezed**: inmutabilidad, `copyWith`, igualdad por valor, unions, JSON. Pero **una clase `freezed` no puede heredar de otra**, lo que rompe la separación entidad/modelo.
    - **Decisión de CleanScope**: `equatable` para entidades y modelos; `freezed` **solo para estados** de presentación.
- Errata importante: el snippet de `StoreItemFirestore.fromFirestore` devuelve `StoreItemModel` desde un factory de `StoreItemFirestore` (el propio autor lo llama "un desastre total").

## Vol. 7 — DataSources

- `DataSource` (o `DataProvider` en bloc) = trae datos **en crudo**, los convierte en modelos y los entrega al repositorio.
- Se separan en **`local/`** y **`remote/`**, cada uno con su interfaz (`ILocalDataSource`, `IRemoteDataSource`) para poder mockear y sustituir (ej. `hive` ↔ `shared_preferences`, `dio` ↔ `http`).
- **Por qué no meter todo en el repositorio**: una misma acción de negocio suele combinar dos fuentes (traer de la API + guardar en local). Eso son dos responsabilidades distintas → dos data sources, y el repositorio orquesta el flujo.
- Stack: `dio` para remoto (decodifica JSON y permite `BaseOptions(baseUrl:)` reutilizable), `hive` para local.

## Vol. 8 — Implementación del repositorio

El patrón de flujo que recomienda, y que es el más citado de la serie:

```
try:
  modelo = remote.get()
  local.save(modelo)
  return modelo
catch:
  try: return local.getSaved()
  catch: throw CacheError
```

Y el patrón de inyección que repite hasta el cansancio:

```dart
SomeRepository
(
{
required
ILocalDataSource
localDataSource,
required IRemoteDataSource remoteDataSource,
}) : _localDataSource = localDataSource,
_remoteDataSource = remoteDataSource;

final ILocalDataSource _localDataSource;
```

**Por qué privadas**: evita el *bypassing* — que desde fuera hagas `repo.localDataSource.metodo()` saltándote el flujo del repositorio.

## Vol. 9 — Inyección de dependencias

- Definición: no crear la dependencia dentro, recibirla.
- Evolución del patrón: público → privado → **privado con parámetro con nombre en el constructor**. Este último es el recomendado.
- **Fallback opcional**: `Foo({Bar? bar}) : _bar = bar ?? Bar();` para dependencias sin configuración. Si la dependencia necesita config (un `Dio` con `baseUrl`), se exige explícita.
- **Anti-patrón explícito**: `Foo(this._bar)`. Además de feo, con parámetros con nombre **no compila** en Dart (no puedes nombrar un parámetro con `_`).
- DI en la app: `provider`/`flutter_bloc` (InheritedWidget), `riverpod` (ProviderScope), `get_it` (service locator). El autor elige bloc y riverpod.
- Idea de packaging: exportar solo el repositorio y los tipos que la app necesita (`library ...; export ... show ...;`).

## Vol. 10 — Estado e interfaz

- Criterios para elegir gestor de estado: **previsibilidad** (código aburrido), **testeabilidad** (pocas deps, config fácil, cobertura alcanzable), beneficios únicos.
- Veredicto: **bloc** si la app puede volverse gigante (madurez, `bloc_test`, `bloc_concurrency`, `EventTransformers`); **riverpod** como alternativa sólida; `riverbloc` para combinar.
- **Patrón Page-View** (lo más valioso del volumen):
    - `Page` inyecta el Bloc con `BlocProvider` y renderiza la `View` con **un `BuildContext` nuevo**.
    - Evita el clásico "no puedo leer el bloc desde este context".
    - Acota el alcance del Bloc a la rama del árbol que lo consume, no global.
    - Testea la Page (¿renderiza la View?) y la View (inyectando un `MockBloc` con `whenListen`) por separado.
- **Alcance mínimo del `BlocBuilder`**: no envolver el `Scaffold` entero; solo el widget que consume el estado.
- **Reutilización**: si un widget va a reutilizarse, **parametriza la interacción** (`VoidCallback? onRestore`) en vez de acoplarlo a `context.read<CounterBloc>().add(Reset())`.
- Cierre honesto del autor: *"CleanScope sigue siendo una opción sólida, pero mis opiniones cambiaron; hay dónde funcionó y dónde había margen de mejora."*

---

# 3. La arquitectura final (CleanScope)

## 3.1 Capas y dirección de dependencias

```
presentation  ──depende de──▶  domain   (entidades, contratos, casos de uso)
data          ──implementa──▶  domain
presentation  ◀──inyectado──  data      (solo en el composition root / main)
domain        ──no importa──▶  nadie
```

Reglas duras que se desprenden de los 10 volúmenes:

1. **`domain/` y `data/` no importan `package:flutter`.** Se testean con `package:test`, no `flutter_test`.
2. **La UI nunca importa `data/`.** Solo conoce entidades, casos de uso y (vía DI) la interfaz del repositorio.
3. **Nadie instancia sus dependencias**: todas entran por constructor, privadas, con nombre.
4. **Todo lo que se testea o se sustituye tiene interfaz** (`abstract class`), incluso los data sources.
5. **Una feature = una carpeta** con sus tres capas adentro (feature-first), no una carpeta global `models/` con 80 archivos.

## 3.2 Anatomía de una feature

```
features/<feature>/
├── domain/
│   ├── entities/            # clase pura, Equatable, sin JSON
│   ├── repositories/        # I<X>Repository (abstract)
│   └── usecases/            # clase con call()
├── data/
│   ├── models/              # <X>Model extends <X> + fromJson/toJson
│   ├── datasources/
│   │   ├── local/           # I<X>LocalDataSource + impl
│   │   └── remote/          # I<X>RemoteDataSource + impl
│   └── repositories/        # <X>Repository implements I<X>Repository
└── presentation/
    ├── bloc/                # event / state / bloc
    ├── pages/               # inyecta el Bloc
    ├── views/               # consume el estado
    └── widgets/             # reutilizables, parametrizados
```

## 3.3 Stack recomendado

| Pieza                  | Elección                              | Por qué                                     |
|------------------------|---------------------------------------|---------------------------------------------|
| Estado                 | `flutter_bloc` (+ `bloc_concurrency`) | previsible, `bloc_test`, transformers       |
| Inmutabilidad/igualdad | `equatable`                           | `props`, herencia posible (Freezed no)      |
| Estado de UI           | `freezed`                             | unions + `when/maybeWhen`                   |
| HTTP                   | `dio`                                 | decodifica JSON, `BaseOptions` reutilizable |
| Local                  | `hive`                                | simple, sin SQL                             |
| Tests                  | `mocktail` + `bloc_test`              | sin codegen de mocks                        |

## 3.4 Erratas y puntos débiles del material (para que no las copies)

| Vol. | Problema                                                                                                             | Corrección                                                                        |
|------|----------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------|
| 2, 4 | `class X extends IInterface`                                                                                         | en Dart lo idiomático es `implements` para contratos                              |
| 7    | `AnotherRemoteDataSource` usa `response` (variable inexistente) y su firma no coincide con la interfaz               | usar `result.statusCode` y respetar la firma                                      |
| 7    | `LocalDataSource.getSomeModel()` no es `async` en la interfaz pero sí en el uso                                      | unificar a `Future`                                                               |
| 8    | El `try` envuelve también el `save` local: si falla el guardado, **descartas datos frescos** y devuelves caché vieja | aislar el `save` en su propio `try` (lo hago en el ejemplo)                       |
| 8    | `CacheError` vs `CacheException` (nombres inconsistentes en toda la serie)                                           | jerarquía única de excepciones                                                    |
| 6    | `json_serializable` + herencia: los campos heredados **no** se serializan solos                                      | serialización manual, o anotar también la base, o Freezed (que rompe la herencia) |
| 6    | Un modelo que añade campos y no sobrescribe `props` hereda la igualdad de la entidad                                 | `props => [...super.props, extra]`                                                |
| 10   | `textTheme.headline1`                                                                                                | deprecado: `displayLarge` / `headlineLarge`                                       |
| 1    | "no podemos desacoplar demasiado en Flutter"                                                                         | falso dentro de la propia serie: vol. 10 desacopla UI por completo                |
| —    | **Nunca formaliza el manejo de errores** (no hay `Failure`/`Result`)                                                 | jerarquía de excepciones + mapeo en el Bloc (abajo)                               |

---

# 4. Feature completa: `movies` (últimas películas con caché)

Feature sencilla pero que ejercita **todas** las piezas: entidad, modelo, dos data sources, contrato + implementación de repositorio, caso de uso, evento/estado/bloc, Page-View, widget reutilizable, DI y tests.

## 4.1 Estructura de archivos

```
lib/
├── core/errors/exceptions.dart
├── features/movies/
│   ├── domain/
│   │   ├── entities/movie.dart
│   │   ├── repositories/i_movie_repository.dart
│   │   └── usecases/get_latest_movies.dart
│   ├── data/
│   │   ├── models/movie_model.dart
│   │   ├── datasources/
│   │   │   ├── local/i_local_movie_data_source.dart
│   │   │   ├── local/local_movie_data_source.dart
│   │   │   ├── remote/i_remote_movie_data_source.dart
│   │   │   └── remote/remote_movie_data_source.dart
│   │   └── repositories/movie_repository.dart
│   └── presentation/
│       ├── bloc/movies_event.dart
│       ├── bloc/movies_state.dart
│       ├── bloc/movies_bloc.dart
│       ├── pages/movies_page.dart
│       ├── views/movies_view.dart
│       └── widgets/movie_card.dart
├── app.dart
└── main.dart

test/features/movies/
├── data/repositories/movie_repository_test.dart
└── presentation/bloc/movies_bloc_test.dart
```

## 4.2 Núcleo compartido

```dart
// lib/core/errors/exceptions.dart
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class ServerException extends AppException {
  const ServerException() : super('El servidor respondió con un error.');
}

class NetworkException extends AppException {
  const NetworkException() : super('No hay conexión a internet.');
}

class CacheException extends AppException {
  const CacheException() : super('No hay datos guardados en el dispositivo.');
}
```

## 4.3 Domain — entidad

```dart
// lib/features/movies/domain/entities/movie.dart
import 'package:equatable/equatable.dart';

/// Entidad: lo mínimo que define una película en TODA la app.
/// No sabe nada de JSON, dio, hive ni Flutter.
class Movie extends Equatable {
  const Movie({
    required this.id,
    required this.title,
    required this.posterUrl,
  });

  final int id;
  final String title;
  final String posterUrl;

  @override
  List<Object?> get props => [id, title, posterUrl];
}
```

## 4.4 Domain — contrato de repositorio

```dart
// lib/features/movies/domain/repositories/i_movie_repository.dart
import '../entities/movie.dart';

/// Contrato: qué necesita la app, no cómo se obtiene.
abstract class IMovieRepository {
  Future<List<Movie>> getLatestMovies();
}
```

## 4.5 Domain — caso de uso

```dart
// lib/features/movies/domain/usecases/get_latest_movies.dart
import '../entities/movie.dart';
import '../repositories/i_movie_repository.dart';

/// Caso de uso invocable: `await getLatestMovies()`.
class GetLatestMovies {
  const GetLatestMovies({required IMovieRepository movieRepository})
      : _movieRepository = movieRepository;

  final IMovieRepository _movieRepository;

  Future<List<Movie>> call() => _movieRepository.getLatestMovies();
}
```

## 4.6 Data — modelo

```dart
// lib/features/movies/data/models/movie_model.dart
import '../../domain/entities/movie.dart';

/// Modelo: conoce el formato de transporte y añade lo que la API da de más.
class MovieModel extends Movie {
  const MovieModel({
    required int id,
    required String title,
    required String posterUrl,
    required this.voteAverage,
  }) : super(id: id, title: title, posterUrl: posterUrl);

  final double voteAverage;

  factory MovieModel.fromJson(Map<String, dynamic> json) {
    return MovieModel(
      id: json['id'] as int,
      title: json['title'] as String,
      posterUrl: json['poster_url'] as String? ?? '',
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() =>
      <String, dynamic>{
        'id': id,
        'title': title,
        'poster_url': posterUrl,
        'vote_average': voteAverage,
      };

  /// La entidad define `props`; si añadimos campos, hay que extenderlo,
  /// si no, `voteAverage` no participa de la igualdad.
  @override
  List<Object?> get props => [...super.props, voteAverage];
}
```

> Si querés automatizar con `json_serializable`, ojo: los campos **heredados** de `Movie` no se generan solos. Opciones: serializar a mano (lo de arriba), o marcar también la entidad (rompe la separación), o Freezed (no permite heredar). En CleanScope, `equatable` + manual/`json_serializable` con la entidad anotada es lo más consistente.

## 4.7 Data — contrato e implementación remota

```dart
// lib/features/movies/data/datasources/remote/i_remote_movie_data_source.dart
import '../../models/movie_model.dart';

abstract class IRemoteMovieDataSource {
  Future<List<MovieModel>> getLatestMovies();
}
```

```dart
// lib/features/movies/data/datasources/remote/remote_movie_data_source.dart
import 'package:dio/dio.dart';

import '../../../../../core/errors/exceptions.dart';
import '../../models/movie_model.dart';
import 'i_remote_movie_data_source.dart';

class RemoteMovieDataSource implements IRemoteMovieDataSource {
  RemoteMovieDataSource({required Dio client}) : _client = client;

  final Dio _client;

  @override
  Future<List<MovieModel>> getLatestMovies() async {
    try {
      final response = await _client.get<Map<String, dynamic>>('/movie/popular');
      if (response.statusCode != 200 || response.data == null) {
        throw const ServerException();
      }
      final results = response.data!['results'] as List<dynamic>;
      return results
          .map((json) => MovieModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException {
      throw const NetworkException();
    } on ServerException {
      rethrow;
    } catch (_) {
      throw const ServerException();
    }
  }
}
```

## 4.8 Data — contrato e implementación local

```dart
// lib/features/movies/data/datasources/local/i_local_movie_data_source.dart
import '../../models/movie_model.dart';

abstract class ILocalMovieDataSource {
  Future<List<MovieModel>> getLatestMovies();

  Future<void> saveLatestMovies(List<MovieModel> movies);
}
```

```dart
// lib/features/movies/data/datasources/local/local_movie_data_source.dart
import 'dart:convert';

import 'package:hive/hive.dart';

import '../../../../../core/errors/exceptions.dart';
import '../../models/movie_model.dart';
import 'i_local_movie_data_source.dart';

class LocalMovieDataSource implements ILocalMovieDataSource {
  LocalMovieDataSource({required Box box}) : _box = box;

  static const _key = 'latest_movies';

  final Box _box;

  @override
  Future<List<MovieModel>> getLatestMovies() async {
    try {
      final encoded = _box.get(_key) as String?;
      if (encoded == null) throw const CacheException();
      final decoded = json.decode(encoded) as List<dynamic>;
      return decoded
          .map((e) => MovieModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException();
    }
  }

  @override
  Future<void> saveLatestMovies(List<MovieModel> movies) async {
    try {
      final encoded = json.encode(movies.map((m) => m.toJson()).toList());
      await _box.put(_key, encoded);
    } catch (_) {
      throw const CacheException();
    }
  }
}
```

## 4.9 Data — repositorio (el orquestador)

```dart
// lib/features/movies/data/repositories/movie_repository.dart
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/i_movie_repository.dart';
import '../datasources/local/i_local_movie_data_source.dart';
import '../datasources/remote/i_remote_movie_data_source.dart';

class MovieRepository implements IMovieRepository {
  MovieRepository({
    required ILocalMovieDataSource localDataSource,
    required IRemoteMovieDataSource remoteDataSource,
  })
      : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource;

  final ILocalMovieDataSource _localDataSource;
  final IRemoteMovieDataSource _remoteDataSource;

  @override
  Future<List<Movie>> getLatestMovies() async {
    try {
      final movies = await _remoteDataSource.getLatestMovies();

      // El guardado es best-effort: si falla la caché, NO perdemos
      // los datos frescos que sí llegaron. (Mejora sobre el vol. 8.)
      try {
        await _localDataSource.saveLatestMovies(movies);
      } on CacheException {
        // se ignora a propósito
      }

      return movies;
    } on AppException {
      // Fallback: último valor guardado. Si tampoco hay, CacheException sube.
      return _localDataSource.getLatestMovies();
    }
  }
}
```

## 4.10 Presentation — eventos y estados

```dart
// lib/features/movies/presentation/bloc/movies_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'movies_event.freezed.dart';

@freezed
class MoviesEvent with _$MoviesEvent {
  const factory MoviesEvent.fetched() = MoviesFetched;

  const factory MoviesEvent.refreshed() = MoviesRefreshed;
}
```

```dart
// lib/features/movies/presentation/bloc/movies_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/movie.dart';

part 'movies_state.freezed.dart';

@freezed
class MoviesState with _$MoviesState {
  const factory MoviesState.initial() = MoviesInitial;

  const factory MoviesState.loading() = MoviesLoading;

  const factory MoviesState.success(List<Movie> movies) = MoviesSuccess;

  const factory MoviesState.failure(String message) = MoviesFailure;
}
```

## 4.11 Presentation — bloc

```dart
// lib/features/movies/presentation/bloc/movies_bloc.dart
import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/errors/exceptions.dart';
import '../../domain/usecases/get_latest_movies.dart';
import 'movies_event.dart';
import 'movies_state.dart';

class MoviesBloc extends Bloc<MoviesEvent, MoviesState> {
  MoviesBloc({required GetLatestMovies getLatestMovies})
      : _getLatestMovies = getLatestMovies,
        super(const MoviesState.initial()) {
    // `restartable()`: si llega otro evento mientras se carga,
    // cancela el anterior. Solo importa el último resultado.
    on<MoviesFetched>(_onFetched, transformer: restartable());
    on<MoviesRefreshed>(_onRefreshed, transformer: restartable());
  }

  final GetLatestMovies _getLatestMovies;

  Future<void> _onFetched(MoviesFetched event,
      Emitter<MoviesState> emit,) =>
      _load(emit);

  Future<void> _onRefreshed(MoviesRefreshed event,
      Emitter<MoviesState> emit,) =>
      _load(emit);

  Future<void> _load(Emitter<MoviesState> emit) async {
    emit(const MoviesState.loading());
    try {
      final movies = await _getLatestMovies();
      emit(MoviesState.success(movies));
    } on NetworkException {
      emit(const MoviesState.failure('Sin conexión y sin datos guardados.'));
    } on ServerException {
      emit(const MoviesState.failure('El servidor no responde. Probá de nuevo.'));
    } on AppException catch (e) {
      emit(MoviesState.failure(e.message));
    }
  }
}
```

## 4.12 Presentation — Page (inyecta el Bloc)

```dart
// lib/features/movies/presentation/pages/movies_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/i_movie_repository.dart';
import '../../domain/usecases/get_latest_movies.dart';
import '../bloc/movies_bloc.dart';
import '../bloc/movies_event.dart';
import '../views/movies_view.dart';

class MoviesPage extends StatelessWidget {
  const MoviesPage({super.key});

  /// Ruta tipada, para navegar sin strings.
  static Page<void> page() =>
      const MaterialPage<void>(child: MoviesPage());

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      MoviesBloc(
        getLatestMovies: GetLatestMovies(
          movieRepository: context.read<IMovieRepository>(),
        ),
      )
        ..add(const MoviesEvent.fetched()),
      // La View recibe un BuildContext NUEVO, ya por debajo del provider.
      child: const MoviesView(),
    );
  }
}
```

## 4.13 Presentation — View (consume el estado)

```dart
// lib/features/movies/presentation/views/movies_view.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/movies_bloc.dart';
import '../bloc/movies_state.dart';
import '../widgets/movie_card.dart';

class MoviesView extends StatelessWidget {
  const MoviesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Últimas películas')),
      // El BlocBuilder abarca solo el body: el AppBar no consume estado.
      body: BlocBuilder<MoviesBloc, MoviesState>(
        builder: (context, state) {
          return state.when(
            initial: () => const SizedBox.shrink(),
            loading: () => const Center(child: CircularProgressIndicator()),
            success: (movies) =>
                RefreshIndicator(
                  onRefresh: () async {
                    context.read<MoviesBloc>().add(const MoviesEvent.refreshed());
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: movies.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final movie = movies[index];
                      return MovieCard(
                        movie: movie,
                        onTap: () {
                          // La navegación la decide la View, no el widget.
                        },
                      );
                    },
                  ),
                ),
            failure: (message) =>
                _ErrorView(
                  message: message,
                  onRetry: () =>
                      context.read<MoviesBloc>().add(const MoviesEvent.refreshed()),
                ),
          );
        },
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}
```

## 4.14 Presentation — widget reutilizable (parametrizado)

```dart
// lib/features/movies/presentation/widgets/movie_card.dart
import 'package:flutter/material.dart';

import '../../domain/entities/movie.dart';

/// Recibe la entidad, no el modelo: sirve para cualquier origen de datos.
/// La interacción entra por parámetro (VoidCallback), sin acoplarse al Bloc.
class MovieCard extends StatelessWidget {
  const MovieCard({
    super.key,
    required this.movie,
    this.onTap,
  });

  final Movie movie;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 84,
                child: movie.posterUrl.isEmpty
                    ? const ColoredBox(color: Colors.black12)
                    : Image.network(movie.posterUrl, fit: BoxFit.cover),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme
                      .of(context)
                      .textTheme
                      .titleMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

## 4.15 Composition root (DI manual)

```dart
// lib/main.dart
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'features/movies/data/datasources/local/local_movie_data_source.dart';
import 'features/movies/data/datasources/remote/remote_movie_data_source.dart';
import 'features/movies/data/repositories/movie_repository.dart';

const _apiUrl = 'https://api.themoviedb.org/3';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox('movies_cache');

  final remoteDataSource = RemoteMovieDataSource(
    client: Dio(BaseOptions(baseUrl: _apiUrl)),
  );
  final localDataSource = LocalMovieDataSource(box: box);

  final movieRepository = MovieRepository(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
  );

  runApp(App(movieRepository: movieRepository));
}
```

```dart
// lib/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'features/movies/domain/repositories/i_movie_repository.dart';
import 'features/movies/presentation/pages/movies_page.dart';

class App extends StatelessWidget {
  const App({super.key, required this.movieRepository});

  /// Se recibe la INTERFAZ: la app no sabe que existe dio ni hive.
  final IMovieRepository movieRepository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<IMovieRepository>.value(
      value: movieRepository,
      child: MaterialApp(
        title: 'Movies',
        theme: ThemeData(useMaterial3: true),
        home: const MoviesPage(),
      ),
    );
  }
}
```

## 4.16 Tests

```dart
// test/features/movies/data/repositories/movie_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:my_app/core/errors/exceptions.dart';
import 'package:my_app/features/movies/data/datasources/local/i_local_movie_data_source.dart';
import 'package:my_app/features/movies/data/datasources/remote/i_remote_movie_data_source.dart';
import 'package:my_app/features/movies/data/models/movie_model.dart';
import 'package:my_app/features/movies/data/repositories/movie_repository.dart';

class MockRemoteMovieDataSource extends Mock
    implements IRemoteMovieDataSource {}

class MockLocalMovieDataSource extends Mock implements ILocalMovieDataSource {}

void main() {
  const tModel = MovieModel(
    id: 1,
    title: 'Interstellar',
    posterUrl: 'https://image.tmdb.org/t/p/w200/poster.jpg',
    voteAverage: 8.4,
  );
  const tModels = [tModel];

  late IRemoteMovieDataSource remote;
  late ILocalMovieDataSource local;
  late MovieRepository repository;

  setUp(() {
    remote = MockRemoteMovieDataSource();
    local = MockLocalMovieDataSource();
    repository = MovieRepository(
      localDataSource: local,
      remoteDataSource: remote,
    );
  });

  group('getLatestMovies', () {
    test('devuelve la API y guarda en caché cuando todo va bien', () async {
      when(() => remote.getLatestMovies()).thenAnswer((_) async => tModels);
      when(() => local.saveLatestMovies(any())).thenAnswer((_) async {});

      final result = await repository.getLatestMovies();

      expect(result, tModels);
      verify(() => local.saveLatestMovies(tModels)).called(1);
    });

    test('devuelve datos frescos aunque falle el guardado en caché', () async {
      when(() => remote.getLatestMovies()).thenAnswer((_) async => tModels);
      when(() => local.saveLatestMovies(any()))
          .thenThrow(const CacheException());

      final result = await repository.getLatestMovies();

      expect(result, tModels);
    });

    test('devuelve la caché cuando la API falla', () async {
      when(() => remote.getLatestMovies())
          .thenThrow(const NetworkException());
      when(() => local.getLatestMovies()).thenAnswer((_) async => tModels);

      final result = await repository.getLatestMovies();

      expect(result, tModels);
      verifyNever(() => local.saveLatestMovies(any()));
    });

    test('propaga CacheException cuando API y caché fallan', () async {
      when(() => remote.getLatestMovies())
          .thenThrow(const NetworkException());
      when(() => local.getLatestMovies()).thenThrow(const CacheException());

      await expectLater(
        repository.getLatestMovies(),
        throwsA(isA<CacheException>()),
      );
    });
  });
}
```

```dart
// test/features/movies/presentation/bloc/movies_bloc_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:my_app/core/errors/exceptions.dart';
import 'package:my_app/features/movies/domain/entities/movie.dart';
import 'package:my_app/features/movies/domain/usecases/get_latest_movies.dart';
import 'package:my_app/features/movies/presentation/bloc/movies_bloc.dart';
import 'package:my_app/features/movies/presentation/bloc/movies_event.dart';
import 'package:my_app/features/movies/presentation/bloc/movies_state.dart';

class MockGetLatestMovies extends Mock implements GetLatestMovies {}

void main() {
  const tMovies = [
    Movie(id: 1, title: 'Interstellar', posterUrl: 'poster.jpg'),
  ];

  late GetLatestMovies getLatestMovies;

  setUp(() {
    getLatestMovies = MockGetLatestMovies();
  });

  group('MoviesBloc', () {
    blocTest<MoviesBloc, MoviesState>(
      'emite [loading, success] cuando el caso de uso responde',
      setUp: () {
        when(() => getLatestMovies())
            .thenAnswer((_) async => tMovies);
      },
      build: () => MoviesBloc(getLatestMovies: getLatestMovies),
      act: (bloc) => bloc.add(const MoviesEvent.fetched()),
      expect: () =>
      <MoviesState>[
        const MoviesState.loading(),
        const MoviesState.success(tMovies),
      ],
    );

    blocTest<MoviesBloc, MoviesState>(
      'emite [loading, failure] cuando no hay red ni caché',
      setUp: () {
        when(() => getLatestMovies())
            .thenThrow(const NetworkException());
      },
      build: () => MoviesBloc(getLatestMovies: getLatestMovies),
      act: (bloc) => bloc.add(const MoviesEvent.fetched()),
      expect: () =>
      <MoviesState>[
        const MoviesState.loading(),
        const MoviesState.failure('Sin conexión y sin datos guardados.'),
      ],
    );
  });
}
```

## 4.17 Dependencias y codegen

```yaml
dependencies:
  flutter_bloc: ^8.1.6
  bloc_concurrency: ^0.2.5
  equatable: ^2.0.5
  dio: ^5.7.0
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  freezed_annotation: ^2.4.4

dev_dependencies:
  bloc_test: ^9.1.7
  build_runner: ^2.4.13
  freezed: ^2.5.7
  mocktail: ^1.0.4
```

> Las versiones son de referencia (la serie es de 2022 y esto se mueve); comprobá las actuales en pub.dev.

```bash
dart run build_runner build --delete-conflicting-outputs
flutter test
```

## 4.18 Cómo encaja todo (traza de una llamada)

```
Usuario abre MoviesPage
  └─ MoviesPage crea MoviesBloc(GetLatestMovies(MovieRepository))
       └─ add(MoviesEvent.fetched())
            └─ MoviesBloc._load → emit(loading)
                 └─ GetLatestMovies.call()
                      └─ IMovieRepository.getLatestMovies()
                           └─ MovieRepository
                                ├─ IRemoteMovieDataSource.getLatestMovies()  → MovieModel → Movie
                                ├─ ILocalMovieDataSource.saveLatestMovies()  (best-effort)
                                └─ fallback: ILocalMovieDataSource.getLatestMovies()
                 └─ emit(success(movies) | failure(message))
                      └─ MoviesView rebuild → ListView → MovieCard(movie, onTap)
```

Nadie de arriba conoce a nadie de abajo: la UI no importa `dio`, `hive` ni `MovieModel`; `main.dart` es el único que conoce las implementaciones concretas. Si mañana cambiás `dio` por `http` o `hive` por `shared_preferences`, tocás **un archivo** y ningún test de dominio/bloc se entera.

---

# 5. Checklist para replicar CleanScope

- [ ] `domain/` y `data/` sin `package:flutter` en los imports.
- [ ] Toda entidad con `equatable` y `props` (modelos que añaden campos → `[...super.props, x]`).
- [ ] Todo contrato es `abstract class` y las implementaciones usan `implements`.
- [ ] Una clase por caso de uso, con `call()`.
- [ ] Data sources separados `local/` y `remote/`, ambos con interfaz.
- [ ] El repositorio orquesta el flujo y **no** deja que falle el guardado en caché tumbe los datos frescos.
- [ ] Dependencias privadas, por constructor, con nombre (`Foo({required Bar bar}) : _bar = bar`). Nunca `Foo(this._bar)`.
- [ ] `main.dart` como único composition root.
- [ ] Page inyecta el Bloc; View consume; widget reutilizable parametriza callbacks.
- [ ] `BlocBuilder` lo más abajo posible en el árbol.
- [ ] Tests: repositorio (3 escenarios), bloc (`blocTest`), view (con `MockBloc` + `whenListen`).
- [ ] Feature-first: una carpeta por feature con sus tres capas.
