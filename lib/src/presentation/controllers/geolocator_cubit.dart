import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:logger/web.dart';

import '../core/worker.dart';
import 'geolocator_state.dart';

class GeolocatorCubit extends Cubit<GeolocatorState> {
  GeolocatorCubit() : super(GeolocatorState());

  final LocationSettings locationSettings = LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 0,
  );

  StreamSubscription<Position>? locationStream;

  Future<void> getStatus() async {
    Logger().i('Obteniendo status');
    emit(state.copyWith(status: const Loading()));
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Logger().i('Servicio no habilitado');
      emit(state.copyWith(status: const Success(GeolocatorStatus.disabled)));
      return;
    }
    Logger().i('Servicio habilitado, obteniendo estado de permiso');
    final status = await Geolocator.checkPermission();
    Logger().i('Estado de permiso: $status');
    _emitGeolocatorStatus(status);
  }

  Future<void> addMarker(Marker marker) async {
    emit(state.copyWith(markers: [...state.markers, marker]));
  }

  Future<void> requestPermission() async {
    emit(state.copyWith(status: const Loading()));
    final status = await Geolocator.requestPermission();
    _emitGeolocatorStatus(status);
  }

  Future<void> getRoute() async {
    final response = await http.post(
      Uri.parse(
        'https://graphhopper.com/api/1/route?key=aac7b42c-390c-40c2-a6de-1966fa244356',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        "profile": "car",
        "points_encoded": false,
        'points': state.markers
            .map((marker) => [marker.point.longitude, marker.point.latitude])
            .toList(),
      }),
    );

    final body = jsonDecode(response.body);

    final points = body['paths'][0]['points']['coordinates'] as List<dynamic>;

    final polyline = Polyline<LatLng>(
      points:
          points.map((point) => LatLng(point[1], point[0])).toList(),
      strokeWidth: 4,
      color: Colors.blue,
    );

    emit(state.copyWith(polyline: polyline));
  }

  Future<void> cleanMap() async {
    emit(state.copyWith(markers: []));
    emit(state.cleanPolyline());
  }

  void _emitGeolocatorStatus(LocationPermission status) {
    switch (status) {
      case LocationPermission.denied:
        emit(state.copyWith(status: const Success(GeolocatorStatus.denied)));
        break;
      case LocationPermission.deniedForever:
        emit(
          state.copyWith(
            status: const Success(GeolocatorStatus.permanentlyDenied),
          ),
        );
        break;
      default:
        emit(state.copyWith(status: const Success(GeolocatorStatus.granted)));
    }
  }

  Future<void> getCurrentPosition() async {
    try {
      emit(state.copyWith(currentPosition: const Loading()));
      final position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );
      emit(state.copyWith(currentPosition: Success(position)));
    } catch (e) {
      emit(
        state.copyWith(
          currentPosition: Error(
            'An error occurred while getting the position',
          ),
        ),
      );
    }
  }

  Future<void> goToSetting() async {
    await Geolocator.openLocationSettings();
  }

  Future<void> goToAppSettings() async {
    await Geolocator.openAppSettings();
  }

  Future<void> getRealTimePosition() async {
    try {
      if (locationStream == null) {
        Logger().i('Obteniendo stream de locacion');
        locationStream =
            Geolocator.getPositionStream(
              locationSettings: locationSettings,
            ).listen((position) {
              Logger().i('Posicion: $position');
              emit(state.copyWith(position: Success(position)));
            });
      }
    } catch (e) {
      emit(
        state.copyWith(
          position: Error('An error occurred while getting the position'),
        ),
      );
    }
  }

  void stopRealTimePosition() async {
    locationStream?.cancel();
    locationStream = null;
  }
}
