import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'travel.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Travel API',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TravelPage(),
    );
  }
}

class TravelPage extends StatefulWidget {
  const TravelPage({super.key});

  @override
  State<TravelPage> createState() => _TravelPageState();
}

class _TravelPageState extends State<TravelPage> {
  late Future<List<Travel>> Travels;

  @override
  void initState() {
    super.initState();
    Travels = fetchTravels();
  }

  Future<List<Travel>> fetchTravels() async {
    final response = await http.get(
      Uri.parse(
        'http://localhost/flutter_application_travel/php_api/Travel.php',
        // ถ้าเป็น Flutter Web เปลี่ยนเป็น localhost
      ),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData =
          json.decode(response.body);

      if (jsonData['success'] == true) {
        List list = jsonData['data'];
        return list.map((e) => Travel.fromJson(e)).toList();
      } else {
        throw Exception('API ส่ง success = false');
      }
    } else {
      throw Exception('ไม่สามารถโหลดข้อมูลได้');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('สถานที่PARTY'),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Travel>>(
        future: Travels,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'เกิดข้อผิดพลาด:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          } else if (!snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return const Center(
                child: Text('ไม่พบข้อมูลสินค้า'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final Travel = snapshot.data![index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      child:
                          Text(Travel.id.toString()),
                    ),
                    title: Text(Travel.name),
                    subtitle: Text(
                        ' ${Travel.description} '),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
