import 'package:flutter/material.dart';

import '../core/enums/tipo_linea_vista.dart';
import '../models/linea_trufi.dart';
import '../services/linea_service.dart';
import '../theme/app_theme.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/lineas_bottom_bar.dart';
import '../widgets/home/lineas_list.dart';
import '../widgets/home/lineas_section_title.dart';
import '../widgets/home/lineas_state_widgets.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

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
  String _query = '';

  bool get _isSearching => _query.trim().isNotEmpty;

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
    _listAnimController.dispose();
    super.dispose();
  }

  void _cambiarTipo(TipoLineaVista nuevoTipo) {
    if (_tipoActual == nuevoTipo) return;

    setState(() {
      _tipoActual = nuevoTipo;
      _query = '';
      _searchController.clear();
    });

    _reiniciarAnimacion();
  }

  void _buscar(String value) {
    setState(() {
      _query = value;
    });
  }

  void _limpiarBusqueda() {
    _searchController.clear();
    _buscar('');
  }

  void _reiniciarAnimacion() {
    _listAnimController.reset();
    _listAnimController.forward();
  }

  List<LineaTrufi> _filtrarLineas(List<LineaTrufi> lineas) {
    final query = _query.trim();

    if (query.isEmpty) {
      return lineas;
    }

    return lineas.where((linea) => linea.matchesSearch(query)).toList();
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('El formulario Agregar línea lo haremos en la Parte 5.'),
      ),
    );
  }

  void _abrirEditarLinea(LineaTrufi linea) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Editar ${linea.nombre} lo haremos en la Parte 5.'),
      ),
    );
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
              final lineasFiltradas = _filtrarLineas(lineasFirebase);

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: HomeHeader(
                      tipoActual: _tipoActual,
                      totalLineas: lineasFirebase.length,
                      searchController: _searchController,
                      query: _query,
                      onSearchChanged: _buscar,
                      onLoginTap: _abrirLogin,
                      isLoggedIn: isLoggedIn,
                      onLogoutTap: _cerrarSesion,
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: LineasSectionTitle(
                      title: _isSearching ? 'Resultados' : _tipoActual.titulo,
                      resultCount: lineasFiltradas.length,
                      isSearching: _isSearching,
                      onClearSearch: _limpiarBusqueda,
                    ),
                  ),

                  if (lineasFirebase.isEmpty)
                    SliverToBoxAdapter(
                      child: LineasEmptyState(tipoActual: _tipoActual),
                    )
                  else if (lineasFiltradas.isEmpty)
                    const SliverToBoxAdapter(child: LineasEmptySearchState())
                  else
                    LineasList(
                      lineas: lineasFiltradas,
                      animationController: _listAnimController,
                      onTapLinea: _abrirDetalle,
                      isAdmin: isLoggedIn,
                      onEditLinea: _abrirEditarLinea,
                      onDeleteLinea: _confirmarEliminarLinea,
                    ),

                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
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
