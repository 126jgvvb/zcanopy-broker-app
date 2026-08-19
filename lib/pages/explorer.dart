import 'package:flutter/material.dart';
import 'package:zcanopy/pages/loadIndicator.dart';
import 'package:zcanopy/widgets/filter_widget.dart';
import 'package:zcanopy/pages/itemDetails.dart';
import 'package:http/http.dart' as http;
import 'package:zcanopy/pages/network.dart';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zcanopy/pages/session.dart';
import 'package:zcanopy/pages/login.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

class ExplorePage extends StatefulWidget {
  @override
  _ExplorePageState createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  String selectedCategory = "All";
  final List<String> categories = [
    "All",
    "House",
    "Apartment",
    "Condominium",
    "Townhouse",
    "Villa",
    "Single Room",
    "Double Room",
    "Flat",
    "Bungalow",
    "Mansion",
    "Duplex",
    "Triplex",
    "Studio",
    "Loft",
    "Penthouse",
    "Cottage",
    "Cabin",
    "Farmhouse",
    "Ranch",
    "Mobile Home",
    "Tiny House",
    "Office Space",
    "Retail Space",
    "Warehouse",
    "Industrial Property",
    "Land",
    "Parking Space",
    "Storage Unit"
  ];

  final ScrollController _scrollController = ScrollController();
  List<dynamic> _items = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _page = 1;
  final int _limit = 10;

  bool isLoading = true;
  bool isLoadingMore = false;
  final int itemsPerPage = 2;

  String selectedType = 'All';
  double maxPrice = 200000;
  String searchQuery = '';
  String selectedLocation = 'All';
  final TextEditingController minPriceCtrl = TextEditingController();
  final TextEditingController maxPriceCtrl = TextEditingController();

  // Example region data
  Map<String, List<Map<String, dynamic>>> regions = {
    "Region A": [
      {
        "name": "Modern Apartment",
        "location": "Kampala",
        "price": 120000,
        "bedrooms": 3,
        "bathrooms": 2,
        "livingRoom": true,
        "kitchen": true,
        "image": "https://picsum.photos/200/120?random=1",
        "propertyType": "Apartment"
      },
      {
        "name": "Luxury Condo",
        "location": "Entebbe",
        "price": 250000,
        "bedrooms": 4,
        "bathrooms": 3,
        "livingRoom": true,
        "kitchen": true,
        "image": "https://picsum.photos/200/120?random=2",
        "propertyType": "Condominium"
      },
    ],
    "Region B": [
      {
        "name": "Cozy Flat",
        "location": "Jinja",
        "price": 800000,
        "bedrooms": 2,
        "bathrooms": 1,
        "livingRoom": true,
        "kitchen": false,
        "image": "https://picsum.photos/200/120?random=3",
        "propertyType": "Flat"
      },
      {
        "name": "Family House",
        "location": "Gulu",
        "price": 180000,
        "bedrooms": 5,
        "bathrooms": 3,
        "livingRoom": true,
        "kitchen": true,
        "image": "https://picsum.photos/200/120?random=4",
        "propertyType": "House"
      },
    ],
  };
  //Map<String, List<Map<String, dynamic>>>
  var displayedRegions = {};

  List<String> regionsX = ["Region A", "Region B"];

  // Helper method to filter regions based on selected category
  Map<String, List<Map<String, dynamic>>> _filterRegions() {
    if (selectedCategory == "All") {
      return regions;
    }

    Map<String, List<Map<String, dynamic>>> filteredRegions = {};
    displayedRegions.forEach((regionName, items) {
      List<Map<String, dynamic>> filteredItems = items
          .where((item) => item['propertyType'] == selectedCategory)
          .toList();
      if (filteredItems.isNotEmpty) {
        filteredRegions[regionName] = filteredItems;
      }
    });

    print(">>>>>>>>>>>>>>${filteredRegions}");

    return filteredRegions;
  }

