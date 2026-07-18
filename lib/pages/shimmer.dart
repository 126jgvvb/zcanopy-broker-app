import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CardShimmer1 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        shrinkWrap: true,
        itemCount: 4,
        padding: EdgeInsets.fromLTRB(0,12,0,12),
        itemBuilder: (context, index) {
          return Shimmer.fromColors(
              baseColor: Colors.grey[500]!,
              highlightColor: Colors.white70,
              child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Column(
                      //              crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //image placeholder
                        Container(
                            width: 500,
                            height: 90,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            )),

                        SizedBox(height: 20),

                 
                      ])));
        });
  }
}


class CardShimmer2 extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap:true,
        itemCount: 1,
        padding: EdgeInsets.all(12),
        itemBuilder: (context, index) {
          return Shimmer.fromColors (
              baseColor: Colors.grey[500]!,
              highlightColor: Colors.white70,
              child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Row(
        //              crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        //image placeholder
                        Container(
                            width: 200,
                            height: 260,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            )),

                              SizedBox(width:20),

                              Container(
                            width: 200,
                            height: 260,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            )),

                            const SizedBox(width:12),
                      ])));
        });
  }
}
