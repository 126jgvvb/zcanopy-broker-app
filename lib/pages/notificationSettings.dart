import 'package:flutter/material.dart';

class NotificationSettingsPage extends StatefulWidget {
  @override
  _NotificationSettingsPageState createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool generalNotification = true;
  bool sound = true;
  bool vibrate = false;
  bool specialOffers = true;
  bool promoDiscount = false;
  bool payments = true;
  bool cashback = false;
  bool appUpdates = true;
  bool newService = false;
  bool newTips = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Notification", style: TextStyle(color: Colors.black)),
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          elevation: 0,
        ),
        body: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/background.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              color: Colors.white.withOpacity(0.85),
              child: ListView(
                children: [
                  buildSwitchTile("General Notification", generalNotification,
                      (val) {
                    setState(() => generalNotification = val);
                  }),
                  buildSwitchTile("Sound", sound, (val) {
                    setState(() => sound = val);
                  }),
                  buildSwitchTile("Vibrate", vibrate, (val) {
                    setState(() => vibrate = val);
                  }),
                  buildSwitchTile("Special Offers", specialOffers, (val) {
                    setState(() => specialOffers = val);
                  }),
                  buildSwitchTile("Promo & Discount", promoDiscount, (val) {
                    setState(() => promoDiscount = val);
                  }),
                  buildSwitchTile("Payments", payments, (val) {
                    setState(() => payments = val);
                  }),
                  buildSwitchTile("App Updates", appUpdates, (val) {
                    setState(() => appUpdates = val);
                  }),
                  buildSwitchTile("New Service Available", newService, (val) {
                    setState(() => newService = val);
                  }),
                  buildSwitchTile("New Tips Available", newTips, (val) {
                    setState(() => newTips = val);
                  }),
                ],
              ),
            )));
  }

  Widget buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(title,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      value: value,
      activeColor: Colors.blue,
      onChanged: onChanged,
    );
  }
}
