import 'package:conectateapp/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/favoritos_provider.dart';
import '../services/geocoding_service.dart';
import '../services/notification_service.dart';
import 'notifications_page.dart';
import 'voluntariado_detalhes_page.dart';
import 'evento_detalhes_page.dart';
import 'projeto_detalhes_page.dart';
import 'donativo_detalhes_page.dart';

enum FilterType { all, volunteering, events, projects, donations }

class HomePage extends StatefulWidget {
  final void Function(int)? onSwitchTab;
  const HomePage({super.key, this.onSwitchTab});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  final MapController _mapController = MapController();
  final GeocodingService _geocoding = GeocodingService();
  int _unreadCount = 0;
  late FilterType _selectedFilter;

  static const _portoCenter = LatLng(41.1579, -8.6291);
  LatLng? _userLocation;
  bool _locationLoading = true;

  List<_MapItem> _allItems = [];
  bool _isGeocoding = false;
  int _lastDataHash = 0;

  bool get _isAjudanteOuHibrido {
    final tipo = context.read<AppProvider>().currentUser?.tipo ?? '';
    return tipo == 'ajudante' || tipo == 'hibrido';
  }

  @override
  void initState() {
    super.initState();
    _selectedFilter = FilterType.all;
    WidgetsBinding.instance.addObserver(this);
    _loadUnreadCount();
    _getUserLocation();
    NotificationService.onNotificationsViewed = _loadUnreadCount;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reagir a mudanças nos dados do provider
    _checkAndGeocodeItems();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadUnreadCount();
  }

