import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bus_service.dart';
import '../models/bus_model.dart';
import '../utils/theme.dart';
import '../widgets/status_badge.dart';

class RoutesScreen extends StatelessWidget {
  const RoutesScreen({super.key});

  static const _routes = [
    (
      id: 'route_01',
      name: 'Route A – North Campus',
      color: Color(0xFF1A73E8),
      stops: ['Main Gate', 'Library', 'Hostel Block A', 'Science Block', 'MG Road'],
    ),
    (
      id: 'route_02',
      name: 'Route B – South Campus',
      color: Color(0xFF34A853),
      stops: ['Stadium', 'Admin Block', 'Koramangala', 'Hospital', 'Market'],
    ),
    (
      id: 'route_03',
      name: 'Route C – East Hostels',
      color: Color(0xFFFF6B35),
      stops: ['Hebbal', 'Hostel Block C', 'Canteen', 'Sports Ground', 'Labs'],
    ),
    (
      id: 'route_04',
      name: 'Route D – Library Loop',
      color: Color(0xFF9C27B0),
      stops: ['Central Library', 'Research Block', 'Faculty Qtrs', 'Workshop'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<BusService>(
      builder: (_, service, __) {
        return CustomScrollView(
          slivers: [
            SliverAppBar(
              title: const Text('Bus Routes'),
              floating: true,
              actions: [
                IconButton(
                  icon: const Icon(Icons.filter_list_rounded),
                  onPressed: () {},
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) {
                    final route = _routes[i];
                    final activeBuses = service.buses
                        .where((b) => b.routeId == route.id)
                        .toList();

                    return _RouteCard(
                      routeId: route.id,
                      name: route.name,
                      color: route.color,
                      stops: route.stops,
                      activeBuses: activeBuses,
                    );
                  },
                  childCount: _routes.length,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RouteCard extends StatefulWidget {
  final String routeId;
  final String name;
  final Color color;
  final List<String> stops;
  final List<BusModel> activeBuses;

  const _RouteCard({
    required this.routeId,
    required this.name,
    required this.color,
    required this.stops,
    required this.activeBuses,
  });

  @override
  State<_RouteCard> createState() => _RouteCardState();
}

class _RouteCardState extends State<_RouteCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 48,
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.stops.length} stops',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.activeBuses.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: widget.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${widget.activeBuses.length} active',
                        style: TextStyle(
                          color: widget.color,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Divider(height: 1, color: Colors.grey.shade100),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stops',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...widget.stops.asMap().entries.map((e) => _StopRow(
                        stop: e.value,
                        index: e.key,
                        total: widget.stops.length,
                        color: widget.color,
                      )),
                  if (widget.activeBuses.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Buses on this route',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.activeBuses.map((bus) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.directions_bus_rounded,
                                  size: 16, color: widget.color),
                              const SizedBox(width: 8),
                              Text(
                                bus.busNumber,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              StatusBadge(status: bus.status),
                              const SizedBox(width: 8),
                              if (bus.etaMinutes != null)
                                Text(
                                  '${bus.etaMinutes}m',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                            ],
                          ),
                        )),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  final String stop;
  final int index;
  final int total;
  final Color color;

  const _StopRow({
    required this.stop,
    required this.index,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: index == 0 || index == total - 1
                        ? color
                        : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                ),
                if (index < total - 1)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: color.withOpacity(0.3),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              stop,
              style: TextStyle(
                fontSize: 13,
                fontWeight: index == 0 || index == total - 1
                    ? FontWeight.w700
                    : FontWeight.w400,
                color: index == 0 || index == total - 1
                    ? null
                    : Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
