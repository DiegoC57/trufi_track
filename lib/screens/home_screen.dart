import 'package:flutter/material.dart';

import '../core/enums/tipo_linea_vista.dart';
import '../models/linea_trufi.dart';
import '../services/linea_service.dart';
import '../theme/app_theme.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/lineas_bottom_bar.dart';
import '../widgets/home/lineas_section_title.dart';
import '../widgets/home/lineas_state_widgets.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../widgets/linea_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final LineaService _lineaService = LineaService();
  final AuthService _authService = AuthService();

  late final AnimationController _listAnimController;

  TipoLineaVista _tipoActual = TipoLineaVista.normal;
  final ValueNotifier<String> _queryNotifier = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();

    _listAnimController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _listAnimController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _queryNotifier.dispose();
    _listAnimController.dispose();
    super.dispose();
  }

  void _cambiarTipo(TipoLineaVista nuevoTipo) {
    if (_tipoActual == nuevoTipo) return;

    setState(() {
      _tipoActual = nuevoTipo;
    });

    _searchController.clear();
    _queryNotifier.value = '';

    _reiniciarAnimacion();
  }

  void _buscar(String value) {
    _queryNotifier.value = value;
  }

  void _limpiarBusqueda() {
    _searchController.clear();
    _queryNotifier.value = '';
  }

  void _reiniciarAnimacion() {
    _listAnimController.reset();
    _listAnimController.forward();
  }

  List<LineaTrufi> _filtrarLineas(List<LineaTrufi> lineas, String query) {
    final cleanQuery = query.trim();

    if (cleanQuery.isEmpty) {
      return lineas;
    }

    return lineas.where((linea) => linea.matchesSearch(cleanQuery)).toList();
  }

  void _abrirDetalle(LineaTrufi linea) {
    Navigator.pushNamed(context, '/detail', arguments: linea);
  }

  void _abrirLogin() {
    Navigator.pushNamed(context, '/login');
  }

  Future<void> _cerrarSesion() async {
    await _authService.logout();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sesión cerrada.'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _abrirAgregarLinea() {
    Navigator.pushNamed(
      context,
      '/lineas/agregar',
      arguments: _tipoActual.tipoFirestore,
    );
  }

  void _abrirEditarLinea(LineaTrufi linea) {
    Navigator.pushNamed(context, '/lineas/editar', arguments: linea);
  }

  Future<void> _confirmarEliminarLinea(LineaTrufi linea) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.error),
              SizedBox(width: 10),
              Text('Eliminar línea'),
            ],
          ),
          content: Text(
            '¿Seguro que deseas eliminar "${linea.nombre}"?\n\n'
            'Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () => Navigator.pop(context, true),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    await _eliminarLinea(linea);
  }

  Future<void> _eliminarLinea(LineaTrufi linea) async {
    try {
      await _lineaService.eliminarLinea(linea.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${linea.nombre} eliminada correctamente.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo eliminar la línea.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, authSnapshot) {
        final isLoggedIn = authSnapshot.data != null;

        return Scaffold(
          body: StreamBuilder<List<LineaTrufi>>(
            stream: _lineaService.obtenerLineasPorTipo(
              _tipoActual.tipoFirestore,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return LineasErrorState(
                  error: snapshot.error.toString(),
                  onRetry: () => setState(() {}),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LineasLoadingState();
              }

              final lineasFirebase = snapshot.data ?? [];

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: HomeHeader(
                      tipoActual: _tipoActual,
                      totalLineas: lineasFirebase.length,
                      searchController: _searchController,
                      queryListenable: _queryNotifier,
                      onSearchChanged: _buscar,
                      onLoginTap: _abrirLogin,
                      isLoggedIn: isLoggedIn,
                      onLogoutTap: _cerrarSesion,
                    ),
                  ),

                  ValueListenableBuilder<String>(
                    valueListenable: _queryNotifier,
                    builder: (context, query, _) {
                      final isSearching = query.trim().isNotEmpty;
                      final lineasFiltradas = _filtrarLineas(
                        lineasFirebase,
                        query,
                      );

                      return SliverList(
                        delegate: SliverChildListDelegate([
                          LineasSectionTitle(
                            title: isSearching
                                ? 'Resultados'
                                : _tipoActual.titulo,
                            resultCount: lineasFiltradas.length,
                            isSearching: isSearching,
                            onClearSearch: _limpiarBusqueda,
                          ),

                          if (lineasFirebase.isEmpty)
                            LineasEmptyState(tipoActual: _tipoActual)
                          else if (lineasFiltradas.isEmpty)
                            const LineasEmptySearchState()
                          else
                            _LineasListWrapper(
                              lineas: lineasFiltradas,
                              onTapLinea: _abrirDetalle,
                              isAdmin: isLoggedIn,
                              onEditLinea: _abrirEditarLinea,
                              onDeleteLinea: _confirmarEliminarLinea,
                            ),

                          const SizedBox(height: 100),
                        ]),
                      );
                    },
                  ),
                ],
              );
            },
          ),
          floatingActionButton: isLoggedIn
              ? FloatingActionButton.extended(
                  onPressed: _abrirAgregarLinea,
                  backgroundColor: AppColors.primary,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Agregar'),
                )
              : null,
          bottomNavigationBar: LineasBottomBar(
            tipoActual: _tipoActual,
            onChanged: _cambiarTipo,
          ),
        );
      },
    );
  }
}

class _LineasListWrapper extends StatelessWidget {
  final List<LineaTrufi> lineas;
  final ValueChanged<LineaTrufi> onTapLinea;
  final bool isAdmin;
  final ValueChanged<LineaTrufi> onEditLinea;
  final ValueChanged<LineaTrufi> onDeleteLinea;

  const _LineasListWrapper({
    required this.lineas,
    required this.onTapLinea,
    required this.isAdmin,
    required this.onEditLinea,
    required this.onDeleteLinea,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(lineas.length, (index) {
        final linea = lineas[index];

        return LineaCard(
          linea: linea,
          isAdmin: isAdmin,
          onTap: () => onTapLinea(linea),
          onEdit: () => onEditLinea(linea),
          onDelete: () => onDeleteLinea(linea),
        );
      }),
    );
  }
}