  @override
  void dispose() {
    if (NotificationService.onNotificationsViewed == _loadUnreadCount) {
      NotificationService.onNotificationsViewed = null;
    }
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadUnreadCount() async {
    final count = await NotificationService().getUnreadCount();
    if (mounted) setState(() => _unreadCount = count);
  }

  Future<void> _openNotifications() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsPage()),
    );
    _loadUnreadCount();
  }

  Future<void> _getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) setState(() => _locationLoading = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) setState(() => _locationLoading = false);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        if (mounted) setState(() => _locationLoading = false);
        return;
      }

      // Tentar posição em cache primeiro (instantâneo)
      Position? position = await Geolocator.getLastKnownPosition();

      // Se não há posição em cache, pedir posição atual com timeout mais longo
      position ??= await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      ).timeout(const Duration(seconds: 20));

      if (mounted) {
        setState(() {
          _userLocation = LatLng(position!.latitude, position.longitude);
          _locationLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Localização indisponível: $e');
      if (mounted) setState(() => _locationLoading = false);
    }
  }

  /// Verifica se os dados mudaram e geocodifica se necessário
  void _checkAndGeocodeItems() {
    final provider = context.read<AppProvider>();
    final hash = provider.voluntariados.length +
        provider.eventos.length * 100 +
        provider.projetos.length * 10000 +
        provider.donativos.length * 1000000;

    print('🗺️ [MAP] checkAndGeocode: hash=$hash, lastHash=$_lastDataHash, isGeocoding=$_isGeocoding');

    if (hash != _lastDataHash && hash > 0 && !_isGeocoding) {
      _lastDataHash = hash;
      _geocodeAllItems();
    }
  }

  Future<void> _geocodeAllItems() async {
    if (_isGeocoding) return;
    _isGeocoding = true;

    final provider = context.read<AppProvider>();
    print('🗺️ [MAP] Iniciando geocodificação...');
    print('🗺️ [MAP] Voluntariados: ${provider.voluntariados.length}, Eventos: ${provider.eventos.length}, Projetos: ${provider.projetos.length}, Donativos: ${provider.donativos.length}');
    final items = <_MapItem>[];

    // Voluntariados
    for (final v in provider.voluntariados) {
      items.add(_MapItem(
        type: FilterType.volunteering,
        label: v.nome,
        address: v.localizacao,
        coords: v.latitude != null && v.longitude != null
            ? LatLng(v.latitude!, v.longitude!)
            : null,
        color: Palette.green7,
        icon: Icons.volunteer_activism,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => VoluntariadoDetalhesPage(voluntariado: v))),
      ));
    }

    // Eventos
    for (final e in provider.eventos) {
      items.add(_MapItem(
        type: FilterType.events,
        label: e.nome,
        address: e.localizacao ?? '',
        coords: e.latitude != null && e.longitude != null
            ? LatLng(e.latitude!, e.longitude!)
            : null,
        color: Colors.orange,
        icon: Icons.event,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => EventoDetalhesPage(evento: e))),
      ));
    }

    // Projetos
    for (final p in provider.projetos) {
      items.add(_MapItem(
        type: FilterType.projects,
        label: p.nome,
        address: p.localizacao ?? '',
        coords: p.latitude != null && p.longitude != null
            ? LatLng(p.latitude!, p.longitude!)
            : null,
        color: Colors.blue,
        icon: Icons.business_center,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => ProjetoDetalhesPage(projeto: p))),
      ));
    }

    // Donativos
    for (final d in provider.donativos) {
      items.add(_MapItem(
        type: FilterType.donations,
        label: d.nome,
        address: d.localizacao,
        coords: d.latitude != null && d.longitude != null
            ? LatLng(d.latitude!, d.longitude!)
            : null,
        color: Colors.red,
        icon: Icons.card_giftcard,
        onTap: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => DonativoDetalhesPage(donativo: d))),
      ));
    }

    // Mostrar items imediatamente (os que já têm coords)
    final withCoords = items.where((i) => i.coords != null).length;
    final withAddress = items.where((i) => i.address.isNotEmpty).length;
    final needGeocode = items.where((i) => i.coords == null && i.address.isNotEmpty).length;
    print('🗺️ [MAP] Total items: ${items.length}, com coords: $withCoords, com morada: $withAddress, precisam geocode: $needGeocode');

    if (mounted) setState(() => _allItems = items);

    // Geocodificar os que não têm coordenadas
    int nominatimCalls = 0;
    for (final item in items) {
      if (item.coords == null && item.address.isNotEmpty) {
        print('🗺️ [MAP] Geocodificando: "${item.label}" -> "${item.address}"');
        // Se vai precisar de Nominatim (não é zona conhecida), respeitar rate limit
        final isKnownZone = GeocodingService.isKnownZone(item.address);
        if (!isKnownZone && nominatimCalls > 0) {
          await Future.delayed(const Duration(milliseconds: 1100));
        }
        final result = await _geocoding.geocode(item.address);
        if (!isKnownZone) nominatimCalls++;
        if (result != null) {
          print('🗺️ [MAP] ✅ Encontrado: "${item.label}" -> ${result.latitude}, ${result.longitude}');
          item.coords = result;
        } else {
          print('🗺️ [MAP] ❌ Não encontrado: "${item.label}" -> "${item.address}"');
        }
        if (!mounted) return;
        setState(() {}); // Atualizar UI progressivamente
      }
    }

    print('🗺️ [MAP] Geocodificação concluída. Markers: ${items.where((i) => i.coords != null).length}');
    _isGeocoding = false;
  }

  List<Marker> _buildMarkers() {
    final List<Marker> markers = [];
    for (final item in _allItems) {
      if (item.coords == null) continue;
      if (_selectedFilter != FilterType.all && item.type != _selectedFilter) continue;

      markers.add(Marker(
        point: item.coords!,
        width: 44,
        height: 44,
        child: GestureDetector(
          onTap: () => _showMarkerSheet(item),
          child: Container(
            decoration: BoxDecoration(
              color: item.color,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(color: item.color.withOpacity(0.4), blurRadius: 6, offset: const Offset(0, 3)),
              ],
            ),
            child: Icon(item.icon, color: Colors.white, size: 22),
          ),
        ),
      ));
    }
    return markers;
  }

  void _showMarkerSheet(_MapItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        margin: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(ctx).padding.bottom),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(ctx).cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: item.color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.label,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(ctx).colorScheme.onSurface),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (item.address.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(item.address,
                          style: TextStyle(fontSize: 13, color: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.6)),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () { Navigator.pop(ctx); item.onTap(); },
                style: ElevatedButton.styleFrom(
                  backgroundColor: item.color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Ver detalhes', style: TextStyle(fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _centerOnUser() {
    if (_userLocation != null) _mapController.move(_userLocation!, 14);
  }

  @override
  Widget build(BuildContext context) {
    // Watch para reagir a mudanças nos dados (rebuild quando provider notifica)
    // ignore: unused_local_variable
    final provider = context.watch<AppProvider>();

    // Verificar se precisa geocodificar (dados novos carregados)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndGeocodeItems();
    });

    final markers = _buildMarkers();
    final mapCenter = _userLocation ?? _portoCenter;
    final totalItems = _allItems.where((i) => i.coords != null).length;
    final itemsWithAddress = _allItems.where((i) => i.address.isNotEmpty).length;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 80),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // Top bar
              Row(
                children: [
                  Text('${provider.currentUser?.genero == 'feminino' ? 'Bem-vinda' : provider.currentUser?.genero == 'masculino' ? 'Bem-vindo' : 'Bem-vindo/a'}, ${provider.currentUser?.nome.split(' ').first ?? 'Utilizador'}!',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
                  const Spacer(),
                  GestureDetector(
                    onTap: _openNotifications,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Palette.green1,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(Icons.notifications_outlined, color: Palette.green7, size: 24),
                          if (_unreadCount > 0)
                            Positioned(
                              top: 4, right: 4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                                child: Text(
                                  _unreadCount > 9 ? '9+' : '$_unreadCount',
                                  style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Card de Participações (ajudante/híbrido) ou Favoritos (beneficiário)
              if (_isAjudanteOuHibrido) ...[
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/participacoes'),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Palette.green7, Palette.green5],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(color: Palette.green7.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.star, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('As Minhas Participações',
                                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(height: 2),
                              Text('Submeter comprovação e ganhar pontos',
                                  style: TextStyle(color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ] else ...[
                Consumer<FavoritosProvider>(
                  builder: (context, favProv, _) {
                    final count = favProv.items.length;
                    return GestureDetector(
                      onTap: () => widget.onSwitchTab?.call(2),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Palette.green7, Palette.green5],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(color: Palette.green7.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.bookmark, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Os Meus Favoritos',
                                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 2),
                                  Text(
                                    count == 0 ? 'Guarda conteúdos para ver mais tarde' : '$count ${count == 1 ? 'conteúdo guardado' : 'conteúdos guardados'}',
                                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 18),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
              ],

              // Chips de filtro
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _filterChip('Todos', FilterType.all, Icons.place),
                    const SizedBox(width: 8),
                    _filterChip('Voluntariados', FilterType.volunteering, Icons.volunteer_activism),
                    const SizedBox(width: 8),
                    _filterChip('Eventos', FilterType.events, Icons.event),
                    const SizedBox(width: 8),
                    _filterChip('Projetos', FilterType.projects, Icons.business_center),
                    const SizedBox(width: 8),
                    _filterChip('Donativos', FilterType.donations, Icons.card_giftcard),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Container do Mapa
              Container(
                height: MediaQuery.of(context).size.height * 0.50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: mapCenter,
                          initialZoom: 13,
                          minZoom: 5,
                          maxZoom: 18,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.conectate.app',
                          ),
                          MarkerLayer(markers: [
                            if (_userLocation != null)
                              Marker(
                                point: _userLocation!,
                                width: 24, height: 24,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade600,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 3),
                                    boxShadow: [
                                      BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 10, spreadRadius: 3),
                                    ],
                                  ),
                                ),
                              ),
                            ...markers,
                          ]),
                        ],
                      ),

                      // Legenda dentro do mapa (canto superior direito)
                      Positioned(
                        top: 10, right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Theme.of(context).cardColor.withOpacity(0.90)
                                : Colors.white.withOpacity(0.94),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.10), blurRadius: 4)],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _legendRow(Palette.green7, Icons.volunteer_activism, 'Voluntariados'),
                              const SizedBox(height: 4),
                              _legendRow(Colors.orange, Icons.event, 'Eventos'),
                              const SizedBox(height: 4),
                              _legendRow(Colors.blue, Icons.business_center, 'Projetos'),
                              const SizedBox(height: 4),
                              _legendRow(Colors.red, Icons.card_giftcard, 'Donativos'),
                            ],
                          ),
                        ),
                      ),

                      // Botão centrar
                      if (_userLocation != null)
                        Positioned(
                          bottom: 12, right: 12,
                          child: FloatingActionButton.small(
                            heroTag: 'centerUser',
                            onPressed: _centerOnUser,
                            backgroundColor: Theme.of(context).brightness == Brightness.dark
                                ? Theme.of(context).cardColor
                                : Colors.white.withOpacity(0.88),
                            child: Icon(Icons.my_location, color: Palette.green7, size: 20),
                          ),
                        ),

                      // Loading localização
                      if (_locationLoading)
                        Positioned(
                          bottom: 12, right: 12,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Theme.of(context).cardColor
                                  : Colors.white.withOpacity(0.88),
                              shape: BoxShape.circle,
                            ),
                            child: const SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),

                      // Contador
                      Positioned(
                        top: 10, left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: Theme.of(context).shadowColor.withOpacity(0.12), blurRadius: 4)],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_isGeocoding) ...[
                                const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 2)),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                _isGeocoding
                                    ? 'A localizar... ($totalItems/$itemsWithAddress)'
                                    : '${markers.length} ${markers.length == 1 ? 'local' : 'locais'}',
                                style: TextStyle(color: Palette.green7, fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }


  Widget _filterChip(String label, FilterType type, IconData icon) {
    final isActive = _selectedFilter == type;
    final color = _colorForFilter(type);
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isActive ? color : color.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isActive ? Colors.white : color),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isActive ? Colors.white : color)),
          ],
        ),
      ),
    );
  }

  Widget _legendRow(Color color, IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 14),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Color _colorForFilter(FilterType t) {
    switch (t) {
      case FilterType.volunteering: return Palette.green7;
      case FilterType.events: return Colors.orange;
      case FilterType.projects: return Colors.blue;
      case FilterType.donations: return Colors.red;
      default: return Palette.green7;
    }
  }
}

