// ignore: unused_import
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:havadurumuapp_flutter/models/weathermodel.dart';

void main(List<String> args) {
  runApp(myhavadurumuapp());
}

class myhavadurumuapp extends StatelessWidget {
  const myhavadurumuapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: homepage(),
    );
  }
}

class homepage extends StatefulWidget {
  const homepage({super.key});

  @override
  State<homepage> createState() => _homepageState();
}

class _homepageState extends State<homepage> {
  List<String> sehirler = [
    "kayseri",
    "izmir",
    "ankara",
    "istanbul",
    "antalya",
    "mersin",
  ];
  String? secilensehir;
  Future<WeatherModel>? weatherfuture;
  void selectedcity(String sehir) {
    setState(() {
      secilensehir = sehir;
      weatherfuture = getweather(sehir);
    });
  }

  final dio = Dio(
    BaseOptions(
      baseUrl: "https://api.openweathermap.org/data/2.5",
      queryParameters: {
        "appid": 'b8b86703a9ff1b9f8ec6450f357a9f1b',
        "lang": 'tr',
        "units": 'metric',
      },
    ),
  );
  Future<WeatherModel> getweather(String secilensehir) async {
    final response = await dio.get(
      '/weather',
      queryParameters: {"q": secilensehir},
    );
    var model = WeatherModel.fromJson(response.data);
    debugPrint(model.name);
    return model;
  }

  Widget _buildweathercard(WeatherModel weatherModel) {
    return Card(
      margin: EdgeInsets.all(16),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              weatherModel.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: 2),
            Text(
              "${weatherModel.main.temp.round()}°",
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            SizedBox(height: 2),
            Text(weatherModel.weather[0].description),
            SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  children: [
                    Icon(Icons.water_drop),
                    Text(weatherModel.main.humidity.toString()),
                  ],
                ),
                SizedBox(width: 12),
                Column(
                  children: [
                    Icon(Icons.air),
                    Text(weatherModel.wind.speed.toString()),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("hava durumu")),
      body: Column(
        children: [
          if (weatherfuture != null)
            FutureBuilder(
              future: weatherfuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text(snapshot.error.toString()));
                }
                if (snapshot.hasData) {
                  return _buildweathercard(snapshot.data!);
                }
                return SizedBox();
              },
            ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(20),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemBuilder: (context, index) {
                final isselected = secilensehir == sehirler[index];
                return GestureDetector(
                  onTap: () => selectedcity(sehirler[index]),
                  child: Card(
                    color:
                        isselected
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                    surfaceTintColor: Colors.deepPurple,
                    child: Center(child: Text(sehirler[index])),
                  ),
                );
              },
              itemCount: sehirler.length,
            ),
          ),
        ],
      ),
    );
  }
}
