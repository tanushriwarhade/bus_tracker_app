import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/bus_service.dart';
import '../services/auth_service.dart';
import '../models/bus_model.dart';
import '../utils/theme.dart';
import '../widgets/bus_card.dart';
import '../widgets/bus_detail_sheet.dart';
import '../widgets/status_badge.dart';
import 'login_screen.dart';
import 'routes_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  GoogleMapController? _mapController;
  int _selectedTab = 0;

  final CameraPosition _initialCamera = const CameraPosition(
    target: LatLng(12.9716, 77.5946),
    zoom: 13.0,
  );

  Set<Marker> _buildMarkers(List<BusModel> buses) {
    return buses.map((bus) {
      final color = switch (bus.status) {
        BusStatus.onRoute => BitmapDescriptor.hueBlue,
        BusStatus.atStop => BitmapDescriptor.hueGreen,
        BusStatus.delayed => BitmapDescriptor.hueOrange,
        BusStatus.offline => BitmapDescriptor.hueRed,
      };

      return Marker(
        markerId: MarkerId(bus.id),
        position: LatLng(bus.latitude, bus.longitude),
        infoWindow: InfoWindow(
          title: 'Bus ${bus.busNumber}',
          snippet: bus.nextStop != null ? 'Next: ${bus.nextStop}' : '',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(color),
        onTap: () {
          context.read<BusService>().selectBus(bus);
          _showBusDetail(bus);
        },
      );
    }).toSet();
  }

  void _showBusDetail(BusModel bus) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BusDetailSheet(bus: bus),
    );
  }

  void _centerOnBuses(List<BusModel> buses) {
    if (buses.isEmpty || _mapController == null) return;
    final lat = buses.map((b) => b.latitude).reduce((a, b) => a + b) / buses.length;
    final lng = buses.map((b) => b.longitude).reduce((a, b) => a + b) / buses.length;
    _mapController!.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(lat, lng), 13),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedTab,
        children: [
          _buildMapTab(),
          const RoutesScreen(),
          const NotificationsScreen(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (i) => setState(() => _selectedTab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Live Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Routes',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildMapTab() {
    return Consumer<BusService>(
      builder: (_, service, __) {
        final buses = service.buses;
        final markers = _buildMarkers(buses);

        return Stack(
          children: [
            GoogleMap(
              initialCameraPosition: _initialCamera,
              markers: markers,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              mapToolbarEnabled: false,
              zoomControlsEnabled: false,
              onMapCreated: (c) {
                _mapController = c;
                _centerOnBuses(buses);
              },
            ),

            // Top bar
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 14),
                          const Icon(Icons.directions_bus_rounded,
                              color: AppTheme.primary, size: 20),
                          const SizedBox(width: 8),
                          const Text(
                            'BusTrackr',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            margin: const EdgeInsets.only(right: 12),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.success,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${buses.length} live',
                                  style: const TextStyle(
                                    color: AppTheme.success,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bus list bottom sheet
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 16,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                      child: Row(
                        children: [
                          const Text(
                            'Active Buses',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${buses.length} buses',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 160,
                      child: service.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ListView.separated(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.fromLTRB(20, 8, 20, 20),
                              itemCount: buses.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (_, i) => BusCard(
                                bus: buses[i],
                                onTap: () {
                                  _mapController?.animateCamera(
                                    CameraUpdate.newLatLngZoom(
                                      LatLng(buses[i].latitude,
                                          buses[i].longitude),
                                      15,
                                    ),
                                  );
                                  _showBusDetail(buses[i]);
                                },
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),

            // FAB
            Positioned(
              bottom: 210,
              right: 16,
              child: FloatingActionButton.small(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.primary,
                elevation: 4,
                onPressed: () => _centerOnBuses(buses),
                child: const Icon(Icons.my_location_rounded),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfileTab() {
    return Consumer<AuthService>(
      builder: (_, auth, __) {
        final user = auth.userModel;
        return ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 24,
            left: 20,
            right: 20,
            bottom: 24,
          ),
          children: [
            const Text(
              'Profile',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.primary.withOpacity(0.15)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppTheme.primary,
                    child: Text(
                      (user?.displayName.isNotEmpty == true
                              ? user!.displayName[0]
                              : auth.user?.email?[0] ?? 'U')
                          .toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? 'Student',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          auth.user?.email ?? '',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            user?.role.name.toUpperCase() ?? 'STUDENT',
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildProfileSection('My Route', [
              _buildTile(
                icon: Icons.route_rounded,
                title: 'Assigned Route',
                subtitle: user?.routeId ?? 'Not assigned',
              ),
              _buildTile(
                icon: Icons.notifications_outlined,
                title: 'Arrival Notifications',
                subtitle: 'Notify 5 min before arrival',
                trailing: Switch.adaptive(
                    value: true, onChanged: (_) {}),
              ),
            ]),
            const SizedBox(height: 16),
            _buildProfileSection('App', [
              _buildTile(
                icon: Icons.help_outline_rounded,
                title: 'Help & Support',
                subtitle: 'FAQs and contact us',
              ),
              _buildTile(
                icon: Icons.info_outline_rounded,
                title: 'About BusTrackr',
                subtitle: 'Version 1.0.0',
              ),
            ]),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign out'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.error,
                side: BorderSide(color: AppTheme.error.withOpacity(0.3)),
                minimumSize: const Size(double.infinity, 48),
              ),
              onPressed: () async {
                await auth.signOut();
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfileSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Card(child: Column(children: children)),
      ],
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primary, size: 22),
      title: Text(title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      trailing: trailing ??
          Icon(Icons.chevron_right_rounded,
              color: Colors.grey.shade400, size: 20),
    );
  }
}
