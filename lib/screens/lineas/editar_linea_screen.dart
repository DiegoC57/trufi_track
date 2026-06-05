import 'package:flutter/material.dart';

import '../../models/linea_trufi.dart';
import '../../services/auth_service.dart';
import '../../services/linea_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/linea_form/linea_color_selector.dart';
import '../../widgets/linea_form/linea_selector_card.dart';
import '../../widgets/linea_form/linea_text_field.dart';

class EditarLineaScreen extends StatefulWidget {
  const EditarLineaScreen({super.key});

  @override
  State<EditarLineaScreen> createState() => _EditarLineaScreenState();
}

class _EditarLineaScreenState extends State<EditarLineaScreen> {
  final AuthService _authService = AuthService();
  final LineaService _lineaService = LineaService();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _numeroController = TextEditingController();
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _recorridoController = TextEditingController();
  final TextEditingController _paradaSalidaController =
      TextEditingController();
  final TextEditingController _paradaFinalController = TextEditingController();
  final TextEditingController _horarioInicioController =
      TextEditingController();
  final TextEditingController _horarioFinalController =
      TextEditingController();

  LineaTrufi? _lineaOriginal;

  String _tipo = 'normal';
  String _circulacion = 'Ida y Vuelta';
  String _color = '#1565C0';
  bool _activa = true;
  bool _saving = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;

    final args = ModalRoute.of(context)?.settings.arguments;

    if (args is LineaTrufi) {
      _lineaOriginal = args;
      _cargarDatos(args);
    }

