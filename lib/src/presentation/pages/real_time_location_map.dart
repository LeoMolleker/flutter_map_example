import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/geolocator_cubit.dart';
import '../controllers/geolocator_state.dart';

class RealTimeLocationMap extends StatefulWidget {
  const RealTimeLocationMap({super.key});

  @override
  State<RealTimeLocationMap> createState() => _RealTimeLocationMapState();
}

class _RealTimeLocationMapState extends State<RealTimeLocationMap> {
  late final MapController mapController;
  late final GeolocatorCubit geolocatorCubit;

  @override
  void initState() {
    mapController = MapController();
    geolocatorCubit = BlocProvider.of<GeolocatorCubit>(context);
    unawaited(geolocatorCubit.getRealTimePosition());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GeolocatorCubit, GeolocatorState>(
      listenWhen: (previous, current) => current.position.value != null && current.position != previous.position,
      listener: (context, state) {
        if (state.position.value != null) {
          mapController.move(
            LatLng(
              state.position.value!.latitude,
              state.position.value!.longitude,
            ),
            15,
          );
        }
      },
      child: FlutterMap(
        mapController: mapController,
        options: MapOptions(),
        children: [
          TileLayer(
            urlTemplate:
                'https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=BnYF74VpwTBnnAR7Sl4F',
            userAgentPackageName:
                'FlutterMapsExample (contact: molleker.l.m@gmail.com)',
          ),
          BlocBuilder<GeolocatorCubit, GeolocatorState>(
            bloc: BlocProvider.of<GeolocatorCubit>(context),
            buildWhen: (previous, current) =>
                current.position.value != null &&
                current.position != previous.position,
            builder: (context, state) => state.position.value == null
                ? SizedBox.shrink()
                : MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(
                          state.position.value!.latitude,
                          state.position.value!.longitude,
                        ),
                        child: Icon(Icons.person, color: Colors.black, size: 48),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  @override
  dispose() {
    geolocatorCubit.stopRealTimePosition();
    super.dispose();
  }
}
