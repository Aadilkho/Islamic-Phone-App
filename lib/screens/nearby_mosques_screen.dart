import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/strings_en.dart';
import '../features/nearby_mosques/mosque.dart';
import '../features/nearby_mosques/mosque_service.dart';
import '../services/habits_repository.dart';
import '../services/location_service.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/shell/sakina_top_bar.dart';

/// Shows mosques near the user's current location, queried from the
/// OpenStreetMap Overpass API. Fully offline-capable after the first load;
/// results are cached in-memory per (lat, lng, radius) key.
///
/// Tapping "Log visit" records the mosque visit in [HabitsRepository] and
/// gives a medium haptic so the user knows it counted.
class NearbyMosquesScreen extends StatefulWidget {
  const NearbyMosquesScreen({super.key});

  @override
  State<NearbyMosquesScreen> createState() => _NearbyMosquesScreenState();
}

class _NearbyMosquesScreenState extends State<NearbyMosquesScreen> {
  static const List<int> _radii = <int>[2000, 5000, 10000, 20000];
  static const List<String> _radiusLabels = <String>[
    '2 km', '5 km', '10 km', '20 km'
  ];

  int _radiusIndex = 1; // default 5 km

  UserLocation? _location;
  List<Mosque>? _mosques;
  bool _loading = false;
  String? _error;

  // Visited mosque IDs for this session so the button shows "Logged".
  final Set<String> _visited = <String>{};

  late final MosqueService _service;

  @override
  void initState() {
    super.initState();
    _service = MosqueService();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final LocationService loc = SakinaServices.of(context).location;
      UserLocation? cached = await loc.cached();
      cached ??= await loc.refresh();
      if (!mounted) return;
      setState(() => _location = cached);
      await _fetchMosques(cached!);
    } on LocationUnavailable catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.reason;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppStrings.mosqueError;
      });
    }
  }

  Future<void> _fetchMosques(UserLocation loc) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<Mosque> results = await _service.fetchNearby(
        latitude: loc.latitude,
        longitude: loc.longitude,
        radiusMeters: _radii[_radiusIndex],
      );
      if (!mounted) return;
      setState(() {
        _mosques = results;
        _loading = false;
      });
    } on MosqueServiceException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '${AppStrings.mosqueError}\n${e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '${AppStrings.mosqueError}\n$e';
      });
    }
  }

  void _onRadiusChanged(int index) {
    if (index == _radiusIndex) return;
    setState(() => _radiusIndex = index);
    if (_location != null) _fetchMosques(_location!);
  }

  void _refresh() {
    _service.clearCache();
    _load();
  }

  Future<void> _logVisit(Mosque mosque) async {
    HapticFeedback.mediumImpact();
    setState(() => _visited.add(mosque.id));
    await SakinaServices.of(context).habits.logMosqueVisit();
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Scaffold(
      backgroundColor: s.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            SakinaTopBar(
              title: AppStrings.nearbyMosquesTitle,
              onBack: () => Navigator.of(context).pop(),
              trailing: _loading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: s.fg3,
                      ),
                    )
                  : InkWell(
                      onTap: _refresh,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(Icons.refresh, color: s.fg2, size: 20),
                      ),
                    ),
            ),
            // Radius picker
            _RadiusPicker(
              selected: _radiusIndex,
              labels: _radiusLabels,
              onSelect: _onRadiusChanged,
            ),
            Expanded(child: _buildBody(s)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(SakinaTokens s) {
    if (_error != null) {
      return _CentredMessage(
        message: _error!,
        action: AppStrings.mosqueRetry,
        onAction: _load,
      );
    }
    if (_loading && _mosques == null) {
      return Center(
        child: Text(
          AppStrings.mosqueSearching,
          style: TextStyle(
            fontFamily: RawTokens.fontUi,
            fontSize: RawTokens.fs14,
            color: s.fg3,
          ),
        ),
      );
    }
    final List<Mosque> list = _mosques ?? <Mosque>[];
    if (list.isEmpty) {
      return _CentredMessage(
        message: AppStrings.mosqueEmpty,
        action: AppStrings.mosqueRetry,
        onAction: _refresh,
      );
    }
    final UserLocation? loc = _location;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp5,
        RawTokens.sp3,
        RawTokens.sp5,
        RawTokens.sp16,
      ),
      itemCount: list.length,
      separatorBuilder: (_, __) => Divider(height: 1, color: s.divider),
      itemBuilder: (BuildContext context, int i) {
        final Mosque m = list[i];
        final double dist =
            loc == null ? 0 : m.distanceTo(loc.latitude, loc.longitude);
        return _MosqueRow(
          mosque: m,
          distance: dist,
          visited: _visited.contains(m.id),
          onLogVisit: () => _logVisit(m),
        );
      },
    );
  }
}

// ── Radius chip row ─────────────────────────────────────────────────────────

class _RadiusPicker extends StatelessWidget {
  const _RadiusPicker({
    required this.selected,
    required this.labels,
    required this.onSelect,
  });

  final int selected;
  final List<String> labels;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp5),
        itemCount: labels.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (BuildContext context, int i) {
          final bool active = i == selected;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: active ? RawTokens.midnightClay : Colors.transparent,
                border:
                    active ? null : Border.all(color: s.divider, width: 1),
                borderRadius: BorderRadius.circular(RawTokens.radiusPill),
              ),
              alignment: Alignment.center,
              child: Text(
                labels[i],
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 12,
                  color: active ? RawTokens.darkFg1 : s.fg3,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Individual mosque row ───────────────────────────────────────────────────

class _MosqueRow extends StatelessWidget {
  const _MosqueRow({
    required this.mosque,
    required this.distance,
    required this.visited,
    required this.onLogVisit,
  });

  final Mosque mosque;
  final double distance;
  final bool visited;
  final VoidCallback onLogVisit;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RawTokens.sp3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Mosque dome icon
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(top: 2, right: RawTokens.sp3),
            decoration: BoxDecoration(
              color: s.bgRaised,
              borderRadius: BorderRadius.circular(RawTokens.radiusSm),
              border: Border.all(color: s.divider),
            ),
            child: Icon(Icons.mosque_outlined, size: 18, color: s.accent),
          ),
          // Name + address
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  mosque.name,
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: RawTokens.fs14,
                    color: s.fg1,
                    height: 1.3,
                  ),
                ),
                if (mosque.address != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    mosque.address!,
                    style: TextStyle(
                      fontFamily: RawTokens.fontUi,
                      fontSize: 11,
                      color: s.fg3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Distance + log-visit button
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                AppStrings.mosqueDistanceKm(distance),
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: visited ? null : onLogVisit,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: visited
                        ? s.bgRaised
                        : s.accent.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(RawTokens.radiusPill),
                    border: Border.all(
                      color: visited ? s.divider : s.accent,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    visited
                        ? AppStrings.mosqueVisitLogged
                        : AppStrings.mosqueLogVisit,
                    style: TextStyle(
                      fontFamily: RawTokens.fontUi,
                      fontSize: 10,
                      color: visited ? s.fg3 : s.accent,
                      letterSpacing: 0.02 * 10,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Centred message (empty / error) ────────────────────────────────────────

class _CentredMessage extends StatelessWidget {
  const _CentredMessage({
    required this.message,
    required this.action,
    required this.onAction,
  });

  final String message;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: RawTokens.fs14,
                color: s.fg2,
                height: 1.55,
              ),
            ),
            const SizedBox(height: RawTokens.sp4),
            TextButton(onPressed: onAction, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