    _initialized = true;
  }

  void _cargarDatos(LineaTrufi linea) {
    _numeroController.text = linea.numeroLinea;
    _nombreController.text = linea.nombre;
    _recorridoController.text = linea.recorrido;
    _paradaSalidaController.text = linea.paradaSalida;
    _paradaFinalController.text = linea.paradaFinal;
    _horarioInicioController.text = linea.horarioInicio;
    _horarioFinalController.text = linea.horarioFinal;

    _tipo = linea.tipo;
    _circulacion = linea.circulacion;
    _color = linea.color;
    _activa = linea.activa;
  }

  @override
  void dispose() {
    _numeroController.dispose();
    _nombreController.dispose();
    _recorridoController.dispose();
    _paradaSalidaController.dispose();
    _paradaFinalController.dispose();
    _horarioInicioController.dispose();
    _horarioFinalController.dispose();
    super.dispose();
  }

  Future<void> _guardarCambios() async {
    final linea = _lineaOriginal;

    if (linea == null) {
      _mostrarMensaje(
        'No se encontró la línea para editar.',
        isError: true,
      );
      return;
    }

    if (!_authService.isLoggedIn) {
      _mostrarMensaje(
        'Debes iniciar sesión para editar líneas.',
        isError: true,
      );
      return;
    }

    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) return;

    setState(() {
      _saving = true;
    });

    try {
      final numero = _numeroController.text.trim();

      final nombre = _nombreController.text.trim().isEmpty
          ? (_tipo == 'especial' ? 'Especial $numero' : 'Línea $numero')
          : _nombreController.text.trim();

      final lineaActualizada = LineaTrufi(
        id: linea.id,
        numeroLinea: numero,
        nombre: nombre,
        tipo: _tipo,
        recorrido: _recorridoController.text.trim(),
        paradaSalida: _paradaSalidaController.text.trim(),
        paradaFinal: _paradaFinalController.text.trim(),
        circulacion: _circulacion,
        horarioInicio: _horarioInicioController.text.trim(),
        horarioFinal: _horarioFinalController.text.trim(),
        fotoTrufi: linea.fotoTrufi,
        fotoMapa: linea.fotoMapa,
        color: _color,
        activa: _activa,
      );

      await _lineaService.actualizarLinea(lineaActualizada);

      if (!mounted) return;

      _mostrarMensaje('Línea actualizada correctamente.');

      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;

      _mostrarMensaje(
        'No se pudo actualizar la línea. Intenta nuevamente.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  Future<void> _seleccionarHora(TextEditingController controller) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: _timeFromText(controller.text),
      helpText: 'Seleccionar horario',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );

    if (selectedTime == null) return;

    final hour = selectedTime.hour.toString().padLeft(2, '0');
    final minute = selectedTime.minute.toString().padLeft(2, '0');

    controller.text = '$hour:$minute';
  }

  TimeOfDay _timeFromText(String value) {
    final parts = value.split(':');

    if (parts.length != 2) {
      return TimeOfDay.now();
    }

    final hour = int.tryParse(parts[0]) ?? TimeOfDay.now().hour;
    final minute = int.tryParse(parts[1]) ?? TimeOfDay.now().minute;

    return TimeOfDay(
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
    );
  }

  void _mostrarMensaje(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_authService.isLoggedIn) {
      return _UnauthorizedEditView(
        onLogin: () => Navigator.pushNamed(context, '/login'),
      );
    }

    if (_lineaOriginal == null) {
      return const _InvalidEditView();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Editar línea'),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _saving ? null : _guardarCambios,
            icon: const Icon(Icons.save_rounded),
            tooltip: 'Guardar cambios',
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 100),
            children: [
              _EditIntroCard(
                tipo: _tipo,
                numeroLinea: _numeroController.text,
              ),
              const SizedBox(height: 20),

              LineaTextField(
                controller: _numeroController,
                label: 'Número o código de línea',
                hintText: 'Ej. 101, 210, N1, S1',
                icon: Icons.confirmation_number_outlined,
              ),
              const SizedBox(height: 18),

              LineaTextField(
                controller: _nombreController,
                label: 'Nombre de la línea',
                hintText: 'Ej. Línea 101 o Especial N1',
                icon: Icons.drive_file_rename_outline_rounded,
                validator: (_) => null,
              ),
              const SizedBox(height: 18),

              LineaSelectorCard(
                title: 'Tipo de línea',
                selectedValue: _tipo,
                onChanged: (value) {
                  setState(() {
                    _tipo = value;
                  });
                },
                options: const [
                  LineaSelectorOption(
                    label: 'Normal',
                    value: 'normal',
                    icon: Icons.directions_bus_rounded,
                  ),
                  LineaSelectorOption(
                    label: 'Especial',
                    value: 'especial',
                    icon: Icons.nightlight_round,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              LineaTextField(
                controller: _recorridoController,
                label: 'Recorrido',
                hintText:
                    'Ej. Colcapirhua → Av. Blanco Galindo → Cala Cala',
                icon: Icons.route_rounded,
                maxLines: 3,
              ),
              const SizedBox(height: 18),

              LineaTextField(
                controller: _paradaSalidaController,
                label: 'Parada de salida',
                hintText: 'Ej. Terminal Colcapirhua',
                icon: Icons.trip_origin_rounded,
              ),
              const SizedBox(height: 18),

              LineaTextField(
                controller: _paradaFinalController,
                label: 'Parada final',
                hintText: 'Ej. Cala Cala',
                icon: Icons.location_on_rounded,
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(
                    child: _TimeField(
                      controller: _horarioInicioController,
                      label: 'Horario inicio',
                      icon: Icons.play_circle_outline_rounded,
                      onTap: () =>
                          _seleccionarHora(_horarioInicioController),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _TimeField(
                      controller: _horarioFinalController,
                      label: 'Horario final',
                      icon: Icons.stop_circle_outlined,
                      onTap: () => _seleccionarHora(_horarioFinalController),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              LineaSelectorCard(
                title: 'Circulación',
                selectedValue: _circulacion,
                onChanged: (value) {
                  setState(() {
                    _circulacion = value;
                  });
                },
                options: const [
                  LineaSelectorOption(
                    label: 'Ida y Vuelta',
                    value: 'Ida y Vuelta',
                    icon: Icons.swap_horiz_rounded,
                  ),
                  LineaSelectorOption(
                    label: 'Solo Ida',
                    value: 'Solo Ida',
                    icon: Icons.arrow_forward_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 18),

              LineaColorSelector(
                selectedColor: _color,
                onChanged: (value) {
                  setState(() {
                    _color = value;
                  });
                },
              ),
              const SizedBox(height: 18),

              _ActiveSwitch(
                value: _activa,
                onChanged: (value) {
                  setState(() {
                    _activa = value;
                  });
                },
              ),

              const SizedBox(height: 26),

              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _guardarCambios,
                  icon: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _saving ? 'Guardando...' : 'Guardar cambios',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditIntroCard extends StatelessWidget {
  final String tipo;
  final String numeroLinea;

  const _EditIntroCard({
    required this.tipo,
    required this.numeroLinea,
  });

  @override
  Widget build(BuildContext context) {
    final isSpecial = tipo == 'especial';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isSpecial
                ? Icons.nightlight_round
                : Icons.directions_bus_rounded,
            color: AppColors.primary,
            size: 30,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Editando ${isSpecial ? 'línea especial' : 'línea normal'} $numeroLinea.',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _TimeField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LineaTextField(
      controller: controller,
      label: label,
      hintText: 'HH:MM',
      icon: icon,
      readOnly: true,
      onTap: onTap,
      validator: _validateTime,
    );
  }

  String? _validateTime(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Obligatorio.';
    }

    final regex = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

    if (!regex.hasMatch(text)) {
      return 'Usa HH:MM.';
    }

    return null;
  }
}

class _ActiveSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ActiveSwitch({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E6EF),
        ),
      ),
      child: Row(
        children: [
          Icon(
            value ? Icons.check_circle_rounded : Icons.cancel_rounded,
            color: value ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value ? 'Línea activa' : 'Línea inactiva',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Switch(
            value: value,
            activeColor: AppColors.success,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _UnauthorizedEditView extends StatelessWidget {
  final VoidCallback onLogin;

  const _UnauthorizedEditView({
    required this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Editar línea'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.primary,
                size: 70,
              ),
              const SizedBox(height: 16),
              Text(
                'Acceso restringido',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Debes iniciar sesión como administrador para editar líneas.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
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

class _InvalidEditView extends StatelessWidget {
  const _InvalidEditView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Editar línea'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.error,
                size: 70,
              ),
              const SizedBox(height: 16),
              Text(
                'No se pudo cargar la línea',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'No se recibió una línea válida para editar.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Volver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}