/// Enumeración inmutable de las 4 pestañas principales de Cepal VidSana (HU-01 / SPEC-001).
enum CepalMainTab {
  scanner(indexOrder: 0, id: 'scanner', label: 'Escáner', iconKey: 'lucide_scan_vector'),
  history(indexOrder: 1, id: 'history', label: 'Historial', iconKey: 'lucide_history_vector'),
  aiAgent(indexOrder: 2, id: 'aiAgent', label: 'Agente IA', iconKey: 'lucide_bot_vector'),
  irrigation(indexOrder: 3, id: 'irrigation', label: 'Riego', iconKey: 'lucide_droplet_vector');

  const CepalMainTab({
    required this.indexOrder,
    required this.id,
    required this.label,
    required this.iconKey,
  });

  final int indexOrder;
  final String id;
  final String label;
  final String iconKey;

  static CepalMainTab fromIndex(int index) {
    for (final tab in CepalMainTab.values) {
      if (tab.indexOrder == index) return tab;
    }
    return CepalMainTab.scanner;
  }
}
