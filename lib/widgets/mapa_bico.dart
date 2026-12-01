import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class MapaBico extends StatelessWidget {
  const MapaBico({super.key, this.ponto, this.aoMarcar});
  final LatLng? ponto;
  final ValueChanged<LatLng>? aoMarcar;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: SizedBox(
      height: 300,
      child: FlutterMap(
        options: MapOptions(
          initialCenter: ponto ?? const LatLng(-27.214, -49.643),
          initialZoom: ponto == null ? 13 : 15,
          minZoom: 3,
          maxZoom: 19,
          interactionOptions: const InteractionOptions(
            flags:
                InteractiveFlag.drag |
                InteractiveFlag.pinchZoom |
                InteractiveFlag.doubleTapZoom |
                InteractiveFlag.scrollWheelZoom,
          ),
          onTap: aoMarcar == null ? null : (_, local) => aoMarcar!(local),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'br.edu.unidavi.bicolocal',
            maxNativeZoom: 19,
          ),
          if (ponto != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: ponto!,
                  width: 44,
                  height: 44,
                  alignment: Alignment.topCenter,
                  child: const Icon(
                    Icons.location_pin,
                    size: 44,
                    color: Color(0xffff5479),
                  ),
                ),
              ],
            ),
          Align(
            alignment: Alignment.bottomRight,
            child: Material(
              color: const Color(0xee101426),
              child: InkWell(
                onTap: () =>
                    launchUrl(Uri.https('www.openstreetmap.org', '/copyright')),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  child: Text(
                    '© OpenStreetMap contributors',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
