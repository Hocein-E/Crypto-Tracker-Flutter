import 'package:crytoapp/models/Cryptocurrency.dart';
import 'package:crytoapp/pages/DetailPage.dart';
import 'package:crytoapp/pages/Favorites.dart';
import 'package:crytoapp/pages/Market.dart';
import 'package:crytoapp/pages/news.dart';
import 'package:crytoapp/providers/market_provider.dart';
import 'package:crytoapp/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../widgets/Navbar.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late TabController viewController;
  @override
  void initState() {
    super.initState();
    viewController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    ThemeProvider themeProvider =
        Provider.of<ThemeProvider>(context, listen: false);
    return Scaffold(
      
      drawer: Navbar(),
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: SizedBox(
              height: 45,
              child: Image.asset(
                "assets/images/nametrans2.png",
                fit: BoxFit.contain,
              )),
        ),
        actions: [
          Consumer<MarketProvider>(
            builder: (context, marketProvider, child) {
              return Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: DropdownButton<String>(
                  value: marketProvider.selectedCurrency,
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      marketProvider.setCurrency(newValue);
                    }
                  },
                  dropdownColor: Theme.of(context).cardColor,
                  icon: const Icon(Icons.currency_exchange, size: 20),
                  underline: const SizedBox(),
                  items: <String>['INR', 'MAD', 'EUR', 'USD', 'DZD']
                      .map<DropdownMenuItem<String>>((String value) {
                    String displayText = value;
                    if (value == 'INR') displayText = '₹ INR';
                    if (value == 'MAD') displayText = 'DH MAD';
                    if (value == 'EUR') displayText = '€ EUR';
                    if (value == 'USD') displayText = '\$ USD';
                    if (value == 'DZD') displayText = 'د.ج DZD';
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        displayText,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          
          padding: EdgeInsets.only(top: 10, left: 10, right: 10, bottom: 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              
              
              TabBar(
                controller: viewController,
                
                tabs: [
                  Tab(
                    child: Text(
                      "Markets",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  Tab(
                    child: Text(
                      "Favorites",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  Tab(
                    child: Text(
                      "News",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  
                  physics: BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics()),
                  controller: viewController,
                  children: [Markets(), Favorites(), CryptoNewsList()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
