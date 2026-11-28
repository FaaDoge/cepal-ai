import 'offline_system_status.dart';

abstract class SystemReferenceRepository {
  OfflineSystemStatus getSystemStatus();
  OfflineSystemStatus clearTemporaryCache(String hoy);
  OfflineSystemStatus updateApiKeyConfig(String maskedPreview, String hoy);
}
