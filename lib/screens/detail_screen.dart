import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/user.dart';
import '../services/api_service.dart';
import '../widgets/app_error_widget.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.userId,
    required this.apiService,
  });

  final int userId;
  final ApiService apiService;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<User> _futureUser;

  @override
  void initState() {
    super.initState();
    _futureUser = widget.apiService.getUser(widget.userId);
  }

  void _retry() {
    setState(() {
      _futureUser = widget.apiService.getUser(widget.userId);
    });
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$label$value',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Деталі користувача'),
      ),
      body: FutureBuilder<User>(
        future: _futureUser,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return AppErrorWidget(
              message: snapshot.error.toString().replaceFirst('Exception: ', ''),
              onRetry: _retry,
            );
          }

          if (!snapshot.hasData) {
            return AppErrorWidget(
              message: 'Дані користувача відсутні',
              onRetry: _retry,
            );
          }

          final user = snapshot.data!;
          final lat = double.tryParse(user.address.geo.lat) ?? 0.0;
          final lng = double.tryParse(user.address.geo.lng) ?? 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _infoRow(Icons.person_outline, 'Username: ', user.username),
                    _infoRow(Icons.email_outlined, 'Email: ', user.email),
                    _infoRow(Icons.phone_outlined, 'Phone: ', user.phone),
                    _infoRow(Icons.language_outlined, 'Website: ', user.website),
                    _sectionTitle('Компанія'),
                    Text(
                      user.company.name,
                      style: const TextStyle(fontSize: 16),
                    ),
                    _sectionTitle('Адреса'),
                    Text(
                      '${user.address.street}, ${user.address.city}, ${user.address.zipcode}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    _sectionTitle('Координати'),
                    Text(
                      'Lat: ${user.address.geo.lat}, Lng: ${user.address.geo.lng}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(lat, lng),
                            initialZoom: 4,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.example.f1utter11_1',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(lat, lng),
                                  width: 40,
                                  height: 40,
                                  child: const Icon(
                                    Icons.location_on,
                                    size: 40,
                                    color: Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}