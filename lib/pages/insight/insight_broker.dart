import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:my_wealth/utils/icon/my_ionicons.dart';
import 'package:provider/provider.dart';
import 'package:my_wealth/_index.g.dart';

class InsightBrokerPage extends StatefulWidget {
  const InsightBrokerPage({super.key});

  @override
  State<InsightBrokerPage> createState() => _InsightBrokerPageState();
}

class _InsightBrokerPageState extends State<InsightBrokerPage> {
  final CompanyAPI _companyAPI = CompanyAPI();
  final BrokerSummaryAPI _brokerSummaryAPI = BrokerSummaryAPI();
  final InsightAPI _insightAPI = InsightAPI();
  final InfoSahamsAPI _infoSahamsAPI = InfoSahamsAPI();

  final ScrollController _scrollController = ScrollController();

  late BrokerSummaryTopModel? _brokerTopList;
  late List<BrokerSummaryBuyElement> _brokerTopListBuy;
  late List<BrokerSummaryBuyElement> _brokerTopListSell;
  late BrokerSummaryFlowModel? _brokerSummaryFlow;
  late BrokerTopTransactionModel _brokerTopTransaction;
  late BuySell _brokerTopTransactionBuySell;
  late MarketTodayModel _marketToday;
  late List<MarketCapModel> _marketCap;
  late List<Price52WeeksLowModel> _price52WeeksLowList;

  String _brokerSummarySelected = 'a';
  String _brokerTopTransactionSelected = 'a';

