import 'package:material_ui/material_ui.dart';
import 'package:my_wealth/_index.g.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({ super.key });

  @override
  IndexPageState createState() => IndexPageState();
}

class IndexPageState extends State<IndexPage> {
  final ScrollController _scrollController = ScrollController();
  final IndexAPI _indexApi = IndexAPI();

  late String _filterMode;
  late SortBoxType _filterSort;
  final Map<String, String> _filterList = {};

  late List<IndexModel> _indexList;
  late UserLoginInfoModel _userInfo;

  @override
  void initState() {
    super.initState();
    
    _indexList = IndexSharedPreferences.getIndexList();
    _userInfo = UserSharedPreferences.getUserInfo()!;

    // list all the filter that we want to put here
    _filterList["AB"] = "Code";
    _filterList["PR"] = "Price";
    _filterList["CP"] = "Change (%)";
    _filterList["CH"] = "Change (\$)";

    // default filter mode to Code and ASC
    _filterMode = "AB";
    _filterSort = SortBoxType.ascending;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        SortBox(
          initialFilter: _filterMode,
          filterList: _filterList,
          filterSort: _filterSort,
          enabledTextFilter: true,
          textFilterMode: TextFilterMode.alwaysShow,
          onChanged: (filter, sort) {
            _filterMode = filter;
            _filterSort = sort;
            setState(() {            
              _sortedIndexList();
            });
          },
          onTextFilterChanged: (filter) {
            // let's filter the current index list
            setState(() {
              _sortedIndexList(textFilter: filter);
            });
          },
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: (() async {
              await _refreshIndex().then((value) {
                Log.success(message: "🔃 Refresh Index");
              }).onError((error, stackTrace) {
                Log.error(
                  message: 'Error when refresh index',
                  error: error,
                  stackTrace: stackTrace,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(createSnackBar(message: error.toString()));
                }
              });

              // once finished just rebuild the widget
              setState(() {
                // just rebuild
              });
            }),
            color: accentColor,
            child: ListView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              children: List.generate(_indexList.length, (index) {
                String indexName = _indexList[index].indexName;
                if (Globals.indexName.containsKey(_indexList[index].indexName)) {
                  indexName = "(${_indexList[index].indexName}) ${Globals.indexName[_indexList[index].indexName]}";
                }

                return InkWell(
                  onTap: (() {
                    Navigator.pushNamed(context, '/index/detail', arguments: _indexList[index]);
                  }),
                  child: SimpleListItem(
                    name: indexName,
                    date: Globals.dfddMMyyyy.formatLocal(_indexList[index].indexLastUpdate),
                    price: _indexList[index].indexNetAssetValue,
                    percentChange: (_indexList[index].indexDailyReturn * 100),
                    priceChange: (_indexList[index].indexNetAssetValue - _indexList[index].indexPrevPrice),
                    riskFactor: _userInfo.risk,
                  ),
                );
              }),
            ),
          ),
        ),
      ],
    );
  }

  void _refreshIndexList() {
    setState(() {
      _sortedIndexList();
    });
  }

  Future<void> _refreshIndex() async {
    // show loading screen
    LoadingScreen.instance().show(context: context);

    // get the index data
    await _indexApi.getIndex().then((resp) async {
      // set the shared preferences and provider for index
      await IndexSharedPreferences.setIndexList(indexList: resp);
      _refreshIndexList();
    }).onError((error, stackTrace) {
      throw Exception(error.toString());
    }).whenComplete(() {
      // remove loading screen
      LoadingScreen.instance().hide();
    },);
  }

  void _sortedIndexList({String textFilter = ""}) {
    // if the filter mode is "AB" which is code, then just copy from the _companyList
    if (_filterMode == "AB") {
      // check the sort methode?
      if (_filterSort == SortBoxType.ascending) {
        _indexList = IndexSharedPreferences.getIndexList();
      }
      else {
        _indexList = List<IndexModel>.from(IndexSharedPreferences.getIndexList().reversed);
      }
    }
    else {
      List<IndexModel> tempFilter = List<IndexModel>.from(IndexSharedPreferences.getIndexList());
      switch(_filterMode) {
        case "PR":
          tempFilter.sort(((a, b) => (a.indexNetAssetValue).compareTo((b.indexNetAssetValue))));
          break;
        case "CP":
          tempFilter.sort(((a, b) => (a.indexDailyReturn).compareTo((b.indexDailyReturn))));
          break;
        case "CH":
          tempFilter.sort(((a, b) => (a.indexNetAssetValue - a.indexPrevPrice).compareTo((b.indexNetAssetValue - b.indexPrevPrice))));
          break;
        default:
          tempFilter.sort(((a, b) => (a.indexNetAssetValue).compareTo((b.indexNetAssetValue))));
          break;
      }

      // check the filter type
      if (_filterSort == SortBoxType.ascending) {
        _indexList = List<IndexModel>.from(tempFilter);
      }
      else {
        _indexList = List<IndexModel>.from(tempFilter.reversed);
      }
    }

    // once we got the index list check text filter.
    // if text filter is not empty, then we need to filter the index list again
    if (textFilter.isNotEmpty) {
      _indexList = _indexList.where((index) => "${index.indexName} ${Globals.indexName[index.indexName]}".trim().toLowerCase().contains(textFilter.trim().toLowerCase())).toList();
    }
  }
}