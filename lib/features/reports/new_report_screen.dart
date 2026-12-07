import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pawspot/features/auth/auth_service.dart';
import 'package:pawspot/features/reports/location_service.dart';
import 'package:pawspot/features/reports/photo_selection_service.dart';
import 'package:pawspot/features/reports/report_repository.dart';
import 'package:pawspot/features/reports/sighting_report.dart';
import 'package:pawspot/shared/widgets/info_card.dart';

class NewReportScreen extends StatefulWidget {
  const NewReportScreen({
    required this.user,
    required this.reports,
    required this.onPublished,
    this.locationService,
    this.photoSelectionService,
    super.key,
  });

  final AuthUser? user;
  final ReportRepository? reports;
  final VoidCallback onPublished;
  final LocationService? locationService;
  final PhotoSelectionService? photoSelectionService;

  @override
  State<NewReportScreen> createState() => _NewReportScreenState();
}

class _NewReportScreenState extends State<NewReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  late final LocationService _locationService;
  late final PhotoSelectionService _photoService;

  PetType _petType = PetType.dog;
  Uint8List? _photo;
  ReportLocation? _location;
  DateTime _observedAt = DateTime.now();
  bool _dateAdjusted = false;
  String? _error;
  bool _busy = false;

  bool get _canCompose => widget.user != null && widget.reports != null;

  @override
  void initState() {
    super.initState();
    _locationService = widget.locationService ?? DeviceLocationService();
    _photoService =
        widget.photoSelectionService ?? DevicePhotoSelectionService();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectPhoto(ImageSource source) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final photo = await _photoService.pick(source);
      if (photo != null && mounted) {
        setState(() => _photo = photo);
      }
    } on PhotoFailure catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo abrir la cámara o galería.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _getLocation() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final location = await _locationService.currentLocation();
      if (mounted) setState(() => _location = location);
    } on LocationFailure catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'No se pudo obtener la ubicación GPS.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _selectDateTime() async {
    final today = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _observedAt,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_observedAt),
    );
    if (time == null || !mounted) return;
    final selected = DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
    );
    if (selected.isAfter(DateTime.now())) {
      setState(() => _error = 'El avistamiento no puede estar en el futuro.');
      return;
    }
    setState(() {
      _observedAt = selected;
      _dateAdjusted = true;
      _error = null;
    });
  }

  Future<void> _publish() async {
    if (!_formKey.currentState!.validate()) return;
    final photo = _photo;
    final location = _location;
    final user = widget.user;
    final repository = widget.reports;
    if (photo == null) {
      setState(() => _error = 'Añade una fotografía.');
      return;
    }
    if (location == null) {
      setState(() => _error = 'Obtén la ubicación GPS del avistamiento.');
      return;
    }
    if (user == null || repository == null) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await repository.create(
        ReportDraft(
          ownerId: user.id,
          petType: _petType,
          description: _descriptionController.text,
          latitude: location.latitude,
          longitude: location.longitude,
          observedAt: _dateAdjusted ? _observedAt : DateTime.now(),
          photoBytes: photo,
        ),
      );
      if (!mounted) return;
      _descriptionController.clear();
      setState(() {
        _photo = null;
        _location = null;
        _observedAt = DateTime.now();
        _dateAdjusted = false;
        _petType = PetType.dog;
      });
      widget.onPublished();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Avistamiento publicado.')));
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se pudo publicar. Revisa la conexión y las reglas de Firestore.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = _canCompose && !_busy;

    return ListView(
      key: const Key('new_report_list'),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Text('Nuevo avistamiento', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Comparte información real para ayudar a encontrar a su familia.',
        ),
        const SizedBox(height: 18),
        if (!_canCompose) ...[
          InfoCard(
            icon: Icons.lock_outline_rounded,
            title: 'Acceso necesario',
            message: widget.reports == null
                ? 'Configura Firebase para publicar reportes.'
                : 'Inicia sesión en Perfil para publicar reportes.',
          ),
          const SizedBox(height: 12),
        ],
        if (_photo != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.memory(_photo!, height: 190, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: enabled
                    ? () => _selectPhoto(ImageSource.camera)
                    : null,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Cámara'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: enabled
                    ? () => _selectPhoto(ImageSource.gallery)
                    : null,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galería'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Form(
          key: _formKey,
          child: Column(
            children: [
              DropdownButtonFormField<PetType>(
                key: ValueKey(_petType),
                initialValue: _petType,
                decoration: const InputDecoration(labelText: 'Tipo de mascota'),
                items: [
                  for (final type in PetType.values)
                    DropdownMenuItem(value: type, child: Text(type.label)),
                ],
                onChanged: enabled
                    ? (type) {
                        if (type != null) setState(() => _petType = type);
                      }
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                enabled: enabled,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Descripción opcional',
                  hintText: 'Color, tamaño, collar u otros detalles',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: enabled ? _getLocation : null,
          icon: const Icon(Icons.my_location_rounded),
          label: Text(
            _location == null
                ? 'Obtener ubicación GPS'
                : 'Ubicación: ${_location!.latitude.toStringAsFixed(5)}, ${_location!.longitude.toStringAsFixed(5)}',
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'La ubicación aproximada será visible para usuarios registrados.',
            style: TextStyle(fontSize: 12),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: enabled ? _selectDateTime : null,
          icon: const Icon(Icons.schedule_rounded),
          label: Text(
            _dateAdjusted
                ? 'Avistado: ${DateFormat('dd/MM/yyyy, HH:mm').format(_observedAt)}'
                : 'Fecha y hora: al publicar (toca para cambiar)',
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 14),
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const Key('report_publish'),
          onPressed: enabled ? _publish : null,
          icon: const Icon(Icons.send_outlined),
          label: Text(_busy ? 'Publicando...' : 'Publicar reporte'),
        ),
      ],
    );
  }
}