  @override
  void initState() {
    super.initState();

    _brokerTopList = BrokerSharedPreferences.getBrokerTopList();
    _brokerSummaryFlow = BrokerSharedPreferences.getBrokerSummaryFlow();
    _brokerTopTransaction = InsightSharedPreferences.getBrokerTopTxn();
    _marketToday = InsightSharedPreferences.getBrokerMarketToday();
    _marketCap = InsightSharedPreferences.getMarketCap();
    _price52WeeksLowList = InsightSharedPreferences.getPrice52WeeksLow();

    _brokerSummarySelected = 'a';    
    _brokerTopListBuy = _brokerTopList!.brokerSummaryAll.brokerSummaryBuy;
    _brokerTopListSell = _brokerTopList!.brokerSummaryAll.brokerSummarySell;

    _brokerTopTransactionSelected = 'a';
    _brokerTopTransactionBuySell = _brokerTopTransaction.all;
  }

  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Consumer2<BrokerProvider, InsightProvider>(
      builder: ((context, brokerProvider, insightProvider, child) {
        _brokerTopList = brokerProvider.brokerTopList;
        _brokerSummaryFlow = brokerProvider.brokerSummaryFlow;
        _brokerTopTransaction = insightProvider.brokerTopTransactionList!;
        _marketToday = insightProvider.brokerMarketToday!;
        _marketCap = (insightProvider.marketCap ?? []);
        _price52WeeksLowList = (insightProvider.price52WeeksLowList ?? []);

        return RefreshIndicator(
          onRefresh: (() async {
            await _getInsightInformation().onError((error, stackTrace) {
              // got error show the snack bar
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(createSnackBar(message: error.toString()));
              }
            },).then((_) {
              // if all good rebuild the state
              setState(() {
                // rebuild to refresh the widget
              });
            },);
          }),
          color: accentColor,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: Container(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  const Center(
                    child: Text(
                      "Market Today",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10,),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: <Widget>[
                      _marketTodayBox(
                        color: Colors.green[900]!,
                        type: "Buy",
                        totalLot: _marketToday.buy.brokerSummaryTotalLot,
                        totalValue: _marketToday.buy.brokerSummaryTotalValue,
                      ),
                      const SizedBox(width: 10,),
                      _marketTodayBox(
                        color: secondaryDark,
                        type: "Sell",
                        totalLot: _marketToday.sell.brokerSummaryTotalLot,
                        totalValue: _marketToday.sell.brokerSummaryTotalValue,
                      ),
                    ],
                  ),
                  _transactionFlow(),
                  _price52WeeksLow(),
                  const SizedBox(height: 20,),
                  const Center(
                    child: Text(
                      "Broker Query",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10,),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: <Widget>[
                          TransparentButton(
                            icon: MyIonicons(MyIoniconsData.funnel).data,
                            iconSize: 12,
                            color: primaryDark,
                            borderColor: primaryLight,
                            text: "Broker\nAccumulation",
                            vertical: true,
                            onTap: (() {
                              Navigator.pushNamed(context, '/insight/broker/specificbroker');
                            })
                          ),
                          const SizedBox(width: 10,),
                          TransparentButton(
                            icon: MyIonicons(MyIoniconsData.funnel).data,
                            iconSize: 12,
                            color: primaryDark,
                            borderColor: primaryLight,
                            text: "Broker and\nCode",
                            vertical: true,
                            onTap: (() {
                              Navigator.pushNamed(context, '/insight/broker/specificquery');
                            })
                          ),
                          const SizedBox(width: 10,),
                          TransparentButton(
                            icon: MyIonicons(MyIoniconsData.funnel).data,
                            iconSize: 12,
                            color: primaryDark,
                            borderColor: primaryLight,
                            text: "Code\nOnly",
                            vertical: true,
                            onTap: (() {
                              Navigator.pushNamed(context, '/insight/broker/specificcode');
                            })
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20,),
                  const Center(
                    child: Text(
                      "Broker Top Traded Stock",
                      style: TextStyle(
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                  const SizedBox(height: 5,),
                  Center(
                    child: Text(
                      Globals.dfDDMMMyyyy.formatLocal(_brokerTopList!.brokerSummaryDate),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: secondaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8,),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoSegmentedControl(
                      children: const {
                        "a": Text("All"),
                        "d": Text("Domestic"),
                        "f": Text("Foreign"),
                      },
                      onValueChanged: ((value) {
                        String selectedValue = value.toString();
                            
                        setState(() {
                          if(selectedValue == "a") {
                            _brokerTopListBuy = _brokerTopList!.brokerSummaryAll.brokerSummaryBuy;
                            _brokerTopListSell = _brokerTopList!.brokerSummaryAll.brokerSummarySell;
                            _brokerSummarySelected = "a";
                          }
                          else if(selectedValue == "d") {
                            _brokerTopListBuy = _brokerTopList!.brokerSummaryDomestic.brokerSummaryBuy;
                            _brokerTopListSell = _brokerTopList!.brokerSummaryDomestic.brokerSummarySell;
                            _brokerSummarySelected = "d";
                          }
                          else if(selectedValue == "f") {
                            _brokerTopListBuy = _brokerTopList!.brokerSummaryForeign.brokerSummaryBuy;
                            _brokerTopListSell = _brokerTopList!.brokerSummaryForeign.brokerSummarySell;
                            _brokerSummarySelected = "f";
                          }
                        });
                      }),
                      groupValue: _brokerSummarySelected,
                      selectedColor: secondaryColor,
                      borderColor: secondaryDark,
                      pressedColor: primaryDark,
                    ),
                  ),
                  const SizedBox(height: 10,),
                  _generateRow(
                    num: '#',
                    code: 'Code',
                    lastPrice: 'Last',
                    average: 'B.Avg',
                    lot: 'B.Lot',
                    count: 'Cnt',
                    backgroundColor: Colors.green[900],
                    textBold: true,
                    enableTap: false,
                  ),
                  _generateBrokerTopListTable(_brokerTopListBuy),
                  _generateRow(
                    num: '#',
                    code: 'Code',
                    lastPrice: 'Last',
                    average: 'S.Avg',
                    lot: 'S.Lot',
                    count: 'Cnt',
                    backgroundColor: secondaryDark,
                    textBold: true,
                    enableTap: false,
                  ),
                  _generateBrokerTopListTable(_brokerTopListSell),
                  const SizedBox(height: 20,),
                  const Center(
                    child: Text(
                      "Broker Top Transaction",
                      style: TextStyle(
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                  const SizedBox(height: 5,),
                  Center(
                    child: Text(
                      Globals.dfDDMMMyyyy.formatLocal(_brokerTopTransaction.brokerSummaryDate),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: secondaryLight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8,),
                  SizedBox(
                    width: double.infinity,
                    child: CupertinoSegmentedControl(
                      children: const {
                        "a": Text("All"),
                        "d": Text("Domestic"),
                        "f": Text("Foreign"),
                      },
                      onValueChanged: ((value) {
                        String selectedValue = value.toString();
                            
                        setState(() {
                          if(selectedValue == "a") {
                            _brokerTopTransactionBuySell = _brokerTopTransaction.all;
                            _brokerTopTransactionSelected = "a";
                          }
                          else if(selectedValue == "d") {
                            _brokerTopTransactionBuySell = _brokerTopTransaction.domestic;
                            _brokerTopTransactionSelected = "d";
                          }
                          else if(selectedValue == "f") {
                            _brokerTopTransactionBuySell = _brokerTopTransaction.foreign;
                            _brokerTopTransactionSelected = "f";
                          }
                        });
                      }),
                      groupValue: _brokerTopTransactionSelected,
                      selectedColor: secondaryColor,
                      borderColor: secondaryDark,
                      pressedColor: primaryDark,
                    ),
                  ),
                  const SizedBox(height: 10,),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: <Widget>[
                            _brokerTopItem(byText: 'BY', txnText: 'Txn', lotText: 'Lot', bgColor: Colors.green[900], align: Alignment.center, fontWeight: FontWeight.bold),
                            ..._generateBroketTopTransactionTable(data: _brokerTopTransactionBuySell.buy),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: <Widget>[
                            _brokerTopItem(byText: 'SY', txnText: 'Txn', lotText: 'Lot', bgColor: secondaryDark, align: Alignment.center, fontWeight: FontWeight.bold),
                            ..._generateBroketTopTransactionTable(data: _brokerTopTransactionBuySell.sell),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20,),
                  const Center(
                    child: Text(
                      "Market Cap",
                      style: TextStyle(
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                  const SizedBox(height: 8,),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: <Widget>[
                      _marketCapHeader(),
                      ...List<Widget>.generate(_marketCap.length, (index) {
                        return _marketCapRow(
                          no: (index + 1),
                          code: _marketCap[index].code,
                          price: _marketCap[index].lastPrice,
                          marketCap: _marketCap[index].capitalization.toInt(),
                          shareOut: _marketCap[index].shareOut
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _marketCapHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 40,
          padding: const EdgeInsets.all(5),
          color: Colors.green[900],
          child: const Text(
            "No",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          )
        ),
        Container(
          width: 70,
          padding: const EdgeInsets.all(5),
          color: Colors.green[900],
          child: const Text(
            "Code",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          )
        ),
        Container(
          width: 70,
          padding: const EdgeInsets.all(5),
          color: Colors.green[900],
          child: const Text(
            "Price",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
          )
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(5),
            color: Colors.green[900],
            child: const Text(
              "Market Cap",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            )
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(5),
            color: Colors.green[900],
            child: const Text(
              "Share Out",
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            )
          ),
        ),
      ],
    );
  }

  Widget _marketCapRow({required int no, required String code, required int price, required int marketCap, required int shareOut}) {
    return InkWell(
      onTap: (() async {
        // show loading screen
        LoadingScreen.instance().show(context: context);

        // get the stock information by code
        await _companyAPI.getCompanyByCode(
          companyCode: code,
          type: 'saham',
        ).then((resp) {
          CompanyDetailArgs args = CompanyDetailArgs(
            companyId: resp.companyId,
            companyName: resp.companyName,
            companyCode: code,
            companyFavourite: (resp.companyFavourites ?? false),
            favouritesId: (resp.companyFavouritesId ?? -1),
            type: "saham",
          );
          
          if (mounted) {
            // go to the company page
            Navigator.pushNamed(context, '/company/detail/saham', arguments: args);
          }
        }).onError((error, stackTrace) {
          if (mounted) {
            // show the error message
            ScaffoldMessenger.of(context).showSnackBar(createSnackBar(message: 'Error when try to get the company detail from server'));
          }
        }).whenComplete(() {
          // remove the loading screen
          LoadingScreen.instance().hide();
        },);
      }),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            padding: const EdgeInsets.all(5),
            color: primaryDark,
            child: Text(
              "$no",
              textAlign: TextAlign.center,
            )
          ),
          Container(
            width: 70,
            padding: const EdgeInsets.all(5),
            color: primaryDark,
            child: Text(
              code,
              textAlign: TextAlign.center,
            )
          ),
          Container(
            width: 70,
            padding: const EdgeInsets.all(5),
            color: primaryDark,
            child: Text(
              formatIntWithNull(
                price,
                showDecimal: false
              ),
              textAlign: TextAlign.center,
            )
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(5),
              color: primaryDark,
              child: Text(
                formatIntWithNull(marketCap,),
                textAlign: TextAlign.center,
              )
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(5),
              color: primaryDark,
              child: Text(
                formatIntWithNull(shareOut,),
                textAlign: TextAlign.center,
              )
            ),
          ),
        ],
      ),
    );
  }

  Widget _brokerTopItem({required Color? bgColor, required String byText, required String txnText, required String lotText, AlignmentGeometry? align, FontWeight? fontWeight}) {
    AlignmentGeometry currentAlign = (align ?? Alignment.centerLeft);
    FontWeight currentFontWeight = (fontWeight ?? FontWeight.normal);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        Container(
          color: bgColor,
          width: 40,
          padding: const EdgeInsets.all(2),
          child: Align(
            alignment: currentAlign,
            child: Text(
              byText,
              style: TextStyle(
                fontWeight: currentFontWeight,
              ),
            )
          ),
        ),
        Expanded(
          child: Container(
            color: bgColor,
            padding: const EdgeInsets.all(2),
            child: Align(
              alignment: currentAlign,
              child: Text(
                txnText,
                style: TextStyle(
                  fontWeight: currentFontWeight,
                ),
              )
            ),
          ),
        ),
        Expanded(
          child: Container(
            color: bgColor,
            padding: const EdgeInsets.all(2),
            child: Align(
              alignment: currentAlign,
              child: Text(
                lotText,
                style: TextStyle(
                  fontWeight: currentFontWeight,
                ),
              )
            ),
          ),
        ),
      ],
    );
  }

  Widget _generateRow({required String num, required String code, required String lastPrice, required String average, required String lot, required String count, Color? textColor, bool? textBold, Color? backgroundColor, bool? enableTap}) {
    Color textColorUse = (textColor ?? Colors.white);
    bool textBoldUse = (textBold ?? false);
    Color backgroundColorUse = (backgroundColor ?? Colors.transparent);
    bool isTapEnabled = (enableTap ?? true);

    return InkWell(
      onTap: (() async {
        if (!isTapEnabled) {
          return;
        }

        // show loading screen
        LoadingScreen.instance().show(context: context);

        // get the stock information using code
        await _companyAPI.getCompanyByCode(
          companyCode: code,
          type: 'saham',
        ).then((resp) {
          CompanyDetailArgs args = CompanyDetailArgs(
            companyId: resp.companyId,
            companyName: resp.companyName,
            companyCode: code,
            companyFavourite: (resp.companyFavourites ?? false),
            favouritesId: (resp.companyFavouritesId ?? -1),
            type: "saham",
          );
          
          if (mounted) {
            // go to the company page
            Navigator.pushNamed(context, '/company/detail/saham', arguments: args);
          }
        }).onError((error, stackTrace) {
          if (mounted) {
            // show the error message
            ScaffoldMessenger.of(context).showSnackBar(createSnackBar(message: 'Error when try to get the company detail from server'));
          }
        }).whenComplete(() {
          // remove loading screen
          LoadingScreen.instance().hide();
        },);
      }),
      child: SizedBox(
        width: double.infinity,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 35,
              color: backgroundColorUse,
              padding: const EdgeInsets.all(2),
              child: Center(
                child: Text(
                  num,
                  style: TextStyle(
                    fontWeight: (textBoldUse ? FontWeight.bold : FontWeight.normal),
                    color: textColorUse
                  ),
                )
              ),
            ),
            Container(
              color: backgroundColorUse,
              padding: const EdgeInsets.all(2),
              width: 55,
              child: Text(
                code,
                style: TextStyle(
                  fontWeight: (textBoldUse ? FontWeight.bold : FontWeight.normal),
                  color: textColorUse
                ),
              ),
            ),
            Expanded(
              child: Container(
                color: backgroundColorUse,
                padding: const EdgeInsets.all(2),
                child: Text(
                  lastPrice,
                  style: TextStyle(
                    fontWeight: (textBoldUse ? FontWeight.bold : FontWeight.normal),
                    color: textColorUse
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                color: backgroundColorUse,
                padding: const EdgeInsets.all(2),
                child: Text(
                  average,
                  style: TextStyle(
                    fontWeight: (textBoldUse ? FontWeight.bold : FontWeight.normal),
                    color: textColorUse
                  ),
                ),
              ),
            ),
            Expanded(
              child: Container(
                color: backgroundColorUse,
                padding: const EdgeInsets.all(2),
                child: Text(
                  lot,
                  style: TextStyle(
                    fontWeight: (textBoldUse ? FontWeight.bold : FontWeight.normal),
                    color: textColorUse
                  ),
                ),
              ),
            ),
            Container(
              width: 35,
              color: backgroundColorUse,
              padding: const EdgeInsets.all(2),
              child: Center(
                child: Text(
                  count,
                  style: TextStyle(
                    fontWeight: (textBoldUse ? FontWeight.bold : FontWeight.normal),
                    color: textColorUse
                  ),
                )
              ),
            ),
          ], 
        ),
      ),
    );
  }

  Widget _generateBrokerTopListTable(List<BrokerSummaryBuyElement> data) {
    // check the data length, if it's zero then return it as "data not yet available"
    // instead generate an empty data
    if (data.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(2),
        color: primaryDark,
        child: const Center(
          child: Text(
            "Data Not Yet Available"
          ),
        ),
      );
    }
    else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          ...List<Widget>.generate(data.length, (index) {
            return _generateRow(
              num: (index+1).toString(),
              code: data[index].brokerSummaryCode,
              lastPrice: formatIntWithNull(
                data[index].brokerSummaryLastPrice,
                showDecimal: false
              ),
              average: formatIntWithNull(
                data[index].brokerSummaryAverage,
                showDecimal: false
              ),
              lot: formatIntWithNull(
                data[index].brokerSummaryLot,
                checkThousand: true,
              ),
              count: data[index].brokerSummaryCount,
              backgroundColor: primaryDark
            );
          }),
        ],
      );
    }
  }

  List<Widget> _generateBroketTopTransactionTable({required List<BuySellItem> data}) {
    // check if data is empty, if empty then we can just print "Data N/A"
    if (data.isEmpty) {
      return [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Expanded (
              child: Container(
                color: primaryDark,
                padding: const EdgeInsets.all(2),
                child: const Center(
                  child: Text(
                    "Data N/A",
                  )
                ),
              ),
            ),
          ],
        ),
      ];
    }
    else {
      return List<Widget>.generate(data.length, (index) {
        BrokerDetailArgs args = BrokerDetailArgs(brokerFirmID: data[index].brokerSummaryId);

        return InkWell(
          onTap: (() {
            Navigator.pushNamed(context, '/broker/detail', arguments: args);
          }),
          child: _brokerTopItem(
            bgColor: primaryDark,
            byText: data[index].brokerSummaryId,
            txnText: data[index].brokerTotalTxn,
            lotText: formatCurrency(
              data[index].brokerTotalLot,
              checkThousand: true,
              showDecimal: false,
            ),
            align: Alignment.center,
          ),
        );
      });
    }
  }

  Future<void> _getInsightInformation() async {
    // show loading screen
    LoadingScreen.instance().show(context: context);

    // get all the insight and broker summary information
    await Future.wait([
      _brokerSummaryAPI.getBrokerSummaryTop().then((resp) async {
        Log.success(message: "🔃 Refresh Broker Summary Top");
        await BrokerSharedPreferences.setBrokerTopList(topList: resp);
        if (mounted) {
          Provider.of<BrokerProvider>(
            context,
            listen: false
          ).setBrokerTopList(brokerTopListData: resp);
        }
      }),
      
      _insightAPI.getBrokerTopTransaction().then((resp) async {
        Log.success(message: "🔃 Refresh Broker Top Transaction List");
        await InsightSharedPreferences.setBrokerTopTxn(brokerTopList: resp);
        if (mounted) {
          Provider.of<InsightProvider>(
            context,
            listen: false
          ).setBrokerTopTransactionList(data: resp);
        }
      }),

      _insightAPI.getMarketToday().then((resp) async {
        Log.success(message: "🔃 Refresh Broker Market Today");
        await InsightSharedPreferences.setBrokerMarketToday(marketToday: resp);
        if (mounted) {
          Provider.of<InsightProvider>(
            context,
            listen: false
          ).setBrokerMarketToday(data: resp);
        }
      }),

       _insightAPI.getMarketCap().then((resp) async {
        Log.success(message: "🔃 Refresh Broker Market Cap");
        await InsightSharedPreferences.setMarketCap(marketCapList: resp);
        if (mounted) {
          Provider.of<InsightProvider>(
            context,
            listen: false
          ).setMarketCap(data: resp);
        }
      }),

      _brokerSummaryAPI.getBrokerSummaryFlow(force: true).then((resp) async {
        Log.success(message: "🔃 Refresh Broker Summary Flow");
        await BrokerSharedPreferences.setBrokerSummaryFlow(data: resp);
        if (mounted) {
          Provider.of<BrokerProvider>(
            context,
            listen: false
          ).setBrokerSummaryFlow(data: resp);
        }
      }),

      _infoSahamsAPI.get52WeeksLowPrice().then((resp) async {
        Log.success(message: "🔃 Refresh Broker Summary Flow");
        await InsightSharedPreferences.setPrice52WeeksLow(data: resp);
        if (mounted) {
          Provider.of<InsightProvider>(
            context,
            listen: false
          ).setPrice52WeeksLow(data: resp);
        }
      }),
    ]).onError((error, stackTrace) {
      Log.error(
        message: 'Error getting broker insight information',
        error: error,
        stackTrace: stackTrace,
      );

      throw Exception('Error when get broker insight information');
    }).whenComplete(() {
      // remove the loading screen
      LoadingScreen.instance().hide();
    });
  }

  Widget _marketTodayBox({
    required Color color,
    required String type,
    required int totalLot,
    required int totalValue,
  }) {
    return Expanded(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 10,
              color: color,
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                color: primaryDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      type,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2,),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            "Lot",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            formatIntWithNull(
                              totalLot,
                            ),
                          )
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            "Value",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            formatIntWithNull(
                              totalValue,
                            ),
                          )
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _brokerFlowBox({
    required IconData icon,
    required String type,
    required int buy,
    required int sell,
    required int net,
  }) {
    Color color = primaryDark;
    if (net > 0) {
      color = Colors.green[900]!;
    }
    else if (net < 0) {
      color = secondaryDark;
    }

    return Expanded(
      child: InkWell(
        onTap: (() {
          Navigator.pushNamed(context, '/insight/broker/flow');
        }),
        child: Container(
          padding: const EdgeInsets.all(10),
          color: color,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    icon,
                    size: 14,
                  ),
                  const SizedBox(width: 5,),
                  Text(
                    type,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5,),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      "Buy",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      formatIntWithNull(
                        buy,
                      ),
                    )
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      "Sell",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      formatIntWithNull(
                        sell,
                      ),
                    )
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  const Expanded(
                    child: Text(
                      "Net",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      formatIntWithNull(
                        net,
                      ),
                    )
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _rowPrice52WeeksLow({
    required String code,
    required String price,
    required String date,
    TextStyle? style,
    Color bgColor = primaryDark,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(5),
          width: 120,
          decoration: BoxDecoration(
            color: bgColor,
          ),
          child: Text(
            code,
            style: style,
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(5),
            width: 120,
            decoration: BoxDecoration(
              color: bgColor,
            ),
            child: Text(
              price,
              style: style,
            ),
          )
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(5),
            width: 120,
            decoration: BoxDecoration(
              color: bgColor,
            ),
            child: Text(
              date,
              style: style,
            ),
          )
        ),
      ],
    );
  }

  Widget _price52WeeksLow() {
    // check if we got price 52 weeks today or not
    if (_price52WeeksLowList.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 20,),
        const Center(
          child: Text(
            "52 Weeks Low",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 10,),
        _rowPrice52WeeksLow(
          code: "CODE",
          price: "PRICE",
          date: "DATE",
          bgColor: extendedDark,
          style: TextStyle(
            fontWeight: FontWeight.bold,
          )
        ),
        ...List<Widget>.generate(_price52WeeksLowList.length, (index) {
          return InkWell(
            onTap: (() async {
              // get the stock information by code
              await _companyAPI.getCompanyByCode(
                companyCode: _price52WeeksLowList[index].code,
                type: 'saham',
              ).then((resp) {
                CompanyDetailArgs args = CompanyDetailArgs(
                  companyId: resp.companyId,
                  companyName: resp.companyName,
                  companyCode: _price52WeeksLowList[index].code,
                  companyFavourite: (resp.companyFavourites ?? false),
                  favouritesId: (resp.companyFavouritesId ?? -1),
                  type: "saham",
                );
                
                if (mounted) {
                  // go to the company page
                  Navigator.pushNamed(context, '/company/detail/saham', arguments: args);
                }
              }).onError((error, stackTrace) {
                if (mounted) {
                  // show the error message
                  ScaffoldMessenger.of(context).showSnackBar(createSnackBar(message: 'Error when try to get the company detail from server'));
                }
              }).whenComplete(() {
                // remove the loading screen
                LoadingScreen.instance().hide();
              },);
            }),
            child: _rowPrice52WeeksLow(
              code: _price52WeeksLowList[index].code,
              price: formatIntWithNull(_price52WeeksLowList[index].minPrice),
              date: Globals.dfDDMMMyyyy.format(_price52WeeksLowList[index].date),
            ),
          );
        }),
      ],
    );
  }

