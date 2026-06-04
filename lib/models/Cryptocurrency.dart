class CryptoCurrency {
  String? id;
  String? symbol;
  String? name;
  String? image;
  double? currentPrice;
  double? marketCap;
  int? marketCapRank;
  double? priceChangePercentage24;
  double? circulatingSupply;
  bool isFavorite = false;
  String? volume;

  CryptoCurrency({
    this.id,
    this.symbol,
    this.name,
    this.image,
    this.currentPrice,
    this.marketCap,
    this.marketCapRank,
    this.priceChangePercentage24,
    this.circulatingSupply,
  });

  factory CryptoCurrency.fromJSON(Map<String, dynamic> map) {
    return CryptoCurrency(
      id: (map["id"] ?? map["slug"] ?? "").toString(),
      symbol: (map["symbol"] ?? "").toString(),
      name: (map["name"] ?? "").toString(),
      image: "https://raw.githubusercontent.com/spothq/cryptocurrency-icons/master/128/color/${(map["symbol"] ?? "").toString().toLowerCase()}.png",
      currentPrice: double.tryParse(map["priceUsd"]?.toString() ?? "0") ?? 0.0,
      marketCap: double.tryParse(map["marketCapUsd"]?.toString() ?? "0") ?? 0.0,
      marketCapRank: int.tryParse(map["rank"]?.toString() ?? "0") ?? 0,
      priceChangePercentage24: double.tryParse(map["changePercent24Hr"]?.toString() ?? "0") ?? 0.0,
      circulatingSupply: double.tryParse(map["supply"]?.toString() ?? "0") ?? 0.0,
    );
  }
}
