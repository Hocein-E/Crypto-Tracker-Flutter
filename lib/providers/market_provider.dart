import 'dart:async';
import 'dart:developer';

import 'package:crytoapp/db/markets_cache_dao.dart';
import 'package:crytoapp/models/API.dart';
import 'package:crytoapp/models/Cryptocurrency.dart';
import 'package:crytoapp/models/LocalStorage.dart';
import 'package:flutter/cupertino.dart';

class MarketProvider with ChangeNotifier {
  bool isLoading = true;
  List<CryptoCurrency> markets = [];

  final MarketsCacheDao _cacheDao = MarketsCacheDao();

  static const List<Map<String, dynamic>> _mockMarkets = [
    {
      "id": "bitcoin",
      "symbol": "BTC",
      "name": "Bitcoin",
      "priceUsd": "67500.00",
      "marketCapUsd": "1328000000000.00",
      "rank": "1",
      "changePercent24Hr": "1.25",
      "supply": "19700000.00"
    },
    {
      "id": "ethereum",
      "symbol": "ETH",
      "name": "Ethereum",
      "priceUsd": "3500.00",
      "marketCapUsd": "420000000000.00",
      "rank": "2",
      "changePercent24Hr": "-0.75",
      "supply": "120000000.00"
    },
    {
      "id": "tether",
      "symbol": "USDT",
      "name": "Tether",
      "priceUsd": "1.00",
      "marketCapUsd": "112000000000.00",
      "rank": "3",
      "changePercent24Hr": "0.01",
      "supply": "112000000000.00"
    },
    {
      "id": "binance-coin",
      "symbol": "BNB",
      "name": "BNB",
      "priceUsd": "580.00",
      "marketCapUsd": "85000000000.00",
      "rank": "4",
      "changePercent24Hr": "2.40",
      "supply": "146000000.00"
    },
    {
      "id": "solana",
      "symbol": "SOL",
      "name": "Solana",
      "priceUsd": "150.00",
      "marketCapUsd": "69000000000.00",
      "rank": "5",
      "changePercent24Hr": "-1.80",
      "supply": "460000000.00"
    },
    {
      "id": "ripple",
      "symbol": "XRP",
      "name": "Ripple",
      "priceUsd": "0.52",
      "marketCapUsd": "28800000000.00",
      "rank": "6",
      "changePercent24Hr": "0.45",
      "supply": "55000000000.00"
    },
    {
      "id": "dogecoin",
      "symbol": "DOGE",
      "name": "Dogecoin",
      "priceUsd": "0.14",
      "marketCapUsd": "20000000000.00",
      "rank": "7",
      "changePercent24Hr": "-3.10",
      "supply": "144000000000.00"
    },
    {
      "id": "cardano",
      "symbol": "ADA",
      "name": "Cardano",
      "priceUsd": "0.45",
      "marketCapUsd": "16000000000.00",
      "rank": "8",
      "changePercent24Hr": "1.15",
      "supply": "35600000000.00"
    },
    {
      "id": "shiba-inu",
      "symbol": "SHIB",
      "name": "Shiba Inu",
      "priceUsd": "0.000022",
      "marketCapUsd": "13000000000.00",
      "rank": "9",
      "changePercent24Hr": "-2.50",
      "supply": "589000000000000.00"
    },
    {
      "id": "avalanche-2",
      "symbol": "AVAX",
      "name": "Avalanche",
      "priceUsd": "32.50",
      "marketCapUsd": "12800000000.00",
      "rank": "10",
      "changePercent24Hr": "3.80",
      "supply": "392000000.00"
    }
  ];

  String _selectedCurrency = "INR";
  String get selectedCurrency => _selectedCurrency;

  MarketProvider() {
    _loadCurrency();
    fetchData();
  }

  Future<void> _loadCurrency() async {
    _selectedCurrency = await LocalStorage.getCurrency() ?? "INR";
    notifyListeners();
  }

  Future<void> setCurrency(String newCurrency) async {
    _selectedCurrency = newCurrency;
    await LocalStorage.saveCurrency(newCurrency);
    notifyListeners();
  }

  String get currencySymbol {
    switch (_selectedCurrency) {
      case "INR": return "₹";
      case "MAD": return "DH";
      case "EUR": return "€";
      case "DZD": return "د.ج";
      case "USD":
      default:
        return "\$";
    }
  }

