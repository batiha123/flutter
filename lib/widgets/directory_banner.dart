import 'package:flutter/material.dart';

class DirectoryBanner extends StatelessWidget {
  final String title;
  final String photo;
  final int count;
  const DirectoryBanner(
      {super.key,
      required this.title,
      required this.photo,
      required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(20, 44, 20, 16),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          image: DecorationImage(
              image: AssetImage('assets/images/$photo.jpg'),
              fit: BoxFit.cover,
              colorFilter:
                  const ColorFilter.mode(Color(0xAA101629), BlendMode.darken))),
      child: Row(children: [
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w900))),
        Text('$count',
            style: const TextStyle(
                color: Color(0xFFBDEB89),
                fontSize: 30,
                fontWeight: FontWeight.w900)),
      ]),
    );
  }
}
