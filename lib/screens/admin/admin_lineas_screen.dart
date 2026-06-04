import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/enums/tipo_linea_vista.dart';
import '../../models/linea_trufi.dart';
import '../../services/auth_service.dart';
import '../../services/linea_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin/admin_header.dart';
import '../../widgets/admin/admin_info_banner.dart';
import '../../widgets/admin/admin_linea_card.dart';
import '../../widgets/admin/admin_search_bar.dart';
import '../../widgets/home/lineas_bottom_bar.dart';
import '../../widgets/home/lineas_state_widgets.dart';

class AdminLineasScreen extends StatefulWidget {
  const AdminLineasScreen({super.key});

  @override
  State<AdminLineasScreen> createState() => _AdminLineasScreenState();
}

class _AdminLineasScreenState extends State<AdminLineasScreen> {
  final AuthService _authService = AuthService();
  final LineaService _lineaService = LineaService();
  final TextEditingController _searchController = TextEditingController();

  TipoLineaVista _tipoActual = TipoLineaVista.normal;
  String _query = '';

  bool get _isSearching => _query.trim().isNotEmpty;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _cambiarTipo(TipoLineaVista tipo) {
    if (_tipoActual == tipo) return;

    setState(() {
      _tipoActual = tipo;
      _query = '';
      _searchController.clear();
    });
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

  List<LineaTrufi> _filtrarLineas(List<LineaTrufi> lineas) {
    final query = _query.trim();

    if (query.isEmpty) return lineas;

    return lineas.where((linea) => linea.matchesSearch(query)).toList();
  }

  void _abrirAgregarLinea() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('La pantalla Agregar línea la haremos en la Parte 5.'),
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
              Icon(
                Icons.warning_amber_rounded,
                color: AppColors.error,
              ),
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
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.error,
              ),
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

        if (!isLoggedIn) {
          return _AdminUnauthorizedView(
            onLogin: () => Navigator.pushNamed(context, '/login'),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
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
                    child: AdminHeader(
                      title: 'Administrar líneas',
                      subtitle: _tipoActual.esNormal
                          ? 'Líneas normales'
                          : 'Líneas especiales',
                      onBack: () => Navigator.pop(context),
                    ),
                  ),

                  const SliverToBoxAdapter(
                    child: AdminInfoBanner(),
                  ),

                  SliverToBoxAdapter(
                    child: AdminSearchBar(
                      controller: _searchController,
                      query: _query,
                      onChanged: _buscar,
                      onClear: _limpiarBusqueda,
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                      child: Row(
                        children: [
                          Text(
                            _isSearching
                                ? 'Resultados (${lineasFiltradas.length})'
                                : _tipoActual.titulo,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Spacer(),
                          if (_isSearching)
                            TextButton(
                              onPressed: _limpiarBusqueda,
                              child: const Text('Ver todas'),
                            ),
                        ],
                      ),
                    ),
                  ),

                  if (lineasFirebase.isEmpty)
                    SliverToBoxAdapter(
                      child: LineasEmptyState(tipoActual: _tipoActual),
                    )
                  else if (lineasFiltradas.isEmpty)
                    const SliverToBoxAdapter(
                      child: LineasEmptySearchState(),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final linea = lineasFiltradas[index];

                          return AdminLineaCard(
                            linea: linea,
                            onEdit: () => _abrirEditarLinea(linea),
                            onDelete: () => _confirmarEliminarLinea(linea),
                          );
                        },
                        childCount: lineasFiltradas.length,
                      ),
                    ),

                  const SliverToBoxAdapter(
                    child: SizedBox(height: 110),
                  ),
                ],
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _abrirAgregarLinea,
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Agregar'),
          ),
          bottomNavigationBar: LineasBottomBar(
            tipoActual: _tipoActual,
            onChanged: _cambiarTipo,
          ),
        );
      },
    );
  }
}

class _AdminUnauthorizedView extends StatelessWidget {
  final VoidCallback onLogin;

  const _AdminUnauthorizedView({
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Administrar líneas'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 70,
                color: AppColors.primary,
              ),
              const SizedBox(height: 18),
              Text(
                'Acceso restringido',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Debes iniciar sesión como administrador para agregar, editar o eliminar líneas.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: onLogin,
                icon: const Icon(Icons.login_rounded),
                label: const Text('Iniciar sesión'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}