  double convertPrice(double priceInUsd) {
    switch (_selectedCurrency) {
      case "INR": return priceInUsd * 83.5;
      case "MAD": return priceInUsd * 10.0;
      case "EUR": return priceInUsd * 0.92;
      case "DZD": return priceInUsd * 134.0;
      case "USD":
      default:
        return priceInUsd;
    }
  }

  Future<void> fetchData() async {
    try {
      isLoading = true;
      notifyListeners();

      // 1) Get favorites
      final List<String> favorites = await LocalStorage.fetchFavorites();

      // 2) Fetch from API
      final List<dynamic> apiMarkets = await API.getMarkets();
      log("API MARKETS LENGTH: ${apiMarkets.length}");

      if (apiMarkets.isNotEmpty) {
        final List<CryptoCurrency> temp = [];
        for (final market in apiMarkets) {
          final CryptoCurrency newCrypto = CryptoCurrency.fromJSON(market);
          if (favorites.contains(newCrypto.id)) {
            newCrypto.isFavorite = true;
          }
          temp.add(newCrypto);
        }

        // 3) Update Cache
        await _cacheDao.clearMarketsCache();
        await _cacheDao.insertMarketsCache(temp);

        markets = temp;
      } else {
        // Fallback to SQLite if API is empty
        log("API empty, loading from SQLite cache...");
        final cached = await _cacheDao.getMarketsCache();
        if (cached.isNotEmpty) {
          for (final c in cached) {
            if (favorites.contains(c.id)) {
              c.isFavorite = true;
            }
          }
          markets = cached;
        } else {
          log("SQLite cache is also empty, loading mock fallback data...");
          final List<CryptoCurrency> temp = [];
          for (final market in _mockMarkets) {
            final CryptoCurrency newCrypto = CryptoCurrency.fromJSON(market);
            if (favorites.contains(newCrypto.id)) {
              newCrypto.isFavorite = true;
            }
            temp.add(newCrypto);
          }
          markets = temp;
        }
      }
    } catch (e) {
      log('fetchData error, attempting cache fallback: $e');
      final List<String> favorites = await LocalStorage.fetchFavorites();
      try {
        final cached = await _cacheDao.getMarketsCache();
        if (cached.isNotEmpty) {
          for (final c in cached) {
            if (favorites.contains(c.id)) {
              c.isFavorite = true;
            }
          }
          markets = cached;
        } else {
          log("SQLite cache empty in error fallback, loading mock fallback data...");
          final List<CryptoCurrency> temp = [];
          for (final market in _mockMarkets) {
            final CryptoCurrency newCrypto = CryptoCurrency.fromJSON(market);
            if (favorites.contains(newCrypto.id)) {
              newCrypto.isFavorite = true;
            }
            temp.add(newCrypto);
          }
          markets = temp;
        }
      } catch (cacheError) {
        log('Cache fallback also failed: $cacheError');
        final List<CryptoCurrency> temp = [];
        for (final market in _mockMarkets) {
          final CryptoCurrency newCrypto = CryptoCurrency.fromJSON(market);
          if (favorites.contains(newCrypto.id)) {
            newCrypto.isFavorite = true;
          }
          temp.add(newCrypto);
        }
        markets = temp;
      }
    } finally {
      log("FINAL MARKETS LENGTH: ${markets.length}");
      isLoading = false;
      notifyListeners();
    }
  }

  CryptoCurrency fetchCryptoById(String id) {
    return markets.firstWhere((element) => element.id == id);
  }

  void addFavorite(CryptoCurrency crypto) async {
    int indexOfCrypto = markets.indexOf(crypto);
    if (indexOfCrypto != -1) {
      markets[indexOfCrypto].isFavorite = true;
      await LocalStorage.addFavorite(crypto.id!);
      notifyListeners();
    }
  }

  void removeFavorite(CryptoCurrency crypto) async {
    int indexOfCrypto = markets.indexOf(crypto);
    if (indexOfCrypto != -1) {
      markets[indexOfCrypto].isFavorite = false;
      await LocalStorage.removeFavorite(crypto.id!);
      notifyListeners();
    }
  }
}
