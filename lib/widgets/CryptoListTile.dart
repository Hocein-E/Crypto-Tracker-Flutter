import 'package:crytoapp/models/Cryptocurrency.dart';
import 'package:crytoapp/providers/market_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../pages/DetailPage.dart';

class CryptoListTile extends StatelessWidget {
  final CryptoCurrency currentCrypto;
    

  const CryptoListTile({Key? key, required this.currentCrypto})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
     
    MarketProvider marketProvider =
        Provider.of<MarketProvider>(context, listen: true);
    return Column(
      children: [
        ListTile(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => DetailsPage(
          
                        id: currentCrypto.id!,
                      )),
            );
          },
          tileColor: Color.fromARGB(19, 92, 92, 92),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 00),
          leading: CircleAvatar(
            backgroundColor: Colors.white,
            child: ClipOval(
              child: Image.network(
                currentCrypto.image!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.blueAccent,
                    child: Center(
                      child: Text(
                        currentCrypto.symbol?.toUpperCase().substring(0, 1) ?? "?",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          title: Row(
            children: [
              Flexible(
                  child:
                      Text(currentCrypto.name!, overflow: TextOverflow.ellipsis)),
              SizedBox(
                width: 10,
              ),
              (currentCrypto.isFavorite == false)
                  ? GestureDetector(
                      onTap: () {
                        marketProvider.addFavorite(currentCrypto);
                      },
                      child: Icon(
                        CupertinoIcons.heart,
                        size: 18,
                      ),
                    )
                  : GestureDetector(
                      onTap: () {
                        marketProvider.removeFavorite(currentCrypto);
                      },
                      child: Icon(
                        CupertinoIcons.heart_fill,
                        size: 20,
                        color: Colors.red,
                      ),
                    ),
            ],
          ),
          subtitle: Text(currentCrypto.symbol!.toUpperCase()),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                marketProvider.currencySymbol + " " + marketProvider.convertPrice(currentCrypto.currentPrice!).toStringAsFixed(4),
                style: TextStyle(
                  color: Color(0xff0395eb),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Builder(
                builder: (context) {
                  double priceChangePercentage =
                      currentCrypto.priceChangePercentage24!;

                  if (priceChangePercentage < 0) {
                    // negative
                    return Text(
                      "${priceChangePercentage.toStringAsFixed(2)}%",
                      style: TextStyle(color: Colors.red),
                    );
                  } else {
                    // positive
                    return Text(
                      "+${priceChangePercentage.toStringAsFixed(2)}%",
                      style: TextStyle(color: Colors.green),
                    );
                  }
                },
              ),
            ],
          ),
        ),
       SizedBox(
            height: 5,
          ),],
    );
  }
}