  Future<void> _reloadList() async {
    //network simulation
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      regions = {
        "Region A": [
          {
            "name": "Modern Apartment",
            "location": "Kampala",
            "price": 120000,
            "bedrooms": 3,
            "bathrooms": 2,
            "livingRoom": true,
            "kitchen": true,
            "image": "https://picsum.photos/200/120?random=1",
            "propertyType": "Apartment"
          },
          {
            "name": "Luxury Condo",
            "location": "Entebbe",
            "price": 250000,
            "bedrooms": 4,
            "bathrooms": 3,
            "livingRoom": true,
            "kitchen": true,
            "image": "https://picsum.photos/200/120?random=2",
            "propertyType": "Condominium"
          },
        ],
        "Region B": [
          {
            "name": "Cozy Flat",
            "location": "Jinja",
            "price": 800000,
            "bedrooms": 2,
            "bathrooms": 1,
            "livingRoom": true,
            "kitchen": false,
            "image": "https://picsum.photos/200/120?random=3",
            "propertyType": "Flat"
          },
          {
            "name": "Family House",
            "location": "Gulu",
            "price": 180000,
            "bedrooms": 5,
            "bathrooms": 3,
            "livingRoom": true,
            "kitchen": true,
            "image": "https://picsum.photos/200/120?random=4",
            "propertyType": "House"
          },
        ],
      };
    });
  }

 Future<void> forceLogout(BuildContext context) async {
    await database.clear();
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Future<void> _fetchItems({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      setState(() {
        _page = 1;
        _items.clear();
        _hasMore = true;
      });
    }

    setState(() => _isLoading = true);

  final isSessionValid = await SessionService.validateSession();
    if (!isSessionValid) {
      if (mounted) {
        await forceLogout(context);
      }
    }

    try {
      final url = Uri.parse(
          "https://my-server-url/get-all-properties?region=wakiso&_limit=$_limit&_page=$_page");

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        setState(() {
          if (data.isNotEmpty) {
            _items.addAll(data);
            //      regions.addAll(data);
            _page++;
          } else {
            _hasMore = false;
          }
        });
      } else {
        debugPrint("Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Network error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _fetchItems();
    }
  }

  Future<void> _refresh() async {
    await _fetchItems(refresh: true);
  }

  @override
  void initState() {
    super.initState();
    _fetchItems();
    loadInitialData();
    //   _scrollController.addListener(_onScroll);

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoadingMore &&
          displayedRegions.length < regions.length) {
        loadMoreData();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> loadInitialData() async {
    try {
      final url = Uri.parse(
          "https://my-server-url/get-all-properties?region=wakiso&_limit=50&_page=1");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          final fetchedRegions = <String, List<Map<String, dynamic>>>{};
          for (final item in data) {
            final loc = item['location']?.toString() ?? 'Unknown';
            fetchedRegions.putIfAbsent(loc, () => [])
                .add(Map<String, dynamic>.from(item));
          }
          if (fetchedRegions.isNotEmpty) {
            if (mounted) {
              setState(() {
                regions = fetchedRegions;
                displayedRegions = Map.fromEntries(regions.entries.take(itemsPerPage));
                isLoading = false;
              });
            }
            regionsX = regions.keys.toList();
            return;
          }
        }
      }
    } catch (e) {
      debugPrint("Network error: $e");
    }

    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      displayedRegions = Map.fromEntries(regions.entries.take(itemsPerPage));
      isLoading = false;
    });
    regionsX = regions.keys.toList();
  }

  fetchData(itemsPerPage) async {
    try {
      final data = await NetworkService.get(
          'http://127.0.0.1:4000/listings/get-nearby-properties?itemPerPage=${itemsPerPage}');
      return data;
    } catch (e) {
      print(e);
    }
  }

  Future<void> loadMoreData() async {
    setState(() => isLoadingMore = true);

    /*  var data = await fetchData(itemsPerPage);
    setState(() {
      regions = data.regions;
     isLoadingMore=data.loadingMore;
    });*/

    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      final start = displayedRegions.length;
      final end = (start + itemsPerPage).clamp(0, regions.length);

      displayedRegions.addAll(Map.fromEntries(regions.entries
          .skip(start)
          .take(end - start))); //this is like--> regions.sublist(start, end));

      isLoadingMore = false;
    });
  }

  void applyFilters() {
    double? maxPrice = double.tryParse(maxPriceCtrl.text);
    double? minPrice = double.tryParse(minPriceCtrl.text);
    var tempX;

/*
    regions.forEach((region, valuesArray) {
      List<Map<String, dynamic>> newList = valuesArray
          .where((object) => object['location'] == searchQuery)
          .toList();

      if (newList.isNotEmpty) {
        displayedRegions[region] = newList;
      }
    });*/

    setState(() {
      regions.forEach((region, valuesArray) {
        List<Map<String, dynamic>> newList = valuesArray.where((object) {
          final matchesType =
              selectedType == 'All' || object['propertyType'] == selectedType;
          final matchesSearch =
              object['name'].toLowerCase().contains(searchQuery.toLowerCase());
          final matchesPrice =
              (minPrice == null || object['price'] >= minPrice) &&
                  (maxPrice == null || object['price'] <= maxPrice);
          final matchesLocation = selectedLocation == 'All' ||
              object['location'] == selectedLocation;

          return matchesType &&
              matchesSearch &&
              matchesPrice &&
              matchesLocation;
        }).toList();

        //        displayedRegions = newList;
        tempX = newList;
      });

      displayedRegions = {for (var item in tempX) item["id"]: item};
      
    });

/*
    setState(() {
      displayedRegions = regions.where((prop) {
        final matchesType =
            selectedType == 'All' || prop['type'] == selectedType;
        final matchesSearch =
            prop['name'].toLowerCase().contains(searchQuery.toLowerCase());
        final matchesPrice = (minPrice == null || prop['price'] >= minPrice) &&
            (maxPrice == null || prop['price'] <= maxPrice);
        final matchesLocation =
            selectedLocation == 'All' || prop['location'] == selectedLocation;

        return matchesType && matchesSearch && matchesPrice && matchesLocation;
      }).toList();
    });*/
  }

  void openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
      ),
      builder: (_) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context)
                      .viewInsets
                      .bottom), //const EdgeInsets.all(16),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Filter Properties",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: selectedLocation,
                      items: [
                        'All',
                        'Ntinda',
                        'Kisaasi',
                        'Naalya',
                        'Bweyogerere'
                      ]
                          .map((e) => DropdownMenuItem(
                              value: e, child: Text(e.toString())))
                          .toList(),
                      onChanged: (val) {
                        setModalState(() => selectedLocation = val!);
                      },
                      decoration: const InputDecoration(
                          fillColor: Color.fromARGB(255, 169, 97, 14),
                          labelText: "Location",
                          border: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color.fromARGB(255, 169, 97, 14)),
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          labelStyle: TextStyle(color: Colors.grey),
                          floatingLabelStyle: TextStyle(
                              color: Color.fromARGB(255, 169, 97, 14)),
                          focusedBorder: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10)),
                              borderSide: BorderSide(
                                  color: Color.fromARGB(255, 169, 97, 14),
                                  width: 1.5))),
                    ),
                    const SizedBox(height: 20),
                    Text("Max Price: ${maxPrice.toInt()} UGX"),
                    /*   Slider(
                  activeColor: Color.fromARGB(255, 169, 97, 14),
                  value: maxPrice,
                  min: 100000,
                  max: 3000000,
                  divisions: 13,
                  label: maxPrice.toStringAsFixed(0),
                  onChanged: (val) {
                    setModalState(() => maxPrice = val);
                  },
                ),*/

                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                            child: TextFormField(
                          controller: minPriceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 20),
                            labelText: 'Min Price',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30)),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide(color: Colors.brown)),
                            floatingLabelStyle: TextStyle(
                                color: Color.fromARGB(255, 169, 97, 14)),
                          ),
                          onChanged: (_) => applyFilters(),
                        )),
                        SizedBox(
                          width: 12,
                        ),
                        Expanded(
                            child: TextFormField(
                          controller: maxPriceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 20),
                            labelText: 'Max Price',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30)),
                            focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide: BorderSide(color: Colors.brown)),
                            floatingLabelStyle: TextStyle(
                                color: Color.fromARGB(255, 169, 97, 14)),
                          ),
                          onChanged: (_) => applyFilters(),
                        ))
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        applyFilters();
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Color.fromARGB(255, 169, 97, 14)),
                      child: const Text("Apply Filters",
                          style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ));
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Scaffold(
            body: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
                image: AssetImage('assets/background.jpg'), fit: BoxFit.cover),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔹 Search bar
                  TextField(
                    style: const TextStyle(color: Colors.black),
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                        applyFilters();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Search",
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        onPressed: openFilterSheet,
                        icon: Icon(
                          Icons.filter_list,
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 🔹 Horizontal category filter
                  FilterWidget(
                    categories: categories,
                    onCategorySelected: (category) {
                      setState(() {
                        // isLoadingMore = false; //just testing this...
                        selectedCategory = category;
                      });
                    },
                    selectedCategory: selectedCategory,
                  ),

                  const SizedBox(height: 20),

                  /*     RefreshIndicator(
                      onRefresh: _reloadList,
                      color: Colors.brown,
                      child:Text('hello')
                          //      Expanded(
                        /*  AnimationLimiter(
                              child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _filterRegions().length,
                        itemBuilder: (context, index) {
                          if (index == regionsX.length) {
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Align(
                                alignment: Alignment.center,
                                child: ZLoadingIndicator(
                                  size: 22,
                                  color: Color.fromARGB(255, 169, 97, 14),
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          }

                          final item = regionsX[index];

                          return Text(
                              'hello'); /* Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Row of items in this region
                              SizedBox(
                                height: 520, //220
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: regions.length,
                                  itemBuilder: (context, index) {
                                    final item = regions[index];
                               //     final arrXCnt = regions[item]!.length;

                                    return SizedBox(
                                      height: 400,
                                      child: Text('hello') 
                                      
                                      /*ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: regions[item]?.length ?? 0,
                                          itemBuilder: (context, index) {
                                          //  final item2 = item![index];
                                            final item2 = regions[item]![index];

                                        /*
                                            return AnimationConfiguration
                                                .staggeredList(
                                                    position: index,
                                                    duration: const Duration(
                                                        milliseconds: 500),
                                                    child: SlideAnimation(
                                                        verticalOffset: 50.0,
                                                        child: FadeInAnimation(
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              Navigator.pushReplacement(
                                                                  context,
                                                                  MaterialPageRoute(
                                                                      builder:
                                                                          (_) =>
                                                                              PropertyDetailsPage()));
                                                            },
                                                            child: Container(
                                                              width: 320, //220
                                                              margin:
                                                                  const EdgeInsets
                                                                      .only(
                                                                      right:
                                                                          12),
                                                              decoration:
                                                                  BoxDecoration(
                                                                color: Colors
                                                                    .white,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            15),
                                                                boxShadow: [
                                                                  BoxShadow(
                                                                    color: Colors
                                                                        .black
                                                                        .withOpacity(
                                                                            0.05),
                                                                    blurRadius:
                                                                        6,
                                                                    offset:
                                                                        const Offset(
                                                                            0,
                                                                            3),
                                                                  ),
                                                                ],
                                                              ),
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  // 🔹 Image
                                                                  ClipRRect(
                                                                    borderRadius: const BorderRadius
                                                                        .vertical(
                                                                        top: Radius.circular(
                                                                            15)),
                                                                    child: Image
                                                                        .network(
                                                                      item2[
                                                                          'image'],
                                                                      height:
                                                                          310,
                                                                      width: double
                                                                          .infinity,
                                                                      fit: BoxFit
                                                                          .cover,
                                                                    ),
                                                                  ),

                                                                  SizedBox(
                                                                      height:
                                                                          20),
                                                                  // 🔹 Property Info
                                                                  Padding(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            8.0),
                                                                    child:
                                                                        Column(
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .start,
                                                                      children: [
                                                                        Text(
                                                                          item2[
                                                                              'name'],
                                                                          style:
                                                                              const TextStyle(fontWeight: FontWeight.bold),
                                                                        ),
                                                                        Text(
                                                                          item2[
                                                                              'location'],
                                                                          style: const TextStyle(
                                                                              color: Colors.grey,
                                                                              fontSize: 12),
                                                                        ),
                                                                        const SizedBox(
                                                                            height:
                                                                                4),
                                                                        if (item2['propertyType'] !=
                                                                            null)
                                                                          Text(
                                                                            item2['propertyType'],
                                                                            style:
                                                                                const TextStyle(
                                                                              fontSize: 12,
                                                                              color: Colors.grey,
                                                                              fontStyle: FontStyle.italic,
                                                                            ),
                                                                          ),
                                                                        const SizedBox(
                                                                            height:
                                                                                4),
                                                                        Row(
                                                                          children: [
                                                                            Icon(Icons.bed,
                                                                                size: 16,
                                                                                color: Color.fromARGB(255, 169, 97, 14)),
                                                                            Text(" ${item2['bedrooms']}"),
                                                                            const SizedBox(width: 8),
                                                                            Icon(Icons.bathtub,
                                                                                size: 16,
                                                                                color: Color.fromARGB(255, 169, 97, 14)),
                                                                            Text(" ${item2['bathrooms']}"),
                                                                          ],
                                                                        ),
                                                                        Row(
                                                                          children: [
                                                                            Icon(Icons.weekend,
                                                                                size: 16,
                                                                                color: Color.fromARGB(255, 169, 97, 14)),
                                                                            Text(item2['livingRoom']
                                                                                ? " Living Room"
                                                                                : " No Living"),
                                                                            const SizedBox(width: 8),
                                                                            Icon(Icons.kitchen,
                                                                                size: 16,
                                                                                color: Color.fromARGB(255, 169, 97, 14)),
                                                                            Text(item2['kitchen']
                                                                                ? " Kitchen"
                                                                                : " No Kitchen"),
                                                                          ],
                                                                        ),
                                                                        const SizedBox(
                                                                            height:
                                                                                6),
                                                                        Text(
                                                                          "ugx.${item2['price']}/mo",
                                                                          style: const TextStyle(
                                                                              color: Color.fromARGB(255, 169, 97, 14),
                                                                              fontWeight: FontWeight.w600),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        )));
                                      */
                                          }),*/
                                    );
                                  },
                                ),
                              ),

                              const SizedBox(height: 20),
                            ],
                          );*/
                          //    return null;
                        },
                      )

                              //   }
                              //).toList(),
                              //   ),
                              //   )
                              )*/
                      //      )
                      ) */
                  //    }
                  //   },
                  // )
                  //   )

                  // 🔹 Filter regions based on selected category
                  FutureBuilder(
                    future: Future.delayed(Duration(milliseconds: 300))
                        .then((_) => _filterRegions()),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Align(
                          alignment: Alignment.center,
                          child: ZLoadingIndicator(
                            size: 22,
                            color: Color.fromARGB(255, 169, 97, 14),
                            strokeWidth: 2,
                          ),
                        );
                      }

                      if (!snapshot.hasData) {
                        return Align(
                          alignment: Alignment.center,
                          child: ZLoadingIndicator(
                            size: 22,
                            color: Color.fromARGB(255, 169, 97, 14),
                            strokeWidth: 2,
                          ),
                        );
                      }

                      var filteredRegions = snapshot.data
                          as Map<String, List<Map<String, dynamic>>>;
                      if (filteredRegions.length == 0) {
                        return Align(
                          alignment: Alignment.center,
                          child: ZLoadingIndicator(
                            size: 22,
                            color: Color.fromARGB(255, 169, 97, 14),
                            strokeWidth: 2,
                          ),
                        );
                      } else {
                        // 🔹 Regions list

                        return Expanded(
                          child: ListView(
                            children: filteredRegions.entries.map((entry) {
                              String regionName = entry.key;
                              List<Map<String, dynamic>> items = entry.value;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    regionName,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  // Row of items in this region
                                  SizedBox(
                                    height: 520, //220
                                    child: ListView.builder(
                                      controller: _scrollController,
                                      scrollDirection: Axis.horizontal,
                                      itemCount: items.length +
                                          (isLoadingMore
                                              ? 1
                                              : 0), //items.length,
                                      itemBuilder: (context, index) {
                                        final item = items[index];

                                        if (index < items.length) {
                                          return AnimationConfiguration
                                              .staggeredList(
                                                  position: index,
                                                  duration: const Duration(
                                                      milliseconds: 500),
                                                  child: SlideAnimation(
                                                      verticalOffset: 50.0,
                                                      child: FadeInAnimation(
                                                        child: GestureDetector(
                                                          onTap: () {
                                                            Navigator
                                                                .pushReplacement(
                                                                    context,
                                                                    MaterialPageRoute(
                                                                        builder: (_) =>
                                                                            PropertyDetailsPage(
                                                                              itemID: item['itemID'] != null ? item['itemID'] : '123',
                                                                            )));
                                                          },
                                                          child: Container(
                                                            width: 320, //220
                                                            margin:
                                                                const EdgeInsets
                                                                    .only(
                                                                    right: 12),
                                                            decoration:
                                                                BoxDecoration(
                                                              color:
                                                                  Colors.white,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          15),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: Colors
                                                                      .black
                                                                      .withOpacity(
                                                                          0.05),
                                                                  blurRadius: 6,
                                                                  offset:
                                                                      const Offset(
                                                                          0, 3),
                                                                ),
                                                              ],
                                                            ),
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                // 🔹 Image
                                                                ClipRRect(
                                                                  borderRadius: const BorderRadius
                                                                      .vertical(
                                                                      top: Radius
                                                                          .circular(
                                                                              15)),
                                                                  child: Image
                                                                      .network(
                                                                    item[
                                                                        'image'],
                                                                    height: 310,
                                                                    width: double
                                                                        .infinity,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  ),
                                                                ),

                                                                SizedBox(
                                                                    height: 20),
                                                                // 🔹 Property Info
                                                                Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .all(
                                                                          8.0),
                                                                  child: Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Text(
                                                                        item[
                                                                            'name'],
                                                                        style: const TextStyle(
                                                                            fontWeight:
                                                                                FontWeight.bold),
                                                                      ),
                                                                      Text(
                                                                        item[
                                                                            'location'],
                                                                        style: const TextStyle(
                                                                            color:
                                                                                Colors.grey,
                                                                            fontSize: 12),
                                                                      ),
                                                                      const SizedBox(
                                                                          height:
                                                                              4),
                                                                      if (item[
                                                                              'propertyType'] !=
                                                                          null)
                                                                        Text(
                                                                          item[
                                                                              'propertyType'],
                                                                          style:
                                                                              const TextStyle(
                                                                            fontSize:
                                                                                12,
                                                                            color:
                                                                                Colors.grey,
                                                                            fontStyle:
                                                                                FontStyle.italic,
                                                                          ),
                                                                        ),
                                                                      const SizedBox(
                                                                          height:
                                                                              4),
                                                                      Row(
                                                                        children: [
                                                                          Icon(
                                                                              Icons.bed,
                                                                              size: 16,
                                                                              color: Color.fromARGB(255, 169, 97, 14)),
                                                                          Text(
                                                                              " ${item['bedrooms']}"),
                                                                          const SizedBox(
                                                                              width: 8),
                                                                          Icon(
                                                                              Icons.bathtub,
                                                                              size: 16,
                                                                              color: Color.fromARGB(255, 169, 97, 14)),
                                                                          Text(
                                                                              " ${item['bathrooms']}"),
                                                                        ],
                                                                      ),
                                                                      Row(
                                                                        children: [
                                                                          Icon(
                                                                              Icons.weekend,
                                                                              size: 16,
                                                                              color: Color.fromARGB(255, 169, 97, 14)),
                                                                          Text(item['livingRoom']
                                                                              ? " Living Room"
                                                                              : " No Living"),
                                                                          const SizedBox(
                                                                              width: 8),
                                                                          Icon(
                                                                              Icons.kitchen,
                                                                              size: 16,
                                                                              color: Color.fromARGB(255, 169, 97, 14)),
                                                                          Text(item['kitchen']
                                                                              ? " Kitchen"
                                                                              : " No Kitchen"),
                                                                        ],
                                                                      ),
                                                                      const SizedBox(
                                                                          height:
                                                                              6),
                                                                      Text(
                                                                        "ugx.${item['price']}/mo",
                                                                        style: const TextStyle(
                                                                            color: Color.fromARGB(
                                                                                255,
                                                                                169,
                                                                                97,
                                                                                14),
                                                                            fontWeight:
                                                                                FontWeight.w600),
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                      )));
                                        } else {
                                          return const Padding(
                                            padding: EdgeInsets.symmetric(
                                                vertical: 20),
                                            child: Center(
                                                child: ZLoadingIndicator(
                                              size: 22,
                                              strokeWidth: 2,
                                              color: Color.fromARGB(
                                                  255, 169, 97, 14),
                                            )),
                                          );
                                        }

/*
                                        return AnimationConfiguration
                                            .staggeredList(
                                                position: index,
                                                duration: const Duration(
                                                    milliseconds: 500),
                                                child: SlideAnimation(
                                                    verticalOffset: 50.0,
                                                    child: FadeInAnimation(
                                                      child: GestureDetector(
                                                        onTap: () {
                                                          Navigator
                                                              .pushReplacement(
                                                                  context,
                                                                  MaterialPageRoute(
                                                                      builder: (_) =>
                                                                          PropertyDetailsPage(
                                                                            itemID: item['itemID'] != null
                                                                                ? item['itemID']
                                                                                : '123',
                                                                          )));
                                                        },
                                                        child: Container(
                                                          width: 320, //220
                                                          margin:
                                                              const EdgeInsets
                                                                  .only(
                                                                  right: 12),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors.white,
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        15),
                                                            boxShadow: [
                                                              BoxShadow(
                                                                color: Colors
                                                                    .black
                                                                    .withOpacity(
                                                                        0.05),
                                                                blurRadius: 6,
                                                                offset:
                                                                    const Offset(
                                                                        0, 3),
                                                              ),
                                                            ],
                                                          ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              // 🔹 Image
                                                              ClipRRect(
                                                                borderRadius: const BorderRadius
                                                                    .vertical(
                                                                    top: Radius
                                                                        .circular(
                                                                            15)),
                                                                child: Image
                                                                    .network(
                                                                  item['image'],
                                                                  height: 310,
                                                                  width: double
                                                                      .infinity,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                ),
                                                              ),

                                                              SizedBox(
                                                                  height: 20),
                                                              // 🔹 Property Info
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        8.0),
                                                                child: Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    Text(
                                                                      item[
                                                                          'name'],
                                                                      style: const TextStyle(
                                                                          fontWeight:
                                                                              FontWeight.bold),
                                                                    ),
                                                                    Text(
                                                                      item[
                                                                          'location'],
                                                                      style: const TextStyle(
                                                                          color: Colors
                                                                              .grey,
                                                                          fontSize:
                                                                              12),
                                                                    ),
                                                                    const SizedBox(
                                                                        height:
                                                                            4),
                                                                    if (item[
                                                                            'propertyType'] !=
                                                                        null)
                                                                      Text(
                                                                        item[
                                                                            'propertyType'],
                                                                        style:
                                                                            const TextStyle(
                                                                          fontSize:
                                                                              12,
                                                                          color:
                                                                              Colors.grey,
                                                                          fontStyle:
                                                                              FontStyle.italic,
                                                                        ),
                                                                      ),
                                                                    const SizedBox(
                                                                        height:
                                                                            4),
                                                                    Row(
                                                                      children: [
                                                                        Icon(
                                                                            Icons
                                                                                .bed,
                                                                            size:
                                                                                16,
                                                                            color: Color.fromARGB(
                                                                                255,
                                                                                169,
                                                                                97,
                                                                                14)),
                                                                        Text(
                                                                            " ${item['bedrooms']}"),
                                                                        const SizedBox(
                                                                            width:
                                                                                8),
                                                                        Icon(
                                                                            Icons
                                                                                .bathtub,
                                                                            size:
                                                                                16,
                                                                            color: Color.fromARGB(
                                                                                255,
                                                                                169,
                                                                                97,
                                                                                14)),
                                                                        Text(
                                                                            " ${item['bathrooms']}"),
                                                                      ],
                                                                    ),
                                                                    Row(
                                                                      children: [
                                                                        Icon(
                                                                            Icons
                                                                                .weekend,
                                                                            size:
                                                                                16,
                                                                            color: Color.fromARGB(
                                                                                255,
                                                                                169,
                                                                                97,
                                                                                14)),
                                                                        Text(item['livingRoom']
                                                                            ? " Living Room"
                                                                            : " No Living"),
                                                                        const SizedBox(
                                                                            width:
                                                                                8),
                                                                        Icon(
                                                                            Icons
                                                                                .kitchen,
                                                                            size:
                                                                                16,
                                                                            color: Color.fromARGB(
                                                                                255,
                                                                                169,
                                                                                97,
                                                                                14)),
                                                                        Text(item['kitchen']
                                                                            ? " Kitchen"
                                                                            : " No Kitchen"),
                                                                      ],
                                                                    ),
                                                                    const SizedBox(
                                                                        height:
                                                                            6),
                                                                    Text(
                                                                      "ugx.${item['price']}/mo",
                                                                      style: const TextStyle(
                                                                          color: Color.fromARGB(
                                                                              255,
                                                                              169,
                                                                              97,
                                                                              14),
                                                                          fontWeight:
                                                                              FontWeight.w600),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    )));*/
                                      },
                                    ),
                                  ),

                                  const SizedBox(height: 20),
                                ],
                              );
                            }).toList(),
                          ),
                        );
                      }
                    },
                  )
                ],
              ),
            ),
          ),
        )));
  }
}
