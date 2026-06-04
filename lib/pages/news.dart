import 'package:crytoapp/models/API.dart';
import 'package:flutter/material.dart';

class CryptoNewsList extends StatefulWidget {
  const CryptoNewsList({Key? key}) : super(key: key);

  @override
  _CryptoNewsListState createState() => _CryptoNewsListState();
}

class _CryptoNewsListState extends State<CryptoNewsList> {
  List<dynamic> newsHeadlines = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNews();
  }

  Future<void> fetchNews() async {
    setState(() => isLoading = true);
    final news = await API.getNews();
    if (mounted) {
      setState(() {
        newsHeadlines = news;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (newsHeadlines.isEmpty) {
      return const Center(child: Text("No news found at the moment."));
    }

    return RefreshIndicator(
      onRefresh: fetchNews,
      child: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: newsHeadlines.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.newspaper, color: Colors.blue, size: 30),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      newsHeadlines[index].toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
