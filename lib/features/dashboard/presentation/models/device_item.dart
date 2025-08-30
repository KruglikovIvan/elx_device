class DeviceItem {
  const DeviceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.enabled,
  });

  final String title;
  final String subtitle;
  final String icon;
  final bool enabled;
}