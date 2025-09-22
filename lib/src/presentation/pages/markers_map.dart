import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/geolocator_cubit.dart';
import '../controllers/geolocator_state.dart';

class MarkersMap extends StatelessWidget {
  const MarkersMap({super.key});

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(-34.599722222222, -58.381944444444),
        onLongPress: (tapPosition, latLng) {
          BlocProvider.of<GeolocatorCubit>(context).addMarker(
            Marker(
              point: latLng,
              child: Icon(Icons.add_location, color: Colors.black, size: 48),
            ),
          );
        },
      ),
      children: [
        TileLayer(
          urlTemplate:
              'https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=BnYF74VpwTBnnAR7Sl4F',
          userAgentPackageName:
              'FlutterMapsExample (contact: molleker.l.m@gmail.com)',
        ),
        BlocBuilder<GeolocatorCubit, GeolocatorState>(
          bloc: BlocProvider.of<GeolocatorCubit>(context),
          buildWhen: (previous, current) => current.markers != previous.markers,
          builder: (context, state) => MarkerLayer(markers: state.markers),
        ),
        BlocBuilder<GeolocatorCubit, GeolocatorState>(
          bloc: BlocProvider.of<GeolocatorCubit>(context),
          buildWhen: (previous, current) =>
              current.polyline != previous.polyline,
          builder: (context, state) {
            if (state.polyline != null) {
              return PolylineLayer<LatLng>(polylines: [state.polyline!]);
            } else {
              return SizedBox.shrink();
            }
          },
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    BlocProvider.of<GeolocatorCubit>(context).getRoute();
                  },
                  child: Text('Generate route'),
                ),
                ElevatedButton(
                  onPressed: () {
                    BlocProvider.of<GeolocatorCubit>(context).cleanMap();
                  },
                  child: Text('Clean map'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