class _MapItem {
  final FilterType type;
  final String label;
  final String address;
  LatLng? coords;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  _MapItem({required this.type, required this.label, required this.address,
    this.coords, required this.color, required this.icon, required this.onTap});
}

// ----------------- FilterPage -----------------
class FilterPage extends StatefulWidget {
  final FilterType selected;
  const FilterPage({super.key, this.selected = FilterType.all});
  @override
  _FilterPageState createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  late FilterType _sel;
  @override
  void initState() { super.initState(); _sel = widget.selected; }
  void _apply() => Navigator.of(context).pop(_sel);

  Widget _chip(String label, FilterType t, IconData icon, Color color) {
    final active = _sel == t;
    return ChoiceChip(
      avatar: Icon(icon, size: 18, color: active ? Colors.white : color),
      label: Text(label),
      selected: active,
      onSelected: (_) => setState(() => _sel = t),
      selectedColor: color,
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(
        color: active ? Colors.white : Theme.of(context).colorScheme.onSurface,
        fontWeight: active ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Filtros'), backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          elevation: 0, leading: BackButton(color: Theme.of(context).colorScheme.onSurface)),
      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Seleciona o tipo de local',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 18),
            Wrap(spacing: 10, runSpacing: 10, children: [
              _chip('Todos', FilterType.all, Icons.place, Palette.green7),
              _chip('Voluntariado', FilterType.volunteering, Icons.volunteer_activism, Palette.green7),
              _chip('Eventos', FilterType.events, Icons.event, Colors.orange),
              _chip('Projetos', FilterType.projects, Icons.business_center, Colors.blue),
              _chip('Donativos', FilterType.donations, Icons.card_giftcard, Colors.red),
            ]),
            const Spacer(),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Palette.green7, minimumSize: const Size(double.infinity, 52)),
              onPressed: _apply,
              child: const Text('Aplicar filtros', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
