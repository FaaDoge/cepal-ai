import 'foliar_dictamen_report.dart';

abstract class LocalDictamenRepository {
  FoliarDictamenReport getDictamenById(String dictamenId);
  List<FoliarDictamenReport> getAllSavedDictamenes();
  FoliarDictamenReport saveDictamenLocally(
    FoliarDictamenReport report,
    String hoy,
  );
  FoliarDictamenReport updateChecklistStep(
    String dictamenId,
    String stepId,
    String hoy,
  );
}
