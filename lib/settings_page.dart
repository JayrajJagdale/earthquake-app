import 'package:earthquake_app/providers/app_data_provider.dart';
import 'package:earthquake_app/utils/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Consumer<AppDataProvider>(
        builder: (context, provider, child) => ListView(
          padding: const EdgeInsets.all(8.0),
          children: [
            Text(
              'Time Settings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Card(
              child: Column(
                children: [
                  ListTile(
                    title: const Text('Start time'),
                    subtitle: Text(provider.startTime),
                    trailing: IconButton(
                      onPressed: () async {
                        final date = await selectDate();
                        print(date);
                        if (date != null) {
                          provider.setStartTime(date);
                        }
                      },
                      icon: const Icon(Icons.calendar_month),
                    ),
                  ),
                  ListTile(
                    title: const Text('End time'),
                    subtitle: Text(provider.endTime),
                    trailing: IconButton(
                      onPressed: () async {
                        final date = await selectDate();
                        if (date != null) {
                          provider.setEndTime(date);
                        }
                      },
                      icon: const Icon(Icons.calendar_month),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      provider.getEarthquakeData();
                      showMsg(context, 'Times are updated');
                      Navigator.pop(context);
                    },
                    child: const Text('Update Time Changes'),
                  ),
                ],
              ),
            ),
            Text(
              'Location Settings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Card(
              child: SwitchListTile(
                title: Text(provider.currentCity ?? 'Your city is unknown'),
                subtitle: provider.currentCity == null
                    ? null
                    : Text(
                        'Earthquake data will be shown within ${provider.maxRadiusKm} km radius from ${provider.currentCity}',
                      ),
                value: provider.shouldUseLocation,
                onChanged: (value) async {
                  EasyLoading.show(status: 'Getting location...');
                  await provider.setLocation(value);
                  EasyLoading.dismiss();
                },
              ),
            ),
            provider.shouldUseLocation
                ? Column(
                    children: [
                      Text(
                        'Set new MaxRadius',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Slider(
                        value: provider.maxRadiusKm.clamp(500.0, 5000.0),
                        onChanged: (value) {
                          provider.sliderMaxRadius(value);
                          print(value);
                        },
                        divisions: 9,
                        min: 500,
                        max: 5000,
                        label: '${provider.maxRadiusKm.round()} km',
                        onChangeEnd: (value) => provider.getEarthquakeData(),
                      ),
                    ],
                  )
                : Text('On the location setting'),

            Text(
              'Set new Magnitude',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Slider(
              value: provider.minmagnitude.clamp(1.0, 10.0),
              onChanged: (value) {
                provider.sliderMinMagnitude(value);
                print(value);
              },
              divisions: 18,
              min: 1,
              max: 10,
              label: provider.minmagnitude.toStringAsFixed(1),
              onChangeEnd: (value) => provider.getEarthquakeData(),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> selectDate() async {
    final dt = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDate: DateTime.now(),
    );
    if (dt != null) {
      return getFormattedDateTime(dt.millisecondsSinceEpoch);
    }
    return null;
  }
}
