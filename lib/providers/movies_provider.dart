
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

part 'movies_provider.g.dart';

@riverpod
class SearchQuery extends _$SearchQuery {
  @override
  String build() => '';

  void update(String query) => state = query;
}


@riverpod
class MovieList extends _$MovieList {
  @override
  Future<List<Movie>> build() async {
    // BUG 4 : ref.read() esta en lugar de ref.watch()
    // Antes: final query = ref.read(searchQueryProvider);  no es reactivo
    // Ahora: ref.watch() establece dependencia reactiv
    final query = ref.watch(searchQueryProvider);  //  se actualiza cuando cambia la búsqueda
    
    final all = await MovieService().fetchMovies();

    if (query.isEmpty) return all;

    return all
        .where((m) => m.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    // BUG 3 CORREGIDO: AsyncValue.guard() correctamente tipado
    // la clase ya extiende correctamente _$MovieList gracias al generador
    state = await AsyncValue.guard(() => MovieService().fetchMovies());
  }
}