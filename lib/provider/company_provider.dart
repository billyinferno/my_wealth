import 'package:material_ui/material_ui.dart';
import 'package:my_wealth/_index.g.dart';

class CompanyProvider extends ChangeNotifier {
  List<SectorNameModel>? sectorNameList;
  List<CompanySahamListModel>? companySahamList;

  void setSectorList({
    required List<SectorNameModel> sectorListData
  }) {
    sectorNameList = sectorListData;
    notifyListeners();
  }

  void setCompanySahamList({
    required List<CompanySahamListModel> companySahamListData
  }) {
    companySahamList = companySahamListData;
    notifyListeners();
  }
}