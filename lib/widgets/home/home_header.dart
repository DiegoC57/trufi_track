import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../core/enums/tipo_linea_vista.dart';
import '../../theme/app_theme.dart';

class HomeHeader extends StatelessWidget {
  final TipoLineaVista tipoActual;
  final int totalLineas;
  final TextEditingController searchController;
  final ValueListenable<String> queryListenable;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onLoginTap;
  final bool isLoggedIn;
  final VoidCallback onLogoutTap;

  const HomeHeader({
    super.key,
    required this.tipoActual,
    required this.totalLineas,
    required this.searchController,
    required this.queryListenable,
    required this.onSearchChanged,
    required this.onLoginTap,
    required this.isLoggedIn,
    required this.onLogoutTap,
  });

  IconData get _iconoContador {
    return tipoActual.esNormal
        ? Icons.directions_bus_rounded
        : Icons.nightlight_round;
  }

  @override
  Widget build(BuildContext context) {
    final tituloCantidad = '$totalLineas ${tipoActual.textoContador}';

    return Container(
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeaderTop(
                isLoggedIn: isLoggedIn,
                onLoginTap: onLoginTap,
                onLogoutTap: onLogoutTap,
              ),
              const SizedBox(height: 20),
              _HeaderCounter(icon: _iconoContador, text: tituloCantidad),
              const SizedBox(height: 16),
              ValueListenableBuilder<String>(
                valueListenable: queryListenable,
                builder: (context, query, _) {
                  final isSearching = query.trim().isNotEmpty;

                  return _SearchBox(
                    controller: searchController,
                    isSearching: isSearching,
                    onChanged: onSearchChanged,
                    onClear: () {
                      searchController.clear();
                      onSearchChanged('');
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderTop extends StatelessWidget {
  final bool isLoggedIn;
  final VoidCallback onLoginTap;
  final VoidCallback onLogoutTap;

  const _HeaderTop({
    required this.isLoggedIn,
    required this.onLoginTap,
    required this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TrufiTrack',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                isLoggedIn ? 'Modo administrador' : 'Cochabamba, Bolivia',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isLoggedIn) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],

            Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: PopupMenuButton<String>(
                icon: const Icon(
                  Icons.account_circle_outlined,
                  color: Colors.white,
                ),
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                onSelected: (value) {
                  if (value == 'login') {
                    onLoginTap();
                  }

                  if (value == 'logout') {
                    onLogoutTap();
                  }
                },
                itemBuilder: (context) {
                  if (isLoggedIn) {
                    return const [
                      PopupMenuItem(
                        enabled: false,
                        child: Row(
                          children: [
                            Icon(
                              Icons.verified_user_rounded,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 10),
                            Text('Administrador activo'),
                          ],
                        ),
                      ),
                      PopupMenuDivider(),
                      PopupMenuItem(
                        value: 'logout',
                        child: Row(
                          children: [
                            Icon(
                              Icons.logout_rounded,
                              color: AppColors.error,
                            ),
                            SizedBox(width: 10),
                            Text('Cerrar sesión'),
                          ],
                        ),
                      ),
                    ];
                  }

                  return const [
                    PopupMenuItem(
                      value: 'login',
                      child: Row(
                        children: [
                          Icon(
                            Icons.login_rounded,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 10),
                          Text('Iniciar sesión'),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeaderCounter extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeaderCounter({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final bool isSearching;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBox({
    required this.controller,
    required this.isSearching,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Buscar por línea, ruta o parada...',
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
            size: 22,
          ),
          suffixIcon: isSearching
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: onClear,
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}