  Widget _transactionFlow() {
    if (_brokerSummaryFlow == null) {
      return const SizedBox.shrink();
    }

    if (_brokerSummaryFlow!.domestic.isEmpty || _brokerSummaryFlow!.foreign.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 20,),
        const Center(
          child: Text(
            "Transaction Flow",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Center(
          child: Text(
            Globals.dfDDMMMyyyy.format(_brokerSummaryFlow!.domestic[_brokerSummaryFlow!.domestic.length - 1].date),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: secondaryLight,
            ),
          ),
        ),
        const SizedBox(height: 10,),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: <Widget>[
            _brokerFlowBox(
              icon: LucideIcons.flag,
              type: "Domestic",
              buy: _brokerSummaryFlow!.domestic[_brokerSummaryFlow!.domestic.length - 1].buyValue,
              sell: _brokerSummaryFlow!.domestic[_brokerSummaryFlow!.domestic.length - 1].sellValue,
              net: _brokerSummaryFlow!.domestic[_brokerSummaryFlow!.domestic.length - 1].netValue,
            ),
            const SizedBox(width: 10,),
            _brokerFlowBox(
              icon: LucideIcons.globe,
              type: "Foreign",
              buy: _brokerSummaryFlow!.foreign[_brokerSummaryFlow!.foreign.length - 1].buyValue,
              sell: _brokerSummaryFlow!.foreign[_brokerSummaryFlow!.foreign.length - 1].sellValue,
              net: _brokerSummaryFlow!.foreign[_brokerSummaryFlow!.foreign.length - 1].netValue,
            ),
          ],
        ),
      ],
    );
  }
}