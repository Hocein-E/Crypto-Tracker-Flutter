import 'package:crytoapp/models/Cryptocurrency.dart';
import 'package:crytoapp/providers/market_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:developer';
import 'package:crytoapp/models/GraphPoint.dart';
import 'package:crytoapp/providers/graph_provider.dart';
import "package:syncfusion_flutter_charts/charts.dart";

class DetailsPage extends StatefulWidget {
  final String id;

  const DetailsPage({Key? key, required this.id}) : super(key: key);

  @override
  _DetailsPageState createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  Widget titleAndDetail(
      String title, String detail, CrossAxisAlignment crossAxisAlignment) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        Text(
          detail,
          style: const TextStyle(fontSize: 17),
        ),
      ],
    );
  }

  late GraphProvider graphProvider;

  int days = 1;
  List<bool> isSelected = [true, false, false, false];

  void toggleDate(int index) async {
    log("Loading....");

    for (int i = 0; i < isSelected.length; i++) {
      isSelected[i] = (i == index);
    }
    
    switch (index) {
      case 0:
        days = 1;
        break;
      case 1:
        days = 7;
        break;
      case 2:
        days = 28;
        break;
      case 3:
        days = 90;
        break;
      default:
        break;
    }

    double? usdPrice;
    try {
      final marketProvider = Provider.of<MarketProvider>(context, listen: false);
      usdPrice = marketProvider.fetchCryptoById(widget.id).currentPrice;
    } catch (_) {}
    await graphProvider.initializeGraph(widget.id, days, currentPrice: usdPrice);

    if (mounted) {
      setState(() {});
    }

    log("Graph Loaded!");
  }

  void initializeInitialGraph() async {
    log("Loading Graph...");

    double? usdPrice;
    try {
      final marketProvider = Provider.of<MarketProvider>(context, listen: false);
      usdPrice = marketProvider.fetchCryptoById(widget.id).currentPrice;
    } catch (_) {}
    await graphProvider.initializeGraph(widget.id, days, currentPrice: usdPrice);
    if (mounted) {
      setState(() {});
    }

    log("Graph Loaded!");
  }

  @override
  void initState() {
    super.initState();

    graphProvider = Provider.of<GraphProvider>(context, listen: false);
    initializeInitialGraph();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
          ),
          child: Consumer<MarketProvider>(
            builder: (context, marketProvider, child) {
              CryptoCurrency currentCrypto;
              try {
                currentCrypto = marketProvider.fetchCryptoById(widget.id);
              } catch (e) {
                return const Center(child: Text("Crypto not found"));
              }

              return ListView(
                children: [
                  const SizedBox(
                    height: 20,
                  ),
                  Center(
                    child: ToggleButtons(
                      borderRadius: BorderRadius.circular(10),
                      onPressed: (index) {
                        toggleDate(index);
                      },
                      children: const [
                        Text("1D"),
                        Text("7D"),
                        Text("28D"),
                        Text("90D"),
                      ],
                      isSelected: isSelected,
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    height: 300,
                    child: SfCartesianChart(
                      primaryXAxis: DateTimeAxis(),
                      series: <AreaSeries>[
                        AreaSeries<GraphPoint, dynamic>(
                            color: const Color(0xff1ab7c3).withOpacity(0.5),
                            borderColor: const Color(0xff1ab7c3),
                            borderWidth: 2,
                            dataSource: graphProvider.graphPoints,
                            xValueMapper: (GraphPoint graphPoint, index) =>
                                graphPoint.date,
                            yValueMapper: (GraphPoint graphpoint, index) =>
                                marketProvider.convertPrice(graphpoint.price ?? 0.0)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0)),
                        contentPadding: const EdgeInsets.all(10),
                        tileColor: const Color.fromARGB(19, 92, 92, 92),
                        leading: ClipOval(
                          child: Image.network(
                            currentCrypto.image ?? "",
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.monetization_on),
                          ),
                        ),
                        title: Text(
                          "${currentCrypto.name ?? ""} (${currentCrypto.symbol?.toUpperCase() ?? ""})",
                          style: const TextStyle(
                            fontSize: 30,
                          ),
                        ),
                        subtitle: Text(
                          "${marketProvider.currencySymbol} ${(currentCrypto.currentPrice != null ? marketProvider.convertPrice(currentCrypto.currentPrice!).toStringAsFixed(4) : "0.0000")}",
                          style: const TextStyle(
                              color: Color(0xff0395eb),
                              fontSize: 30,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Price Change (24h)",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          Builder(
                            builder: (context) {
                              double priceChangePercentage =
                                  currentCrypto.priceChangePercentage24 ?? 0.0;

                              if (priceChangePercentage < 0) {
                                // negative
                                return Text(
                                  "${priceChangePercentage.toStringAsFixed(2)}%",
                                  style: const TextStyle(
                                      color: Colors.red, fontSize: 23),
                                );
                              } else {
                                // positive
                                return Text(
                                  "+${priceChangePercentage.toStringAsFixed(2)}%",
                                  style: const TextStyle(
                                      color: Colors.green, fontSize: 23),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 30,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          titleAndDetail(
                              "Market Cap",
                              "${marketProvider.currencySymbol} ${(currentCrypto.marketCap != null ? marketProvider.convertPrice(currentCrypto.marketCap!).toStringAsFixed(2) : "0.00")}",
                              CrossAxisAlignment.start),
                          titleAndDetail(
                              "Market Cap Rank",
                              "#${currentCrypto.marketCapRank ?? "N/A"}",
                              CrossAxisAlignment.end),
                        ],
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          titleAndDetail(
                              "Circulating Supply",
                              currentCrypto.circulatingSupply?.toInt().toString() ?? "0",
                              CrossAxisAlignment.start),
                        ],
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
