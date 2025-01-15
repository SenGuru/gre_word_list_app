import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For number input restriction
import 'package:gre_word_list_app/SharedPrefs.dart';

class OptionsPage extends StatefulWidget {
  @override
  _OptionsPageState createState() => _OptionsPageState();
}

class _OptionsPageState extends State<OptionsPage> {
  bool isAutoMoveOn = false;
  bool isSpellOut = false;
  int timeInterval = 5; // Default value for the time interval

  final TextEditingController _timeIntervalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // Load preferences for the switches and time interval
  void _loadPreferences() {
    setState(() {
      isAutoMoveOn = SharedPrefsHelper.getBool('auto_move_on', defaultValue: false);
      isSpellOut = SharedPrefsHelper.getBool('spell_out', defaultValue: false);
      timeInterval = SharedPrefsHelper.getInt('time_interval', defaultValue: 5);
      _timeIntervalController.text = timeInterval.toString();
    });
  }

  // Save the preference when toggled
  void _toggleAutoMoveOn(bool value) {
    setState(() {
      isAutoMoveOn = value;
      SharedPrefsHelper.saveBool('auto_move_on', value);
    });
  }

  void _toggleSpellOut(bool value) {
    setState(() {
      isSpellOut = value;
      SharedPrefsHelper.saveBool('spell_out', value);
    });
  }

  // Save the time interval value
  void _saveTimeInterval(String value) {
    int? interval = int.tryParse(value);
    if (interval != null && interval > 0) {
      setState(() {
        timeInterval = interval;
        SharedPrefsHelper.saveInt('time_interval', interval);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Options'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Automatically Move On',
                  style: TextStyle(fontSize: 16.0),
                ),
                Switch(
                  value: isAutoMoveOn,
                  onChanged: _toggleAutoMoveOn,
                ),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Spell Out',
                  style: TextStyle(fontSize: 16.0),
                ),
                Switch(
                  value: isSpellOut,
                  onChanged: _toggleSpellOut,
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Time Interval (seconds)',
                  style: TextStyle(fontSize: 16.0),
                ),
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    controller: _timeIntervalController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly, // Restrict input to numbers
                    ],
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    ),
                    onChanged: _saveTimeInterval,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timeIntervalController.dispose();
    super.dispose();
  }
}
