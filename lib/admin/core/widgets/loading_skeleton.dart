import 'package:flutter/material.dart';

class LoadingSkeleton extends StatelessWidget {
  final int lines;
  const LoadingSkeleton({Key? key, this.lines = 6}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: lines,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 12.0),
        child: Row(children: [
          Container(width: 40, height: 24, color: Colors.grey.shade300),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 20, color: Colors.grey.shade300)),
        ]),
      ),
    );
  }
}
