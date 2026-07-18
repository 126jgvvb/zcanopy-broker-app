import 'package:flutter/material.dart';
import 'package:zcanopy/pages/videoWidget.dart';
import '../utils/colors.dart';
import 'dart:async';

const clients = [
  {
    "propertyID": "123",
    "expiry": 60,
    "names": "delos kevin",
    "phoneNumber": "+256741882818"
  },
  {
    "propertyID": "123",
    "expiry": 60,
    "names": "delos kevin",
    "phoneNumber": "+256741882818"
  },
  {
    "propertyID": "123",
    "expiry": 60,
    "names": "delos kevin",
    "phoneNumber": "+256741882818"
  },
  {
    "propertyID": "123",
    "expiry": 60,
    "names": "delos kevin",
    "phoneNumber": "+256741882818"
  },
  {
    "propertyID": "123",
    "expiry": 60,
    "names": "delos kevin",
    "phoneNumber": "+256741882818"
  },
];

class PropertyCardItem extends StatefulWidget {
  final Map<String, dynamic> property;
  final VoidCallback onDelete;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;
  final VoidCallback? onDecline;

  const PropertyCardItem({
    super.key,
    required this.property,
    required this.onDelete,
    this.onApprove,
    this.onReject,
    this.onDecline
  });

  @override
  State<PropertyCardItem> createState() => _PropertyCardItem();
}

class _PropertyCardItem extends State<PropertyCardItem> {
/*  final Map<String, dynamic> property;
  final VoidCallback onDelete;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const PropertyCardItem({
    super.key,
    required this.property,
    required this.onDelete,
    this.onApprove,
    this.onReject,
  });
*/
  int _minutesRemaining = 60;
  List<Map<String, dynamic>> minutesArray = [];
  Timer? _timer;
  bool _isInitialized = false;
  var propertyN;

