import 'package:flutter/material.dart';
import '../utils/theme.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _arrivalAlerts = true;
  bool _delayAlerts = true;
  bool _routeChanges = false;
  int _alertMinutes = 5;

  static final _sampleNotifications = [
    (
      title: 'Bus BT-101 is arriving soon',
      body: 'Arriving at MG Road in 4 minutes',
      time: '2 min ago',
      icon: Icons.directions_bus_rounded,
      color: AppTheme.primary,
    ),
    (
      title: 'Bus BT-404 is delayed',
      body: 'Running approximately 8 minutes late',
      time: '15 min ago',
      icon: Icons.warning_amber_rounded,
      color: AppTheme.warning,
    ),
    (
      title: 'Bus BT-202 at your stop',
      body: 'Bus is now at Koramangala stop',
      time: '32 min ago',
      icon: Icons.location_on_rounded,
      color: AppTheme.success,
    ),
    (
      title: 'Route B – Schedule update',
      body: 'Friday service will end 30 minutes early',
      time: '2 hr ago',
      icon: Icons.info_outline_rounded,
      color: Colors.grey,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          title: Text('Notifications'),
          floating: true,
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Alert settings card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.notifications_active_rounded,
                                color: AppTheme.primary,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Text(
                              'Alert Preferences',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildToggle(
                          label: 'Bus arrival alerts',
                          subtitle: 'Get notified when bus is near',
                          value: _arrivalAlerts,
                          onChanged: (v) =>
                              setState(() => _arrivalAlerts = v),
                        ),
                        const Divider(height: 24),
                        _buildToggle(
                          label: 'Delay notifications',
                          subtitle: 'When bus is running late',
                          value: _delayAlerts,
                          onChanged: (v) => setState(() => _delayAlerts = v),
                        ),
                        const Divider(height: 24),
                        _buildToggle(
                          label: 'Route changes',
                          subtitle: 'Detours and service updates',
                          value: _routeChanges,
                          onChanged: (v) =>
                              setState(() => _routeChanges = v),
                        ),
                        if (_arrivalAlerts) ...[
                          const Divider(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Alert me when bus is',
                                      style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      '$_alertMinutes minutes away',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _alertMinutes.toDouble(),
                            min: 1,
                            max: 15,
                            divisions: 14,
                            label: '$_alertMinutes min',
                            onChanged: (v) =>
                                setState(() => _alertMinutes = v.round()),
                          ),
                        ],
                        const SizedBox(height: 4),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              await NotificationService.sendBusArrivalAlert(
                                busNumber: 'BT-101',
                                stopName: 'Your Stop',
                                etaMinutes: _alertMinutes,
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Test notification sent!'),
                                    backgroundColor: AppTheme.success,
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppTheme.primary.withOpacity(0.1),
                              foregroundColor: AppTheme.primary,
                              elevation: 0,
                            ),
                            child: const Text('Send Test Notification'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Recent Alerts',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                ..._sampleNotifications.map((n) => _NotificationTile(
                      title: n.title,
                      body: n.body,
                      time: n.time,
                      icon: n.icon,
                      color: n.color,
                    )),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildToggle({
    required String label,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              Text(subtitle,
                  style: TextStyle(
                      fontSize: 12, color: Colors.grey.shade500)),
            ],
          ),
        ),
        Switch.adaptive(value: value, onChanged: onChanged),
      ],
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Color color;

  const _NotificationTile({
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style:
                      TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}
