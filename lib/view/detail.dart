import 'package:flutter/material.dart';
import 'package:game_app/viewmodel/fetchgame.dart';
import 'package:game_app/model/detailgame.dart';
import 'package:readmore/readmore.dart';

class Detail extends StatelessWidget {
  final int gameTerpilih;
  const Detail({super.key, required this.gameTerpilih});

  Future<DetailGame> fetchData() async {
    final jsonData = await fetchDataFromAPI(gameTerpilih);
    return DetailGame.fromJson(jsonData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.amberAccent.shade400,
      body: FutureBuilder<DetailGame>(
        future: fetchData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('Data tidak tersedia'));
          } else {
            final game = snapshot.data!;
            final req = game.minimumSystemRequirements;

            return Column(
              children: [
                // Header: gambar + tombol kembali
                SizedBox(
                  width: double.infinity,
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(25),
                            bottomRight: Radius.circular(25)),
                        child: Image.network(
                          game.thumbnail,
                          fit: BoxFit.cover,
                          height: 300,
                        ),
                      ),
                      Positioned(
                        top: 25,
                        left: 10,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.grey.withOpacity(0.8),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Minimum System Requirements
                Expanded(
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedBox(
                              width: double.maxFinite,
                              child: Text(
                                'Minimum System Requirements',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54.withOpacity(0.8),
                                ),
                              ),
                            ),
                            if (req != null)
                              Column(
                                children: [
                                  _requirementRow('OS', req.os),
                                  _requirementRow('Processor', req.processor),
                                  _requirementRow('Memory', req.memory),
                                  _requirementRow('Graphics', req.graphics),
                                  _requirementRow('Storage', req.storage),
                                ],
                              )
                            else
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Informasi tidak tersedia.',
                                  style: TextStyle(
                                    color: Colors.black54.withOpacity(0.8),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Screenshot (scroll horizontal)
                if (game.screenshots.isNotEmpty)
                  Container(
                    height: 200,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: game.screenshots.length,
                      separatorBuilder: (context, index) =>
                      const SizedBox(width: 15),
                      itemBuilder: (context, index) =>
                          _itemList(game.screenshots[index].image),
                    ),
                  ),

                // Deskripsi
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                  child: ReadMoreText(
                    game.description,
                    trimLines: 2,
                    colorClickableText: Colors.amberAccent.shade400,
                    trimMode: TrimMode.Line,
                    style: TextStyle(
                      color: Colors.black54.withOpacity(0.8),
                      height: 1.5,
                    ),
                    trimCollapsedText: 'more',
                    trimExpandedText: 'less',
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}

SizedBox _itemList(String url) {
  return SizedBox(
    width: 250,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Image.network(
        url,
        fit: BoxFit.cover,
      ),
    ),
  );
}

Row _requirementRow(String title, String? value) {
  final style = TextStyle(color: Colors.black54.withOpacity(0.8));
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(flex: 3, child: Text(title, style: style)),
      Expanded(flex: 1, child: Text(':', style: style)),
      Expanded(flex: 8, child: Text(value ?? '-', style: style)),
    ],
  );
}