  @override
  void initState() {
    super.initState();
    // startTimer2();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialized) {
      propertyN = widget.property['clients'];
      _isInitialized = true;
      configureArray();
    }
  }

  @override
  void dispose() {
    // _timer?.can();
    super.dispose();
  }

  void configureArray() {
    final clientArray = propertyN;
    print('||||||${clientArray}');
    int n = 0;

    setState(() {
      for (var item in clientArray) {
        print("::::${item}");

        minutesArray.add({
          "index": n,
          "propertyID": item['propertyID'],
          "expiry": item['expiry'] ?? 0
        });

        ++n;
        print(">>>>>${minutesArray.length}");
      }

      n = 0;
    });

    startTimer2();
  }

  void startTimer() {
    _minutesRemaining = 60;
    _timer?.cancel();
    _timer = Timer.periodic(Duration(minutes: 1), (timer) {
      if (_minutesRemaining == 0) {
        timer.cancel();
      } else {
        setState(() {
          _minutesRemaining--;
        });
      }
    });
  }

  void startTimer2() {
    _timer = Timer.periodic(Duration(minutes: 1), (timer) {
      //updating current values
      setState(() {
        for (int i = 0; i < minutesArray.length; ++i) {
          if (minutesArray[i]['expiry'] > 0) minutesArray[i]['expiry']--;
        }

        if (minutesArray.every((element) => element['expiry'] == 0)) {
          _timer?.cancel();
        }
      });

//removing expired items
      setState(() {
        minutesArray.removeWhere((element) => element['expiry'] <= 0);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    var status = widget.property['status'];
    final color = status == 'Approved'
        ? Color.fromARGB(255, 169, 97, 14)
        : status == 'Rejected'
            ? Colors.red
            : Colors.orange;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 28),
      padding: EdgeInsets.fromLTRB(4, 10, 4, 10),
      color: Colors.white.withOpacity(0.85),
      /*   decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.cardBrown, Colors.brown.shade300],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
              color: Colors.black26, blurRadius: 8, offset: const Offset(0, 4))
        ],
      ),*/
      child: Column(
        children: [
          ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                widget.property["mainImage"],
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
            ),
            title: Text(
              widget.property["name"],
              style: const TextStyle(color: Colors.black, fontSize: 16),
            ),
            subtitle: Text(
              widget.property["location"],
              style: const TextStyle(color: Colors.black45, fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(
                  size: 30, Icons.delete_forever, color: Colors.redAccent),
              onPressed: widget.onDelete,
            ),
          ),
          SizedBox(
            height: 460,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.property["images"].length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    widget.property["images"][index],
                    width: 320,
                    height: 360,
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 60.0,
          ),
           VideoPlayerX(video_url:"${widget.property['video']}"),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Bookings: ${widget.property["bookings"]}",
                    style: const TextStyle(color: Colors.black)),
                Text("Queue: ${widget.property["bookingsInQueue"]}",
                    style: const TextStyle(color: Colors.black)),
                Chip(
                  backgroundColor: color.withOpacity(0.15),
                  label: Text(
                    status,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (status == "Pending")
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  "Note: Please Approve one client from this list to avoid complaints",
                  style: TextStyle(
                    fontSize: 14,
                    color: Color.fromARGB(255, 169, 97, 14),
                  ),
                ),
              ),

              /* Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check, color: Colors.white),
                      label: const Text("Approve"),
                      onPressed: onApprove,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.close, color: Colors.white),
                      label: const Text("Reject"),
                      onPressed: onReject,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
              */
            ),
          if (status == "Pending")
            SizedBox(
                height: 240,
                child: ListView.builder(
                    itemCount: widget.property['clients'].length,
                    itemBuilder: (context, index) {
                      final item = widget.property['clients'][index];
                      var perioder;

                      for (var item in minutesArray) {
                        if (item['propertyID'] == item['propertyID'] 
                        && item['index']==index
                        ) {
                          perioder = item['expiry'];
                        }
                      }

                      return Container(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(3),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: Offset(0, 5))
                              ]),
                          child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: _minutesRemaining > 0
                                    ? Colors.white
                                    : Color.fromARGB(255, 128, 69, 65),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Contact:${item["phoneNumber"]}',
                                        style: TextStyle(
                                            //  fontWeight: FontWeight.bold,
                                            color: perioder > 0
                                                ? Color.fromARGB(
                                                    255, 169, 97, 14)
                                                : Color.fromARGB(
                                                    255, 232, 81, 81)),
                                      ),
                                      Spacer(),
                                      perioder > 0
                                          ? Text("Expires in ${perioder} mins",
                                              style: TextStyle(
                                                color: Color.fromARGB(
                                                    255, 169, 97, 14),
                                              ))
                                          : Text('Expired',
                                              style:
                                                  TextStyle(color: Colors.red))
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      perioder > 0
                                          ? ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Color.fromARGB(
                                                    255, 169, 97, 14),
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12)),
                                              ),
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) =>
                                                      AlertDialog(
                                                    backgroundColor:
                                                        Colors.black87,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        5)),
                                                    title: const Text(
                                                        'Confirm!',
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white)),
                                                    content: const Text(
                                                        'Please confirm that you have communicated with this client and agreed over whatsapp.Other digits will be declined after this approval',
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                context),
                                                        child: const Text(
                                                            'Cancel',
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .white)),
                                                      ),
                                                      TextButton(
                                                        onPressed:widget.onApprove,
                                                        child: const Text('OK',
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .white)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              child: const Text("Approve",
                                                  style: TextStyle(
                                                      color: Colors.white)),
                                            )
                                          : SizedBox.shrink(),
                                      Spacer(),
                                     /* _minutesRemaining > 0
                                          ? ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                                shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            12)),
                                              ),
                                              onPressed: () {
                                                showDialog(
                                                  context: context,
                                                  builder: (context) =>
                                                      AlertDialog(
                                                    backgroundColor:
                                                        Colors.black87,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        5)),
                                                    title: const Text(
                                                        'Warning!',
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white)),
                                                    content: const Text(
                                                        'Please confirm the decline of this client.',
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>{
                                                     
                                                     //     Navigator.pop(context)
                                                        },
                                                        child: const Text('OK',
                                                            style: TextStyle(
                                                                color: Colors
                                                                    .white)),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              child: const Text("Decline",
                                                  style: TextStyle(
                                                      color: Colors.white)),
                                            )
                                          : SizedBox.shrink(),
                                          */
                                    ],
                                  )
                                ],
                              )));
                    }))
        ],
      ),
    );
  }
}
